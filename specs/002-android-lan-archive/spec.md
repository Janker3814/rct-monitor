# Android-Einrichtung und lokales Messarchiv

## Einrichtung

- **AC-001** Die Suche startet auf Antippen in einem privaten lokalen IPv4-/24-Netz. Sie lässt sich abbrechen. Das Öffnen der manuellen Adresseingabe beendet eine laufende Suche. Erst danach wird die eingegebene Adresse abgefragt.
- **AC-002** Bei der Einrichtung bestätigt die Nutzerin einen gefundenen Wechselrichter. Vor dem Speichern liest die App die Seriennummer erneut.
- **AC-003** Bei einem Adresswechsel verwendet „Wechselrichter wiederfinden“ die bereits gespeicherte Seriennummer. Antwortet ein zweites Gerät, bleibt dessen Adresse ungespeichert.
- **AC-009** Bei einem fehlgeschlagenen Wechsel auf ein gespeichertes Gerät steht der Fehler neben diesem Profil. Die vorherige Auswahl bleibt gespeichert. Die Wiederherstellung von Geräteprofilen wartet einen laufenden Abruf ab.

## Messarchiv

- **AC-004** Die App übernimmt je Gerät und UTC-Fünf-Minuten-Intervall den neuesten erfolgreich gelesenen Schnappschuss. Der vorhandene Wert bleibt erhalten, wenn eine ältere Messung verspätet eintrifft.
- **AC-005** Der Verlauf ist offline verfügbar. Er bietet Zeiträume, mehrere gespeicherte Geräte, Zoomen und die Auswahl von Einzelwerten. Fehlende Werte unterbrechen die Linie und gemessene Nullwerte bleiben sichtbar.
- **AC-006** Die gewählte Messreihe lässt sich als CSV exportieren. Eine versionierte Sicherung enthält gespeicherte Messungen und Anzeigeeinstellungen. Wiederholte Wiederherstellung erzeugt keine Duplikate.
- **AC-007** Beim Start ohne Verbindung erscheint der letzte gespeicherte Wert mit Datum und Uhrzeit. Die Animation bleibt im Offlinezustand pausiert.
- **AC-008** Ein Demo-Modus zeigt lokale Beispieldaten. Theme, Sprache und Vordergrund-Abrufintervall sind unabhängig vom Wechselrichter einstellbar.

Das Archiv entsteht aus erfolgreichen Abfragen durch die Android-App. Historische Geräteabfragen, die vor der Einrichtung oder während App-Pausen liegende Zeiten füllen, folgen der [Logger-Prüfung](../../docs/historical-data.md).

SQLite wird über `sqflite` angesprochen. Ein versioniertes Schema und Transaktionen decken die Speicherung von Live-Schnappschüssen ab. Vor einem vollständigen Logger-Archiv müssen Datenreihen und Abdeckungsstatus anhand der Geräteantworten weiter spezifiziert werden.
