#!/bin/bash

BASE="https://informatik.hs-bremerhaven.de/docker-infra-2026-team-e-web/cgi-bin/infra-Projekt-Team-e/cgi"
ERGEBNIS="$HOME/lasttest-login-ergebnis.log"
COOKIE_DIR="/tmp/lasttest-login-cookies"

mkdir -p "$COOKIE_DIR"
rm -f "$ERGEBNIS"
rm -f "$COOKIE_DIR"/*

login_simulieren() {
    local id="$1"
    local jar="$COOKIE_DIR/cookie-$id.jar"
    local start
    local ende
    local dauer
    local antwort

    start=$(date +%s%3N)

    antwort=$(curl -s -c "$jar" \
        "$BASE/login.sh?user=mam@test.de&password=sow")

    ende=$(date +%s%3N)
    dauer=$((ende - start))

    if echo "$antwort" | grep -q "token"; then
        echo "$(date +%s) LOGIN OK $id ${dauer}ms" >> "$ERGEBNIS"
    else
        echo "$(date +%s) LOGIN FEHLER $id ${dauer}ms" >> "$ERGEBNIS"
    fi
}

test_runde() {
    local n="$1"
    local pids=()
    local i
    local pid

    # Start des blocs
    echo "# BEGIN ROUND $n" >> "$ERGEBNIS"
    echo "login: $n gleichzeitige Anfragen" >> "$ERGEBNIS"
    echo "Starte $n gleichzeitige LOGIN-Anfragen..."

    for i in $(seq 1 "$n"); do
        login_simulieren "$i" &
        pids+=($!)
    done

    # Warten bis alle fertig
    for pid in "${pids[@]}"; do
        wait "$pid"
    done

    echo "Fertig" >> "$ERGEBNIS"
    # ende des blocks
    echo "# END ROUND $n" >> "$ERGEBNIS"
    echo "" >> "$ERGEBNIS"
}

# fileheader
echo "# Login Lasttest" >> "$ERGEBNIS"
echo "Start: $(date)" >> "$ERGEBNIS"
echo "" >> "$ERGEBNIS"

for n in 1 50 100 150 200 250 300 350 400 500 600 700; do
    test_runde "$n"
    sleep 10
done

echo "" >> "$ERGEBNIS"
echo "# Login Lasttest beendet: $(date)" >> "$ERGEBNIS"

echo "Login-Lasttest beendet."
echo "Ergebnisse: $ERGEBNIS"
