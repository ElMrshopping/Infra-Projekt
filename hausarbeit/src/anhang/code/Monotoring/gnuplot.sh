#!/bin/bash
verzeichnis="$(cd "$(dirname "$0")" && pwd)"
cd "$verzeichnis" || exit 1
OUTPUT_PATH="/var/www/html/$(whoami)-web/monotoring_rhodes.png"
GP_DATEI="$verzeichnis/rhodes_nachricht.gp"
rhodes_nachricht="$verzeichnis/rhodes_nachricht_bearbeitet.dat"
docker_leistung="$verzeichnis/docker_leistung.dat"

tail -n 500 "$rhodes_nachricht" > "$verzeichnis/rhodes_nachricht_bearbeitet_aktuel.dat"
tail -n 500 "$docker_leistung" > "$verzeichnis/docker_leistung_aktuel.dat"

gnuplot -e "output_path='$OUTPUT_PATH'" "$GP_DATEI"
