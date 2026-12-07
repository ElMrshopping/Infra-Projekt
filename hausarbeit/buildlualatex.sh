#!/bin/bash

#lualatex poster.tex
latexmk -pdf -pdflatex="lualatex -shell-escape %O %S" -interaction=nonstopmode -f -outdir=log hauptdatei.tex
mv log/hauptdatei.pdf ./
cp hauptdatei.pdf /var/www/html/$USER/
