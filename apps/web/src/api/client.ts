import { toast } from 'sonner';
import type { ApiError } from '@/types';

const API_BASE = '/api/v1';

function getAccessToken(): string | null {
  return localStorage.getItem('seo_access_token');
}

async function parseError(response: Response): Promise<ApiError> {
  try {
    const body = await response.json();
    return {
      code: body.error?.code ?? `HTTP_${response.status}`,
      message: body.error?.message ?? 'Request failed',
      details: body.error?.details ?? [],
      requestId: body.request_id ?? response.headers.get('x-request-id') ?? 'unknown',
    };
  } catch {
    return { code: `HTTP_${response.status}`, message: 'Request failed', details: [], requestId: 'unknown' };
  }
}

async function refreshAccessToken(): Promise<boolean> {
  const refreshToken = localStorage.getItem('seo_refresh_token');
  if (!refreshToken) return false;
  try {
    const response = await fetch(`${API_BASE}/auth/refresh`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refreshToken }),
    });
    if (!response.ok) return false;
    const body = await response.json();
    if (body.accessToken) localStorage.setItem('seo_access_token', body.accessToken);
    if (body.refreshToken) localStorage.setItem('seo_refresh_token', body.refreshToken);
    return true;
  } catch {
    return false;
  }
}

export async function apiRequest<T>(
  path: string,
  options: RequestInit = {},
  allowRetry = true,
): Promise<T> {
  const token = getAccessToken();
  const request = () =>
    fetch(`${API_BASE}${path}`, {
      ...options,
      headers: {
        'Content-Type': 'application/json',
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...options.headers,
      },
    });

  let response = await request();
  if (response.status === 401 && allowRetry && (await refreshAccessToken())) {
    response = await request();
  }

  if (!response.ok) {
    const error = await parseError(response);
    const friendly =
      response.status === 403 ? 'You do not have permission to perform this action.'
      : response.status === 429 ? 'Too many requests. Please wait before retrying.'
      : response.status >= 500 ? 'The service is temporarily unavailable.'
      : error.message;
    toast.error(friendly, { description: `Request ${error.requestId} · ${error.code}` });
    throw error;
  }

  return response.status === 204 ? (undefined as T) : response.json();
}

export async function logout(): Promise<void> {
  try {
    await apiRequest('/auth/logout', { method: 'POST' }, false);
  } finally {
    localStorage.removeItem('seo_access_token');
    localStorage.removeItem('seo_refresh_token');
  }
}
