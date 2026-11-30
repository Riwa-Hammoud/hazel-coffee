const config = require('./config');
const app = require('./app');
const mailService = require('./services/mailService');

app.listen(config.port, () => {
  const email = mailService.isConfigured() ? 'configured' : 'NOT configured';
  console.log(`${config.business} listening on port ${config.port} (email ${email})`);
});
