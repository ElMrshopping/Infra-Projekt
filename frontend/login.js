/**
 * Login / Logout / Session-Handling
 * GET-Aufruf mit email + password (wie login.sh es erwartet)
 */

window.benutzerEingeloggt = false;
let aktuelleEmail = '';

function zeigeNachricht(text, typ) {
    const box = document.getElementById('nachricht');
    if (!box) return;
    box.textContent = text;
    box.className = 'meldung ' + typ;
    box.style.display = 'block';
}

function loginAusfuehren(ereignis) {
    ereignis.preventDefault();

    const email = document.getElementById('emailFeld').value.trim();
    const passwort = document.getElementById('passwortFeld').value;

    if (!email || !passwort) {
        zeigeNachricht('Bitte E-Mail und Passwort eingeben.', 'fehler');
        return;
    }

    let url = '/docker-infra-2026-team-e-web/cgi-bin/infra-Projekt-Team-e/cgi/login.sh?user=' + email + '&password=' + passwort

    let xhr = new XMLHttpRequest();
    xhr.open('GET', url, true);

    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4) {
            let antwort = xhr.responseText.trim();

            if (xhr.status === 200 && antwort.includes('token')) {
                window.benutzerEingeloggt = true;
                aktuelleEmail = email;
                uiNachLogin(email);
                zeigeNachricht('Login erfolgreich.', 'erfolg');

                let panel = document.getElementById('loginPanel');
                let btn = document.getElementById('loginBtn');
                if (panel) panel.classList.remove('offen');
                if (btn) btn.classList.remove('offen');
                aktuellOffen = null;

                if (typeof karteInitialisiert !== 'undefined' && karteInitialisiert) {
                    if (typeof startPolling === 'function') startPolling();
                }
                return;
            }

            zeigeNachricht('Login fehlgeschlagen. Bitte E-Mail und Passwort prüfen.', 'fehler');
        }
    };

    xhr.onerror = function() {
        console.warn('Netzwerkfehler beim Login.');
        zeigeNachricht('Netzwerkfehler. Server nicht erreichbar.', 'fehler');
    };

    xhr.send();
}

function logoutAusfuehren() {
    let xhr = new XMLHttpRequest();
    xhr.open('GET', '/docker-infra-2026-team-e-web/cgi-bin/infra-Projekt-Team-e/cgi/logout.sh', true);

    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4) {
            window.benutzerEingeloggt = false;
            aktuelleEmail = '';
            uiNachLogout();
            zeigeNachricht('Abgemeldet.', 'hinweis');
            if (typeof stopPolling === 'function') stopPolling();
            setTimeout(function() {
                location.reload();
            }, 400);
        }
    };

    xhr.onerror = function() {
        console.warn('Netzwerkfehler beim Logout.');
    };

    xhr.send();
}

function uiNachLogin(email) {
    let btn = document.getElementById('loginBtn');
    if (btn) {
        btn.innerHTML = email + ' (eingeloggt) <span class="pfeil">▾</span>';
    }

    let panel = document.getElementById('loginPanel');
    if (panel) {
        panel.innerHTML = `
            <div class="form-gruppe">
                <p style="font-size:1.05rem;">Angemeldet als <strong>${email}</strong></p>
                <p style="color:#5a6a7a; font-size:0.9rem; margin:0.5rem 0 1rem 0;">
                    Zugriff auf Karte und Schiffstabelle.
                </p>
            </div>
            <div class="form-gruppe">
                <button class="abmelden" id="abmeldenBtn">Abmelden</button>
            </div>
            <div id="nachricht" class="meldung"></div>
        `;
        document.getElementById('abmeldenBtn').addEventListener('click', logoutAusfuehren);
    }
}

function uiNachLogout() {
    let btn = document.getElementById('loginBtn');
    if (btn) {
        btn.innerHTML = 'Anmelden <span class="pfeil">▾</span>';
    }
}

function sessionPruefen() {
    let xhr = new XMLHttpRequest();
    xhr.open('GET', '/docker-infra-2026-team-e-web/cgi-bin/infra-Projekt-Team-e/cgi/get-ships.sh?last_id=0', true);

    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            let antwort = xhr.responseText.trim();
            if (!antwort.includes('nicht autorisiert') && antwort.length > 0) {
                window.benutzerEingeloggt = true;
                let btn = document.getElementById('loginBtn');
                if (btn) {
                    btn.innerHTML = 'Eingeloggt <span class="pfeil">▾</span>';
                }
                let panel = document.getElementById('loginPanel');
                if (panel) {
                    panel.innerHTML = `
                        <div class="form-gruppe">
                            <p style="font-size:1.05rem;">Angemeldet</p>
                            <p style="color:#5a6a7a; font-size:0.9rem; margin:0.5rem 0 1rem 0;">
                                Zugriff auf Karte und Schiffstabelle.
                            </p>
                        </div>
                        <div class="form-gruppe">
                            <button class="abmelden" id="abmeldenBtn">Abmelden</button>
                        </div>
                        <div id="nachricht" class="meldung"></div>
                    `;
                    document.getElementById('abmeldenBtn').addEventListener('click', logoutAusfuehren);
                }
            }
        }
    };

    xhr.onerror = function() {
        console.warn('Netzwerkfehler bei Session-Prüfung.');
    };

    xhr.send();
}

document.addEventListener('DOMContentLoaded', function() {
    let form = document.getElementById('loginFormular');
    if (form) {
        form.addEventListener('submit', loginAusfuehren);
    }
    sessionPruefen();
});
