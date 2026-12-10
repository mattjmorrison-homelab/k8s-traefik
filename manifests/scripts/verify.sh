#!/bin/sh
set -eu

apk add --no-cache curl >/dev/null

SVC="traefik.kube-system.svc"
VHOST="traefik.morrisons.site"
SVC_IP=$(getent hosts "$SVC" | awk '{print $1}')

body_file=$(mktemp)
http_code=$(curl -s -o "$body_file" -w "%{http_code}" --resolve "$VHOST:443:$SVC_IP" "https://$VHOST/ping")
body=$(cat "$body_file")
rm -f "$body_file"

if [ "$http_code" != "200" ] || [ "$body" != "OK" ]; then
  echo "FAIL: $VHOST/ping returned HTTP $http_code with body '$body'"
  exit 1
fi

echo "PASS: $VHOST/ping returned HTTP 200 OK"
