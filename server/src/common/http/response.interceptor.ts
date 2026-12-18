import { CallHandler, ExecutionContext, Injectable, NestInterceptor } from '@nestjs/common';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { isPaginated } from './pagination';
import { requestIdOf } from './request-id';

/**
 * One response envelope for the whole API (contract §3):
 *   single: { data, meta: { requestId, tenantId } }
 *   list:   { data, page: { limit, nextCursor, hasMore }, meta }
 */
@Injectable()
export class ResponseInterceptor implements NestInterceptor {
  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const request = context.switchToHttp().getRequest();
    const auth = request.auth as { tenantId?: string } | undefined;
    const meta = { requestId: requestIdOf(request), tenantId: auth?.tenantId ?? null };

    return next.handle().pipe(
      map((result) => {
        if (result === undefined || result === null) return { data: null, meta };
        if (isPaginated(result)) return { data: result.data, page: result.page, meta };
        return { data: result, meta };
      }),
    );
  }
}
