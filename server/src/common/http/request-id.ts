import { randomBytes } from 'crypto';
import { NextFunction, Request, Response } from 'express';

export const REQUEST_ID_HEADER = 'x-request-id';

/** Every request gets a correlation id, echoed in the header, the body and the audit trail. */
export function requestIdMiddleware(req: Request, res: Response, next: NextFunction): void {
  const incoming = req.headers[REQUEST_ID_HEADER];
  const requestId =
    typeof incoming === 'string' && /^[A-Za-z0-9_-]{8,64}$/.test(incoming)
      ? incoming
      : `req_${randomBytes(9).toString('base64url')}`;
  (req as Request & { requestId: string }).requestId = requestId;
  res.setHeader('X-Request-Id', requestId);
  next();
}

export function requestIdOf(req: Request): string {
  return (req as Request & { requestId?: string }).requestId ?? 'req_unknown';
}
