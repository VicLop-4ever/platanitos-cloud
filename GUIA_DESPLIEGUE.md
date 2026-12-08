# Guía de despliegue — Platanitos.com en Google Cloud (v2)

Esta guía te lleva desde **crear la cuenta** hasta tener el proyecto **desplegado, escalando y
monitoreado** en GKE, y grabar el video. Está alineada con la rúbrica del APF3.

> Trabajamos todo desde **Google Cloud Shell** (terminal en el navegador): no instalas nada en
> tu PC. Solo necesitas un navegador y una cuenta de Google.

---

## Parte 1 — Crear la cuenta y el proyecto

1. Entra a **https://cloud.google.com** → "Comenzar gratis". El free trial da **USD 300 / 90 días**.
   Google pide una **tarjeta** solo para verificar; no cobra nada.
2. Crea un proyecto llamado `platanitos-prod` y anota su **ID**.
3. Abre **Cloud Shell** (ícono `>_` arriba a la derecha).
4. Sube el proyecto: arrastra `platanitos-cloud.zip` a Cloud Shell y `unzip platanitos-cloud.zip`,
   o clónalo desde tu GitHub. Entra con `cd platanitos-cloud`.

## Parte 2 — Desplegar (scripts en orden)

```bash
nano scripts/00-variables.sh        # pon tu PROJECT_ID y una clave de BD
source scripts/00-variables.sh
bash scripts/01-setup-red.sh        # VPC, subredes, NAT, firewall, PSA
bash scripts/02-datos.sh            # Cloud SQL, Redis, Storage, Pub/Sub + DLQ, Secret Manager
bash scripts/03-build.sh            # construye las 5 imágenes con Cloud Build
bash scripts/04-cluster.sh          # clúster GKE + Workload Identity
bash scripts/05-deploy.sh           # ConfigMap/Secret + manifiestos + Ingress TLS
```
Carga la tabla de productos en Cloud SQL (una vez):
```bash
gcloud sql connect platanitos-db --user=postgres --database=platanitos
# pega el contenido de db/init.sql y luego \q
```
Espera la IP del Ingress (unos minutos): `kubectl get ingress -n platanitos-prod -w`.
Ábrela en el navegador (https, acepta el aviso del certificado autofirmado).

## Parte 3 — Escalado y monitoreo

```bash
nano scripts/06-monitoreo.sh        # pon tu correo
bash scripts/06-monitoreo.sh        # métrica de negocio + alerta
bash scripts/07-carga.sh            # prueba de carga k6
```
En otra pestaña, mira el autoescalado en vivo:
```bash
kubectl get hpa -n platanitos-prod -w
```

## Parte 4 — Evidencias para el APF3 (checklist)

**Criterio 1 — Orquestación (4 pts)**
- [ ] `kubectl get all -n platanitos-prod` con Pods Running
- [ ] carpeta `k8s/` en el repo (manifiestos versionados)
- [ ] `kubectl get ingress` con TLS; `kubectl get secret` muestra db-credentials y platanitos-tls

**Criterio 2 — Integración (4 pts)**
- [ ] Abrir el frontend y usar Catálogo, Carrito y Pagar (flujo end-to-end)
- [ ] `kubectl logs -n platanitos-prod deploy/notificaciones` muestra "enviando confirmacion"
      (el evento llegó por Pub/Sub)
- [ ] Mostrar el reintento/timeout: apaga el catálogo (`kubectl scale deploy/api-catalogo --replicas=0`)
      y al pagar responde "reintente_en_unos_minutos" (degradación elegante)

**Criterio 3 — Escalabilidad (4 pts)**
- [ ] `kubectl get hpa` con métrica, umbral, min y max
- [ ] Durante `07-carga.sh`, las réplicas suben y luego bajan

**Criterio 4 — Monitoreo (4 pts)**
- [ ] Dashboard con CPU/memoria/latencia
- [ ] Métrica de negocio `pagos_procesados`
- [ ] La alerta configurada (muestra cómo se dispara)

**Criterio 5 — Repo e informe (4 pts)**
- [ ] Commits de todos los integrantes, sin secretos subidos
- [ ] Informe al 70 % (caps. 1–9), control de versiones en 3.0

## Parte 5 — FinOps: no quemar créditos

- Crea una **alerta de presupuesto** (Facturación → Presupuestos) de USD 50.
- Apaga entre sesiones: `gcloud container clusters resize platanitos-gke --zone=$ZONE --num-nodes=0`
  y `gcloud sql instances patch platanitos-db --activation-policy=NEVER`.
- Al terminar todo: `bash scripts/99-teardown.sh` (o borra el proyecto completo).

## Parte 6 — Guion del video de simulación (5–8 min)

1. **Intro (30 s):** quién eres, el caso Platanitos y la arquitectura (muestra el diagrama).
2. **Infraestructura (1 min):** consola GCP → VPC, GKE, Cloud SQL corriendo.
3. **Despliegue (1 min):** `kubectl get all -n platanitos-prod` con los Pods Running.
4. **Flujo end-to-end (1–2 min):** abre el frontend, usa Catálogo/Carrito/Pagar;
   muestra los logs de notificaciones recibiendo el evento de Pub/Sub.
5. **Resiliencia (1 min):** baja el catálogo a 0 réplicas y muestra la degradación elegante.
6. **Escalado (1–2 min):** lanza `07-carga.sh` y muestra el HPA subiendo réplicas en vivo.
7. **Monitoreo (30 s):** el dashboard y la alerta.
8. **Cierre (30 s):** costos (FinOps) y conclusión.

> Consejo: graba con OBS o con la grabación de pantalla de Windows (Win+G). Ten las pestañas
> listas de antemano para que el video fluya.
