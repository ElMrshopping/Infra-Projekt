#!/bin/bash

MONITORING_DIR="/var/www/data/monitoring"
LOCK_DIR="$MONITORING_DIR/login-counter.lock.dir"
increment_file() {
    local file="$1"
    local count

    if [ ! -f "$file" ]; then
        echo 0 > "$file"
    fi

    read -r count < "$file"

    if [ -z "$count" ]; then
        count=0
    fi

    count=$((count + 1))

    echo "$count" > "$file"
}

mkdir -p "$MONITORING_DIR"

while ! mkdir "$LOCK_DIR" 2>/dev/null; do
    sleep 0.1
done

    increment_file "$MONITORING_DIR/login-total.txt"
    increment_file "$MONITORING_DIR/login-$(date +%F).txt"

    rmdir "$LOCK_DIR"
