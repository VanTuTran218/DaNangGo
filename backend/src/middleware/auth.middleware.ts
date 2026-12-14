import type { RequestHandler } from 'express';
import { AuthError } from '../modules/auth/auth.errors';
import { getAccountAuthDetails, verifyAccessToken, refreshSession } from '../modules/auth/auth.service';
import type { AccountRole } from '../modules/auth/auth.repository';

declare global {
  namespace Express {
    interface Locals {
      authUserId?: number;
      authRole?: AccountRole;
      authPartnerId?: number;
    }
    interface Request {
      user?: {
        user_id: number;
        role: AccountRole;
        partner_id?: number;
      };
    }
  }
}

export function requireAuth(sessionType: 'USER' | 'ADMIN' = 'USER'): RequestHandler {
  return async (req, res, next) => {
    const cookies = req.cookies as Record<string, string> | undefined;
    const authHeader = req.headers.authorization;
    const headerToken = authHeader?.startsWith('Bearer ') ? authHeader.slice(7).trim() : undefined;
    let effectiveSession: 'USER' | 'ADMIN' = sessionType;

    // Cô lập tuyệt đối cookie phiên ADMIN và USER/PARTNER để đăng nhập song song không đè phiên nhau
    const preferredAccessCookie = sessionType === 'ADMIN' ? cookies?.admin_access : cookies?.access_token;
    const preferredRefreshCookie = sessionType === 'ADMIN' ? cookies?.admin_refresh : cookies?.refresh_token;
    let token: string | undefined = preferredAccessCookie || headerToken;

    // Tự động làm mới đúng loại phiên nếu access cookie hết hạn nhưng vẫn còn refresh cookie tương ứng
    if (!token && preferredRefreshCookie) {
      try {
        const newSession = await refreshSession(preferredRefreshCookie, sessionType, {
          userAgent: req.get('user-agent') ?? null,
          ip: req.ip ?? null,
        });
        token = newSession.accessToken;
        effectiveSession = sessionType;
        const accessName = sessionType === 'ADMIN' ? 'admin_access' : 'access_token';
        const refreshName = sessionType === 'ADMIN' ? 'admin_refresh' : 'refresh_token';
        const isProd = process.env.NODE_ENV === 'production';
        const accessMaxAge = isProd ? 2 * 60 * 60 * 1000 : 24 * 60 * 60 * 1000;
        res.cookie(accessName, newSession.accessToken, { httpOnly: true, sameSite: 'lax', secure: isProd, path: '/', maxAge: accessMaxAge });
        res.cookie(refreshName, newSession.refreshToken, { httpOnly: true, sameSite: 'lax', secure: isProd, path: '/' });
      } catch {
        // Bỏ qua lỗi refresh và tiếp tục kiểm tra token
      }
    }

    if (!token) {
      if (sessionType === 'ADMIN' && cookies?.access_token) {
        try {
          await verifyAccessToken(cookies.access_token, 'USER');
          next(new AuthError(403, 'Bạn không có quyền truy cập khu vực quản trị.'));
          return;
        } catch (error) {
          if (error instanceof AuthError && error.statusCode === 403) {
            next(error);
            return;
          }
        }
      }
      next(new AuthError(401, 'Vui lòng đăng nhập để tiếp tục.'));
      return;
    }
    try {
      let userId: number;
      try {
        userId = await verifyAccessToken(token, effectiveSession);
      } catch (err) {
        if (headerToken) {
          // Thử phiên đối ứng nếu dùng headerToken
          const fallbackSession = effectiveSession === 'ADMIN' ? 'USER' : 'ADMIN';
          userId = await verifyAccessToken(token, fallbackSession);
          effectiveSession = fallbackSession;
        } else if (preferredRefreshCookie) {
          // Token cookie đã hết hạn -> tự động dùng đúng refresh token của phiên đó lấy token mới
          const newSession = await refreshSession(preferredRefreshCookie, sessionType, {
            userAgent: req.get('user-agent') ?? null,
            ip: req.ip ?? null,
          });
          userId = await verifyAccessToken(newSession.accessToken, sessionType);
          effectiveSession = sessionType;
          const accessName = sessionType === 'ADMIN' ? 'admin_access' : 'access_token';
          const refreshName = sessionType === 'ADMIN' ? 'admin_refresh' : 'refresh_token';
          const isProd = process.env.NODE_ENV === 'production';
          const accessMaxAge = isProd ? 2 * 60 * 60 * 1000 : 24 * 60 * 60 * 1000;
          res.cookie(accessName, newSession.accessToken, { httpOnly: true, sameSite: 'lax', secure: isProd, path: '/', maxAge: accessMaxAge });
          res.cookie(refreshName, newSession.refreshToken, { httpOnly: true, sameSite: 'lax', secure: isProd, path: '/' });
        } else {
          throw err;
        }
      }
      const authDetails = await getAccountAuthDetails(userId);
      if (!authDetails) throw new AuthError(401, 'Phiên đăng nhập không còn hiệu lực.');
      if (String(authDetails.status).toUpperCase() === 'LOCKED') {
        throw new AuthError(403, 'Tài khoản của bạn đã bị khóa bởi quản trị viên.');
      }
      res.locals.authUserId = userId;
      res.locals.authRole = authDetails.role;
      if (authDetails.partnerId) {
        res.locals.authPartnerId = authDetails.partnerId;
      }
      req.user = {
        user_id: userId,
        role: authDetails.role,
        ...(authDetails.partnerId ? { partner_id: authDetails.partnerId } : {}),
      };
      req.authenticatedUser = { id: userId };
      next();
    } catch (error) {
      next(error);
    }
  };
}

