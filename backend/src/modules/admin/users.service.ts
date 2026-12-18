import { AuthError } from '../auth/auth.errors';
import {
  deleteUserByIdTx,
  getUserForStatusChange,
  listUserRegistrationTimestamps,
  listUsers,
  updateUserStatus,
} from './users.repository';
import { buildDailyUserStats, type DailyUserStat } from './users-stats';

const DAY_MS = 24 * 60 * 60 * 1000;

export async function adminListUsers(input: {
  page: number; limit: number; role?: string; status?: string; search?: string;
}) {
  const result = await listUsers(input);
  return { ...result, totalPages: Math.ceil(result.total / input.limit) };
}

export async function adminGetUserDailyStats(input: {
  days: number;
  role?: string;
  now?: Date;
}): Promise<DailyUserStat[]> {
  const now = input.now ?? new Date();
  // Buffer thêm 1 ngày để không sót ranh giới UTC và UTC+7 (Asia/Ho_Chi_Minh).
  const sinceUtc = new Date(now.getTime() - (input.days + 1) * DAY_MS);
  const timestamps = await listUserRegistrationTimestamps({
    role: input.role,
    sinceUtc,
  });
  return buildDailyUserStats(timestamps, { days: input.days, now });
}

export async function adminChangeUserStatus(id: number, adminId: number, status: 'ACTIVE' | 'LOCKED') {
  const user = await getUserForStatusChange(id);
  if (!user) throw new AuthError(404, 'Không tìm thấy người dùng.');
  if (user.role.toUpperCase() === 'ADMIN') {
    if (user.id === adminId) throw new AuthError(403, 'Bạn không thể khóa hoặc mở khóa chính tài khoản Admin của mình.');
    throw new AuthError(403, 'Không thể thay đổi trạng thái tài khoản Admin khác.');
  }
  const updated = await updateUserStatus(id, status);
  if (!updated) throw new AuthError(404, 'Không tìm thấy người dùng.');
  return updated;
}

export async function adminDeleteUser(id: number, adminId: number): Promise<void> {
  const user = await getUserForStatusChange(id);
  if (!user) throw new AuthError(404, 'Không tìm thấy người dùng.');
  const role = user.role.toUpperCase();
  if (role === 'ADMIN') {
    if (user.id === adminId) throw new AuthError(403, 'Bạn không thể xóa chính tài khoản Admin của mình.');
    throw new AuthError(403, 'Không thể xóa tài khoản Admin.');
  }
  if (role === 'PARTNER') {
    throw new AuthError(403, 'Không thể xóa trực tiếp tài khoản Đối tác từ mục này.');
  }
  const deleted = await deleteUserByIdTx(id);
  if (!deleted) throw new AuthError(404, 'Không tìm thấy người dùng.');
}
