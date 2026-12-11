import nodemailer from 'nodemailer';

export interface SendEmailInput {
  to: string;
  subject: string;
  html: string;
  text?: string;
}

export type MailProvider = 'gas_webhook' | 'brevo' | 'gmail_smtp';

const BREVO_API_URL = 'https://api.brevo.com/v3/smtp/email';
const HTTP_TIMEOUT_MS = 15_000;

function getMailEnv() {
  const gasWebhookUrl = process.env.GAS_MAIL_WEBHOOK_URL?.trim() || '';
  const gasWebhookSecret = process.env.GAS_MAIL_WEBHOOK_SECRET?.trim() || '';
  const brevoApiKey = process.env.BREVO_API_KEY?.trim() || '';
  const mailUser = process.env.MAIL_USER?.trim() || '';
  const mailAppPassword = process.env.MAIL_APP_PASSWORD?.trim() || '';
  const fromEmail = process.env.MAIL_FROM_EMAIL?.trim() || mailUser;
  const fromName = process.env.MAIL_FROM_NAME?.trim() || 'DaNangGo';

  return {
    gasWebhookUrl,
    gasWebhookSecret,
    brevoApiKey,
    mailUser,
    mailAppPassword,
    fromEmail,
    fromName,
  };
}

/**
 * Xác định provider gửi mail hiện khả dụng:
 * 1. Google Apps Script Webhook (cổng 443 HTTPS — gửi thẳng từ Gmail, không bị chặn trên Render Free)
 * 2. Brevo HTTP API (cổng 443 HTTPS)
 * 3. Fallback về Gmail SMTP khi chạy local
 */
export function getMailProvider(): MailProvider | null {
  const { gasWebhookUrl, brevoApiKey, mailUser, mailAppPassword, fromEmail } = getMailEnv();
  if (gasWebhookUrl) return 'gas_webhook';
  if (brevoApiKey && fromEmail) return 'brevo';
  if (mailUser && mailAppPassword) return 'gmail_smtp';
  return null;
}

export function isMailConfigured(): boolean {
  return getMailProvider() !== null;
}

async function sendViaGasWebhook(input: SendEmailInput): Promise<void> {
  const { gasWebhookUrl, gasWebhookSecret, fromName } = getMailEnv();
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), HTTP_TIMEOUT_MS);

  try {
    const res = await fetch(gasWebhookUrl, {
      method: 'POST',
      headers: {
        'content-type': 'application/json',
      },
      body: JSON.stringify({
        secret: gasWebhookSecret,
        fromName,
        to: input.to,
        subject: input.subject,
        html: input.html,
        text: input.text || '',
      }),
      redirect: 'follow',
      signal: controller.signal,
    });

    const rawText = await res.text().catch(() => '');
    if (!res.ok) {
      throw new Error(`GAS Mail Webhook error (${res.status}): ${rawText || res.statusText}`);
    }

    if (rawText) {
      try {
        const data = JSON.parse(rawText) as { ok?: boolean; error?: string };
        if (data.ok === false) {
          throw new Error(`GAS Mail Webhook rejected: ${data.error || 'Unknown error'}`);
        }
      } catch (parseErr) {
        if (parseErr instanceof Error && parseErr.message.startsWith('GAS Mail Webhook rejected:')) {
          throw parseErr;
        }
      }
    }
  } finally {
    clearTimeout(timer);
  }
}

async function sendViaBrevoHttp(input: SendEmailInput): Promise<void> {
  const { brevoApiKey, fromEmail, fromName } = getMailEnv();
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), HTTP_TIMEOUT_MS);

  try {
    const res = await fetch(BREVO_API_URL, {
      method: 'POST',
      headers: {
        accept: 'application/json',
        'content-type': 'application/json',
        'api-key': brevoApiKey,
      },
      body: JSON.stringify({
        sender: { name: fromName, email: fromEmail },
        to: [{ email: input.to }],
        subject: input.subject,
        htmlContent: input.html,
        ...(input.text ? { textContent: input.text } : {}),
      }),
      signal: controller.signal,
    });

    if (!res.ok) {
      const detail = await res.text().catch(() => '');
      throw new Error(`Brevo API error (${res.status}): ${detail || res.statusText}`);
    }
  } finally {
    clearTimeout(timer);
  }
}

async function sendViaGmailSmtp(input: SendEmailInput): Promise<void> {
  const { mailUser, mailAppPassword, fromEmail, fromName } = getMailEnv();
  const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: { user: mailUser, pass: mailAppPassword },
    connectionTimeout: 10_000,
    greetingTimeout: 10_000,
    socketTimeout: 15_000,
  });

  await transporter.sendMail({
    from: `"${fromName}" <${fromEmail}>`,
    to: input.to,
    subject: input.subject,
    html: input.html,
    text: input.text,
  });
}

/**
 * Gửi email qua Google Apps Script Webhook / Brevo HTTP API / fallback Gmail SMTP.
 */
export async function sendEmail(input: SendEmailInput): Promise<{ provider: MailProvider }> {
  const provider = getMailProvider();
  if (!provider) {
    throw new Error('Máy chủ chưa được cấu hình dịch vụ email.');
  }

  if (provider === 'gas_webhook') {
    await sendViaGasWebhook(input);
    return { provider: 'gas_webhook' };
  }

  if (provider === 'brevo') {
    await sendViaBrevoHttp(input);
    return { provider: 'brevo' };
  }

  await sendViaGmailSmtp(input);
  return { provider: 'gmail_smtp' };
}
