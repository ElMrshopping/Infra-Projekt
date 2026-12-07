#!/bin/bash

mariadb -e "CREATE TABLE schiffen (
  ts TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  typ INT,
  mmsi INT UNSIGNED PRIMARY KEY,
  imo INT UNSIGNED,
  callsign VARCHAR(10),
  shipname VARCHAR(50),
  shiptype INT,
  shiptype_text VARCHAR(50),
  to_bow INT,
  to_stern INT,
  to_port INT,
  to_starboard INT,
  epfd INT,
  eta VARCHAR(20),
  epfd_text VARCHAR(50),
  month INT,
  day INT,
  hour INT,
  minute INT,
  draught DECIMAL(4,1),
  destination VARCHAR(50),
  dte BOOLEAN
);"

mariadb -e " CREATE TABLE meldungen (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ts TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  typ INT,
  mmsi INT UNSIGNED,
  status INT,
  status_text VARCHAR(50),
  turn VARCHAR(50),
  speed DECIMAL(4,1),
  accuracy CHAR(6),
  lat DECIMAL(8,6),
  lon DECIMAL(9,6),
  course DECIMAL(5,1),
  heading INT,
  second INT,
  maneuver INT,
  maneuvrer_text VARCHAR(50),
  raim CHAR(6),
  radio INT,
  FOREIGN KEY (mmsi) REFERENCES schiffen(mmsi)
); "

mariadb -e "CREATE TABLE user(
      id INT AUTO_INCREMENT PRIMARY kEY ,
      passwort VARCHAR(18),
      email VARCHAR(255),
      name VARCHAR(255)
  );"
#mariadb -e "CREATE INDEX idx_ts ON meldungen(ts);"
