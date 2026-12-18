import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { IS_PUBLIC_KEY } from '../decorators/public.decorator';
import { PERMISSIONS_KEY } from '../decorators/permissions.decorator';
import { AppError } from '../errors/app-error';
import { AuthContext } from '../types/auth-context';

/** Route-level authorization, checked before the handler runs (contract §1.3). */
@Injectable()
export class PermissionsGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) return true;

    const required =
      this.reflector.getAllAndOverride<string[]>(PERMISSIONS_KEY, [
        context.getHandler(),
        context.getClass(),
      ]) ?? [];
    if (required.length === 0) return true;

    const auth = context.switchToHttp().getRequest<{ auth?: AuthContext }>().auth;
    if (!auth) throw AppError.unauthenticated();

    const missing = required.filter((permission) => !auth.permissions.includes(permission));
    if (missing.length > 0) {
      throw AppError.forbidden(`لا تملك صلاحية تنفيذ هذه العملية (${missing.join(', ')}).`);
    }
    return true;
  }
}
