const healthService = require('../services/healthService');

function check(req, res) {
  res.json(healthService.getStatus());
}

module.exports = { check };
