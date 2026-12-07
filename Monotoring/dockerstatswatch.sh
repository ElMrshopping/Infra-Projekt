#!/bin/bash
verzeichnis="$(dirname "$0")"
LOG="$verzeichnis/docker_leistung.csv"
ANTWORT="$verzeichnis/antwort.log"
if pgrep -f "hbv_dockerstats" > /dev/null; then
    echo "$(date '+%Y-%m-%d  %H:%M:%S') -> Es läuft schon ein Prozess" > "$ANTWORT"
else
/usr/local/bin/hbv_dockerstatswatch >> "$LOG"
fi

