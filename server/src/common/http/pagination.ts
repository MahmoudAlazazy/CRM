import { ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsInt, IsOptional, IsString, Max, MaxLength, Min } from 'class-validator';
import { AppError } from '../errors/app-error';

export const DEFAULT_PAGE_SIZE = 25;
export const MAX_PAGE_SIZE = 100;

export class PageQueryDto {
  @ApiPropertyOptional({ default: DEFAULT_PAGE_SIZE, minimum: 1, maximum: MAX_PAGE_SIZE })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(MAX_PAGE_SIZE)
  limit: number = DEFAULT_PAGE_SIZE;

  @ApiPropertyOptional({ description: 'Opaque cursor from the previous page' })
  @IsOptional()
  @IsString()
  @MaxLength(512)
  cursor?: string;

  @ApiPropertyOptional({ description: 'Field name, prefix with - for descending' })
  @IsOptional()
  @IsString()
  @MaxLength(40)
  sort?: string;

  @ApiPropertyOptional({ description: 'Free text search' })
  @IsOptional()
  @IsString()
  @MaxLength(120)
  q?: string;

  @ApiPropertyOptional({ description: 'Set to true to also return the total count' })
  @IsOptional()
  @IsString()
  withCount?: string;
}

export interface PageInfo {
  limit: number;
  nextCursor: string | null;
  hasMore: boolean;
  total?: number;
}

export interface Paginated<T> {
  data: T[];
  page: PageInfo;
}

export interface CursorPayload {
  f: string;
  v: unknown;
  i: string;
}

export function encodeCursor(payload: CursorPayload): string {
  return Buffer.from(JSON.stringify(payload), 'utf8').toString('base64url');
}

export function decodeCursor(cursor: string, sortField: string): CursorPayload {
  let parsed: CursorPayload;
  try {
    parsed = JSON.parse(Buffer.from(cursor, 'base64url').toString('utf8')) as CursorPayload;
  } catch {
    throw AppError.validation([{ field: 'cursor', code: 'invalid' }], 'المؤشر غير صالح.');
  }
  if (!parsed || typeof parsed.i !== 'string' || parsed.f !== sortField) {
    throw AppError.validation([{ field: 'cursor', code: 'mismatch' }], 'المؤشر لا يطابق الترتيب المطلوب.');
  }
  return parsed;
}

export function parseSort(sort: string | undefined, allowed: string[], fallback: string) {
  const raw = sort ?? fallback;
  const desc = raw.startsWith('-');
  const field = desc ? raw.slice(1) : raw;
  if (!allowed.includes(field)) {
    throw AppError.validation([{ field: 'sort', code: 'not_allowed' }], 'ترتيب غير مدعوم.');
  }
  return { field, direction: (desc ? 'desc' : 'asc') as 'asc' | 'desc' };
}

export function isPaginated(value: unknown): value is Paginated<unknown> {
  return (
    typeof value === 'object' &&
    value !== null &&
    Array.isArray((value as Paginated<unknown>).data) &&
    typeof (value as Paginated<unknown>).page === 'object'
  );
}
