const HttpError = require('../utils/httpError');

const INVALID_REQUEST = 'Invalid request.';
const UNEXPECTED_ERROR = 'Something went wrong.';

const isClientError = (err) => err.status >= 400 && err.status < 500;

// Express recognises error handlers by their four parameters.
module.exports = (err, _req, res, _next) => {
  if (err instanceof HttpError) {
    return res.status(err.status).json({ error: err.message });
  }
  if (isClientError(err)) {
    return res.status(err.status).json({ error: INVALID_REQUEST });
  }
  console.error(err);
  return res.status(500).json({ error: UNEXPECTED_ERROR });
};
