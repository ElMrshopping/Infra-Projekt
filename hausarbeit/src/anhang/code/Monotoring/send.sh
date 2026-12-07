verzeichnis="$(dirname "$0")"
LOG="$verzeichnis/docker_leistung.csv"

scp "$LOG" mydocker:/home/docker-infra-2026-team-e/infra-2026/Monotoring/

