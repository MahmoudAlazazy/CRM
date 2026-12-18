import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

export type PaymentMode = 'manual' | 'online';

/** Platform-wide switches the owner controls, stored as rows so they survive a deploy. */
@Injectable()
export class PlatformSettingsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async paymentMode(): Promise<PaymentMode> {
    const row = await this.prisma.platformSetting.findUnique({ where: { key: 'paymentMode' } });
    return row?.value === 'online' ? 'online' : 'manual';
  }

  /** What the app needs to draw the subscription screen, and nothing more. */
  async publicSettings() {
    const mode = await this.paymentMode();
    return { paymentMode: mode, onlineAvailable: mode === 'online' && this.paymobConfigured() };
  }

  paymobConfigured(): boolean {
    return Boolean(
      process.env.PAYMOB_API_KEY &&
        process.env.PAYMOB_INTEGRATION_ID &&
        process.env.PAYMOB_HMAC_SECRET,
    );
  }

  async setPaymentMode(ctx: AuthContext, mode: PaymentMode) {
    if (mode !== 'manual' && mode !== 'online') {
      throw AppError.validation([{ field: 'paymentMode', code: 'invalid' }], 'وضع دفع غير معروف.');
    }
    const before = await this.paymentMode();
    // Inside the platform tenant's own context, so the audit row is written
    // under row-level security like every other audit event.
    const row = await this.tenant.run(ctx.tenantId, async (tx) => {
      const saved = await tx.platformSetting.upsert({
        where: { key: 'paymentMode' },
        create: { key: 'paymentMode', value: mode, updatedBy: ctx.userId },
        update: { value: mode, updatedBy: ctx.userId },
      });
      // Every switch of the payment mode is recorded with who changed it.
      await this.audit.record(tx as never, ctx, {
        action: 'platform.payment_mode',
        entityType: 'platform_setting',
        entityId: null,
        before: { paymentMode: before },
        after: { paymentMode: mode },
      });
      return saved;
    });
    return {
      paymentMode: row.value,
      onlineAvailable: mode === 'online' && this.paymobConfigured(),
      previous: before,
    };
  }
}
