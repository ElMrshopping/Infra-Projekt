verzeichnis="$(dirname "$0")"
LOG="$verzeichnis/docker_leistung.csv"

scp "$LOG" mydocker:/home/docker-bobtetsadjou/infra-2026/Monotoring/

