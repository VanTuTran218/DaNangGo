import { Router, type CookieOptions, type Request, type Response } from 'express';
import { z } from 'zod';
import { AuthError } from './auth.errors';
import { forgotPasswordRateLimit, loginRateLimit, registerRateLimit, resetPasswordRateLimit, verifyEmailRateLimit, resendCodeRateLimit } from './auth.rate-limit';
import {
  ACCESS_TOKEN_TTL_MS,
  adminLogin,
  forgotPassword,
  getCurrentUser,
  login,
  logout,
  logoutAll,
  refreshSession,
  register,
  resetPassword,
  resetPasswordWithOtp,
  verifyResetOtp,
  updatePassword,
  verifyEmail,
  resendCode,
  updateCurrentUserAvatar,
  updateCurrentUserProfile,
  type IssuedSession,
} from './auth.service';
import { requireAuth, requireRole } from '../../middleware/auth.middleware';
import { parseAvatarUpload, removeStoredAvatar, saveAvatar } from './avatar-upload';

const router = Router();
const adminRouter = Router();

const passwordRule = z.string()
  .min(8, 'Mật khẩu phải có ít nhất 8 ký tự.')
  .regex(/(?=.*\p{L})(?=.*\d)/u, 'Mật khẩu phải có ít nhất một chữ cái và một chữ số.');

const partnerSchema = z.object({
  businessName: z.string().trim().min(2, 'Vui lòng nhập tên doanh nghiệp/cơ sở.').max(75, 'Tên doanh nghiệp tối đa 75 ký tự.'),
  serviceType: z.enum(['STAY', 'TABLE'], { error: 'Loại dịch vụ chỉ hỗ trợ Lưu trú hoặc Ẩm thực.' }),
  taxCode: z.string().trim().max(20, 'Mã số thuế tối đa 20 ký tự.').optional(),
  address: z.string().trim().max(125, 'Địa chỉ tối đa 125 ký tự.').optional(),
});

const registerSchema = z.object({
  role: z.enum(['USER', 'PARTNER', 'ADMIN'], { error: 'Vai trò tài khoản không hợp lệ.' }),
  name: z.string().trim().min(2, 'Vui lòng nhập họ tên.').max(50, 'Họ tên tối đa 50 ký tự.'),
  email: z.string().trim().email('Email không hợp lệ.').max(150, 'Email tối đa 150 ký tự.'),
  phone: z.string().trim().max(30, 'Số điện thoại không hợp lệ.').optional(),
  password: passwordRule,
  confirmPassword: z.string(),
  agreedToTerms: z.literal(true, { error: 'Bạn cần đồng ý với điều khoản sử dụng.' }),
  partner: partnerSchema.optional(),
}).superRefine((input, context) => {
  if (input.password !== input.confirmPassword) {
    context.addIssue({ code: 'custom', path: ['confirmPassword'], message: 'Mật khẩu xác nhận không khớp.' });
  }
  if (input.role === 'PARTNER' && !input.partner) {
    context.addIssue({ code: 'custom', path: ['partner'], message: 'Vui lòng nhập thông tin nhà cung cấp.' });
  }
  if (input.role === 'USER' && input.partner) {
    context.addIssue({ code: 'custom', path: ['partner'], message: 'Tài khoản khách du lịch không cần thông tin nhà cung cấp.' });
  }
});

const loginSchema = z.preprocess((val: any) => {
  if (val && typeof val === 'object') {
    const identifier = val.identifier || val.email;
    return { ...val, identifier };
  }
  return val;
}, z.object({
  identifier: z.string().trim().min(3, 'Vui lòng nhập email hoặc số điện thoại.'),
  password: z.string().min(1, 'Vui lòng nhập mật khẩu.'),
  rememberMe: z.boolean().optional(),
}));

const forgotSchema = z.object({ email: z.string().trim().email('Email không hợp lệ.').max(150) });
const resetSchema = z.object({ token: z.string().min(20), newPassword: passwordRule, confirmPassword: z.string() })
  .refine((input) => input.newPassword === input.confirmPassword, {
    path: ['confirmPassword'], message: 'Mật khẩu xác nhận không khớp.',
  });
