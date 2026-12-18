import { Injectable, Logger } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { PrismaService } from '../../prisma/prisma.service';
import { PaymobService } from './paymob.service';

/** Online payments: a checkout the company pays on, and the callback that confirms it. */
@Injectable()
export class PaymentsService {
  private readonly logger = new Logger(PaymentsService.name);

  constructor(
    private readonly tenant: TenantService,
    private readonly prisma: PrismaService,
    private readonly paymob: PaymobService,
  ) {}

  /** Starts a checkout for one plan and returns the URL to open. */
  async checkout(ctx: AuthContext, planCode: string, billingCycle: string) {
    if (!this.paymob.configured) {
      throw new AppError(
        503,
        'PAYMENTS_UNAVAILABLE',
        'الدفع الأونلاين مش متاح دلوقتي. اختار باقة وهنبعت طلب لفريق المنصة.',
      );
    }
    const plan = await this.prisma.plan.findUnique({ where: { code: planCode } });
    if (!plan || !plan.isActive) {
      throw AppError.validation([{ field: 'planCode', code: 'not_found' }], 'الباقة غير متاحة.');
    }
    const months = billingCycle === 'yearly' ? 12 : 1;
    const amount = Number(plan.priceMonthly.toString()) * months;
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: ctx.userId } });
    const [firstName, ...rest] = (user.fullName ?? '').split(' ');

    const intention = await this.paymob.createCheckout({
      amountCents: Math.round(amount * 100),
      currency: 'EGP',
      planName: plan.name,
      reference: `${ctx.tenantId}:${plan.code}:${months}`,
      customer: {
        firstName: firstName || 'عميل',
        lastName: rest.join(' ') || 'سكنا',
        email: user.email,
        phone: user.phoneE164 ?? '+201000000000',
      },
    });

    await this.prisma.paymentAttempt.create({
      data: {
        tenantId: ctx.tenantId,
        planId: plan.id,
        billingCycle: billingCycle === 'yearly' ? 'yearly' : 'monthly',
        amount,
        currency: 'EGP',
        status: 'pending',
        provider: 'paymob',
        providerRef: intention.intentionId,
      },
    });
    return { url: intention.url, amount, currency: 'EGP' };
  }

  /**
   * Paymob's callback. A payment only becomes a subscription when the signature
   * checks out and the transaction says it succeeded.
   */
  async handleCallback(body: Record<string, any>, receivedHmac: string) {
    const ok = this.paymob.verifyHmac(body, receivedHmac);
    const obj = (body.obj ?? {}) as Record<string, any>;
    const order = (obj.order ?? {}) as Record<string, any>;
    const reference: string = order.merchant_order_id ?? '';
    const [tenantId, planCode, monthsText] = reference.split(':');

    const attempt = await this.prisma.paymentAttempt.findFirst({
      where: { providerRef: obj.intention_id ? String(obj.intention_id) : undefined },
      orderBy: { createdAt: 'desc' },
    });

    if (!ok) {
      if (attempt) {
        await this.prisma.paymentAttempt.update({
          where: { id: attempt.id },
          data: { status: 'failed', failureReason: 'HMAC mismatch' },
        });
      }
      this.logger.warn('paymob callback with a bad signature');
      return { received: true };
    }

    const success = obj.success === true;
    if (attempt) {
      await this.prisma.paymentAttempt.update({
        where: { id: attempt.id },
        data: {
          status: success ? 'paid' : 'failed',
          providerRef: String(obj.id ?? attempt.providerRef),
          failureReason: success ? null : String(obj.data?.message ?? 'declined'),
        },
      });
    }
    if (!success || !tenantId || !planCode) {
      return { received: true };
    }

    const plan = await this.prisma.plan.findUnique({ where: { code: planCode } });
    if (!plan) return { received: true };
    const months = monthsText === '12' ? 12 : 1;
    const periodEnd = new Date();
    periodEnd.setMonth(periodEnd.getMonth() + months);

    // The subscription is written inside the company's own context.
    await this.tenant.run(tenantId, async (tx) => {
      const existing = await tx.subscription.findFirst({
        where: { tenantId, status: 'active' },
        orderBy: { createdAt: 'desc' },
      });
      if (existing) {
        await tx.subscription.update({
          where: { id: existing.id },
          data: { planId: plan.id, status: 'active', currentPeriodEnd: periodEnd },
        });
      } else {
        await tx.subscription.create({
          data: {
            tenantId,
            planId: plan.id,
            status: 'active',
            currentPeriodEnd: periodEnd,
          },
        });
      }
      await tx.tenant.update({ where: { id: tenantId }, data: { status: 'active' } });
    });
    return { received: true };
  }
}
