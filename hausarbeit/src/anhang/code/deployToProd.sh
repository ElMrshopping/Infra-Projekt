#!/bin/bash

set -e

PROJECT="$HOME/infraProjekt-2026"

sudo -u infra-2026-team-e \
    PROJECT="$PROJECT" \
    bash -c '
        set -e
        cd "$PROJECT"

        scp -r cgi warteschlange \
            mydocker:/usr/lib/cgi-bin/infra-Projekt-Team-e/

        scp -r frontend/* \
            mydocker:/var/www/html/docker-infra-2026-team-e-web/

        scp -r DatenbankManager \
            mydocker:infra-2026/

        scp -r Monotoring \
            mydocker:infra-2026/
        scp -r hausarbeit \
                mydocker:/var/www/html/docker-infra-2026-team-e-web/
    '

echo "Deployment erfolgreich."
