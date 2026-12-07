#!/bin/bash

mariadb -e "DELETE FROM meldungen WHERE ts < (NOW() - INTERVAL 7 DAY);"