const verifyResetOtpSchema = z.object({
  email: z.string().trim().email('Email không hợp lệ.').max(150),
  code: z.string().trim().length(6, 'Mã xác nhận phải có đúng 6 chữ số.').regex(/^\d{6}$/, 'Mã xác nhận chỉ gồm chữ số.'),
});
const resetPasswordOtpSchema = z.object({
  email: z.string().trim().email('Email không hợp lệ.').max(150),
  code: z.string().trim().length(6, 'Mã xác nhận phải có đúng 6 chữ số.').regex(/^\d{6}$/, 'Mã chỉ gồm chữ số.'),
  newPassword: passwordRule,
  confirmPassword: z.string(),
}).refine((input) => input.newPassword === input.confirmPassword, {
  path: ['confirmPassword'], message: 'Mật khẩu xác nhận không khớp.',
});
const changePasswordSchema = z.object({
  currentPassword: z.string().min(1, 'Vui lòng nhập mật khẩu hiện tại.'),
  newPassword: passwordRule,
  confirmPassword: z.string(),
}).refine((input) => input.newPassword === input.confirmPassword, {
  path: ['confirmPassword'], message: 'Mật khẩu xác nhận không khớp.',
});
const profileBirthday = z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Ngày sinh không hợp lệ.').refine((value) => {
  const date = new Date(`${value}T00:00:00.000Z`);
  return !Number.isNaN(date.valueOf()) && date.toISOString().slice(0, 10) === value;
}, 'Ngày sinh không hợp lệ.').refine((value) => {
  const now = new Date();
  const today = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
  return value <= today;
}, 'Ngày sinh không được lớn hơn ngày hiện tại');
const updateProfileSchema = z.object({
  name: z.string().trim().min(2, 'Há» tÃªn pháº£i cÃ³ Ã­t nháº¥t 2 kÃ½ tá»±.').max(50, 'Há» tÃªn tá»‘i Ä‘a 50 kÃ½ tá»±.'),
  phone: z.string().trim().max(30, 'Sá»‘ Ä‘iá»‡n thoáº¡i khÃ´ng há»£p lá»‡.').nullable(),
  birthday: profileBirthday.nullable(),
}).strict();

function clientMetadata(request: Request) {
  return { userAgent: request.get('user-agent') ?? null, ip: request.ip ?? null };
}

const isProduction = () => process.env.NODE_ENV === 'production';
function cookieOptions(): CookieOptions {
  return { httpOnly: true, sameSite: 'lax', secure: isProduction(), path: '/' };
}
function cookieNames(admin: boolean) {
  return admin
    ? { access: 'admin_access', refresh: 'admin_refresh' }
    : { access: 'access_token', refresh: 'refresh_token' };
}
function setSessionCookies(response: Response, session: IssuedSession, admin: boolean): void {
  const names = cookieNames(admin);
  const accessMaxAge = isProduction() ? ACCESS_TOKEN_TTL_MS : 24 * 60 * 60 * 1000;
  response.cookie(names.access, session.accessToken, { ...cookieOptions(), maxAge: accessMaxAge });
  response.cookie(names.refresh, session.refreshToken, {
    ...cookieOptions(),
    ...(session.rememberMe ? { maxAge: 30 * 24 * 60 * 60 * 1000 } : {}),
  });
}
function clearSessionCookies(response: Response, admin: boolean): void {
  const names = cookieNames(admin);
  response.clearCookie(names.access, cookieOptions());
  response.clearCookie(names.refresh, cookieOptions());
}

const verifyEmailSchema = z.object({
  email: z.string().trim().email('Email không hợp lệ.').max(150),
  code: z.string().trim().length(6, 'Mã xác nhận phải có đúng 6 chữ số.').regex(/^\d{6}$/, 'Mã xác nhận chỉ gồm chữ số.'),
});

const resendCodeSchema = z.object({
  email: z.string().trim().email('Email không hợp lệ.').max(150),
});

