set terminal png size 1000,600
set output output_path
set title "Monitoring : Rhodes Nachrichten/s und Systembelastung"
set xdata time
set timefmt "%Y-%m-%d %H:%M:%S"
set format x "%H:%M"
set xlabel "Uhrzeit"
set ylabel "Nachricht / Sekunde"
set y2label "CPU %"
set y2tics
set ytics nomirror
set grid
plot "rhodes_nachricht_bearbeitet_aktuel.dat" using 1:($3/60) with lines title "Rhodes Nachrichten/s" axes x1y1, \
     "docker_leistung_aktuel.dat" using 1:3 with lines title "CPU %" axes x1y2 
