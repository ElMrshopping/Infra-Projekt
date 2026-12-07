reset

datafile = "./lasttest-login.dat"

set terminal pngcairo size 1600,1000 enhanced font "Sans,12"
set output "./lasttest-login.png"

set datafile separator whitespace

set multiplot layout 2,1 title "Login-Lasttest - Result"


# Grafik 1 : ANtwortzeit


set title "Antwortzeit der Logins"
set xlabel "Gleichzeitige Benutzer"
set ylabel "Antwortzeit (ms)"

set grid
set key outside right top
set xrange [0:750]
set yrange [0:*]

plot \
    datafile using 1:5 with linespoints lw 2 pt 7 title "Durchschnitt", \
    datafile using 1:6 with linespoints lw 2 pt 5 title "Minimum", \
    datafile using 1:7 with linespoints lw 2 pt 13 title "Maximum"


# Grafik 2 : Success and Fehler


set title "Erfolgsquote und Anzahl der Fehler"
set xlabel "Gleichzeitige Benutzer"
set ylabel "Erfolgsquote (%)"

set y2label "Anzahl der Anfragen"
set y2tics

set yrange [0:105]
set y2range [0:*]

set grid
set key outside right top

plot \
    datafile using 1:4 axes x1y1 with linespoints lw 2 pt 7 title "Erfolgreich (%)", \
    datafile using 1:2 axes x1y2 with impulses lw 3 title "Logins OK", \
    datafile using 1:3 axes x1y2 with impulses lw 3 title "Fehler"

unset multiplot

