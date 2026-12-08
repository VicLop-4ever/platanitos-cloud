#!/usr/bin/env bash
set -e
gcloud services enable compute.googleapis.com container.googleapis.com \
  sqladmin.googleapis.com redis.googleapis.com servicenetworking.googleapis.com \
  pubsub.googleapis.com artifactregistry.googleapis.com cloudbuild.googleapis.com \
  secretmanager.googleapis.com monitoring.googleapis.com logging.googleapis.com

gcloud compute networks create platanitos-vpc --subnet-mode=custom --bgp-routing-mode=regional
gcloud compute networks subnets create public-subnet-a  --network=platanitos-vpc --region=$REGION --range=10.0.1.0/24
gcloud compute networks subnets create private-app-a    --network=platanitos-vpc --region=$REGION --range=10.0.11.0/24 --enable-private-ip-google-access
gcloud compute networks subnets create private-app-b    --network=platanitos-vpc --region=$REGION --range=10.0.12.0/24 --enable-private-ip-google-access

gcloud compute routers create platanitos-router --network=platanitos-vpc --region=$REGION
gcloud compute routers nats create platanitos-nat --router=platanitos-router --region=$REGION \
  --nat-all-subnet-ip-ranges --auto-allocate-nat-external-ips

gcloud compute firewall-rules create allow-internal --network=platanitos-vpc \
  --allow=tcp,udp,icmp --source-ranges=10.0.0.0/16
gcloud compute firewall-rules create allow-health-checks --network=platanitos-vpc \
  --allow=tcp --source-ranges=130.211.0.0/22,35.191.0.0/16

# Private Service Access (para Cloud SQL y Redis con IP privada)
gcloud compute addresses create google-managed-services-platanitos \
  --global --purpose=VPC_PEERING --prefix-length=16 --network=platanitos-vpc
gcloud services vpc-peerings connect --service=servicenetworking.googleapis.com \
  --ranges=google-managed-services-platanitos --network=platanitos-vpc
echo "Red lista."
