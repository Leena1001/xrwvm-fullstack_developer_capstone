#!/bin/bash
# Run in the main lab terminal AFTER the local screenshots. Deploys Django to Kubernetes.
BACKEND="$1"
if [ -z "$BACKEND" ]; then read -r -p "Paste the port 3030 URL (Launch Application > 3030): " BACKEND; fi
BACKEND="${BACKEND%/}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/server" || exit 1
sed -i "s#^backend_url=.*#backend_url=$BACKEND#" djangoapp/.env
cat djangoapp/.env
printf "frontend/node_modules\ndjangoenv\n" > .dockerignore
pkill -f "manage.py runserver" 2>/dev/null
MY_NAMESPACE=$(ibmcloud cr namespaces | grep sn-labs- | head -1 | tr -d ' ')
echo "Namespace: $MY_NAMESPACE"
docker build -t us.icr.io/$MY_NAMESPACE/dealership . && docker push us.icr.io/$MY_NAMESPACE/dealership || exit 1
sed -i "s#us.icr.io/[^/]*/dealership#us.icr.io/$MY_NAMESPACE/dealership#" deployment.yaml
kubectl apply -f deployment.yaml
kubectl rollout restart deployment/dealership
kubectl rollout status deployment/dealership --timeout=300s
kubectl get pods
echo
echo "Deployed. Keep this terminal open. Now: Launch Application > 8000 = your deployment URL."
kubectl port-forward deployment.apps/dealership 8000:8000
