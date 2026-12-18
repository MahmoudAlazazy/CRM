import { SetMetadata } from '@nestjs/common';

export const AUTHENTICATED_ONLY_KEY = 'authenticatedOnly';

/**
 * Marks a route that any signed-in person may call and that needs no particular
 * permission: your own profile, your own sessions, signing out.
 *
 * The permission guard is fail-closed: a route with neither @Public(),
 * @RequirePermissions() nor this decorator is refused, so a new controller can
 * never be reachable just because its author forgot an annotation.
 */
export const AuthenticatedOnly = () => SetMetadata(AUTHENTICATED_ONLY_KEY, true);
