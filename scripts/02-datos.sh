#!/usr/bin/env bash
set -e
# Cloud SQL (PostgreSQL, IP privada)
gcloud sql instances create platanitos-db \
  --database-version=POSTGRES_16 --edition=ENTERPRISE --tier=db-custom-1-3840 --region=$REGION \
  --network=projects/$PROJECT_ID/global/networks/platanitos-vpc --no-assign-ip --storage-size=20GB
gcloud sql users set-password postgres --instance=platanitos-db --password="$DB_PASS"
gcloud sql databases create platanitos --instance=platanitos-db

# Memorystore (Redis, IP privada)
gcloud redis instances create platanitos-cache --size=1 --region=$REGION \
  --network=projects/$PROJECT_ID/global/networks/platanitos-vpc \
  --connect-mode=private_service_access --redis-version=redis_7_0

# Cloud Storage
gcloud storage buckets create gs://platanitos-media-$PROJECT_ID --location=$REGION --uniform-bucket-level-access

# Pub/Sub con Dead Letter Queue (DLQ)
gcloud pubsub topics create ordenes
gcloud pubsub topics create ordenes-dlq
gcloud pubsub subscriptions create ordenes-sub --topic=ordenes \
  --dead-letter-topic=ordenes-dlq --max-delivery-attempts=5

# Secreto de la BD en Secret Manager
printf "%s" "$DB_PASS" | gcloud secrets create db-password --data-file=-
echo "Datos listos. IPs:"
gcloud sql instances describe platanitos-db --format='value(ipAddresses[0].ipAddress)'
gcloud redis instances describe platanitos-cache --region=$REGION --format='value(host)'
