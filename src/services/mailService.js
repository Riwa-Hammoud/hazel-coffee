const config = require('../config');
const HttpError = require('../utils/httpError');

const SEND_FAILED_MESSAGE = "We couldn't send your message right now. Please try again later.";

const isConfigured = () => Boolean(config.mail.apiKey && config.mail.to);

function buildPayload({ name, email, message }) {
  return {
    from: config.mail.from,
    to: [config.mail.to],
    reply_to: email,
    subject: `New message from ${name} via the ${config.business} website`,
    text: `Name: ${name}\nEmail: ${email}\n\n${message}\n`,
  };
}

function postToProvider(payload) {
  return fetch(config.mail.apiUrl, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${config.mail.apiKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload),
    signal: AbortSignal.timeout(config.mail.timeoutMs),
  });
}

async function sendContactEmail(contact) {
  let response;
  try {
    response = await postToProvider(buildPayload(contact));
  } catch (err) {
    console.error('Sending email failed:', err.message);
    throw new HttpError(502, SEND_FAILED_MESSAGE);
  }

  if (!response.ok) {
    console.error('Resend rejected the email:', response.status, await response.text());
    throw new HttpError(502, SEND_FAILED_MESSAGE);
  }
}

module.exports = { isConfigured, sendContactEmail };
