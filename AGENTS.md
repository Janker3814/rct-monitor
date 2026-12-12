# RCT Monitor

Die [Spec-Kit-Constitution](.specify/memory/constitution.md) gilt für Produkt- und Implementierungsentscheidungen. Die Projekt-Skills liegen unter `.agents/skills`.

- Halte Gerätekommunikation, Datenbank und Darstellung getrennt. Serialisiere Geräteabfragen und validiere Antworten vor der Speicherung.
- Der Probe-Code erlaubt ausschließlich feste READ-Abfragen. Für spätere Historienabfragen gelten die Anforderungen in [historical-data.md](docs/historical-data.md).
- Belege Protokollannahmen mit Quelle, Simulator oder Modell und Firmware. Halte unbekannte Werte, Lücken und gemessene Nullwerte getrennt.
- Führe für Änderungen am Probe-Code `flutter analyze` und `flutter test test/probe_test.dart` aus. Vergleiche Protokolländerungen mit dem Referenzsimulator.
- Halte Anlagendaten aus Fixtures und Repository heraus. Dokumentiere Herkunft und Lizenz übernommener Quelltexte.
