if (typeof process.loadEnvFile === 'function') {
  try { process.loadEnvFile(); } catch { /* no .env file: fine */ }
}

const { env } = process;

const BUSINESS_NAME = 'Hazel Coffee';
const MINUTE_MS = 60 * 1000;
const HOUR_MS = 60 * MINUTE_MS;

module.exports = {
  business: BUSINESS_NAME,
  port: env.PORT || 3000,
  mail: {
    apiUrl: env.RESEND_API_URL || 'https://api.resend.com/emails',
    apiKey: env.RESEND_API_KEY,
    to: env.MAIL_TO,
    from: env.MAIL_FROM || `${BUSINESS_NAME} Website <onboarding@resend.dev>`,
    timeoutMs: 8000,
  },
  rateLimit: {
    perIp: { limit: 5, windowMs: 10 * MINUTE_MS },
    global: { limit: 30, windowMs: HOUR_MS },
  },
};
