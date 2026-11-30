const os = require('os');

module.exports = (_req, res, next) => {
  res.set('X-Served-By', os.hostname());
  next();
};
