const test = require('node:test');
const assert = require('node:assert');
const server = require('./server');

test('reports the service name', async () => {
  await new Promise((done) => server.listen(0, done));
  const res = await fetch(`http://localhost:${server.address().port}/`);
  assert.equal(res.status, 200);
  assert.equal((await res.json()).service, 'nodejs-app');
  server.closeAllConnections();
  server.close();
});
