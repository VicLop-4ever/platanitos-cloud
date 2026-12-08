import http from 'k6/http';
import { sleep } from 'k6';
export const options = {
  stages: [
    { duration: '1m', target: 50 },   // sube a 50 usuarios
    { duration: '2m', target: 200 },  // pico de 200 usuarios
    { duration: '1m', target: 0 },    // baja (el HPA debe reducir réplicas)
  ],
};
export default function () {
  http.get('http://__IP__/catalogo', { insecureSkipTLSVerify: true });
  sleep(1);
}
