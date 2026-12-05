#!/bin/bash
# Run in the CODE ENGINE lab terminal. Deploys the sentiment analyzer.
cd "$(dirname "$0")/../server/djangoapp/microservices" || exit 1
IMG=us.icr.io/${SN_ICR_NAMESPACE}/senti_analyzer
docker build . -t "$IMG" && docker push "$IMG" || exit 1
if ibmcloud ce application get --name sentianalyzer >/dev/null 2>&1; then
  ibmcloud ce application update --name sentianalyzer --image "$IMG" --registry-secret icr-secret --port 5000
else
  ibmcloud ce application create --name sentianalyzer --image "$IMG" --registry-secret icr-secret --port 5000
fi
URL=$(ibmcloud ce application get --name sentianalyzer --output url)
echo
echo "===== TASK 16 (analyzereview) ====="
echo "\$ curl $URL/analyze/Fantastic%20services"
curl -s "$URL/analyze/Fantastic%20services"; echo
echo
echo "COPY THIS URL FOR STEP 2:  $URL"
