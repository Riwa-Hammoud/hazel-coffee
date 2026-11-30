const os = require('os');
const mailService = require('./mailService');

function getStatus() {
  return {
    status: 'ok',
    host: os.hostname(),
    emailConfigured: mailService.isConfigured(),
  };
}

module.exports = { getStatus };
