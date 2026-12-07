#!/bin/bash
cd "$(dirname "$0")"
source config.sh

vorher=$(wc -l < ~/mail.log 2>/dev/null || echo 0)

./lasttest.sh

tail -n +"$((vorher + 1))" ~/mail.log > lasttest_rohdaten.txt

> lasttest_plotdaten.txt
start=""
zeile=0
while read -r ts rest; do
  zeile=$((zeile + 1))
  if test -z "$start"; then
    start="$ts"
  fi
  diff_mikro=$((ts - start))
  sekunden=$((diff_mikro / 1000000))
  rest_mikro=$((diff_mikro % 1000000))
  printf "%d.%06d %d\n" "$sekunden" "$rest_mikro" "$zeile" >> lasttest_plotdaten.txt
done < lasttest_rohdaten.txt

gnuplot -e "
set terminal png size 800,500;
set output 'lasttest_diagramm.png';
set title 'Verarbeitungsrate der Warteschlange (Lasttest)';
set xlabel 'Zeit seit erster Verarbeitung (Sekunden)';
set ylabel 'Anzahl verarbeiteter E-Mails (kumulativ)';
set grid;
plot 'lasttest_plotdaten.txt' using 1:2 with steps lw 2 title 'Verarbeitet'
"

echo "Diagramm erstellt: lasttest_diagramm.png"
