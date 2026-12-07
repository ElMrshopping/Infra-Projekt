#!/bin/bash

source web-lib.sh
getsession
logaction

if test "$user" != ""; then
   echo "Content-Type: text/plain"
   echo

   echo "loesche: $cookie"
   deletesession
else
	echo "Content-Type: text/plain"
	echo
	echo "Kein Zugangsrecht"
fi
