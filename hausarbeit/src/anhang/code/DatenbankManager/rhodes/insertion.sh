#!/bin/bash
 # Meine Ergänzung: "destination" und "dte" ergänzt: ohne diese zwei
    # Felder landet der Rest (1.8|PATROL|0) komplett in $draught und zerstört die SQL-Syntax
#Hilfsfunktion: AIS liefert 'true'/'false' als Text, aber die Spalte
# "raim" ist numerisch (INT/TINYINT). Ohne diese Umwandlung schlaegt
# JEDER Insert in "meldungen" fehl
bool_to_int() {
    case "$1" in
        true|True|TRUE) echo 1 ;;
        false|False|FALSE) echo 0 ;;
        *) echo "NULL" ;;
    esac
}

insertion_typ1_3(){
  local zeitstempel="$1"
  local typ="$2"
  local mmsi="$3"
  local rest="$4"
    IFS="|" read status status_text turn speed accuracy lon lat course heading second maneuver maneuvrer_text raim radio <<< "$rest"

    local raim_int
    raim_int=$(bool_to_int "$raim")

    mariadb -e "INSERT INTO meldungen(ts, typ, mmsi, status, status_text, turn, speed, accuracy, lat, lon, course, heading, second, maneuver, maneuvrer_text, raim, radio)
VALUES('$zeitstempel', $typ, $mmsi, $status, '$status_text', '$turn', $speed, '$accuracy', $lat, $lon, $course, $heading, $second, $maneuver, '$maneuvrer_text', $raim_int,
$radio);" 2>> "$(dirname "$0")/sql-errors.log"
}

insertion_typ_18(){
    local zeitstempel="$1"
    local typ="$2"
    local mmsi="$3"
    local rest="$4"
    IFS="|" read speed accuracy lon lat course heading second raim radio <<< "$rest"

    local raim_int
    raim_int=$(bool_to_int "$raim")

    mariadb -e "INSERT INTO meldungen(ts, typ, mmsi, speed, accuracy, lat, lon, course, heading, second, raim, radio)
    VALUES('$zeitstempel', $typ, $mmsi, $speed, '$accuracy', $lat, $lon, $course, $heading, $second, $raim_int, $radio);" 2>> "$(dirname "$0")/sql-errors.log"
}

insertion_typ_5(){
    local zeitstempel="$1"
    local typ="$2"
    local mmsi="$3"
    local rest="$4"

   
    IFS="|" read imo callsign shipname shiptype shiptype_text to_bow to_stern to_port to_starboard epfd eta epfd_text month day hour minute draught destination dte <<< "$rest"

    mariadb -e "INSERT INTO schiffen(ts, typ, mmsi, imo, callsign, shipname, shiptype, shiptype_text, to_bow, to_stern, to_port, to_starboard, epfd, eta, epfd_text, month, day, hour, minute, draught, destination, dte)
 VALUES('$zeitstempel', $typ, $mmsi, $imo, '$callsign', '$shipname', $shiptype, '$shiptype_text', $to_bow, $to_stern, $to_port, $to_starboard,$epfd, '$eta', '$epfd_text',$month, $day, $hour, $minute, $draught, '$destination', $dte)
    ON DUPLICATE KEY UPDATE
        ts = '$zeitstempel',
        imo = $imo,
        callsign = '$callsign',
        shipname = '$shipname',
        shiptype = $shiptype,
        shiptype_text = '$shiptype_text',
        to_bow = $to_bow,
        to_stern = $to_stern,
        to_port = $to_port,
        to_starboard = $to_starboard,
        epfd = $epfd,
        eta = '$eta',
        epfd_text = '$epfd_text',
        month = $month,
        day = $day,
        hour = $hour,
        minute = $minute,
        draught = $draught,
        destination = '$destination',
        dte = $dte;" 2>> "$(dirname "$0")/sql-errors.log"

}

insertion_typ_24(){
    local zeitstempel="$1"
    local typ="$2"
    local mmsi="$3"
    local rest="$4"

    IFS="|" read partno partno2 data_rest <<< "$rest"

    if test "$partno" = "A"; then
        IFS="|" read shipname <<< "$data_rest"

        mariadb -e "INSERT INTO schiffen(ts, typ, mmsi, shipname) VALUES('$zeitstempel', $typ, $mmsi, '$shipname')
        ON DUPLICATE KEY UPDATE ts = '$zeitstempel', shipname = '$shipname';" 2>> "$(dirname "$0")/sql-errors.log"

    elif test "$partno" = "B"; then
        IFS="|" read shiptype shiptype_text callsign mothership_mmsi vendorid model serial to_bow to_stern to_port to_starboard <<< "$data_rest"

        mariadb -e "INSERT INTO schiffen(ts, typ, mmsi, shiptype, shiptype_text, callsign, to_bow, to_stern, to_port, to_starboard)
        VALUES('$zeitstempel', $typ, $mmsi, $shiptype, '$shiptype_text', '$callsign', $to_bow, $to_stern, $to_port, $to_starboard)
        ON DUPLICATE KEY UPDATE
            ts = '$zeitstempel',
            shiptype = $shiptype,
            shiptype_text = '$shiptype_text',
            callsign = '$callsign',
            to_bow = $to_bow,
            to_stern = $to_stern,
            to_port = $to_port,
            to_starboard = $to_starboard;" 2>> "$(dirname "$0")/sql-errors.log"
    fi
}
