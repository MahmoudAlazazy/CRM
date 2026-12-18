import { Injectable, Logger } from '@nestjs/common';
import { env } from '../../config/env';

export interface MailMessage {
  to: string;
  subject: string;
  html: string;
  text: string;
}

export interface MailResult {
  sent: boolean;
  id?: string;
  error?: string;
  /** Resend refused the recipient (403): the account has no verified domain yet. */
  recipientNotAllowed?: boolean;
}

/**
 * Outgoing mail. Uses the Resend HTTP API when a key is configured; otherwise the
 * message is only logged, so development and tests never touch the network.
 * Every message is also kept in `outbox` for tests and for the console.
 */
@Injectable()
export class MailService {
  private readonly logger = new Logger(MailService.name);
  readonly outbox: MailMessage[] = [];

  get enabled(): boolean {
    return env.mailTransport === 'resend' && env.resendApiKey.length > 0;
  }

  async send(message: MailMessage): Promise<MailResult> {
    this.outbox.push(message);
    if (!this.enabled) {
      // Development only: the text body carries the code, so the signup flow can
      // be walked through without a mail provider. Production never logs it.
      const code = /(\d{6})/.exec(message.text)?.[1];
      this.logger.log(
        `[mail:log] to=${message.to} subject="${message.subject}"` +
          (env.nodeEnv === 'production' ? '' : ` code=${code ?? '-'}`),
      );
      return { sent: false };
    }
    try {
      const response = await fetch('https://api.resend.com/emails', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${env.resendApiKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          from: env.mailFrom,
          to: [message.to],
          subject: message.subject,
          html: message.html,
          text: message.text,
        }),
      });
      const body = (await response.json().catch(() => ({}))) as { id?: string; message?: string };
      if (!response.ok) {
        // The provider's own words go to the log, never to a screen.
        this.logger.error(
          `[mail:error] to=${message.to} status=${response.status} message=${body.message ?? 'unknown'}`,
        );
        return {
          sent: false,
          error: body.message ?? `HTTP ${response.status}`,
          recipientNotAllowed: response.status === 403 || response.status === 422,
        };
      }
      this.logger.log(`[mail:sent] to=${message.to} id=${body.id ?? 'unknown'}`);
      return { sent: true, id: body.id };
    } catch (error) {
      const message2 = error instanceof Error ? error.message : String(error);
      this.logger.error(`[mail:error] to=${message.to} ${message2}`);
      return { sent: false, error: message2 };
    }
  }
}
