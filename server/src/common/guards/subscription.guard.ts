import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { IS_PUBLIC_KEY } from '../decorators/public.decorator';
import { AppError } from '../errors/app-error';
import { TenantService } from '../tenant/tenant.service';

/// Paths a company can still use after its trial ends: signing in, its own
/// account, asking for a plan, and paying.
const ALLOWED_PREFIXES = [
  '/api/v1/auth',
  '/api/v1/billing',
  '/api/v1/platform',
  '/api/v1/health',
];

const WRITE_METHODS = new Set(['POST', 'PATCH', 'PUT', 'DELETE']);

/**
 * A company whose trial ran out and that has no active paid plan can still read
 * everything and still sign in, ask for a plan and pay. Every other write is
 * refused with a clear Arabic message until the subscription is approved.
 */
@Injectable()
export class SubscriptionGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly tenantService: TenantService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const method: string = request.method ?? 'GET';
    if (!WRITE_METHODS.has(method)) return true;

    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) return true;

    const path: string = request.route?.path ?? request.url ?? '';
    const full = request.originalUrl ?? request.url ?? '';
    if (ALLOWED_PREFIXES.some((prefix) => full.startsWith(prefix))) return true;
    void path;

    const auth = (request.user ?? request.auth) as
      | { tenantId?: string; isPlatformOwner?: boolean }
      | undefined;
    if (!auth?.tenantId) return true;
    if (auth.isPlatformOwner) return true;

    // Read the company's live state: an approval in the console has to lift the
    // restriction on the very next request.
    // The tenant registry is under row-level security, so the row is only
    // visible inside its own tenant context.
    const tenant = await this.tenantService.run(auth.tenantId, (tx) =>
      tx.tenant.findUnique({
        where: { id: auth.tenantId },
        select: { status: true, trialEndsAt: true },
      }),
    );
    if (!tenant) return true;
    if (tenant.status === 'suspended' || tenant.status === 'closed') {
      throw new AppError(403, 'TENANT_SUSPENDED', 'الشركة موقوفة. تواصل مع الدعم.');
    }
    if (tenant.status === 'active') return true;
    const ends = tenant.trialEndsAt ? new Date(tenant.trialEndsAt) : null;
    if (ends && ends.getTime() > Date.now()) return true;
    throw new AppError(
      402,
      'TRIAL_ENDED',
      'التجربة خلصت. البيانات كلها موجودة وبتتقرأ عادي، بس الإضافة والتعديل بيتفتحوا بعد الاشتراك. اضغط «اشترك دلوقتي».',
    );
  }
}
