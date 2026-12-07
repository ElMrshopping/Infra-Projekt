#!/bin/bash
verzeichnis="$(dirname "$0")"
pfad="$verzeichnis/rhodes.log"
ncat_pid="$verzeichnis/ncat.pid"
restar="$verzeichnis/restart.log"
AIS="$verzeichnis/ais.sh"

rhodes_start(){
if test -f "$ncat_pid";then
    old_pid=$(cat "$ncat_pid")

       if kill -0 "$old_pid" 2>/dev/null;then
          kill "$old_pid" 2>/dev/null || true
          sleep 1
 
          kill -9 "$old_pid" 2>/dev/null || true
        fi
        rm -f "$ncat_pid"
fi
      #Rhodes Neustart
    echo "$(date '+%Y-%m-%d  %H:%M:%S') -> Rhodes wird neu gestartet" > "$restar"
    nohup ncat --recv-only --exec "$AIS" rhodes 8082 >/dev/null 2>&1 &
      echo "$!" > "$ncat_pid"
}
if ! test -f "$pfad";then
  rhodes_start
  exit 0
fi
#letzte Zeitstempel extrahieren
letzte_zeitstempel=$(tail -n 1 "$pfad" | cut -d "|" -f1)
if test -z "$letzte_zeitstempel";then
  exit 0
fi
  #Wandeln wir die letzte zeitstempel in sekunde um
  zeitstempel=$(date -d "$letzte_zeitstempel" +%s)
  aktuel_zeit=$(date +%s)
  diff_zeit=$((aktuel_zeit-zeitstempel))
  if test "$diff_zeit" -gt 60;then
    rhodes_start
 fi
