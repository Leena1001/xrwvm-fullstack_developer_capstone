#!/bin/bash
# Run in the main lab terminal. Starts everything and saves the curl outputs.
SENTI="$1"
if [ -z "$SENTI" ]; then read -r -p "Paste the sentiment URL from step 1: " SENTI; fi
SENTI="${SENTI%/}/"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/outputs"; mkdir -p "$OUT"

echo ">> Starting MongoDB + Express (port 3030)"
cd "$ROOT/server/database" || exit 1
docker build . -t nodeapp && docker-compose up -d
for i in $(seq 1 60); do curl -s localhost:3030 >/dev/null && break; sleep 2; done
sleep 3

echo ">> Writing .env"
printf "backend_url=http://localhost:3030\nsentiment_analyzer_url=%s\n" "$SENTI" > "$ROOT/server/djangoapp/.env"

echo ">> Building React frontend"
cd "$ROOT/server/frontend" && npm install --no-audit --no-fund && npm run build

echo ">> Setting up Django"
cd "$ROOT/server"
pip install virtualenv -q
virtualenv djangoenv -q
source djangoenv/bin/activate
python3 -m pip install -U -r requirements.txt -q
python3 manage.py makemigrations
python3 manage.py migrate --run-syncdb
DJANGO_SUPERUSER_PASSWORD=Root@12345 python3 manage.py createsuperuser --noinput --username root --email root@example.com 2>/dev/null
pkill -f "manage.py runserver" 2>/dev/null; sleep 1
nohup python3 manage.py runserver 8000 > "$OUT/django_server.log" 2>&1 &
for i in $(seq 1 30); do curl -s localhost:8000 >/dev/null && break; sleep 1; done

run () { # file, command
  { echo "\$ $2"; eval "$2"; echo; } > "$OUT/$1.txt" 2>&1
}
run 05_loginuser "curl -s -X POST http://localhost:8000/djangoapp/login -H 'Content-Type: application/json' -d '{\"userName\": \"root\", \"password\": \"Root@12345\"}'"
run 06_logoutuser "curl -s http://localhost:8000/djangoapp/logout"
run 08_getdealerreviews "curl -s http://localhost:3030/fetchReviews"
run 09_getalldealers "curl -s http://localhost:3030/fetchDealers"
run 10_getdealerbyid "curl -s http://localhost:3030/fetchDealer/3"
run 11_getdealersbyState "curl -s http://localhost:3030/fetchDealers/Kansas"
run 14_getallcarmakes "curl -s http://localhost:8000/djangoapp/get_cars"
run 16_analyzereview "curl -s ${SENTI}analyze/Fantastic%20services"
{ echo "\$ python3 manage.py runserver"; cat "$OUT/django_server.log"; } > "$OUT/02_django_server.txt"

echo
echo "=========== ALL DONE ==========="
for f in "$OUT"/0*.txt "$OUT"/1*.txt; do echo; echo "######## $(basename "$f" .txt)"; head -c 1500 "$f"; echo; done
echo
echo "Admin login: root / Root@12345"
echo "Now open port 8000 (Skills Network Toolbox > Launch Application > 8000) and take the screenshots."
