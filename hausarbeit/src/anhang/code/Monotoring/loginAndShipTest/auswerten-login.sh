#!/bin/bash

LOG="$HOME/lasttest-login-ergebnis.log"
DAT="$HOME/lasttest-login.dat"
TMP="/tmp/login-lasttest-$$"

mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

echo "# users ok error success_percent avg_ms min_ms max_ms" > "$DAT"

USERS_LIST="1 50 100 150 200 250 300 350 400 500 600 700"

sum_file() {
    local file="$1"
    local sum=0
    local num

    while read -r num; do
        test -z "$num" && continue
        sum=$((sum + num))
    done < "$file"

    echo "$sum"
}

extract_runde() {
    local users="$1"
    local log="$2"
    local out="$3"

    sed -n "/^# BEGIN ROUND $users$/,/^# END ROUND $users$/p" "$log" \
        | grep -E 'LOGIN (OK|FEHLER)' > "$out"
}

for users in $USERS_LIST; do
    ronde="$TMP/ronde-$users.log"
    durees="$TMP/durees-$users.txt"

    extract_runde "$users" "$LOG" "$ronde"

    total=$(wc -l < "$ronde")

    if [ "$total" -eq 0 ]; then
        echo "Avertissement : aucune requête trouvée pour $users utilisateurs."
        continue
    fi

    ok=$(grep -c 'LOGIN OK' "$ronde" || true)
    error=$(grep -c 'LOGIN FEHLER' "$ronde" || true)

    tr -s ' ' < "$ronde"  | cut -d ' ' -f5 | sed 's/ms$//'  > "$durees"

    min=$(sort -n "$durees" | head -n 1)
    max=$(sort -n "$durees" | tail -n 1)

    summe=$(sum_file "$durees")

    moyenne=$(echo "scale=2; $summe / $total" | bc -l)
    success=$(echo "scale=2; $ok * 100 / $total" | bc -l)

    printf "%d %d %d %.2f %.2f %.2f %.2f\n" \
        "$users" "$ok" "$error" "$success" \
        "$moyenne" "$min" "$max" >> "$DAT"
done

column -t "$DAT"
