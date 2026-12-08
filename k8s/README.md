# Manifiestos de Kubernetes

Orden de aplicación (lo hace `scripts/05-deploy.sh`):
1. `00-namespace.yaml` — namespace platanitos-prod
2. `01-serviceaccount.yaml` — ServiceAccount (Workload Identity)
3. `02-configmap.yaml` — configuración no sensible
4. `02-secret.example.yaml` — PLANTILLA; el secret real se crea desde Secret Manager
5. `10..14` — Deployments + Services (requests/limits, readiness/liveness, reparto por zonas)
6. `15-hpa-catalogo.yaml` — autoescalado del catálogo
7. `20-managedcert.yaml` / `21-ingress.yaml` — exposición con TLS

Las imágenes llevan `PROJECT_ID` y `REGION` como marcadores; el script los reemplaza al desplegar.
