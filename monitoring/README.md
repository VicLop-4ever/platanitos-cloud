# Monitoreo y telemetría

`scripts/06-monitoreo.sh` crea:
- **Métrica de negocio** (log-based): `pagos_procesados`, cuenta los pagos que publican evento.
- **Canal de notificación** por correo.
- **Alerta**: se dispara si no hay pagos procesados en 5 minutos (síntoma que sufre el cliente).

Métricas de infraestructura (CPU, memoria, red, latencia) y logs centralizados vienen de
Cloud Monitoring y Cloud Logging automáticamente para el clúster GKE.

Dashboard sugerido (Monitoring → Dashboards → Crear): CPU y memoria por Deployment,
latencia del Ingress, réplicas del HPA, y la métrica `pagos_procesados`.
