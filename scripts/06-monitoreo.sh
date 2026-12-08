#!/usr/bin/env bash
set -e
# Métrica de negocio basada en logs: cuenta los pagos procesados
gcloud logging metrics create pagos_procesados \
  --description="Numero de pagos procesados por api-pagos" \
  --log-filter='resource.type="k8s_container" AND textPayload:"evento publicado en Pub/Sub"' || true

# Canal de notificación por correo (cambia el email)
CHANNEL=$(gcloud beta monitoring channels create --display-name="Correo equipo" \
  --type=email --channel-labels=email_address=TU_CORREO@gmail.com \
  --format='value(name)')

# Alerta: no hay pagos en 5 min (síntoma que sufre el negocio)
cat > /tmp/alerta.json <<JSON
{
  "displayName": "Sin pagos procesados (5 min)",
  "combiner": "OR",
  "conditions": [{
    "displayName": "pagos_procesados = 0",
    "conditionThreshold": {
      "filter": "metric.type=\"logging.googleapis.com/user/pagos_procesados\" AND resource.type=\"k8s_container\"",
      "comparison": "COMPARISON_LT",
      "thresholdValue": 1,
      "duration": "300s",
      "aggregations": [{"alignmentPeriod": "300s", "perSeriesAligner": "ALIGN_SUM"}]
    }
  }],
  "notificationChannels": ["$CHANNEL"]
}
JSON
gcloud alpha monitoring policies create --policy-from-file=/tmp/alerta.json
echo "Métrica de negocio y alerta creadas."
