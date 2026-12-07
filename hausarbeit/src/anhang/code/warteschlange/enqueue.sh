#!/bin/bash
source "$(dirname "$0")/queuelib.sh"
data="$1"
ts="${EPOCHREALTIME/[.,]}-$$"

mkdir -p "$working"
lock

cd "$working" || { unlock; exit 1; }

if ! test -e tail; then
	echo "$ts" - "$data" > "$ts"
	echo "$ts" > head
	echo "$ts" > tail
else
	read -r old_tail_name < tail
	read -r old_ts _ old_content < "$old_tail_name"
	rm -f "$old_tail_name"
	echo "$old_ts $ts $old_content" > "$old_tail_name"
	echo "$ts - $data" > "$ts"
	rm -f tail
	echo "$ts" > tail
fi

unlock
