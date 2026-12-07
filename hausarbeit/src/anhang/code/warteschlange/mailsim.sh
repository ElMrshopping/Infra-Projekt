#!/bin/bash
email="$1"
betreff="$2"
inhalt="$3"

sleep 0.3

ts="${EPOCHREALTIME/[.,]}"
echo "$ts E-Mail simuliert an $email | Betreff: $betreff | Inhalt: $inhalt" >> "$HOME/mail.log"
