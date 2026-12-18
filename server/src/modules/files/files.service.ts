import { createHash, randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

/** What the logo picker may send: images only, 2 MB at most. */
export const ALLOWED_IMAGE_TYPES = ['image/png', 'image/jpeg', 'image/webp'];
export const MAX_IMAGE_BYTES = 2 * 1024 * 1024;

export interface UploadImageInput {
  filename: string;
  mimeType: string;
  base64: string;
  entityType?: string;
}

@Injectable()
export class FilesService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async uploadImage(ctx: AuthContext, input: UploadImageInput) {
    const mimeType = (input.mimeType || '').toLowerCase().trim();
    if (!ALLOWED_IMAGE_TYPES.includes(mimeType)) {
      throw new AppError(400, 'VALIDATION_FAILED', 'الملف لازم يكون صورة PNG أو JPG أو WebP.');
    }
    const data = Buffer.from(input.base64 ?? '', 'base64');
    if (data.length === 0) {
      throw new AppError(400, 'VALIDATION_FAILED', 'الملف فاضي.');
    }
    if (data.length > MAX_IMAGE_BYTES) {
      throw new AppError(400, 'VALIDATION_FAILED', 'أقصى حجم للصورة ٢ ميجابايت.');
    }

    const storageKey = `${ctx.tenantId}/${randomUUID()}`;
    const checksum = createHash('sha256').update(data).digest('hex');

    return this.tenant.run(ctx.tenantId, async (tx) => {
      const file = await tx.fileObject.create({
        data: {
          tenantId: ctx.tenantId,
          storageKey,
          originalName: input.filename || 'image',
          mimeType,
          byteSize: BigInt(data.length),
          checksumSha256: checksum,
          entityType: input.entityType ?? null,
          scanStatus: 'clean',
          uploadedBy: ctx.userId,
        },
      });
      await tx.fileBlob.create({ data: { storageKey, tenantId: ctx.tenantId, data } });
      await this.audit.record(tx, ctx, {
        action: 'file.upload',
        entityType: 'file',
        entityId: file.id,
        after: { mimeType, byteSize: data.length },
      });
      return this.serialize(file);
    });
  }

  /** Uploads the picture and records its id on the company, so every screen
   * reads the same logo from the tenant record. */
  async uploadLogo(ctx: AuthContext, input: UploadImageInput) {
    const file = await this.uploadImage(ctx, { ...input, entityType: 'tenant_logo' });
    await this.tenant.run(ctx.tenantId, async (tx) => {
      const tenant = await tx.tenant.findUnique({ where: { id: ctx.tenantId } });
      const settings = (tenant?.settings ?? {}) as Record<string, unknown>;
      await tx.tenant.update({
        where: { id: ctx.tenantId },
        data: { settings: { ...settings, logoFileId: file.id } },
      });
    });
    return file;
  }

  async currentLogo(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const tenant = await tx.tenant.findUnique({ where: { id: ctx.tenantId } });
      const settings = (tenant?.settings ?? {}) as Record<string, unknown>;
      const id = settings.logoFileId;
      if (typeof id !== 'string') {
        return { logo: null };
      }
      return { logo: { id, url: `/api/v1/files/${id}` } };
    });
  }

  async read(ctx: AuthContext, id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const file = await tx.fileObject.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!file) {
        throw new AppError(404, 'NOT_FOUND', 'الملف مش موجود.');
      }
      const blob = await tx.fileBlob.findUnique({ where: { storageKey: file.storageKey } });
      if (!blob) {
        throw new AppError(404, 'NOT_FOUND', 'الملف مش موجود.');
      }
      return { mimeType: file.mimeType, data: Buffer.from(blob.data) };
    });
  }

  private serialize(file: {
    id: string;
    mimeType: string;
    byteSize: bigint;
    originalName: string;
    createdAt: Date;
  }) {
    return {
      id: file.id,
      url: `/api/v1/files/${file.id}`,
      mimeType: file.mimeType,
      byteSize: Number(file.byteSize),
      originalName: file.originalName,
      createdAt: file.createdAt,
    };
  }
}
