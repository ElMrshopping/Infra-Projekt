#!/bin/bash
source "$(dirname "$0")/config.sh"
start=$(date +%s)

for i in {1..500}; do
  ./enqueue.sh "test${i}@example.com|Betreff${i}|Inhalt${i}" &
done
wait

while true; do
  anzahl=$(ls "$queue_ordner" 2>/dev/null | wc -l)
  if test "$anzahl" -eq 0; then
    break
  fi
  sleep 0.2
done

ende=$(date +%s)
echo "Dauer bis Warteschlange leer: $((ende - start)) Sekunden"
