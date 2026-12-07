/**
 * UI-Tests – definierte Zustaende prüfen, unabhaengig vom Backend
 */

// Test: Simuliere 3 Schiffe auf der Karte
function testKarteMitDreiSchiffen() {
    const testDaten = [
        { mmsi: '111', lat: 53.54, lon: 8.57, name: 'Tester1', ts: Date.now() },
        { mmsi: '222', lat: 53.55, lon: 8.58, name: 'Tester2', ts: Date.now() },
        { mmsi: '333', lat: 53.56, lon: 8.59, name: 'Tester3', ts: Date.now() }
    ];

    if (typeof verarbeiteNeueDaten === 'function') {
        verarbeiteNeueDaten(testDaten);
    }

    const zustand = typeof getSchiffZustand === 'function' ? getSchiffZustand() : {};
    const anzahl = Object.keys(zustand).length;

    console.log('TEST: Erwarte 3 Schiffe, habe ' + anzahl);
    if (anzahl === 3) {
        console.log('TEST BESTANDEN: 3 Schiffe auf der Karte');
    } else {
        console.log('TEST FEHLGESCHLAGEN: Erwarte 3, habe ' + anzahl);
    }

    return anzahl === 3;
}

// Test: Cleanup – Schiffe >5 Minuten entfernen
function testCleanupNachFuenfMinuten() {
    const jetzt = Date.now();
    const alt = jetzt - (6 * 60 * 1000);

    const testDaten = [
        { mmsi: '111', lat: 53.54, lon: 8.57, name: 'Alt', ts: alt },
        { mmsi: '222', lat: 53.55, lon: 8.58, name: 'Neu', ts: jetzt }
    ];

    if (typeof verarbeiteNeueDaten === 'function') {
        verarbeiteNeueDaten(testDaten);
    }

    if (typeof cleanupAlteSchiffe === 'function') {
        cleanupAlteSchiffe();
    }

    const zustand = typeof getSchiffZustand === 'function' ? getSchiffZustand() : {};
    const anzahl = Object.keys(zustand).length;

    console.log('TEST: Erwarte 1 Schiff (das alte wurde entfernt), habe ' + anzahl);
    if (anzahl === 1 && zustand['222']) {
        console.log('TEST BESTANDEN: Altes Schiff entfernt');
    } else {
        console.log('TEST FEHLGESCHLAGEN: Erwarte 1, habe ' + anzahl);
    }

    return anzahl === 1;
}

// Alle Tests ausfuehren
function alleTestsAusfuehren() {
    console.log('=== STARTE UI-TESTS ===');
    const test1 = testKarteMitDreiSchiffen();
    const test2 = testCleanupNachFuenfMinuten();
    console.log('=== TESTS ABGESCHLOSSEN ===');
    console.log('Test 1 (Marker): ' + (test1 ? 'BESTANDEN' : 'FEHLGESCHLAGEN'));
    console.log('Test 2 (Cleanup): ' + (test2 ? 'BESTANDEN' : 'FEHLGESCHLAGEN'));
}

// Tests im Browser ausfuehrbar machen
window.tests = {
    alleTestsAusfuehren: alleTestsAusfuehren,
    testKarteMitDreiSchiffen: testKarteMitDreiSchiffen,
    testCleanupNachFuenfMinuten: testCleanupNachFuenfMinuten
};
