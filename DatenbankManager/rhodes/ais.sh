#!/bin/bash
verzeichnis="$(dirname "$0")"
rhodes="$verzeichnis/rhodes.log"
source "$verzeichnis/insertion.sh"
while IFS="|" read zeitstempel type mmsi rest;do
  echo "$zeitstempel |  $type | $mmsi " >> "$rhodes"

  if test "$type" = "1" || test "$type" = "3" ;then
    insertion_typ1_3 "$zeitstempel" "$type" "$mmsi" "$rest"
  fi 

  if test "$type" = "5";then
    insertion_typ_5 "$zeitstempel" "$type" "$mmsi" "$rest"
  fi

  if test "$type" = "18";then
    insertion_typ_18 "$zeitstempel" "$type" "$mmsi" "$rest"
  fi
  
  if test "$type" = "24";then
    insertion_typ_24 "$zeitstempel" "$type" "$mmsi" "$rest"
  fi
done
