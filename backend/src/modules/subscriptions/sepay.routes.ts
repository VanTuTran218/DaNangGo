import { createHmac, timingSafeEqual } from 'node:crypto';
import express, { Router, type Request, type Response } from 'express';
import { processSePayTransaction, type SePayTransactionPayload } from './sepay.repository';

const router = Router();

// This route is mounted before express.json() so the HMAC is checked against
// the exact JSON bytes sent by SePay.
router.use(express.raw({ type: 'application/json', limit: '1mb' }));

function safeStringEqual(a: string, b: string): boolean {
  const bufA = Buffer.from(a, 'utf8');
  const bufB = Buffer.from(b, 'utf8');
  return bufA.length === bufB.length && timingSafeEqual(bufA, bufB);
}

export function verifySePayWebhookAuth(input: {
  authorizationHeader?: string;
  timestampHeader?: string;
  signatureHeader?: string;
  rawBody: Buffer;
  apiKey?: string;
  webhookSecret?: string;
  maxAgeSeconds?: number;
  nowSeconds?: number;
}): { ok: true } | { ok: false; status: number; message: string } {
  const apiKey = input.apiKey?.trim() || '';
  const webhookSecret = input.webhookSecret?.trim() || '';
  if (!apiKey && !webhookSecret) {
    return { ok: false, status: 503, message: 'SePay webhook chưa được cấu hình.' };
  }

  // 1. Hỗ trợ chuẩn xác thực mặc định của SePay: Authorization: Apikey <API_KEY>
  const authHeader = input.authorizationHeader?.trim() || '';
  const apiKeyMatch = authHeader.match(/^Apikey\s+(.+)$/i);
  if (apiKeyMatch) {
    const receivedKey = apiKeyMatch[1].trim();
    const validCandidates = [apiKey, webhookSecret].filter(Boolean);
    if (validCandidates.some((candidate) => safeStringEqual(receivedKey, candidate))) {
      return { ok: true };
    }
    return { ok: false, status: 401, message: 'API Key SePay không hợp lệ.' };
  }

  // 2. Hỗ trợ xác thực chữ ký HMAC-SHA256: x-sepay-timestamp + x-sepay-signature
  const hmacSecret = webhookSecret || apiKey;
  const timestamp = input.timestampHeader?.trim() || '';
  const signature = input.signatureHeader?.trim() || '';
  if (!/^\d{10}$/.test(timestamp) || !/^sha256=[a-f0-9]{64}$/i.test(signature)) {
    return { ok: false, status: 401, message: 'Thiếu hoặc sai định dạng xác thực SePay.' };
  }

  const maxAgeSeconds = input.maxAgeSeconds ?? Number(process.env.SEPAY_WEBHOOK_MAX_AGE_SECONDS || 300);
  const nowSeconds = input.nowSeconds ?? Math.floor(Date.now() / 1000);
  const requestAge = Math.abs(nowSeconds - Number(timestamp));
  if (!Number.isFinite(maxAgeSeconds) || requestAge > maxAgeSeconds) {
    return { ok: false, status: 401, message: 'Webhook đã quá thời hạn chấp nhận.' };
  }

  const expected = `sha256=${createHmac('sha256', hmacSecret)
    .update(Buffer.concat([Buffer.from(`${timestamp}.`, 'utf8'), input.rawBody]))
    .digest('hex')}`;
  if (!safeStringEqual(signature.toLowerCase(), expected)) {
    return { ok: false, status: 401, message: 'Chữ ký webhook không hợp lệ.' };
  }

  return { ok: true };
}

router.post('/', async (req: Request, res: Response) => {
  if (!Buffer.isBuffer(req.body) || req.body.length === 0) {
    res.status(400).json({ success: false, message: 'Webhook cần raw JSON body.' });
    return;
  }

  const rawBody = req.body as Buffer;
  const authResult = verifySePayWebhookAuth({
    authorizationHeader: req.get('authorization'),
    timestampHeader: req.get('x-sepay-timestamp'),
    signatureHeader: req.get('x-sepay-signature'),
    rawBody,
    apiKey: process.env.SEPAY_API_KEY,
    webhookSecret: process.env.SEPAY_WEBHOOK_SECRET,
  });
  if (!authResult.ok) {
    res.status(authResult.status).json({ success: false, message: authResult.message });
    return;
  }

  let payload: unknown;
  try {
    payload = JSON.parse(rawBody.toString('utf8'));
  } catch {
    res.status(400).json({ success: false, message: 'Payload webhook không phải JSON hợp lệ.' });
    return;
  }

  if (!isSePayPayload(payload)) {
    res.status(400).json({ success: false, message: 'Payload giao dịch SePay không hợp lệ.' });
    return;
  }

  try {
    const result = await processSePayTransaction(payload, rawBody.toString('utf8'));
    // Acknowledge valid but unmatched transactions too; they are stored for manual review.
    res.status(200).json({ success: true, duplicate: result.duplicate, status: result.status });
  } catch (error) {
    console.error('SePay webhook processing failed:', error);
    // A 5xx response asks SePay to retry. DB changes are transactional/idempotent.
    res.status(500).json({ success: false, message: 'Không thể xử lý giao dịch lúc này.' });
  }
});

function isSePayPayload(value: unknown): value is SePayTransactionPayload {
  if (!value || typeof value !== 'object') return false;
  const payload = value as Record<string, unknown>;
  return Number.isSafeInteger(payload.id)
    && Number(payload.id) > 0
    && (payload.accountNumber === undefined || payload.accountNumber === null || typeof payload.accountNumber === 'string')
    && (payload.transferType === 'in' || payload.transferType === 'out')
    && Number.isSafeInteger(payload.transferAmount)
    && Number(payload.transferAmount) >= 0
    && (payload.code === undefined || payload.code === null || typeof payload.code === 'string')
    && (payload.content === undefined || payload.content === null || typeof payload.content === 'string')
    && (payload.referenceCode === undefined || payload.referenceCode === null || typeof payload.referenceCode === 'string')
    && (payload.transactionDate === undefined || payload.transactionDate === null || typeof payload.transactionDate === 'string');
}

export default router;
