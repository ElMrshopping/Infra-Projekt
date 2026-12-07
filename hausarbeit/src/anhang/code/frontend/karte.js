/**
 * Leaflet-Karte
 */

let karte = null;
let markerEbene = null;
let pfadEbene = null;
let karteInitialisiert = false;
let letzteId = 0;
let pollInterval = null;

let schiffZustand = {};

const FUENF_MINUTEN = 5 * 60 * 1000;
const EINE_STUNDE = 60 * 60 * 1000;

function karteInitialisieren() {
    if (karteInitialisiert) {
        setTimeout(function() {
            karte.invalidateSize();
        }, 300);
        return;
    }

    karte = L.map('karte-container').setView([53.5357, 8.5745], 13);

    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; <a href="http://www.openstreetmap.org/copyright">OpenStreetMap</a>'
    }).addTo(karte);

    markerEbene = L.layerGroup().addTo(karte);
    pfadEbene = L.layerGroup().addTo(karte);

    karteInitialisiert = true;
    schiffeLaden();
    startPolling();
}

function startPolling() {
    if (pollInterval) clearInterval(pollInterval);
    pollInterval = setInterval(schiffeLaden, 1000);
}

function stopPolling() {
    if (pollInterval) {
        clearInterval(pollInterval);
        pollInterval = null;
    }
}

function schiffeLaden() {
    if (!karteInitialisiert) return;
    if (!window.benutzerEingeloggt) {
        stopPolling();
        return;
    }

    let xhr = new XMLHttpRequest();
    xhr.open('GET', '/docker-infra-2026-team-e-web/cgi-bin/infra-Projekt-Team-e/cgi/get-ships.sh?last_id=' + letzteId, true);

    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            let antwort = xhr.responseText.trim();

            if (antwort === 'nicht autorisiert') {
                window.benutzerEingeloggt = false;
                stopPolling();
                return;
            }

            if (antwort === '') {
                cleanupAlteSchiffe();
                return;
            }

            let zeilen = antwort.split('\n');
            let maxId = letzteId;
            let neueDaten = [];

           for (let i = 0; i < zeilen.length; i++) {
    let spalten = zeilen[i].split('\t');

    if (spalten.length >= 9) {
        let id = parseInt(spalten[0]);
        let mmsi = spalten[1];
        let lat = parseFloat(spalten[2]);
        let lon = parseFloat(spalten[3]);
        let speed = spalten[4];
        let course = spalten[5];
        let heading = spalten[6];
        let status = spalten[7];
        let name = spalten[8];
        let callsign = spalten[9];
        let destination = spalten[10];
        let shiptype = spalten[11];

        if (name === "" || name === "NULL" || name === "undefined") {
            name ="Nicht verfügbar" ;
        }

        let jetzt = Date.now();

        if (id > maxId) {
            maxId = id;
        }

        neueDaten.push({
            id: id,
            mmsi: mmsi,
            lat: lat,
            lon: lon,
            speed: speed,
            course: course,
            heading: heading,
            status: status,
            name: name,
            callsign: callsign,
            destination: destination,
            shiptype: shiptype,
            ts: jetzt
        });
    }
} 

            letzteId = maxId;
            verarbeiteNeueDaten(neueDaten);
            cleanupAlteSchiffe();

            if (typeof schiffeTabelleAktualisieren === 'function') {
                schiffeTabelleAktualisieren();
            }
        }
    };

    xhr.onerror = function() {
        console.warn('Netzwerkfehler beim Laden der Schiffsdaten.');
    };

    xhr.send();
}

function verarbeiteNeueDaten(neueDaten) {
    let jetzt = Date.now();

    for (let i = 0; i < neueDaten.length; i++) {
        let d = neueDaten[i];
        let mmsi = d.mmsi;

        if (!schiffZustand[mmsi]) {
            let marker = L.marker([d.lat, d.lon], { title: mmsi })
                .bindPopup('Schiff: ' + d.name + ' (MMSI: ' + mmsi + ')')
                .addTo(markerEbene);

            let polyline = L.polyline([], {
                color: '#e67e22',
                weight: 3,
                opacity: 0.7,
                dashArray: '6, 8'
            }).addTo(pfadEbene);

            schiffZustand[mmsi] = {
                marker: marker,
                polyline: polyline,
                punkte: [{ lat: d.lat, lon: d.lon, ts: jetzt }],
                letzteAktualisierung: jetzt,
                name: d.name,
		speed: d.speed,
    		course: d.course,
    		heading: d.heading,
    		status: d.status
            };

        } else {
            let zustand = schiffZustand[mmsi];
            zustand.marker.setLatLng([d.lat, d.lon]);
            zustand.punkte.push({ lat: d.lat, lon: d.lon, ts: jetzt });
            zustand.letzteAktualisierung = jetzt;
            zustand.name = d.name;
	    zustand.speed = d.speed;
	    zustand.course = d.course;
	    zustand.heading = d.heading;
            zustand.status = d.status;
            let latLngs = [];
            for (let j = 0; j < zustand.punkte.length; j++) {
                latLngs.push([zustand.punkte[j].lat, zustand.punkte[j].lon]);
            }
            zustand.polyline.setLatLngs(latLngs);
        }
    }
}

function cleanupAlteSchiffe() {
    let jetzt = Date.now();
    let zuLoeschen = [];

    for (let mmsi in schiffZustand) {
        let zustand = schiffZustand[mmsi];
        let alterLetzteAktualisierung = jetzt - zustand.letzteAktualisierung;

        if (alterLetzteAktualisierung > FUENF_MINUTEN) {
            zuLoeschen.push(mmsi);
            continue;
        }

        let altePunkte = [];
        for (let j = 0; j < zustand.punkte.length; j++) {
            if ((jetzt - zustand.punkte[j].ts) <= EINE_STUNDE) {
                altePunkte.push(zustand.punkte[j]);
            }
        }

        if (altePunkte.length !== zustand.punkte.length) {
            zustand.punkte = altePunkte;
            let latLngs = [];
            for (let j = 0; j < altePunkte.length; j++) {
                latLngs.push([altePunkte[j].lat, altePunkte[j].lon]);
            }
            if (latLngs.length >= 2) {
                zustand.polyline.setLatLngs(latLngs);
            } else {
                zustand.polyline.setLatLngs([]);
            }
        }
    }

    for (let i = 0; i < zuLoeschen.length; i++) {
        let mmsi = zuLoeschen[i];
        let zustand = schiffZustand[mmsi];
        if (zustand.marker) {
            markerEbene.removeLayer(zustand.marker);
        }
        if (zustand.polyline) {
            pfadEbene.removeLayer(zustand.polyline);
        }
        delete schiffZustand[mmsi];
    }
}

function getSchiffZustand() {
    return schiffZustand;
}

document.addEventListener('DOMContentLoaded', function() {
    let btn = document.getElementById('karteBtn');
    if (btn) {
        btn.addEventListener('click', function() {
            if (window.benutzerEingeloggt) {
                karteInitialisieren();
            }
        });
    }
});
