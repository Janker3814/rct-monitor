# Implementation Plan: Lokales RCT-Monitoring

## Summary

Zuerst die beiden lokalen READ-Abfragen des Dart-Probe bestätigen. Danach eine begrenzte Loggerabfrage pro Gerät erproben und die Android-Version um lokales Archiv und wiederaufnehmbaren Import erweitern.

## Technical Context

Native Dart-Sockets und SQLite für die App-Daten. Flutter für Android. Drift für Datenbankzugriff und Migrationen bei Einführung des Archivs. Der externe Python-Referenzsimulator deckt kurze Leseantworten ab. Die echte Hardware bestimmt Logger-Kompatibilität und Vorhaltung.

## Constitution Check

- Konto, Hintergrunddienst und Internetzugang sind keine Voraussetzung.
- Der Probe sendet feste READ-Abfragen. Eine spätere Loggerabfrage benötigt einen eng eingegrenzten und geprüften Aufruf.
- SQLite bleibt die maßgebliche Datenquelle der Offline-Ansicht.
- Geräteversprechen brauchen Modell, Firmware und Messergebnis.

## Implementation

Der erste Android-Build setzt den Live-Abruf als eigenen Teilschritt um. Eine Hilfsperson trägt einmal die lokale Adresse ein. Die App speichert Adresse und Gerätekennung nach erfolgreicher Leseabfrage. Ein einzelner Bildschirm zeigt die aktuelle oder zuletzt bekannte Leistung, Verbindungsstatus und einen großen Knopf zur Wiederholung. Die App unterscheidet einen fehlenden Messwert von gültigen 0 W.

| Schritt | Abnahme |
|---|---|
| Nativer Dart-Probe | Seriennummer und Leistung stimmen mit der Referenzantwort überein. Beschädigte Frames werden verworfen. |
| Historienprobe | Eine ausgewählte Reihe auf echter Hardware liefert valide Seiten. Ein vorab mit dem Referenzexport abgeglichener Zeitraum bleibt nach Pause vollständig nachladbar. |
| Android-Archiv | Importfortschritt und Unterbrechung sind sichtbar. Wiederholung aktualisiert Messpunkte ohne Duplikate. Offline bleiben archivierte Werte lesbar. |

Die [Protokolldokumentation](../../docs/rct-protocol.md), [Loggergrenzen](../../docs/historical-data.md) und [Synchronisierungsregeln](../../docs/synchronization.md) beschreiben die technischen Details.
