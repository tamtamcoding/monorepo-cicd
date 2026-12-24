const http = require('node:http');

const server = http.createServer((req, res) => {
  res.setHeader('content-type', 'application/json');
  res.end(JSON.stringify({ service: 'nodejs-app', version: process.env.APP_VERSION || 'dev' }));
});

if (require.main === module) {
  server.listen(process.env.PORT || 80);
  process.on('SIGTERM', () => server.close(() => process.exit(0)));
}

module.exports = server;
