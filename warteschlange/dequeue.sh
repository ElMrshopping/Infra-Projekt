#!/bin/bash
source "$(dirname "$0")/queuelib.sh"
mkdir -p "$working"
lock

cd "$working" || { unlock; exit 1; }

if ! test -e head; then
  unlock
  exit 1
fi

read -r old_head_name < head
read -r ts next content < "$old_head_name"
echo "$content"

if test "$next" = "-"; then
  rm -f "$old_head_name" head tail
else
	rm -f head
  echo "$next" > head
  rm -f "$old_head_name"
fi

unlock
