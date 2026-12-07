#!/bin/bash
verzeichnis="$(cd "$(dirname "$0")" && pwd)"
pfad="$verzeichnis/docker_leistung.csv"
docker_leistung="$verzeichnis/docker_leistung.dat"
gnuplot="$verzeichnis/gnuplot.sh"
position="$verzeichnis/position.txt"
kontroller="$verzeichnis/kontroller.txt"

if test -f "$kontroller";then
  exit 0
fi
touch "$kontroller"
trap 'rm -f "$kontroller"' EXIT
if ! test -f "$position";then
  echo "0" > "$position"
fi
letzte_position=$(cat "$position")
anfang_zeile=$((letzte_position+1))
tail -n +"$anfang_zeile" "$pfad"| tr " " "|" | while IFS="|" read a b c d e f g h i rest;do
echo "$a $b $i"  | tr -d "%" >> "$docker_leistung"
done

neue_position=$(wc -l < "$pfad")
echo "$neue_position" > "$position"

"$gnuplot"
