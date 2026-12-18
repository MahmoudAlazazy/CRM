import { Injectable, Logger } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';

export interface IntentionInput {
  amountCents: number;
  currency: string;
  planName: string;
  reference: string;
  customer: { firstName: string; lastName: string; email: string; phone: string };
}

/**
 * Paymob (Accept) intentions. Every key comes from the environment; when one is
 * missing the service reports itself unavailable instead of failing mid-payment.
 */
@Injectable()
export class PaymobService {
  private readonly logger = new Logger(PaymobService.name);

  private get secretKey() {
    return process.env.PAYMOB_SECRET_KEY ?? '';
  }

  private get publicKey() {
    return process.env.PAYMOB_PUBLIC_KEY ?? '';
  }

  private get integrationId() {
    return process.env.PAYMOB_INTEGRATION_ID ?? '';
  }

  get hmacSecret() {
    return process.env.PAYMOB_HMAC_SECRET ?? '';
  }

  get baseUrl() {
    return process.env.PAYMOB_BASE_URL ?? 'https://accept.paymob.com';
  }

  get checkoutBaseUrl() {
    return process.env.PAYMOB_CHECKOUT_URL ?? 'https://eg.checkout.paymob.com';
  }

  get configured(): boolean {
    return Boolean(this.secretKey && this.publicKey && this.integrationId && this.hmacSecret);
  }

  /** Creates an intention and returns the URL the customer pays on. */
  async createCheckout(input: IntentionInput): Promise<{ url: string; intentionId: string }> {
    if (!this.configured) {
      throw new AppError(
        503,
        'PAYMENTS_UNAVAILABLE',
        'الدفع الأونلاين مش متاح دلوقتي. اختار باقة وهنبعت طلب لفريق المنصة.',
      );
    }
    const response = await fetch(`${this.baseUrl}/v1/intention/`, {
      method: 'POST',
      headers: {
        'content-type': 'application/json',
        authorization: `Token ${this.secretKey}`,
      },
      body: JSON.stringify({
        amount: input.amountCents,
        currency: input.currency,
        payment_methods: [Number(this.integrationId)],
        items: [{ name: input.planName, amount: input.amountCents, quantity: 1 }],
        billing_data: {
          first_name: input.customer.firstName,
          last_name: input.customer.lastName,
          email: input.customer.email,
          phone_number: input.customer.phone,
        },
        special_reference: input.reference,
      }),
    });
    const body = (await response.json().catch(() => ({}))) as Record<string, unknown>;
    if (!response.ok) {
      this.logger.warn(`paymob intention failed: ${response.status}`);
      throw new AppError(502, 'PAYMENT_PROVIDER_ERROR', 'مزود الدفع رفض الطلب. جرّب تاني.');
    }
    const clientSecret = body.client_secret as string | undefined;
    const intentionId = (body.id as string | number | undefined)?.toString() ?? '';
    if (!clientSecret) {
      throw new AppError(502, 'PAYMENT_PROVIDER_ERROR', 'مزود الدفع مرجّعش بيانات الدفع.');
    }
    return {
      url: `${this.checkoutBaseUrl}/?publicKey=${this.publicKey}&clientSecret=${clientSecret}`,
      intentionId,
    };
  }

  /**
   * Paymob signs the transaction fields in a fixed order; recomputing the same
   * order here is what proves the callback really came from them.
   */
  verifyHmac(payload: Record<string, any>, received: string): boolean {
    if (!this.hmacSecret || !received) return false;
    const obj = (payload.obj ?? payload) as Record<string, any>;
    const fields = [
      'amount_cents',
      'created_at',
      'currency',
      'error_occured',
      'has_parent_transaction',
      'id',
      'integration_id',
      'is_3d_secure',
      'is_auth',
      'is_capture',
      'is_refund',
      'is_standalone_payment',
      'is_voided',
      'order.id',
      'owner',
      'pending',
      'source_data.pan',
      'source_data.sub_type',
      'source_data.type',
      'success',
    ];
    const read = (path: string): string => {
      const parts = path.split('.');
      let value: any = obj;
      for (const part of parts) value = value?.[part];
      if (value === true) return 'true';
      if (value === false) return 'false';
      return value === undefined || value === null ? '' : String(value);
    };
    const message = fields.map(read).join('');
    // eslint-disable-next-line @typescript-eslint/no-var-requires
    const { createHmac, timingSafeEqual } = require('crypto') as typeof import('crypto');
    const expected = createHmac('sha512', this.hmacSecret).update(message).digest('hex');
    const a = Buffer.from(expected, 'utf8');
    const b = Buffer.from(received.toLowerCase(), 'utf8');
    return a.length === b.length && timingSafeEqual(a, b);
  }
}
