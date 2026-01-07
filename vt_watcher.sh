#!/bin/bash

API_KEY=$(cat ~/.vtkey)
WATCH_DIR="$HOME/vt-scanner/watch"
MAX_MB=32

echo "========================================"
echo " VirusTotal Auto File Scanner Started"
echo " Watching: $WATCH_DIR"
echo "========================================"

inotifywait -m -e create --format "%f" "$WATCH_DIR" | while read FILE
do
    FULL="$WATCH_DIR/$FILE"
    sleep 3

    SIZE_MB=$(du -m "$FULL" | cut -f1)

    echo ""
    echo "[+] New file detected: $FILE"
    echo "[+] File size: ${SIZE_MB} MB"

    if [ "$SIZE_MB" -gt "$MAX_MB" ]; then
        echo "[!] File exceeds free API size limit."
        echo "[!] Upload manually:"
        echo "    https://www.virustotal.com/gui/home/upload"
        continue
    fi

    echo "[+] Uploading to VirusTotal..."

    RESPONSE=$(curl -s -X POST "https://www.virustotal.com/api/v3/files" \
      -H "x-apikey: $API_KEY" \
      -F "file=@$FULL")

    ID=$(echo "$RESPONSE" | jq -r '.data.id')

    if [[ "$ID" == "null" || -z "$ID" ]]; then
        echo "[!] Upload failed or rate limit reached."
        continue
    fi

    echo "[+] Analysis ID: $ID"
    echo "[+] Waiting for scan result..."
    sleep 20

    curl -s "https://www.virustotal.com/api/v3/analyses/$ID" \
      -H "x-apikey: $API_KEY" | jq '.data.attributes.stats'
done
