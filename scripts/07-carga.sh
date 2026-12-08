#!/usr/bin/env bash
set -e
# Instala k6 si falta
command -v k6 >/dev/null || (curl -sL https://github.com/grafana/k6/releases/download/v0.49.0/k6-v0.49.0-linux-amd64.tar.gz | tar xz && sudo mv k6*/k6 /usr/local/bin/)
IP=$(kubectl get ingress platanitos-ingress -n platanitos-prod -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
sed "s/__IP__/$IP/" tests/load/carga.js > /tmp/carga.js
echo "Observa el HPA en otra terminal: kubectl get hpa -n platanitos-prod -w"
k6 run /tmp/carga.js
