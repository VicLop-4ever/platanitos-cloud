#!/usr/bin/env bash
# Borra todo para no gastar créditos
kubectl delete namespace platanitos-prod || true
gcloud container clusters delete platanitos-gke --zone=$ZONE --quiet || true
gcloud sql instances delete platanitos-db --quiet || true
gcloud redis instances delete platanitos-cache --region=$REGION --quiet || true
gcloud storage rm -r gs://platanitos-media-$PROJECT_ID || true
gcloud pubsub subscriptions delete ordenes-sub --quiet || true
gcloud pubsub topics delete ordenes ordenes-dlq --quiet || true
echo "Recursos eliminados. Para asegurar cero costo, borra el proyecto en la consola."
