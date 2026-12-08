# Platanitos.com — Microservicios en Kubernetes (GKE)

Proyecto Final · Servicios Cloud (UTP) · Caso **Platanitos.com** (e-commerce de calzado).
Arquitectura de microservicios contenerizados, orquestados con **Google Kubernetes Engine**.

## Arquitectura
```
Internet → Ingress (TLS) → ┌ frontend (Nginx)
                           ├ api-catalogo (Node + Cloud SQL)
                           ├ api-carrito  (Node + Memorystore/Redis)
                           └ api-pagos    (Node) → Pub/Sub → notificaciones (worker)
```
- **Resiliencia:** api-pagos llama al catálogo con *timeout + reintento con backoff* y
  *degradación elegante*; Pub/Sub tiene *Dead Letter Queue*.
- **Escalado:** HorizontalPodAutoscaler en el catálogo (3→15, CPU 60 %).
- **Seguridad:** credenciales en Secret Manager, Workload Identity, Ingress con TLS,
  base de datos sin IP pública.

## Estructura
```
services/        # 5 microservicios, cada uno con Dockerfile multi-stage
k8s/             # manifiestos versionados (Deployments, Services, HPA, Ingress, ConfigMap)
scripts/         # despliegue reproducible (00 a 07) + teardown (99)
db/init.sql      # tabla de productos
tests/load/      # prueba de carga k6
docker-compose.yml   # ejecución local (sin nube)
```

## Opción A — Ejecutar en local (rápido, sin nube)
```bash
cp .env.example .env
docker compose up --build
# luego: docker compose ps  /  curl http://localhost:8080/  /  http://localhost:3000
```

## Opción B — Desplegar en Google Cloud (GKE)
Desde **Cloud Shell** (no necesitas instalar nada):
```bash
# 1) edita tus datos y carga variables
nano scripts/00-variables.sh && source scripts/00-variables.sh
# 2) infraestructura y app, en orden
bash scripts/01-setup-red.sh
bash scripts/02-datos.sh
bash scripts/03-build.sh
bash scripts/04-cluster.sh
bash scripts/05-deploy.sh
# 3) escalado y monitoreo
bash scripts/06-monitoreo.sh     # edita el correo antes
bash scripts/07-carga.sh
# 4) al terminar, para no gastar créditos
bash scripts/99-teardown.sh
```
Ver `GUIA_DESPLIEGUE.md` para el paso a paso detallado y la creación de la cuenta.

## Seguridad
Las credenciales van en variables de entorno y en Secret Manager, nunca en el código.
`.env` y `k8s/02-secret.yaml` están en `.gitignore`.
