#!/usr/bin/env bash
set -e
DB_HOST=$(gcloud sql instances describe platanitos-db --format='value(ipAddresses[0].ipAddress)')
REDIS_HOST=$(gcloud redis instances describe platanitos-cache --region=$REGION --format='value(host)')

kubectl apply -f k8s/00-namespace.yaml

# ConfigMap con las IPs reales + PROJECT_ID (parte estática ya en k8s/02-configmap.yaml)
kubectl apply -f k8s/02-configmap.yaml
kubectl -n platanitos-prod patch configmap app-config --type merge \
  -p "{\"data\":{\"DB_HOST\":\"$DB_HOST\",\"REDIS_HOST\":\"$REDIS_HOST\",\"PROJECT_ID\":\"$PROJECT_ID\"}}"

# Secret de la BD desde Secret Manager (NO se sube al repo)
DB_PASS_VAL=$(gcloud secrets versions access latest --secret=db-password)
kubectl -n platanitos-prod create secret generic db-credentials \
  --from-literal=DB_PASSWORD="$DB_PASS_VAL" --dry-run=client -o yaml | kubectl apply -f -

# ServiceAccount + Workload Identity
kubectl apply -f k8s/01-serviceaccount.yaml
kubectl -n platanitos-prod annotate serviceaccount platanitos-sa \
  iam.gke.io/gcp-service-account=platanitos-wi@$PROJECT_ID.iam.gserviceaccount.com --overwrite
gcloud iam service-accounts add-iam-policy-binding \
  platanitos-wi@$PROJECT_ID.iam.gserviceaccount.com \
  --role roles/iam.workloadIdentityUser \
  --member "serviceAccount:$PROJECT_ID.svc.id.goog[platanitos-prod/platanitos-sa]"

# TLS autofirmado (si no tienes dominio para ManagedCertificate)
if ! kubectl -n platanitos-prod get secret platanitos-tls >/dev/null 2>&1; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /tmp/tls.key -out /tmp/tls.crt -subj "/CN=platanitos.demo"
  kubectl -n platanitos-prod create secret tls platanitos-tls \
    --cert=/tmp/tls.crt --key=/tmp/tls.key
fi

# Imágenes: reemplazar PROJECT_ID y REGION en los manifiestos y aplicar
mkdir -p /tmp/k8s-render
for f in k8s/10-catalogo.yaml k8s/11-carrito.yaml k8s/12-pagos.yaml k8s/13-notificaciones.yaml k8s/14-frontend.yaml; do
  sed "s/PROJECT_ID/$PROJECT_ID/g; s/REGION/$REGION/g" "$f" > "/tmp/k8s-render/$(basename $f)"
done
kubectl apply -f /tmp/k8s-render/
kubectl apply -f k8s/15-hpa-catalogo.yaml
kubectl apply -f k8s/21-ingress.yaml

echo "Desplegado. Estado:"
kubectl get pods,svc,hpa,ingress -n platanitos-prod
echo "Espera unos minutos a que el Ingress obtenga IP:"
echo "  kubectl get ingress -n platanitos-prod -w"
