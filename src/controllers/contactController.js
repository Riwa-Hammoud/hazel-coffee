const contactService = require('../services/contactService');

async function submit(req, res) {
  await contactService.submit(req.body ?? {}, req.ip);
  res.json({ ok: true });
}

module.exports = { submit };