router.post('/register', registerRateLimit, async (req, res) => {
  // Strip role ADMIN — không cho phép bất kỳ client nào tự đăng ký admin
  if (req.body && typeof req.body === 'object') {
    const body = req.body as Record<string, unknown>;
    if (body.role === 'ADMIN') body.role = 'USER';
  }
  const input = registerSchema.parse(req.body);
  try {
    const result = await register(input, clientMetadata(req));
    res.status(201).json({
      success: true,
      data: { email: result.email, maskedEmail: result.maskedEmail },
      message: 'Đăng ký thành công. Vui lòng kiểm tra email để nhập mã xác nhận.',
    });
  } catch (err) {
    // Trả code đặc biệt để FE hiển thị thông báo thân thiện
    const authErr = err as AuthError;
    if (authErr instanceof AuthError && authErr.code === 'EMAIL_ALREADY_EXISTS') {
      res.status(409).json({ success: false, code: 'EMAIL_ALREADY_EXISTS', message: authErr.message });
      return;
    }
    throw err;
  }
});

router.post('/login', loginRateLimit, async (req, res) => {
  const input = loginSchema.parse(req.body);
  try {
    const session = await login(input, clientMetadata(req));
    setSessionCookies(res, session, false);
    res.json({
      success: true,
      data: { user: session.user, accessToken: session.accessToken },
      message: 'Đăng nhập thành công.',
    });
  } catch (err) {
    // Nếu tài khoản chưa xác thực email → trả 403 với code đặc biệt
    const authErr = err as AuthError & { code?: string; maskedEmail?: string };
    if (authErr instanceof AuthError && authErr.code === 'EMAIL_NOT_VERIFIED') {
      res.status(403).json({
        success: false,
        code: 'EMAIL_NOT_VERIFIED',
        maskedEmail: authErr.maskedEmail,
        message: authErr.message,
      });
      return;
    }
    throw err;
  }
});

router.post('/verify-email', verifyEmailRateLimit, async (req, res) => {
  const { email, code } = verifyEmailSchema.parse(req.body);
  await verifyEmail(email, code);
  res.json({
    success: true,
    message: 'Xác thực email thành công! Vui lòng đăng nhập để tiếp tục.',
  });
});

router.post('/resend-code', resendCodeRateLimit, async (req, res) => {
  const { email } = resendCodeSchema.parse(req.body);
  await resendCode(email);
  // Luôn trả về 200 để không lộ email nào tồn tại
  res.json({
    success: true,
    message: 'Nếu email tồn tại và chưa xác thực, mã mới đã được gửi.',
  });
});

router.post('/refresh', async (req, res) => {
  try {
    const session = await refreshSession(req.cookies?.refresh_token, 'USER', clientMetadata(req));
    setSessionCookies(res, session, false);
    res.json({ success: true, data: { user: session.user } });
  } catch (error) {
    // Chỉ xóa cookie khi thật sự không hợp lệ (401/403); không xóa nếu DB/server lỗi tạm thời (500/503)
    if (error instanceof AuthError && (error.statusCode === 401 || error.statusCode === 403)) {
      clearSessionCookies(res, false);
    }
    throw error;
  }
});

router.post('/logout', async (req, res) => {
  await logout(req.cookies?.refresh_token);
  clearSessionCookies(res, false);
  res.json({ success: true, message: 'Đã đăng xuất.' });
});

router.post('/logout-all', requireAuth('USER'), requireRole('USER', 'PARTNER'), async (_req, res) => {
  await logoutAll(res.locals.authUserId!);
  clearSessionCookies(res, false);
  res.json({ success: true, message: 'Đã đăng xuất khỏi tất cả thiết bị.' });
});

router.get('/me', requireAuth('USER'), requireRole('USER', 'PARTNER', 'ADMIN'), async (_req, res) => {
  const user = await getCurrentUser(res.locals.authUserId!);
  res.json({ success: true, data: { user } });
});

router.patch('/me', requireAuth('USER'), requireRole('USER', 'PARTNER'), async (req, res) => {
  const input = updateProfileSchema.parse(req.body);
  const user = await updateCurrentUserProfile(res.locals.authUserId!, input);
  res.json({ success: true, data: { user }, message: 'Đã cập nhật hồ sơ.' });
});

