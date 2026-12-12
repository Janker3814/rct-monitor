# RCT Monitor

Android-App für eine RCT-Power-Anlage im Heimnetz. Nach einmaliger Einrichtung zeigt **Solaranlage** die aktuelle AC-Leistung am Wechselrichter. Bei einem Verbindungsfehler bleibt ein bereits gelesener Wert bis zum Schließen der App als „Letzte bekannte Leistung“ sichtbar.

## Einrichten

1. Das Android-Handy mit dem Heim-WLAN der Anlage verbinden.
2. In der Geräteübersicht des Routers die lokale IPv4-Adresse des Wechselrichters nachsehen.
3. Die Adresse in **Solaranlage** eingeben und **Verbinden und speichern** antippen. Die App speichert die Adresse erst nach einem erfolgreichen Abruf. Danach fragt sie den Wechselrichter beim Öffnen und alle 30 Sekunden im Vordergrund ab.

Die App braucht weder Konto noch Internetzugang oder zusätzlichen Server. Bei einer neuen Geräteadresse kann die Verbindung über **Verbindung einstellen** erneut eingerichtet werden. Ob die Anlage in diesem Heimnetz antwortet, muss vor Ort geprüft werden.

```powershell
flutter pub get
flutter test
flutter build apk --release
```

Die APK unter `build/app/outputs/flutter-apk/app-release.apk` wird für die private Installation mit dem lokalen Debug-Schlüssel signiert.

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
- [Roadmap](docs/roadmap.md) und [offene Fragen](docs/open-questions.md) halten die nächsten überprüfbaren Schritte fest. Der erste Android-Build umfasst Live-Werte und Einrichtung aus der ersten User Story. Historienimport bleibt ein Folgeschritt.

## Lizenz

Der Projektcode steht unter der [MIT-Lizenz](LICENSE). Die [Drittanbieterhinweise](licenses/README.md) nennen die Lizenzen der mitgelieferten Vorlagen und Skills. RCT Monitor ist ein unabhängiges Projekt.
