import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { createHash, randomBytes, randomUUID } from 'crypto';
import { env } from '../../config/env';
import { PrismaService } from '../../prisma/prisma.service';

export interface IssuedTokens {
  sessionId: string;
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
  refreshExpiresAt: Date;
}

@Injectable()
export class TokenService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
  ) {}

  /** Refresh and invitation tokens are opaque; only their SHA-256 digest is stored. */
  hashToken(raw: string): string {
    return createHash('sha256').update(raw).digest('hex');
  }

  async issue(input: {
    userId: string;
    tenantId: string;
    membershipId: string;
    familyId?: string;
    ipAddress?: string;
    userAgent?: string;
  }): Promise<IssuedTokens> {
    const refreshToken = randomBytes(48).toString('base64url');
    const expiresAt = new Date(Date.now() + env.refreshTokenTtlDays * 24 * 60 * 60 * 1000);

    const session = await this.prisma.session.create({
      data: {
        userId: input.userId,
        tenantId: input.tenantId,
        membershipId: input.membershipId,
        familyId: input.familyId ?? randomUUID(),
        refreshTokenHash: this.hashToken(refreshToken),
        expiresAt,
        ipAddress: input.ipAddress ?? null,
        userAgent: input.userAgent ?? null,
      },
    });

    const accessToken = await this.jwt.signAsync({
      sub: input.userId,
      tid: input.tenantId,
      mid: input.membershipId,
      sid: session.id,
      typ: 'access',
    });

    return {
      sessionId: session.id,
      accessToken,
      refreshToken,
      expiresIn: env.accessTokenTtlSeconds,
      refreshExpiresAt: expiresAt,
    };
  }
}
