const http = require('http');

// --- Patrón de resiliencia: llamada con timeout ---
function getConTimeout(url, timeoutMs) {
  return new Promise((resolve, reject) => {
    const req = http.get(url, (r) => {
      let data = ''; r.on('data', c => data += c); r.on('end', () => resolve(data));
    });
    req.setTimeout(timeoutMs, () => req.destroy(new Error('timeout')));
    req.on('error', reject);
  });
}

// --- Reintento con backoff exponencial y jitter (Semana 14) ---
async function consultarCatalogo(url, intentos = 3) {
  let espera = 300;
  for (let i = 0; i < intentos; i++) {
    try { return await getConTimeout(url, 2000); }
    catch (e) {
      console.log(`api-pagos: intento ${i + 1} fallo (${e.message})`);
      if (i === intentos - 1) throw e;
      await new Promise(r => setTimeout(r, espera + Math.random() * espera));
      espera *= 2;
    }
  }
}

// --- Pub/Sub: se activa solo si el proyecto está configurado (en GKE) ---
let publicar = async () => { console.log('api-pagos: Pub/Sub no configurado (modo local)'); };
if (process.env.PROJECT_ID && process.env.PUBSUB_TOPIC) {
  const { PubSub } = require('@google-cloud/pubsub');
  const pubsub = new PubSub({ projectId: process.env.PROJECT_ID });
  publicar = async (evento) =>
    pubsub.topic(process.env.PUBSUB_TOPIC).publishMessage({ json: evento });
}

const server = http.createServer(async (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  if (req.url === '/health' || req.url === '/ready') return res.end('{"status":"ok"}');
  const base = `http://${process.env.CATALOGO_HOST || 'api-catalogo'}:8080/`;
  try {
    await consultarCatalogo(base);                       // valida contra el catálogo
    const orden = { id: Date.now(), estado: 'pago procesado' };
    try { await publicar(orden); console.log('api-pagos: evento publicado en Pub/Sub'); }
    catch (e) { console.log('api-pagos: no se pudo publicar el evento:', e.message); }
    res.end(JSON.stringify({ servicio: 'api-pagos', ...orden, catalogo_respondio: true }, null, 2));
  } catch (e) {
    // Degradación elegante: el catálogo no respondió tras los reintentos
    res.statusCode = 503;
    res.end(JSON.stringify({ servicio: 'api-pagos', estado: 'reintente_en_unos_minutos', error: e.message }, null, 2));
  }
});
server.listen(8080, () => console.log('api-pagos escuchando en :8080'));
