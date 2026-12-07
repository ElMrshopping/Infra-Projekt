LOG="$HOME/infra-2026/DatenbankManager/rhodes/rhodes.log"
zeitstempel_log="$HOME/infra-2026/Monotoring/zeitstempel.log"
result="$HOME/infra-2026/Monotoring/rhodes_nachricht_bearbeitet.dat"
zwischenDatei="$HOME/infra-2026/Monotoring/zwischenDatei.log"
 echo "$(cat "$LOG" | tail -n 200 ) " >> "$zwischenDatei"
sum=0
aktuel_zeit=$(date +%s)
while IFS='|' read zeitstempel typ mmsi;do
    zeitstempel_sekunde=$(date -d "$zeitstempel" +%s)
    diff_zeit=$((aktuel_zeit - zeitstempel_sekunde))
    if test "$diff_zeit" -lt "60" && test "$diff_zeit" -ge "0";then
      sum=$((sum+1))
    fi
done < "$zwischenDatei"
echo "$(date +'%Y-%m-%d %H:%M:%S')   $sum" >> "$result"
rm -f "$zwischenDatei"
