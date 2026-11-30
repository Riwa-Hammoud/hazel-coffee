const config = require('../config');
const ContactMessage = require('../models/contactMessage');
const HttpError = require('../utils/httpError');
const RateLimiter = require('../utils/rateLimiter');
const mailService = require('./mailService');

// Hidden form field that real visitors never fill in.
const HONEYPOT_FIELD = 'company_website';

const limiter = new RateLimiter(config.rateLimit);

const isBotSubmission = (body) => Boolean(body[HONEYPOT_FIELD]);

function assertCanSend(contact, ip) {
  if (!contact.isValid()) {
    throw new HttpError(400, 'Please enter your name, a valid email and a message.');
  }
  if (!mailService.isConfigured()) {
    throw new HttpError(503, 'Email is not configured on this server yet.');
  }
  if (!limiter.allow(ip)) {
    throw new HttpError(429, 'Too many messages. Please try again in a few minutes.');
  }
}

async function submit(body, ip) {
  // Pretend success so bots get no signal that they were filtered.
  if (isBotSubmission(body)) return;

  const contact = ContactMessage.fromBody(body);
  assertCanSend(contact, ip);
  await mailService.sendContactEmail(contact);
}

module.exports = { submit };