router.post('/me/avatar', requireAuth('USER'), requireRole('USER', 'PARTNER'), parseAvatarUpload, async (req, res) => {
  if (!Buffer.isBuffer(req.body)) {
    res.status(400).json({ success: false, message: 'Vui lòng gửi ảnh JPG, PNG hoặc WEBP.' });
    return;
  }
  let avatarUrl: string;
  try {
    avatarUrl = await saveAvatar(req.body);
  } catch (error) {
    res.status(400).json({ success: false, message: error instanceof Error ? error.message : 'Ảnh không hợp lệ.' });
    return;
  }
  try {
    const oldUser = await getCurrentUser(res.locals.authUserId!);
    const user = await updateCurrentUserAvatar(res.locals.authUserId!, avatarUrl);
    await removeStoredAvatar(oldUser.avatarUrl).catch(() => undefined);
    res.json({ success: true, data: { user }, message: 'Đã cập nhật ảnh đại diện.' });
  } catch (error) {
    await removeStoredAvatar(avatarUrl);
    throw error;
  }
});

router.delete('/me/avatar', requireAuth('USER'), requireRole('USER', 'PARTNER'), async (_req, res) => {
  const oldUser = await getCurrentUser(res.locals.authUserId!);
  const user = await updateCurrentUserAvatar(res.locals.authUserId!, null);
  await removeStoredAvatar(oldUser.avatarUrl).catch(() => undefined);
  res.json({ success: true, data: { user }, message: 'Đã xóa ảnh đại diện.' });
});

router.post('/forgot-password', forgotPasswordRateLimit, async (req, res) => {
  const { email } = forgotSchema.parse(req.body);
  await forgotPassword(email);
  res.json({ success: true, message: 'Nếu email tồn tại, mã xác nhận sẽ được gửi.' });
});

/** Bước 2: Xác thực OTP đặt lại mật khẩu (chỉ verify, chưa đặt mật khẩu) */
router.post('/verify-reset-otp', resetPasswordRateLimit, async (req, res) => {
  const { email, code } = verifyResetOtpSchema.parse(req.body);
  await verifyResetOtp(email, code);
  res.json({ success: true, message: 'Mã xác nhận hợp lệ.' });
});

/** Bước 3: Đặt mật khẩu mới (xác thực OTP + set password trong 1 request) */
router.post('/reset-password-otp', resetPasswordRateLimit, async (req, res) => {
  const { email, code, newPassword } = resetPasswordOtpSchema.parse(req.body);
  await resetPasswordWithOtp(email, code, newPassword);
  res.json({ success: true, message: 'Đặt lại mật khẩu thành công. Vui lòng đăng nhập lại.' });
});

router.post('/reset-password', resetPasswordRateLimit, async (req, res) => {
  const input = resetSchema.parse(req.body);
  await resetPassword({ token: input.token, newPassword: input.newPassword });
  res.json({ success: true, message: 'Đặt lại mật khẩu thành công. Vui lòng đăng nhập lại.' });
});

router.post('/change-password', requireAuth('USER'), requireRole('USER', 'PARTNER'), async (req, res) => {
  const input = changePasswordSchema.parse(req.body);
  await updatePassword(res.locals.authUserId!, input.currentPassword, input.newPassword);
  clearSessionCookies(res, false);
  res.json({ success: true, message: 'Đổi mật khẩu thành công. Vui lòng đăng nhập lại.' });
});

adminRouter.post('/login', loginRateLimit, async (req, res) => {
  const input = loginSchema.parse(req.body);
  const session = await adminLogin(input, clientMetadata(req));
  setSessionCookies(res, session, true);
  res.json({
    success: true,
    data: { user: session.user, accessToken: session.accessToken },
    message: 'Đăng nhập quản trị thành công.',
  });
});

adminRouter.post('/refresh', async (req, res) => {
  try {
    const session = await refreshSession(req.cookies?.admin_refresh, 'ADMIN', clientMetadata(req));
    setSessionCookies(res, session, true);
    res.json({ success: true, data: { user: session.user } });
  } catch (error) {
    if (error instanceof AuthError && (error.statusCode === 401 || error.statusCode === 403)) {
      clearSessionCookies(res, true);
    }
    throw error;
  }
});

adminRouter.post('/logout', async (req, res) => {
  await logout(req.cookies?.admin_refresh);
  clearSessionCookies(res, true);
  res.json({ success: true, message: 'Đã đăng xuất quản trị.' });
});

adminRouter.get('/me', requireAuth('ADMIN'), requireRole('ADMIN'), async (_req, res) => {
  const user = await getCurrentUser(res.locals.authUserId!);
  res.json({ success: true, data: { user } });
});

export { adminRouter };
export default router;
