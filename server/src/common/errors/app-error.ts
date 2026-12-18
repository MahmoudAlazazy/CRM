import { HttpStatus } from '@nestjs/common';

/** The error table. Codes are stable and translated by the client (contract §3.3). */
export const ErrorCode = {
  VALIDATION_FAILED: 'VALIDATION_FAILED',
  UNAUTHENTICATED: 'UNAUTHENTICATED',
  INVALID_CREDENTIALS: 'INVALID_CREDENTIALS',
  TOKEN_INVALID: 'TOKEN_INVALID',
  TOKEN_REVOKED: 'TOKEN_REVOKED',
  FORBIDDEN: 'FORBIDDEN',
  NOT_FOUND: 'NOT_FOUND',
  CONFLICT: 'CONFLICT',
  RATE_LIMITED: 'RATE_LIMITED',
  TENANT_SUSPENDED: 'TENANT_SUSPENDED',
  TRIAL_ENDED: 'TRIAL_ENDED',
  PAYMENTS_UNAVAILABLE: 'PAYMENTS_UNAVAILABLE',
  PAYMENT_PROVIDER_ERROR: 'PAYMENT_PROVIDER_ERROR',
  TENANT_REQUIRED: 'TENANT_REQUIRED',
  INVITATION_INVALID: 'INVITATION_INVALID',
  ACCOUNT_DISABLED: 'ACCOUNT_DISABLED',
  ACCOUNT_LOCKED: 'ACCOUNT_LOCKED',
  INTERNAL: 'INTERNAL',
} as const;

export type ErrorCodeValue = (typeof ErrorCode)[keyof typeof ErrorCode];

export interface FieldError {
  field: string;
  code: string;
}

export class AppError extends Error {
  constructor(
    readonly status: number,
    readonly code: ErrorCodeValue,
    readonly messageAr: string,
    readonly fields: FieldError[] = [],
  ) {
    super(messageAr);
  }

  static validation(fields: FieldError[], message = 'تحقق من البيانات المدخلة.') {
    return new AppError(HttpStatus.UNPROCESSABLE_ENTITY, ErrorCode.VALIDATION_FAILED, message, fields);
  }

  static unauthenticated(message = 'سجّل الدخول للمتابعة.') {
    return new AppError(HttpStatus.UNAUTHORIZED, ErrorCode.UNAUTHENTICATED, message);
  }

  static invalidCredentials() {
    return new AppError(
      HttpStatus.UNAUTHORIZED,
      ErrorCode.INVALID_CREDENTIALS,
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    );
  }

  static tokenInvalid(message = 'انتهت صلاحية الجلسة، سجّل الدخول مرة أخرى.') {
    return new AppError(HttpStatus.UNAUTHORIZED, ErrorCode.TOKEN_INVALID, message);
  }

  static tokenRevoked(message = 'انتهت صلاحية الجلسة، سجّل الدخول مرة أخرى.') {
    return new AppError(HttpStatus.UNAUTHORIZED, ErrorCode.TOKEN_REVOKED, message);
  }

  static forbidden(message = 'لا تملك صلاحية تنفيذ هذه العملية.') {
    return new AppError(HttpStatus.FORBIDDEN, ErrorCode.FORBIDDEN, message);
  }

  static notFound(message = 'العنصر غير موجود أو لا تملك صلاحية الوصول إليه.') {
    return new AppError(HttpStatus.NOT_FOUND, ErrorCode.NOT_FOUND, message);
  }

  static conflict(message: string, fields: FieldError[] = []) {
    return new AppError(HttpStatus.CONFLICT, ErrorCode.CONFLICT, message, fields);
  }

  static internal(message = 'حدث خطأ غير متوقع، حاول مرة أخرى.') {
    return new AppError(HttpStatus.INTERNAL_SERVER_ERROR, ErrorCode.INTERNAL, message);
  }
}
