#!/usr/bin/env bash
# Teste l'API à travers l'Ingress (ou un port-forward).
#   ./scripts/test-api.sh                         -> http://bc.local
#   BASE=http://localhost:8000 ./scripts/test-api.sh   (après kubectl port-forward svc/bc-api 8000:8000)
set -euo pipefail
BASE=${BASE:-http://bc.local}
KEY=${API_KEY:-k8s-tp-key}

echo "== info";  curl -s "$BASE/api/info" | head -c 300; echo
echo "== classification (tumeur plutôt maligne)"
curl -s -X POST "$BASE/api/predict/classification" -H "Content-Type: application/json" -H "X-API-Key: $KEY" \
  -d '{"features":{"mean radius":20.5,"mean texture":21.0,"mean perimeter":135.0,"mean area":1300.0,"worst radius":25.0,"worst concave points":0.2}}'
echo
echo "== régression (mean area)"
curl -s -X POST "$BASE/api/predict/regression" -H "Content-Type: application/json" -H "X-API-Key: $KEY" \
  -d '{"features":{"mean radius":13.5,"mean perimeter":87.0}}'
echo
echo "== stats (répéter : le pod qui répond change)"
for i in 1 2 3 4 5; do curl -s "$BASE/api/stats"; echo; done
