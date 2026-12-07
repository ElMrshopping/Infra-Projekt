#!/bin/bash

LOG="$HOME/lasttest-getships-ergebnis.log"
DAT="$HOME/lasttest-getships.dat"
TMP="/tmp/getships-lasttest-$$"

mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

echo "# users ok error success_percent avg_ms min_ms max_ms" > "$DAT"

USERS_LIST="1 50 100 150 200 250 300 350 400 500 600 700 800 900 1000"

sum_file() {
    local file="$1"
    local sum=0
    local number

    while read -r number; do
        test -z "$number" && continue
        sum=$((sum + number))
    done < "$file"

    echo "$sum"
}

extract_round() {
    local users="$1"
    local log="$2"
    local output="$3"

    sed -n "/^# BEGIN ROUND $users$/,/^# END ROUND $users$/p" "$log" \
        | grep -E 'GETSHIPS (OK|FEHLER)' > "$output"
}

for users in $USERS_LIST; do
    round="$TMP/round-$users.log"
    durations="$TMP/durations-$users.txt"

    extract_round "$users" "$LOG" "$round"

    total=$(wc -l < "$round")

    if [ "$total" -eq 0 ]; then
        echo "Warning: no requests found for $users users."
        continue
    fi

    ok=$(grep -c 'GETSHIPS OK' "$round" || true)
    error=$(grep -c 'GETSHIPS FEHLER' "$round" || true)

    tr -s ' ' < "$round" \
        | cut -d ' ' -f5  | sed 's/ms$//' > "$durations"

    min=$(sort -n "$durations" | head -n 1)
    max=$(sort -n "$durations" | tail -n 1)

    sum=$(sum_file "$durations")

    average=$(echo "scale=2; $sum / $total" | bc -l)
    success=$(echo "scale=2; $ok * 100 / $total" | bc -l)

    printf "%d %d %d %.2f %.2f %.2f %.2f\n" \
        "$users" "$ok" "$error" "$success" \
        "$average" "$min" "$max" >> "$DAT"
done

column -t "$DAT"
