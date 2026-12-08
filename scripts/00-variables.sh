#!/usr/bin/env bash
# Edita estas variables y luego: source scripts/00-variables.sh
export PROJECT_ID="CAMBIA_tu-project-id"      # ej. platanitos-prod-123456
export REGION="us-central1"
export ZONE="us-central1-a"
export DB_PASS="CAMBIA_tu-password"               # cámbiala
export IMG="$REGION-docker.pkg.dev/$PROJECT_ID/platanitos"
gcloud config set project "$PROJECT_ID"
gcloud config set compute/region "$REGION"
echo "Variables cargadas para proyecto: $PROJECT_ID"
