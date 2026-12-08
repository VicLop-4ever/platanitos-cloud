#!/usr/bin/env bash
set -e
gcloud container clusters create platanitos-gke \
  --zone=$ZONE --num-nodes=2 --machine-type=e2-standard-2 \
  --enable-autoscaling --min-nodes=2 --max-nodes=5 \
  --network=platanitos-vpc --subnetwork=private-app-a \
  --enable-ip-alias --workload-pool=$PROJECT_ID.svc.id.goog
gcloud container node-pools update default-pool --cluster=platanitos-gke --zone=$ZONE --workload-metadata=GKE_METADATA --quiet
gcloud container clusters get-credentials platanitos-gke --zone=$ZONE

# Workload Identity: cuenta de GCP con permiso de Pub/Sub
gcloud iam service-accounts create platanitos-wi || true
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:platanitos-wi@$PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/pubsub.editor"
echo "Clúster listo."
