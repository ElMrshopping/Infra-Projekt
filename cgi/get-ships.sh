#!/bin/bash
source web-lib.sh
getsession
if test "$user" = ""; then
	echo "Content-Type: text/plain"
	echo
	echo "nicht autorisiert"
	exit 1
fi

parsequerystring last_id

if ! test "$get_last_id" -eq "$get_last_id" 2>/dev/null; then
    get_last_id=0
fi

echo "Content-Type: text/plain"
echo 

mariadb $DB_DEFAULTS -sNe "SELECT p.id, p.mmsi, p.lat,p.lon, p.speed,p.course,p.heading, p.status_text, s.shipname, s.callsign, s.destination, s.shiptype_text  from meldungen p,schiffen s 
WHERE p.mmsi = s.mmsi
AND  p.id > $get_last_id
AND p.ts >= NOW() - INTERVAL 1 HOUR
UNION 
SELECT p.id, p.mmsi, p.lat ,p.lon, p.speed,p.course,p.heading, p.status_text, '','','','' 
FROM meldungen p 
WHERE NOT EXISTS (SELECT 1 FROM schiffen s WHERE s.mmsi = p.mmsi)
AND p.id > $get_last_id
AND p.ts >= NOW() - INTERVAL 1 HOUR
ORDER BY id ASC
LIMIT 3600;"
