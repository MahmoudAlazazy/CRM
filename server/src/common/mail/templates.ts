/**
 * The mail the product sends: one layout, used by both the signup code and the
 * password reset code.
 *
 * Built for real mail clients, not for a browser: tables, inline styles only,
 * no external CSS, no webfonts, no images. The code is six separate cells with
 * fixed widths and `white-space: nowrap`, so it can never break across two lines
 * the way a letter-spaced string does on a phone.
 */

export interface CodeMail {
  subject: string;
  html: string;
  text: string;
}

interface CodeMailInput {
  heading: string;
  intro: string;
  code: string;
  validity: string;
  footerNote: string;
  subject: string;
}

const SKY = '#17648F';
const SKY_DEEP = '#0F4C6E';
const INK = '#0B3B5A';
const BODY = '#4A7893';
const GOLD = '#F0B24A';
const CODE_BG = '#EAF3FA';
const PAGE_BG = '#F4FAFF';

export function codeMail(input: CodeMailInput): CodeMail {
  const digits = input.code.split('');
  const cells = digits
    .map(
      (digit) =>
        `<td width="38" style="width:38px;padding:0 2px;" align="center">` +
        `<div style="background:${CODE_BG};border:1px solid #CFE6F5;border-radius:9px;` +
        `font-family:Consolas,Menlo,'Courier New',monospace;font-size:20px;line-height:48px;` +
        `height:48px;color:${SKY};font-weight:700;text-align:center;">${digit}</div>` +
        `</td>`,
    )
    .join('');

  const html = `<!DOCTYPE html>
<html dir="rtl" lang="ar">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>${input.subject}</title>
</head>
<body style="margin:0;padding:0;background:${PAGE_BG};">
<div dir="rtl" style="background:${PAGE_BG};padding:24px 12px;font-family:Tahoma,Arial,Helvetica,sans-serif;">
<table role="presentation" cellpadding="0" cellspacing="0" border="0" width="100%" style="border-collapse:collapse;">
<tr><td align="center">
<table role="presentation" cellpadding="0" cellspacing="0" border="0" width="600" style="width:100%;max-width:600px;border-collapse:collapse;background:#FFFFFF;border-radius:20px;overflow:hidden;">
<tr>
<td style="background:${SKY};padding:22px 28px 20px 28px;">
<table role="presentation" cellpadding="0" cellspacing="0" border="0" width="100%" style="border-collapse:collapse;">
<tr>
<td align="right" style="font-family:Tahoma,Arial,sans-serif;font-size:22px;font-weight:700;color:#FFFFFF;">سكنا</td>
<td align="left" style="font-family:Tahoma,Arial,sans-serif;font-size:11px;color:#CFE8F7;">إدارة علاقات العملاء</td>
</tr>
</table>
<div style="height:3px;width:46px;background:${GOLD};border-radius:2px;margin-top:14px;"></div>
</td>
</tr>
<tr>
<td style="padding:26px 28px 8px 28px;font-family:Tahoma,Arial,sans-serif;font-size:19px;font-weight:700;color:${INK};">${input.heading}</td>
</tr>
<tr>
<td style="padding:0 28px 18px 28px;font-family:Tahoma,Arial,sans-serif;font-size:13px;line-height:1.7;color:${BODY};">${input.intro}</td>
</tr>
<tr>
<td align="center" style="padding:0 28px 18px 28px;">
<table role="presentation" cellpadding="0" cellspacing="0" border="0" dir="ltr" style="border-collapse:separate;white-space:nowrap;margin:0 auto;">
<tr>${cells}</tr>
</table>
</td>
</tr>
<tr>
<td style="padding:0 28px 24px 28px;font-family:Tahoma,Arial,sans-serif;font-size:12px;line-height:1.7;color:${BODY};">${input.validity}</td>
</tr>
<tr><td style="padding:0 28px;"><div style="height:1px;background:${GOLD};opacity:0.5;"></div></td></tr>
<tr>
<td style="padding:16px 28px 24px 28px;font-family:Tahoma,Arial,sans-serif;font-size:11px;line-height:1.6;color:${BODY};">${input.footerNote}</td>
</tr>
</table>
</td></tr>
</table>
<div style="font-family:Tahoma,Arial,sans-serif;font-size:10px;color:#9DB4C4;text-align:center;padding-top:14px;">سكنى CRM · رسالة آلية، مش محتاج ترد عليها</div>
</div>
</body>
</html>`;

  const text = `${input.heading}\n\n${input.intro}\n\nالكود: ${input.code}\n\n${input.validity}\n\n${input.footerNote}`;

  return { subject: input.subject, html, text };
}

export function signupCodeMail(ownerName: string, code: string, ttlMinutes: number): CodeMail {
  return codeMail({
    subject: 'كود تأكيد بريدك - سكنى CRM',
    heading: 'أكّد بريدك',
    intro: `أهلاً ${ownerName}، استخدم الكود ده عشان نكمّل إنشاء حساب شركتك.`,
    code,
    validity: `الكود صالح ${ttlMinutes} دقيقة ولمرة واحدة. الحساب مش هيتعمل غير لما يتأكد.`,
    footerNote: 'لو مش إنت اللي بتحاول تسجّل، تجاهل الرسالة ومش هيتعمل أي حساب.',
  });
}

export function passwordResetMail(ownerName: string, code: string, ttlMinutes: number): CodeMail {
  return codeMail({
    subject: 'كود إعادة تعيين كلمة السر - سكنى CRM',
    heading: 'إعادة تعيين كلمة السر',
    intro: `أهلاً ${ownerName}، استخدم الكود ده لتعيين كلمة سر جديدة.`,
    code,
    validity: `الكود صالح ${ttlMinutes} دقيقة ولمرة واحدة.`,
    footerNote: 'لو مش إنت اللي طلبت الكود، تجاهل الرسالة وكلمة السر القديمة تفضل شغالة.',
  });
}
