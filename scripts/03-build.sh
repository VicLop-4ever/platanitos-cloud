#!/usr/bin/env bash
set -e
# Permisos para Cloud Build (cuenta de servicio de Compute en proyectos nuevos)
PN=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')
SA="$PN-compute@developer.gserviceaccount.com"
for ROLE in roles/storage.admin roles/artifactregistry.writer roles/logging.logWriter; do
  gcloud projects add-iam-policy-binding $PROJECT_ID --member="serviceAccount:$SA" --role="$ROLE" --quiet
done
sleep 30
gcloud artifacts repositories create platanitos --repository-format=docker --location=$REGION || true
for svc in catalogo carrito pagos notificaciones frontend; do
  name="api-$svc"; [ "$svc" = "notificaciones" ] && name="notificaciones"; [ "$svc" = "frontend" ] && name="api-frontend"
  echo ">> Construyendo $name"
  gcloud builds submit "./services/$svc" --tag "$IMG/$name:2.0"
done
echo "Imágenes publicadas en Artifact Registry."
