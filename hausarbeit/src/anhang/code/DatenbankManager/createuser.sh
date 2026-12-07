#!/bin/bash

DB_DEFAULTS="--defaults-file=/var/www/html/private/mariadb-defaults"

echo "Neues Userkonto erstellen"
read -r -p "Name: " name
read -r -p "E-Mail: " email

read -r -s -p "Passwort: " passwort
echo
read -r -s -p "Passwort bestätigen: " passwort2
echo

# Passwortcheck
if test "$passwort" != "$passwort2"; then
    echo "Fehler: Passwörter stimmen nicht überein."
    exit 1
fi

if test -z "$email" || test -z "$passwort"; then
    echo "Fehler: E-Mail und Passwort dürfen nicht leer sein."
    exit 1
fi

# Prüfen ob User bereits existiert
exists=$(mariadb $DB_DEFAULTS -sNe "SELECT COUNT(*) FROM user WHERE email='$email';")
if test "$exists" -gt 0; then
    echo "Fehler: E-Mail bereits registriert."
    exit 1
fi


if mariadb "$DB_DEFAULTS" -e "INSERT INTO user (name,email, passwort) VALUES ('$name', '$email', '$passwort');" 
then
    echo "Konto erfolgreich erstellt für: $email"
else
    echo "Fehler beim Erstellen des Kontos."
    exit 1
fi
