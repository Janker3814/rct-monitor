# RCT Monitor

Die [Spec-Kit-Constitution](.specify/memory/constitution.md) gilt für Produkt- und Implementierungsentscheidungen. Die Projekt-Skills liegen unter `.agents/skills`.

- Halte Gerätekommunikation, Datenbank und Darstellung getrennt. Serialisiere Geräteabfragen und validiere Antworten vor der Speicherung.
- Der Probe-Code erlaubt ausschließlich feste READ-Abfragen. Für spätere Historienabfragen gelten die Anforderungen in [historical-data.md](docs/historical-data.md).
- Belege Protokollannahmen mit Quelle, Simulator oder Modell und Firmware. Halte unbekannte Werte, Lücken und gemessene Nullwerte getrennt.
- Führe für Änderungen am Probe-Code `flutter analyze` und `flutter test test/probe_test.dart` aus. Vergleiche Protokolländerungen mit dem Referenzsimulator.
- Halte Anlagendaten aus Fixtures und Repository heraus. Dokumentiere Herkunft und Lizenz übernommener Quelltexte.

## Tests

- Halte vor Teständerungen kurz fest, welches Risiko der Test abdeckt und welches Ergebnis beobachtbar sein soll. Wähle die kleinste Testebene, die den Fehler zuverlässig erkennen kann.
- Prüfe fachliches Verhalten anhand relevanter Grenz- und Fehlerfälle. Ersetze bei Bedarf externe Abhängigkeiten und teste die betroffene Logik über ihren regulären Einstiegspunkt. Bei Fehlerkorrekturen soll mindestens ein Test nach Möglichkeit am alten Verhalten scheitern.
- Prüfe nach der Umsetzung, ob die Assertions das erwartete Verhalten belegen. Führe die betroffenen Tests aus und gib an, wenn ein Lauf aussteht.
- Nutze `flutter-add-widget-test` für Flutter-Widget-Tests und `flutter-add-android-integration-test` für Tests des Zusammenspiels von App, Android und RCT-Simulator.
