/**
 * Akkordeon-Steuerung
 * Oeffnet/schliesst Panels (Bereiche) – immer nur ein Bereich offen
 */

let aktuellOffen = null;

function akkordeonKlick(ereignis) {
    let btn = ereignis.target;
    let block = btn.closest('.block');
    let panel = block.querySelector('.panel');
    let istOffen = panel.classList.contains('offen');

    let istLogin = btn.id === 'loginBtn';
    let eingeloggt = window.benutzerEingeloggt || false;

    if (!eingeloggt && !istLogin) {
        zeigeNachricht('Bitte zuerst einloggen.', 'hinweis');
        return;
    }

    let panels = document.querySelectorAll('.panel');
    for (let i = 0; i < panels.length; i++) {
        panels[i].classList.remove('offen');
    }

    let buttons = document.querySelectorAll('.opener');
    for (let i = 0; i < buttons.length; i++) {
        buttons[i].classList.remove('offen');
    }

    if (!istOffen) {
        panel.classList.add('offen');
        btn.classList.add('offen');
        aktuellOffen = panel;

        if (btn.id === 'karteBtn' && typeof karte !== 'undefined') {
            setTimeout(function() {
                karte.invalidateSize();
            }, 350);
        }
    } else {
        aktuellOffen = null;
    }
}

document.addEventListener('DOMContentLoaded', function() {
    let buttons = document.querySelectorAll('.opener');
    for (let i = 0; i < buttons.length; i++) {
        buttons[i].addEventListener('click', akkordeonKlick);
    }
});
