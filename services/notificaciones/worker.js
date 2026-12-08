const http = require('http');

// Servidor mínimo de salud para que GKE pueda sondear el worker
http.createServer((req, res) => {
  res.setHeader('Content-Type', 'application/json');
  res.end('{"status":"ok"}');
}).listen(8080, () => console.log('notificaciones: salud en :8080'));

if (process.env.PROJECT_ID && process.env.PUBSUB_SUBSCRIPTION) {
  const { PubSub } = require('@google-cloud/pubsub');
  const pubsub = new PubSub({ projectId: process.env.PROJECT_ID });
  const sub = pubsub.subscription(process.env.PUBSUB_SUBSCRIPTION);
  sub.on('message', (msg) => {
    try {
      const orden = JSON.parse(msg.data.toString());
      console.log(`notificaciones: enviando confirmacion de la orden ${orden.id}`);
      msg.ack();
    } catch (e) { console.error('notificaciones: mensaje invalido', e.message); msg.nack(); }
  });
  sub.on('error', (e) => console.error('notificaciones: error de suscripcion', e.message));
  console.log('notificaciones: suscrito a', process.env.PUBSUB_SUBSCRIPTION);
} else {
  console.log('notificaciones: modo local (sin Pub/Sub), en espera...');
  setInterval(() => console.log('notificaciones: en espera de eventos...'), 15000);
}
