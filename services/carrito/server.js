const http = require('http');
const { createClient } = require('redis');

const client = createClient({ url: `redis://${process.env.REDIS_HOST}:6379` });
client.on('error', (e) => console.error('Redis:', e.message));

const server = http.createServer(async (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  if (req.url === '/health') return res.end('{"status":"ok"}');
  if (req.url === '/ready') {
    try { if (!client.isOpen) await client.connect(); await client.ping();
      return res.end('{"status":"ready"}'); }
    catch (e) { res.statusCode = 503; return res.end('{"status":"not-ready"}'); }
  }
  try {
    if (!client.isOpen) await client.connect();
    const n = await client.incr('items_en_carrito');
    res.end(JSON.stringify({ servicio: 'api-carrito', items_en_carrito: n }, null, 2));
  } catch (e) { res.statusCode = 500; res.end('{"error":"' + e.message + '"}'); }
});
server.listen(8080, () => console.log('api-carrito escuchando en :8080'));
