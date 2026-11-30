const CONTACT_ENDPOINT = '/api/contact';

// Resolves with { ok, error } for any HTTP response; rejects only on network failure.
export async function sendContactMessage(data) {
  const response = await fetch(CONTACT_ENDPOINT, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  });
  const body = await response.json().catch(() => ({}));
  return { ok: response.ok, error: body.error };
}
