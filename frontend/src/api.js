const API_URL = (import.meta.env.VITE_API_URL || 'http://localhost:4000/api').replace(/\/$/, '');
const TOKEN_KEY = 'bitwatt_token';

export function getToken() {
  try {
    return window.localStorage.getItem(TOKEN_KEY);
  } catch {
    return null;
  }
}

export function setToken(token) {
  try {
    if (token) {
      window.localStorage.setItem(TOKEN_KEY, token);
    } else {
      window.localStorage.removeItem(TOKEN_KEY);
    }
  } catch {
    /* almacenamiento no disponible */
  }
}

export function clearToken() {
  setToken(null);
}

async function request(path, options = {}) {
  const token = getToken();
  const headers = {
    ...(options.body ? { 'Content-Type': 'application/json' } : {}),
    ...(options.headers || {}),
  };

  if (token) headers.Authorization = `Bearer ${token}`;

  const response = await fetch(`${API_URL}${path}`, {
    ...options,
    headers,
  });

  let payload = null;

  try {
    payload = await response.json();
  } catch {
    payload = null;
  }

  if (!response.ok) {
    const isAuthForm = path === '/login' || path === '/register';

    if (response.status === 401 && !isAuthForm) {
      clearToken();
      window.dispatchEvent(new CustomEvent('bitwatt:unauthorized'));
    }

    const error = new Error(payload?.message || payload?.error || `Error ${response.status} al conectar con la API.`);
    error.status = response.status;
    error.payload = payload;
    throw error;
  }

  return payload;
}

export function apiGet(path) {
  return request(path);
}

export function apiPost(path, body = {}) {
  return request(path, { method: 'POST', body: JSON.stringify(body) });
}

export function apiPatch(path, body = {}) {
  return request(path, { method: 'PATCH', body: JSON.stringify(body) });
}

export function apiPut(path, body = {}) {
  return request(path, { method: 'PUT', body: JSON.stringify(body) });
}

export { API_URL };
