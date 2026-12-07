#!/bin/bash

BASE="/var/www/data/sessions"
MONITORING_DIR="/var/www/data/monitoring"
DB_DEFAULTS="--defaults-file=/var/www/html/private/mariadb-defaults"

read_counter() {
    local file="$1"
    local value=0

    if test -f "$file"; then
        read -r value < "$file"
    fi

    if test "$value" = ""; then
        value=0
    fi

    echo "$value"
}

users_total=$(mariadb "$DB_DEFAULTS" -sNe \
    "SELECT COUNT(*) FROM user;" 2>/dev/null)

ships_total=$(mariadb "$DB_DEFAULTS" -sNe \
    "SELECT COUNT(*) FROM schiffen;" 2>/dev/null)

active_sessions=$(find "$BASE" \
    -maxdepth 1 \
    -type d \
    -name 'mysession-*' \
    | wc -l)

login_total=$(read_counter "$MONITORING_DIR/login-total.txt")
login_today=$(read_counter "$MONITORING_DIR/login-$(date +%F).txt")

if test "$users_total" = ""; then
    users_total=0
fi

if test "$ships_total" = ""; then
    ships_total=0
fi

echo "Content-Type: text/plain"
echo "Cache-Control: no-store"
echo ""

printf "%s\t%s\t%s\t%s\t%s\n" \
    "$users_total" "$active_sessions"  "$ships_total" "$login_total"  "$login_today"
