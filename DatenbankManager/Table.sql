/*Hier habe ich UNSIGNED verwendet, denn es gibt ein größeres Intervall
 von Zahlen als ein normaler INT*/

CREATE TABLE schiffen (
  mmsi INT UNSIGNED PRIMARY KEY,
  name VARCHAR(255)
);


CREATE TABLE meldungen (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ts TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  typ INT,
  lat DECIMAL(8,6),
  lon DECIMAL(9,6),
  mmsi INT UNSIGNED,
  FOREIGN KEY (mmsi) REFERENCES schiffen(mmsi)
);

CREATE TABLE user(
    id INT AUTO_INCREMENT PRIMARY kEY ,
    passwort VARCHAR(18),
    email VARCHAR(255),
    name VARCHAR(255)
);

CREATE INDEX idx_ts ON meldungen(ts);
