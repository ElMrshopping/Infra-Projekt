#!/bin/bash
verzeichnis="$(dirname "$0")"
DATEI="$verzeichnis/docker_leistung.csv"
zeile=$(head -n 1 "$DATEI")
zeitstempel=$(echo "$zeile" | tr " " "|" | cut -d "|" -f1)
zeitstempel_s=$(date -d "$zeitstempel" +%s)
aktuel_zeit=$(date +%s)
diff_zeit=$((aktuel_zeit-zeitstempel_s))
if test "$diff_zeit" -ge "1";then

    rm -f "$DATEI"
    pkill -f "hbv_dockerstats"
    ssh mydocker "rm -f ~/infra-2026/Monotoring/position.txt"
fi

