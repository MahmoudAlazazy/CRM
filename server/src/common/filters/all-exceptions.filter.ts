import { ArgumentsHost, Catch, ExceptionFilter, HttpException, HttpStatus, Logger } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { Request, Response } from 'express';
import { AppError, ErrorCode, FieldError } from '../errors/app-error';
import { requestIdOf } from '../http/request-id';

interface ErrorBody {
  error: { code: string; message: string; fields: FieldError[]; requestId: string };
}

@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly logger = new Logger(AllExceptionsFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest<Request>();
    const requestId = requestIdOf(request);

    const { status, body } = this.toError(exception, requestId);
    if (status >= 500) {
      this.logger.error(
        `${request.method} ${request.url} -> ${status} [${requestId}] ${body.error.code}`,
        exception instanceof Error ? exception.stack : undefined,
      );
    }
    response.status(status).json(body);
  }

  private toError(exception: unknown, requestId: string): { status: number; body: ErrorBody } {
    const wrap = (status: number, code: string, message: string, fields: FieldError[] = []) => ({
      status,
      body: { error: { code, message, fields, requestId } },
    });

    if (exception instanceof AppError) {
      return wrap(exception.status, exception.code, exception.messageAr, exception.fields);
    }

    if (exception instanceof HttpException) {
      const status = exception.getStatus();
      const payload = exception.getResponse();
      const rawMessage = typeof payload === 'string' ? payload : (payload as { message?: unknown }).message;
      const messages = Array.isArray(rawMessage) ? rawMessage.map(String) : [];
      const code =
        status === HttpStatus.UNAUTHORIZED
          ? ErrorCode.UNAUTHENTICATED
          : status === HttpStatus.FORBIDDEN
            ? ErrorCode.FORBIDDEN
            : status === HttpStatus.NOT_FOUND
              ? ErrorCode.NOT_FOUND
              : status === HttpStatus.CONFLICT
                ? ErrorCode.CONFLICT
                : ErrorCode.VALIDATION_FAILED;
      return wrap(
        status === HttpStatus.BAD_REQUEST ? HttpStatus.UNPROCESSABLE_ENTITY : status,
        code,
        'تحقق من البيانات المدخلة.',
        messages.map((message) => ({ field: message.split(' ')[0] ?? 'body', code: message })),
      );
    }

    if (exception instanceof Prisma.PrismaClientKnownRequestError) {
      switch (exception.code) {
        case 'P2002':
          return wrap(409, ErrorCode.CONFLICT, 'هذه القيمة مستخدمة بالفعل.');
        case 'P2003':
          return wrap(409, ErrorCode.CONFLICT, 'العنصر المرتبط غير موجود في شركتك.');
        case 'P2025':
          return wrap(404, ErrorCode.NOT_FOUND, 'العنصر غير موجود.');
        default:
          return wrap(400, ErrorCode.VALIDATION_FAILED, 'تعذّر تنفيذ الطلب على البيانات.');
      }
    }

    return wrap(500, ErrorCode.INTERNAL, 'حدث خطأ غير متوقع، حاول مرة أخرى.');
  }
}
