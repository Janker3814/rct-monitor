# RCT Monitor

Android-App für eine RCT-Power-Anlage im Heimnetz. **Solaranlage** zeigt die aktuelle PV-Erzeugung, Netzbezug oder Einspeisung, den Nettoverbrauch im Haus und den Ladezustand der Batterie. Bewegte Punkte zeigen die Richtung aktiver Energieflüsse. Bei einem Verbindungsfehler bleiben die letzten lokal gespeicherten Werte sichtbar und die Animation pausiert.

## Einrichten

1. Das Android-Handy mit dem Heim-WLAN der Anlage verbinden.
2. **Wechselrichter suchen** antippen und die eigene Anlage auswählen. Die Suche unterstützt private lokale IPv4-/24-Netze und lässt sich abbrechen.
3. Für die manuelle Einrichtung **IP-Adresse eingeben** antippen. Das beendet auch eine laufende Suche. Die lokale IPv4-Adresse steht in der Geräteübersicht des Routers. **Verbinden und speichern** übernimmt die Adresse nach einem erfolgreichen Abruf.

Die App braucht weder Konto noch Internetzugang oder zusätzlichen Server. Bei einer neuen Geräteadresse sucht **Wechselrichter wiederfinden** nach der gespeicherten Seriennummer. Die App liest beim Öffnen und standardmäßig alle 30 Sekunden im Vordergrund. Das Intervall lässt sich in den Einstellungen ändern.

Unter **Verlauf** stehen lokal aufgezeichnete Werte auch offline bereit. Pro Gerät und Fünf-Minuten-Intervall bleibt der letzte erfolgreiche Abruf erhalten. Die Zeitreihe lässt sich als CSV exportieren. Die Einstellungen bieten eine wiederherstellbare Sicherung der Messwerte und Anzeigeoptionen. Der [Abruf früherer Werte aus dem Geräte-Logger](docs/historical-data.md) steht noch aus. **Demo ansehen** öffnet Beispieldaten ohne Verbindung zur Anlage.

Die Batteriekachel öffnet den Akkuverlauf mit Ladezustand und Kapazität. **Mehr Werte** bietet dort unter anderem Lade- und Entladeleistung, Spannung und Temperatur. Im allgemeinen Verlauf können Tageszähler und geschätzte Quoten ausgewählt werden. Die **Verbindungsdiagnose** in den Einstellungen zeigt den letzten erfolgreichen Abruf und erlaubt eine erneute Prüfung.

```powershell
flutter pub get
flutter test
flutter build apk --release
```

Die APK unter `build/app/outputs/flutter-apk/app-release.apk` wird für die private Installation mit dem lokalen Debug-Schlüssel signiert.

## Android-Integrationstest

Starte in Android Studio einen separaten Emulator ohne installierten RCT Monitor. Ermittle seine Geräte-ID mit `adb devices`. Führe mit Python 3, Flutter, `adb` und `uvx` im Suchpfad das Testskript aus:

```text
python3 tool/android_e2e.py emulator-5554
```

Das Skript startet den Referenzsimulator auf `127.0.0.1:8899` und prüft auf Android die Einrichtung und die Anzeige von `0 W`. Anschließend beendet es den App-Prozess und prüft nach dem erneuten Start, dass die App mit der gespeicherten Einrichtung wieder einen Live-Wert liest. Nach dem Test entfernt das Skript die Testinstallation.

## Proof of Concept

Mit Dart SDK aus dem Projektverzeichnis ausführen. Die Adresse muss zum eigenen Wechselrichter oder Simulator gehören. Port 8899 ist der Standard.

```powershell
dart run bin/probe.dart 127.0.0.1
flutter test test/probe_test.dart
```

Der Probe liest Seriennummer und AC-Leistung. Für den ersten Befehl kann in einem zweiten Terminal der Referenzsimulator laufen. Python dient dabei als Entwicklungswerkzeug.

```powershell
uvx --from "rctclient[cli] @ git+https://github.com/svalouch/python-rctclient.git@636aabf077998f2e79f120acba3fcca160ff2026" rctclient simulator
```

## Planung

- [Spec Kit](https://github.com/github/spec-kit) ist für Codex eingerichtet. Siehe [Constitution](.specify/memory/constitution.md), [erste Spezifikation](specs/001-local-monitoring/spec.md) und [Implementierungsplan](specs/001-local-monitoring/plan.md).
- Die [Produktanforderungen](docs/requirements.md) halten den ursprünglichen Projektumfang und spätere Funktionen fest.
- [Recherche](docs/research.md) und [Architektur](docs/architecture.md) dokumentieren Produkt- und Stack-Entscheidungen.
- [Protokoll](docs/rct-protocol.md), [Historie](docs/historical-data.md) und [Synchronisierung](docs/synchronization.md) beschreiben die technische Grundlage.
- Die [Android-Spezifikation](specs/002-android-lan-archive/spec.md) deckt Gerätesuche und lokales Messarchiv ab. [Roadmap](docs/roadmap.md) und [offene Fragen](docs/open-questions.md) halten die nächsten überprüfbaren Schritte fest.

## Lizenz

Der Projektcode steht unter der [MIT-Lizenz](LICENSE). Die [Drittanbieterhinweise](licenses/README.md) nennen die Lizenzen der mitgelieferten Vorlagen und Skills. RCT Monitor ist ein unabhängiges Projekt.
