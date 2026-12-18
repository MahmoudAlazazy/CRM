import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import { Request } from 'express';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantService } from '../tenant/tenant.service';
import { AppError } from '../errors/app-error';
import { IS_PUBLIC_KEY } from '../decorators/public.decorator';
import { requestIdOf } from '../http/request-id';
import { AccessTokenPayload, AuthContext } from '../types/auth-context';

/**
 * Verifies the access token, then re-reads the session, user, membership and the role's
 * permissions on every request. The token carries no permissions, so a role change, a
 * suspension or a logout applies on the very next call (contract §2).
 */
@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(
    private readonly jwt: JwtService,
    private readonly prisma: PrismaService,
    private readonly tenant: TenantService,
    private readonly reflector: Reflector,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) return true;

    const request = context.switchToHttp().getRequest<Request & { auth?: AuthContext }>();
    const token = this.extractToken(request);
    if (!token) throw AppError.unauthenticated('سجّل الدخول للمتابعة.');

    let payload: AccessTokenPayload;
    try {
      payload = await this.jwt.verifyAsync<AccessTokenPayload>(token);
    } catch (error) {
      const name = (error as Error).name;
      throw AppError.tokenInvalid(
        name === 'TokenExpiredError'
          ? 'انتهت صلاحية الجلسة، سجّل الدخول مرة أخرى.'
          : 'رمز الدخول غير صالح.',
      );
    }
    if (payload.typ !== 'access') throw AppError.tokenInvalid('رمز الدخول غير صالح.');

    const session = await this.prisma.session.findUnique({
      where: { id: payload.sid },
      include: { user: true },
    });
    if (!session || session.userId !== payload.sub) throw AppError.tokenRevoked();
    if (session.revokedAt) throw AppError.tokenRevoked();
    if (session.expiresAt.getTime() <= Date.now()) throw AppError.tokenRevoked();
    if (session.user.status !== 'active') {
      throw new AppError(403, 'ACCOUNT_DISABLED', 'هذا الحساب موقوف.');
    }

    const loaded = await this.tenant.run(payload.tid, async (tx) => {
      const membership = await tx.membership.findFirst({
        where: { id: payload.mid, tenantId: payload.tid, userId: session.userId },
        include: { role: true, tenant: true },
      });
      const permissionRows = membership
        ? await tx.rolePermission.findMany({
            where: { tenantId: payload.tid, roleId: membership.roleId },
            include: { permission: true },
          })
        : [];
      return { membership, permissionRows };
    });
    const membership = loaded.membership;
    if (!membership || membership.status !== 'active') {
      throw AppError.forbidden('العضوية غير نشطة في هذه الشركة.');
    }
    if (membership.tenant.status === 'suspended' || membership.tenant.status === 'closed') {
      throw AppError.forbidden('هذه الشركة موقوفة.');
    }

    const permissions = loaded.permissionRows.map((row) => row.permission.key);
    if (session.user.isPlatformOwner) permissions.push('system.console.view');

    request.auth = {
      userId: session.userId,
      tenantId: membership.tenantId,
      membershipId: membership.id,
      roleKey: membership.role.key,
      roleName: membership.role.name,
      permissions: [...new Set(permissions)],
      sessionId: session.id,
      isPlatformOwner: session.user.isPlatformOwner,
      requestId: requestIdOf(request),
    };

    void this.prisma.session
      .update({ where: { id: session.id }, data: { lastUsedAt: new Date() } })
      .catch(() => undefined);

    return true;
  }

  private extractToken(request: Request): string | null {
    const header = request.headers.authorization;
    if (!header) return null;
    const [scheme, value] = header.split(' ');
    if (scheme?.toLowerCase() !== 'bearer' || !value) return null;
    return value.trim();
  }
}
