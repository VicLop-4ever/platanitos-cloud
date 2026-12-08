const http = require('http');
const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST, user: process.env.DB_USER,
  password: process.env.DB_PASSWORD, database: process.env.DB_NAME, port: 5432,
  max: 5, connectionTimeoutMillis: 3000
});

const server = http.createServer(async (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  // Liveness: solo dice que el proceso vive
  if (req.url === '/health') return res.end('{"status":"ok"}');
  // Readiness: comprueba que la BD responde
  if (req.url === '/ready') {
    try { await pool.query('SELECT 1'); return res.end('{"status":"ready"}'); }
    catch (e) { res.statusCode = 503; return res.end('{"status":"not-ready"}'); }
  }
  try {
    const r = await pool.query('SELECT id, nombre, precio FROM productos ORDER BY id');
    res.end(JSON.stringify({ servicio: 'api-catalogo', total: r.rowCount, productos: r.rows }, null, 2));
  } catch (e) { res.statusCode = 500; res.end('{"error":"' + e.message + '"}'); }
});
server.listen(8080, () => console.log('api-catalogo escuchando en :8080'));
