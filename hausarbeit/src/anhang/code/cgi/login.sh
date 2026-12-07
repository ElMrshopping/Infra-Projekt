#!/bin/bash

source web-lib.sh
parsequerystring user password

if checkuser "$get_user" "$get_password"; then 
createsession "$get_user"
./increment-login-counter.sh
logaction
"../warteschlange/enqueue.sh"  "$get_user|Willkommen|Sie haben sich erfolgreich angemeldet"
echo "Content-Type: text/plain"
echo "Set-cookie: mysession=$cookie"
echo

echo "Du hast token: $cookie"
else 
	redirect
fi
