reset

datafile = "./lasttest-getships-simple.dat"

set terminal pngcairo size 1600,1000 enhanced font "Sans,12"
set output "./lasttest-getships.png"

set datafile separator whitespace

set multiplot layout 2,1 title "GetShips Lasttest - Result"


# Graph 1: Response time


set title "Antwortzeit von GetShips"
set xlabel "Gleichzeitige Benutzer"
set ylabel "Antwortzeit (ms)"

set grid
set key outside right top
set xrange [0:1050]
set yrange [0:*]

plot \
    datafile using 1:5 with linespoints lw 2 pt 7 title "Durchschnitt", \
    datafile using 1:6 with linespoints lw 2 pt 5 title "Minimum", \
    datafile using 1:7 with linespoints lw 2 pt 13 title "Maximum"


# Graph 2: Success rate and request counts


set title "Erfolgsquote und Anzahl der Anfragen"
set xlabel "Gleichzeitige Benutzer"
set ylabel "Erfolgsquote (%)"
set y2label "Anzahl der Anfragen"

set ytics nomirror
set y2tics

set yrange [0:105]
set y2range [0:*]

set grid
set key outside right top

plot \
    datafile using 1:4 axes x1y1 with linespoints lw 2 pt 7 \
        title "Erfolgreich (%)", \
    datafile using 1:2 axes x1y2 with impulses lw 3 \
        title "GetShips OK", \
    datafile using 1:3 axes x1y2 with impulses lw 3 \
        title "Fehler"

unset multiplot
