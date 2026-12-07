# Infra-Projekt – Echtzeit-Schiffsüberwachung (AIS)

![Linux](https://img.shields.io/badge/Linux-Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![Apache CGI](https://img.shields.io/badge/Apache-CGI-D22128?style=flat-square&logo=apache&logoColor=white)
![MariaDB](https://img.shields.io/badge/MariaDB-SQL-003545?style=flat-square&logo=mariadb&logoColor=white)
![JavaScript](https://img.shields.io/badge/Frontend-Vanilla_JS_%2B_Leaflet-F7DF1E?style=flat-square&logo=javascript&logoColor=black)
![Docker](https://img.shields.io/badge/Docker-Deployment-2496ED?style=flat-square&logo=docker&logoColor=white)
![Gnuplot](https://img.shields.io/badge/Monitoring-Gnuplot-1F4E79?style=flat-square)

Eine ohne Web-Frameworks entwickelte **Single-Page-Webanwendung (SPA)** zur Echtzeit-Verfolgung von Schiffen rund um Bremerhaven auf Basis von **AIS-Signalen** (*Rhodes*). Entstanden im Rahmen des Moduls **Infrastruktur** (Sommersemester 2026, Team E) an der **Hochschule Bremerhaven**.

---

## Überblick & Architektur

Das System folgt einer entkoppelten Drei-Schichten-Architektur (Client – Apache/CGI-Server – MariaDB) ergänzt um eine kontinuierliche Daten-Ingestion, eine dateibasierte FIFO-Warteschlange sowie automatisiertes System-Monitoring und Lasttests:

```text
Rhodes AIS-Stream (TCP :8082)
       │
       ▼  ncat + watcher3.sh / ais.sh / insertion.sh
┌──────────────────┐         ┌─────────────────────────────┐
│     MariaDB      │◄───────►│   Apache CGI Backend (Bash) │
│ schiffen / user  │         │  login · get-ships · stats  │
│    meldungen     │         └──────────┬──────────┬───────┘
└──────────────────┘                    │          │
                                        ▼          ▼
                       ┌──────────────────┐   ┌───────────────────────┐
                       │  Warteschlange   │   │ Frontend SPA (Leaflet)│
                       │  (Bash FIFO +    │   │ Karte · Tabelle ·     │
                       │  mkdir-Locking)  │   │ Monitoring-Dashboard  │
                       └──────────────────┘   └───────────────────────┘
```

---

## Kernfunktionen

- **Echtzeit-AIS-Ingestion (`DatenbankManager/rhodes/`):** Empfang des kontinuierlichen AIS-Datenstroms über `ncat` (Port `8082`), automatische Überwachung und Neustart bei Inaktivität (`watcher3.sh`), Parsing der AIS-Nachrichtentypen `1`, `3`, `5`, `18` und `24` (`ais.sh`, `insertion.sh`) sowie regelmäßige Bereinigung alter Positionsdaten (`loeschjob.sh`, > 7 Tage).
- **Apache-CGI-Backend in Bash (`cgi/`):** Session-Verwaltung im Dateisystem (`pwgen`), Benutzer-Authentifizierung gegen MariaDB (`login.sh`, `logout.sh`), inkrementelle Schiffsabfrage der letzten Stunde (`get-ships.sh`), nebenläufigkeitssicherer Login-Zähler (`increment-login-counter.sh`) sowie Live-Metriken (`complementMonitoring.sh`).
- **Nebenläufigkeitssichere FIFO-Warteschlange (`warteschlange/`):** Im Dateisystem realisierte verkettete Queue (`head`/`tail`-Zeiger) mit atomarem `mkdir`-Locking (`queuelib.sh`), `enqueue.sh`, `dequeue.sh`, Hintergrund-Worker (`worker.sh`) für simulierten E-Mail-Versand (`mailsim.sh`) sowie eigenem Lasttest (`lasttest.sh`, 500 parallele Anfragen).
- **Interaktives Frontend (`frontend/`):** Akkordeon-Oberfläche (`index.html`) mit Login, interaktiver **Leaflet**-Karte (aktive Schiffe der letzten 5 Minuten inkl. 1-Stunden-Routen als Polylinien), Schiffstabelle sowie Live-**Monitoring-Dashboard** (`monitoring.html`).
- **Monitoring & Lasttests (`Monotoring/`):** Cron-gestützte Erfassung von Docker-Ressourcen und AIS-Nachrichtenrate, automatische Diagrammerstellung mit **Gnuplot** (`gnuplot.sh`, `rhodes_nachricht.gp`) sowie reproduzierbare Lasttest- und Auswertungsskripte für `login.sh` und `get-ships.sh` (`Monotoring/loginAndShipTest/`).
- **Ausarbeitung (`hausarbeit/`):** Vollständige LaTeX-Dokumentation (`hauptdatei.pdf` und Quelldateien) zu Anforderungen, Architektur, Technologien, Lasttest-Auswertung und Reflexion.

---

## Projektstruktur

```text
Infra-Projekt/
├── DatenbankManager/
│   ├── Table.sql / Table.sh        # MariaDB-Schema (schiffen, meldungen, user, Index idx_ts)
│   ├── createuser.sh               # CLI-Skript zur Benutzeranlage
│   └── rhodes/                     # AIS-Stream-Empfang (watcher3.sh, ais.sh, insertion.sh, loeschjob.sh)
├── cgi/
│   ├── web-lib.sh                  # Query-Parser, Session-Management, Auth & Logging
│   ├── login.sh / logout.sh        # Authentifizierung & Session-Lifecycle
│   ├── get-ships.sh                # Schiffspositionen (letzte Stunde, inkrementell per last_id)
│   ├── increment-login-counter.sh  # Gelockter Login-Zähler (gesamt & täglich)
│   └── complementMonitoring.sh     # TSV-Endpunkt für Live-Monitoring-Kennzahlen
├── warteschlange/
│   ├── queuelib.sh                 # Atomares mkdir-Locking (barriere)
│   ├── enqueue.sh / dequeue.sh     # Dateibasierte FIFO-Queue
│   ├── worker.sh / mailsim.sh      # Hintergrund-Worker & Mail-Simulation
│   └── lasttest.sh / lasttest_gnuplot.sh
├── frontend/
│   ├── index.html / style.css      # Hauptanwendung (Akkordeon-SPA)
│   ├── akkordeon.js / login.js     # UI-Steuerung & Session-Login
│   ├── karte.js / schiffe.js       # Leaflet-Karte, Routen & Schiffstabelle
│   ├── monitoring.html / .css      # Live-Monitoring-Ansicht (Polling + Gnuplot-Chart)
│   └── tests.js                    # Frontend-Tests
├── Monotoring/
│   ├── dockerstatswatch.sh         # Erfassung der Container-Auslastung
│   ├── docker_leistung_arbeiten.sh # Aufbereitung für Gnuplot
│   ├── rhodes_nachricht.sh         # Zählung eingehender AIS-Nachrichten pro Minute
│   ├── gnuplot.sh / *.gp           # Automatisierte Diagrammerstellung
│   └── loginAndShipTest/           # Lasttest- & Auswertungsskripte (login & get-ships)
├── hausarbeit/                     # LaTeX-Ausarbeitung & fertige PDF (hauptdatei.pdf)
├── deploy.sh                       # Entwicklungs-Deployment per scp
└── deployToProd.sh                 # Produktiv-Deployment auf den Docker-Host
```

---

## CGI-Endpunkte

| Endpunkt | Methode | Beschreibung |
| :--- | :--- | :--- |
| `cgi/login.sh?user=...&password=...` | `GET` | Prüft Zugangsdaten, erstellt Session-Cookie (`mysession`), inkrementiert Login-Zähler und reiht Willkommensnachricht in die Warteschlange ein |
| `cgi/logout.sh` | `GET` | Löscht die aktive Session anhand des Cookies |
| `cgi/get-ships.sh?last_id=<id>` | `GET` | Liefert autorisiert Schiffspositionen & Metadaten der letzten Stunde ab `last_id` (bis zu 3600 Einträge, TSV) |
| `cgi/complementMonitoring.sh` | `GET` | Liefert Live-Kennzahlen (`users_total`, `active_sessions`, `ships_total`, `login_total`, `login_today`) als TSV |

---

## Betrieb, Monitoring & Deployment

### Voraussetzungen (Zielumgebung)
- **Linux** mit **Apache HTTP Server (CGI)**, **Bash**, **MariaDB**, **ncat**, **pwgen**, **Gnuplot** und **cron**
- Konfigurierte MariaDB-Zugangsdaten unter `/var/www/html/private/mariadb-defaults` (für CGI & `createuser.sh`) sowie `~/.my.cnf` (für die Rhodes-Skripte)

### Einrichtung & Start (Kurzübersicht)
1. **Datenbank initialisieren:** Schema aus `DatenbankManager/Table.sql` bzw. `DatenbankManager/Table.sh` anlegen und optional Testnutzer mit `DatenbankManager/createuser.sh` erstellen.
2. **Deployment auf den Server:**
   ```bash
   ./deploy.sh          # Entwicklungs-Deployment per scp
   ./deployToProd.sh    # Produktiv-Deployment (CGI, Queue, Frontend, DB-Skripte, Monitoring, Hausarbeit)
   ```
3. **Hintergrundprozesse & Cronjobs:**
   - `DatenbankManager/rhodes/watcher3.sh` per Cron ausführen (hält die `ncat`-Verbindung zu `rhodes:8082` aktiv).
   - `warteschlange/worker.sh` als Hintergrundprozess starten.
   - Monitoring-Skripte gemäß `Monotoring/README.md` per `crontab` einplanen (`dockerstatswatch.sh`, `send.sh`, `docker_leistung_arbeiten.sh`, `rhodes_nachricht.sh`, `gnuplot.sh` minütlich; `loeschen.sh` täglich).
   - `DatenbankManager/rhodes/loeschjob.sh` regelmäßig einplanen, um Meldungen älter als 7 Tage zu bereinigen.

### Lasttests ausführen
- **Warteschlange:** `warteschlange/lasttest.sh` (500 parallele `enqueue`-Aufrufe)
- **CGI-Endpunkte:** `Monotoring/loginAndShipTest/lasttest-login.sh` & `lasttest-getships.sh`, Auswertung über `auswerten-login.sh` / `auswerten-getships.sh` und zugehörige `.gp`-Skripte.
