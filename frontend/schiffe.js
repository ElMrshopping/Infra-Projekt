/**
 * Schiffstabelle
 */

let tabellenInterval = null;

function schiffeTabelleAktualisieren() {
    let container = document.getElementById('schiffeContainer');
    if (!container) return;

    if (!window.benutzerEingeloggt) {
        container.innerHTML = '<p>Bitte einloggen, um Schiffe zu sehen.</p>';
        return;
    }

    if (typeof getSchiffZustand !== 'function') {
        container.innerHTML = '<p>Karte nicht initialisiert.</p>';
        return;
    }

    let zustand = getSchiffZustand();
    let mmsis = Object.keys(zustand);

    if (mmsis.length === 0) {
        container.innerHTML = '<p>Keine Schiffe in den letzten 5 Minuten.</p>';
        return;
    }

    let html = '<div class="schiffe-tabelle-wrap"><table class="schiffe-tabelle">';
    html += '<thead><tr>';
	html += '<th>MMSI</th>';
	html += '<th>Name</th>';
	html += '<th>Position</th>';
	html += '<th>Speed</th>';
	html += '<th>Course</th>';
	html += '<th>Heading</th>';
	html += '<th>Status</th>';
	html += '<th>Letztes Update</th>';
    html += '</tr></thead><tbody>';

    for (let i = 0; i < mmsis.length; i++) {
        let mmsi = mmsis[i];
        let s = zustand[mmsi];
        let letzterPunkt = s.punkte[s.punkte.length - 1];
        if (letzterPunkt) {
            let lat = letzterPunkt.lat.toFixed(4);
            let lon = letzterPunkt.lon.toFixed(4);
            let ts = new Date(s.letzteAktualisierung).toLocaleTimeString();
    		html += '<tr>';
		html += '<td>' + mmsi + '</td>';
		html += '<td>' + s.name + '</td>';
		html += '<td>' + lat + ', ' + lon + '</td>';
		html += '<td>' + s.speed + '</td>';
		html += '<td>' + s.course + '</td>';
		html += '<td>' + s.heading + '</td>';
		html += '<td>' + s.status + '</td>';
		html += '<td>' + ts + '</td>';
		html += '</tr>';
        }
    }

    html += '</tbody></table></div>';
    container.innerHTML = html;
}

document.addEventListener('DOMContentLoaded', function() {
    let btn = document.getElementById('schiffeBtn');
    if (btn) {
        btn.addEventListener('click', function() {
            if (window.benutzerEingeloggt) {
                schiffeTabelleAktualisieren();
                if (tabellenInterval) clearInterval(tabellenInterval);
                tabellenInterval = setInterval(schiffeTabelleAktualisieren, 2000);
            }
        });
    }

    let panel = document.getElementById('schiffePanel');
    if (panel) {
        let observer = new MutationObserver(function() {
            if (!panel.classList.contains('offen')) {
                if (tabellenInterval) {
                    clearInterval(tabellenInterval);
                    tabellenInterval = null;
                }
            }
        });
        observer.observe(panel, { attributes: true, attributeFilter: ['class'] });
    }
});
