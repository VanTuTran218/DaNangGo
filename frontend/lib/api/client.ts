import type { User, UserRole } from "@/types/user";

const CONFIGURED_API_BASE_URL = (process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000").replace(/\/$/, "");

export function getApiBaseUrl(): string {
  if (typeof window !== "undefined") {
    const host = window.location.hostname;
    const isLocalHost = host === "localhost" || host === "127.0.0.1";
    // Trên domain deploy (vd: dananggo.me), luôn dùng same-origin (/api/* rewrite của Next.js)
    // để HttpOnly cookie (access_token, refresh_token) nằm đúng trên domain hiện tại.
    if (!isLocalHost) {
      return "";
    }
  }
  return CONFIGURED_API_BASE_URL;
}

export interface ApiEnvelope<T> {
  success: boolean;
  data?: T;
  message?: string;
  pagination?: { page: number; limit: number; total: number; totalPages: number };
}

export class ApiError extends Error {
  readonly status: number;
  readonly raw?: Record<string, unknown>;

  constructor(
    message: string,
    status: number,
    raw?: Record<string, unknown>,
  ) {
    super(message);
    this.name = "ApiError";
    this.status = status;
    this.raw = raw;
  }
}

interface ApiUser {
  id: string;
  name: string;
  email: string;
  phone?: string;
  role: UserRole;
  createdAt: string;
  approvalStatus?: string;
  avatarUrl?: string;
  birthday?: string;
  membership?: User["membership"];
}

export function mapApiUser(user: ApiUser): User {
  const mapped: User = {
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    createdAt: user.createdAt,
    membership: user.membership ?? {
      isVip: false,
      tier: "None",
      points: 0,
      nextTierPoints: 1000,
    },
  };
  if (user.phone) mapped.phone = user.phone;
  if (user.avatarUrl) {
    mapped.avatarUrl = user.avatarUrl.startsWith('/')
      ? `${getApiBaseUrl()}${user.avatarUrl}`
      : user.avatarUrl;
  }
  if (user.birthday) mapped.birthday = user.birthday;
  if (user.approvalStatus) mapped.approvalStatus = user.approvalStatus;
  return mapped;
}

function apiUrl(path: string): string {
  return `${getApiBaseUrl()}${path}`;
}

async function readEnvelope<T>(response: Response): Promise<ApiEnvelope<T>> {
  try {
    return (await response.json()) as ApiEnvelope<T>;
  } catch {
    return { success: false, message: "Phản hồi từ máy chủ không hợp lệ." };
  }
}

async function safeFetch(input: string, init: RequestInit): Promise<Response> {
  try {
    return await fetch(input, init);
  } catch (error) {
    if (
      (error instanceof DOMException || error instanceof Error) &&
      error.name === "AbortError"
    ) {
      throw error;
    }
    throw new ApiError(
      "Không thể kết nối máy chủ. Vui lòng thử lại.",
      0,
    );
  }
}

const inFlightRefresh = new Map<string, Promise<boolean>>();
const REFRESH_RECENT_WINDOW_MS = 4_000;

function getRefreshStampKey(refreshPath: string): string {
  return `dananggo_auth_refresh_ts:${refreshPath}`;
}

function readRecentRefreshTs(refreshPath: string): number {
  if (typeof window === "undefined") return 0;
  try {
    const raw = window.localStorage.getItem(getRefreshStampKey(refreshPath));
    return raw ? Number(raw) || 0 : 0;
  } catch {
    return 0;
  }
}

function writeRecentRefreshTs(refreshPath: string, ts: number): void {
  if (typeof window === "undefined") return;
  try {
    window.localStorage.setItem(getRefreshStampKey(refreshPath), String(ts));
  } catch {
    // Ignore storage quota / privacy mode errors
  }
}

async function performRefreshLocked(refreshPath: string): Promise<boolean> {
  const execute = async (): Promise<boolean> => {
    // Nếu 1 tab khác vừa làm mới cookie thành công trong 4 giây vừa qua -> dùng luôn cookie mới
    if (Date.now() - readRecentRefreshTs(refreshPath) < REFRESH_RECENT_WINDOW_MS) {
      return true;
    }
    try {
      const refreshResponse = await safeFetch(apiUrl(refreshPath), {
        method: "POST",
        credentials: "include",
      });
      if (refreshResponse.ok) {
        writeRecentRefreshTs(refreshPath, Date.now());
        return true;
      }
      return false;
    } catch {
      return false;
    }
  };

  if (typeof navigator !== "undefined" && navigator.locks?.request) {
    try {
      return await navigator.locks.request(`dananggo-refresh:${refreshPath}`, execute);
    } catch {
      return execute();
    }
  }
  return execute();
}

export async function refreshAuthSession(refreshPath = "/api/auth/refresh"): Promise<boolean> {
  const existing = inFlightRefresh.get(refreshPath);
  if (existing) {
    return existing;
  }

  const promise = performRefreshLocked(refreshPath);

  inFlightRefresh.set(refreshPath, promise);
  void promise.finally(() => {
    if (inFlightRefresh.get(refreshPath) === promise) {
      inFlightRefresh.delete(refreshPath);
    }
  });
  return promise;
}

export async function apiRequest<T>(
  path: string,
  init: RequestInit = {},
  options: { retryAfterRefresh?: boolean; allowMissingSuccess?: boolean } = {},
): Promise<ApiEnvelope<T>> {
  const requestInit: RequestInit = {
    ...init,
    credentials: "include",
    headers: {
      ...(init.body && !(init.body instanceof FormData)
        ? { "Content-Type": "application/json" }
        : {}),
      ...init.headers,
    },
  };
  let response = await safeFetch(apiUrl(path), requestInit);
  let envelope = await readEnvelope<T>(response);
  const canRefresh =
    options.retryAfterRefresh !== false &&
    response.status === 401 &&
    path !== "/api/auth/refresh" &&
    path !== "/api/admin/auth/refresh";

  if (canRefresh && !requestInit.signal?.aborted) {
    const isAdminRequest =
      path.startsWith("/api/admin/") ||
      (typeof window !== "undefined" && window.location.pathname.startsWith("/admin"));
    const refreshPath = isAdminRequest
      ? "/api/admin/auth/refresh"
      : "/api/auth/refresh";
    const refreshed = await refreshAuthSession(refreshPath);
    if (refreshed && !requestInit.signal?.aborted) {
      response = await safeFetch(apiUrl(path), requestInit);
      envelope = await readEnvelope<T>(response);
    }
  }

  const requestSucceeded = envelope.success || (options.allowMissingSuccess === true && response.ok);
  if (!response.ok || !requestSucceeded) {
    throw new ApiError(
      envelope.message || "Không thể kết nối máy chủ. Vui lòng thử lại.",
      response.status,
      envelope as unknown as Record<string, unknown>,
    );
  }
  return envelope;
}

export function apiPost<T>(
  path: string,
  body?: unknown,
  options?: { retryAfterRefresh?: boolean; allowMissingSuccess?: boolean },
): Promise<ApiEnvelope<T>> {
  return apiRequest<T>(
    path,
    {
      method: "POST",
      ...(body === undefined ? {} : { body: JSON.stringify(body) }),
    },
    options,
  );
}

export function apiPut<T>(path: string, body?: unknown, options?: { retryAfterRefresh?: boolean; allowMissingSuccess?: boolean }): Promise<ApiEnvelope<T>> {
  return apiRequest<T>(path, {
    method: 'PUT',
    ...(body === undefined ? {} : { body: JSON.stringify(body) }),
  }, options);
}

export function apiPatch<T>(path: string, body?: unknown, options?: { retryAfterRefresh?: boolean; allowMissingSuccess?: boolean }): Promise<ApiEnvelope<T>> {
  return apiRequest<T>(path, {
    method: 'PATCH',
    ...(body === undefined ? {} : { body: JSON.stringify(body) }),
  }, options);
}

