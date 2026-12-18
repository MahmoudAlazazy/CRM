import { Injectable } from '@nestjs/common';
import { Algorithm, hash, verify } from '@node-rs/argon2';
import { env } from '../../config/env';

/** Argon2id at the contract's parameters (64 MB, 3 iterations, per-user salt). */
@Injectable()
export class PasswordService {
  private readonly options = {
    algorithm: Algorithm.Argon2id,
    memoryCost: env.argon2MemoryCost,
    timeCost: env.argon2TimeCost,
    parallelism: 1,
  };

  private dummyHash: string | null = null;

  hash(plain: string): Promise<string> {
    return hash(plain, this.options);
  }

  async verify(hashed: string, plain: string): Promise<boolean> {
    try {
      return await verify(hashed, plain, this.options);
    } catch {
      return false;
    }
  }

  /** Same work when the email does not exist, so login timing reveals nothing. */
  async verifyAgainstDummy(plain: string): Promise<void> {
    if (!this.dummyHash) this.dummyHash = await this.hash('timing-equalisation-placeholder');
    await this.verify(this.dummyHash, plain);
  }
}
