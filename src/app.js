const express = require('express');
const path = require('path');
const routes = require('./routes');
const servedBy = require('./middlewares/servedBy');
const errorHandler = require('./middlewares/errorHandler');

const PUBLIC_DIR = path.join(__dirname, '..', 'public');
const JSON_BODY_LIMIT = '10kb';

const app = express();
app.disable('x-powered-by');

// Trust Nginx/Docker so req.ip is the real visitor (needed for rate limiting).
app.set('trust proxy', 'loopback, linklocal, uniquelocal');

app.use(express.json({ limit: JSON_BODY_LIMIT }));
app.use(servedBy);
app.use(routes);
app.use(express.static(PUBLIC_DIR));
app.use(errorHandler);

module.exports = app;
