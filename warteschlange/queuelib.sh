#!/bin/bash
source "$(dirname "$0")/config.sh"
working="$queue_ordner"
lock() {
	while ! mkdir "$working/barriere" 2>/dev/null; do
		sleep 0.01
	done
	trap 'rmdir "$working/barriere" 2>/dev/null' EXIT 
}

unlock() {
	rmdir "$working/barriere"
	trap - EXIT
}
