#!/bin/bash

BASE="https://informatik.hs-bremerhaven.de/docker-infra-2026-team-e-web/cgi-bin/infra-Projekt-Team-e/cgi"
URL="$BASE/get-ships.sh?last_id=0"

ERGEBNIS="$HOME/lasttest-getships-ergebnis.log"
COOKIE_DIR="/tmp/lasttest-getships-cookies"


SESSION_COOKIE="mysession=Weequ5sohthe3bai7fapohphohReeDohvi9ohyur"

mkdir -p "$COOKIE_DIR"
rm -f "$ERGEBNIS"
rm -f "$COOKIE_DIR"/*

getships_simulieren() {
    local id="$1"
    local start
    local ende
    local dauer
    local antwort
    local curl_status

    start=$(date +%s%3N)

    antwort=$(curl -sS --connect-timeout 10 --max-time 120 \
        -b "$SESSION_COOKIE" "$URL")
    curl_status=$?
    ende=$(date +%s%3N)
    dauer=$((ende - start))

    
    if [ "$curl_status" -eq 0 ] && echo "$antwort" | grep -qE '^[0-9]+[[:space:]]+'; then
        echo "$(date +%s) GETSHIPS OK $id ${dauer}ms" >> "$ERGEBNIS"
    else
        echo "$(date +%s) GETSHIPS FEHLER $id ${dauer}ms" >> "$ERGEBNIS"
    fi
}

test_runde() {
    local n="$1"
    local pids=()
    local i
    local pid

    # markers for sed extraction
    echo "# BEGIN ROUND $n" >> "$ERGEBNIS"
    echo "get-ships: $n gleichzeitige Anfragen" >> "$ERGEBNIS"

    echo "Starte $n gleichzeitige GETSHIPS-Anfragen..."

    for i in $(seq 1 "$n"); do
        getships_simulieren "$i" &
        pids+=($!)
    done

    for pid in "${pids[@]}"; do
        wait "$pid"
    done

    echo "# END ROUND $n" >> "$ERGEBNIS"
    echo "" >> "$ERGEBNIS"
}

echo "# GetShips Lasttest" >> "$ERGEBNIS"
echo "Start: $(date)" >> "$ERGEBNIS"
echo "" >> "$ERGEBNIS"

for n in 1 50 100 150 200 250 300 350 400 500 600 700 800 900 1000; do
    test_runde "$n"
    sleep 15
done

echo "# GetShips Lasttest beendet: $(date)" >> "$ERGEBNIS"

echo "GetShips-Lasttest beendet."
echo "Ergebnisse: $ERGEBNIS"
