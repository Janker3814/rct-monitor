# RCT Monitor Constitution

## Core Principles

### I. Lokaler Betrieb

Einrichtung, Live-Abfrage im Heimnetz, Historienimport und Anzeige des lokalen Archivs funktionieren ohne Konto, Herstellerdienst oder zusätzlichen Server. Bereits importierte Werte bleiben ohne Netzwerk verfügbar. Optionale Backups geben Nutzern Kontrolle über Ziel, Zeitpunkt und Wiederherstellung.

### II. Ausschließlich Monitoring

Die App verändert keine Betriebsparameter, Firmware oder Konfiguration. Aktive Abfragen gelten nur ausdrücklich ausgewählten eigenen Geräten. Ein Historienbefehl mit WRITE-Opcode kommt erst nach Prüfung der konkreten Logger-OID und ihrer Wirkung infrage. Die App bietet keinen allgemeinen Schreibpfad.

### III. Nachvollziehbare Daten

Die App kennzeichnet alte Live-Werte, Datenlücken und unbekannte Gerätefunktionen. Import und Wiederaufnahme sind idempotent. Gerätedaten dürfen nicht stillschweigend gelöscht werden. Zeitzonen, Einheiten und Vorzeichen werden an der Grenze zum Gerät geprüft.

### IV. Evidenz vor Geräteversprechen

Ein Simulator belegt das Verhalten der getesteten Nachrichten. Aussagen über Gerätekompatibilität, Aufbewahrung oder Kalendergrenzen benötigen Beobachtungen mit Modell und Firmware. Für übernommene Software werden Lizenz und Herkunft dokumentiert.

## Plattform und Umfang

Android ist das erste Ziel. Die Oberfläche bleibt vom Protokoll und von der Synchronisierung unabhängig. Weitere native Plattformen und ein separates Onlineprodukt werden jeweils durch eigene Spezifikationen entschieden.

## Entwicklungsablauf

Spec Kit hält Nutzerszenarien und Abnahmekriterien fest. Bei Änderungen des Protokolls werden öffentliche Referenz und repräsentative simulierte Antworten abgeglichen. Der erste Hardwaretest verwendet einen einzelnen, explizit ausgewählten eigenen Wechselrichter.

## Governance

Änderungen an diesen Prinzipien werden begründet, versioniert und mit betroffenen Spezifikationen abgeglichen.

**Version**: 1.0.0 | **Ratified**: 2026-12-12 | **Last Amended**: 2026-12-12
