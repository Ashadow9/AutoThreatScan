#!/bin/bash

API_KEY=$(cat ~/.vtkey)

if [ -z "$1" ]; then
  echo "Usage: ./vt_url.sh <url>"
  exit 1
fi

RESP=$(curl -s -X POST "https://www.virustotal.com/api/v3/urls" \
  -H "x-apikey: $API_KEY" \
  -F "url=$1")

ID=$(echo "$RESP" | jq -r '.data.id')

echo "[+] Analysis ID: $ID"
sleep 15

curl -s "https://www.virustotal.com/api/v3/analyses/$ID" \
  -H "x-apikey: $API_KEY" | jq '.data.attributes.stats'
