import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { Request, Response } from 'express';
import { env } from '../../config/env';
import { AppError, ErrorCode } from '../errors/app-error';
import { RATE_LIMIT_KEY, RateLimitOptions } from '../decorators/rate-limit.decorator';

interface Bucket { count: number; resetAt: number }

/** Fixed-window limiter for the credential endpoints (contract §6). In-process: swap for Redis behind several instances. */
@Injectable()
export class RateLimitGuard implements CanActivate {
  private readonly buckets = new Map<string, Bucket>();

  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    if (env.rateLimitDisabled) return true;
    const options = this.reflector.getAllAndOverride<RateLimitOptions>(RATE_LIMIT_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (!options) return true;

    const request = context.switchToHttp().getRequest<Request>();
    const response = context.switchToHttp().getResponse<Response>();
    const email = typeof request.body?.email === 'string' ? request.body.email.toLowerCase() : null;

    const keys = [`ip:${request.ip}:${request.path}`];
    if (options.perEmail && email) keys.push(`email:${email}:${request.path}`);

    const now = Date.now();
    let remaining = options.limit;
    for (const key of keys) {
      const bucket = this.buckets.get(key);
      if (!bucket || bucket.resetAt <= now) {
        this.buckets.set(key, { count: 1, resetAt: now + options.windowSeconds * 1000 });
        continue;
      }
      if (bucket.count >= options.limit) {
        response.setHeader('Retry-After', Math.ceil((bucket.resetAt - now) / 1000));
        throw new AppError(429, ErrorCode.RATE_LIMITED, 'محاولات كثيرة، انتظر قليلاً ثم حاول مرة أخرى.');
      }
      bucket.count += 1;
      remaining = Math.min(remaining, options.limit - bucket.count);
    }

    response.setHeader('X-RateLimit-Limit', String(options.limit));
    response.setHeader('X-RateLimit-Remaining', String(Math.max(remaining, 0)));
    return true;
  }
}
