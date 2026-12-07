#!/bin/bash
BASE="/var/www/data/sessions"
DB_DEFAULTS="--defaults-file=/var/www/html/private/mariadb-defaults"
parsequerystring(){
q="$QUERY_STRING&"
	while test "$q" != ""; do
	kv="${q%%&*}"
	k="${kv%%=*}"
	v="${kv#*=}"
	
	for i in "$@"; do
	  if test "$i" = "$k"; then
	    printf -v "get_$i" "%s" "$v"	  	
          fi
	
	done

	q="${q#*&}"
done
}

createsession() {
	echo "BASE=$BASE" >> /var/www/html/private/debug.log
    cookie="$(pwgen 40 1)"
    mkdir -p "$BASE/mysession-$cookie"
    echo "$1" > "$BASE/mysession-$cookie/user"
    setsessionvalue begin "${EPOCHREALTIME/[.,]}"
}
deletesession() {
    if test "$cookie" != ""; then
        rm -rf "$BASE/mysession-$cookie"
    fi
}

getsession(){
user=""
cookie=""
IFS=';' read -ra teile <<< "$HTTP_COOKIE"
for t in "${teile[@]}"; do
	t="${t# }"
	case "$t" in
		mysession=*) cookie="${t#mysession=}" ;;
	esac
done

if test -e "$BASE/mysession-$cookie/user"; then
	read -r user < "$BASE/mysession-$cookie/user"
fi
}

getsessionvalue(){
	if test -f "$BASE/mysession-$cookie/$1"; then
	read -r "$1" < "$BASE/mysession-$cookie/$1"
	else 
	printf -v "$1" "0"
	fi
}

setsessionvalue(){
	echo "$2" > "$BASE/mysession-$cookie/$1"

}
logaction(){
  	ts="${EPOCHREALTIME/[,.]}"
	action="${0##*/}"
	log="$ts user: $user action: $action ${@}"
	echo "$log" >> $BASE/web.log
}
checkuser(){
    local u="$1"
    local p="$2"
    result=$(mariadb --defaults-file=/var/www/html/private/mariadb-defaults -sNe "SELECT name FROM user WHERE email='$u' AND passwort='$p' LIMIT 1;")
    if test "$result" != ""; then
        user="$result"
        return 0
    fi
    return 1
}


redirect(){
echo "Status: 401 Unauthorized"
echo "Content-Type: text/plain"
echo

echo "Deine Daten sind nicht Korrekt"
}
