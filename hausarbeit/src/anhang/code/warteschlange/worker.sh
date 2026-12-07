#!/bin/bash
verzeichnis="$(dirname "$0")"
source "$verzeichnis/queuelib.sh" 

mkdir -p "$working"
if test -d "$working/barriere"; then
  rmdir "$working/barriere"
fi

while true; do
  if content=$("$verzeichnis/dequeue.sh"); then
    email="${content%%|*}"
    rest="${content#*|}"
    betreff="${rest%%|*}"
    inhalt="${rest#*|}"
     "$verzeichnis/mailsim.sh" "$email" "$betreff" "$inhalt"
  else
    sleep 0.5
  fi
done
