#!/bin/bash
# Runs the sentiment analyzer inside the lab, then everything else (step 2).
LAB="$(cd "$(dirname "$0")" && pwd)"
cd "$LAB/../server/djangoapp/microservices" || exit 1
python3 -m pip install -q flask nltk
pkill -f "flask run --port 5050" 2>/dev/null
nohup python3 -m flask run --host=0.0.0.0 --port 5050 > /tmp/senti.log 2>&1 &
for i in $(seq 1 30); do curl -s localhost:5050 >/dev/null && break; sleep 1; done
bash "$LAB/step2_run_app.sh" http://localhost:5050/
