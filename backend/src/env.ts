// backend/src/env.ts
// Definisi binding lingkungan Cloudflare Workers (D1 + Secrets + Vars).

export interface AppBindings {
  DB: D1Database;
  APP_ORIGIN: string;
  API_BASE_URL: string;
  EMAIL_FROM?: string;
  // Seluruh nilai sensitif di bawah ini WAJIB disuntikkan via `wrangler secret put`
  // atau `.dev.vars` lokal (tidak pernah disimpan di source code atau Git).
  BETTER_AUTH_SECRET: string;
  GOOGLE_CLIENT_ID?: string;
  GOOGLE_CLIENT_SECRET?: string;
  OWM_API_KEY?: string;
  RESEND_API_KEY?: string;
}

export interface AuthenticatedUser {
  id: string;
  email: string;
  name: string;
  emailVerified: boolean;
}