export function requireRole(...roles: AccountRole[]): RequestHandler {
  return (_req, res, next) => {
    const role = res.locals.authRole;
    if (!role) {
      next(new AuthError(401, 'Vui lòng đăng nhập để tiếp tục.'));
      return;
    }
    if (!roles.includes(role)) {
      next(new AuthError(403, 'Bạn không có quyền thực hiện thao tác này.'));
      return;
    }
    next();
  };
}

export function optionalAuth(sessionType: 'USER' | 'ADMIN' = 'USER'): RequestHandler {
  return async (req, res, next) => {
    try {
      const cookies = req.cookies as Record<string, string> | undefined;
      const authHeader = req.headers.authorization;
      const headerToken = authHeader?.startsWith('Bearer ') ? authHeader.slice(7).trim() : undefined;
      let effectiveSession = sessionType;
      let token: string | undefined;

      if (sessionType === 'ADMIN' && cookies?.admin_access) {
        token = cookies.admin_access;
        effectiveSession = 'ADMIN';
      } else if (cookies?.access_token) {
        token = cookies.access_token;
        effectiveSession = 'USER';
      } else if (cookies?.admin_access) {
        token = cookies.admin_access;
        effectiveSession = 'ADMIN';
      } else if (headerToken) {
        token = headerToken;
      }

      if (!token) return next();

      let userId: number;
      try {
        userId = await verifyAccessToken(token, effectiveSession);
      } catch {
        const fallbackSession = effectiveSession === 'ADMIN' ? 'USER' : 'ADMIN';
        userId = await verifyAccessToken(token, fallbackSession);
      }

      const authDetails = await getAccountAuthDetails(userId);
      if (authDetails) {
        res.locals.authUserId = userId;
        res.locals.authRole = authDetails.role;
        if (authDetails.partnerId) res.locals.authPartnerId = authDetails.partnerId;
        req.user = {
          user_id: userId,
          role: authDetails.role,
          ...(authDetails.partnerId ? { partner_id: authDetails.partnerId } : {}),
        };
      }
    } catch {
      // Ignored for optional auth
    }
    next();
  };
}
