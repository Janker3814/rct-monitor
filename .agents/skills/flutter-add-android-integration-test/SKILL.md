---
name: flutter-add-android-integration-test
description: Write or run RCT Monitor integration tests on Android when an acceptance scenario depends on the real app, Android persistence or lifecycle, or TCP reads from the RCT reference simulator.
---

# Android-Integrationstests für RCT Monitor

Lies die betroffene Abnahmebedingung in `specs/` und die Testleitlinien in `AGENTS.md`. Nutze einen Android-Integrationstest für Verhalten, das Android oder mehrere Schichten gemeinsam ausführen müssen. `test/probe_test.dart` deckt die Verarbeitung von RCT-Antworten ab. `test/monitor_widget_test.dart` prüft die Einrichtung, den Verbindungsfehler und die Anzeige des letzten Werts mit einem injizierten Reader.

## Test vorbereiten

- Verwende `integration_test` aus dem Flutter-SDK. Ergänze die SDK-Abhängigkeit in `dev_dependencies`, sobald ein Test sie benötigt, und lege den Test unter `integration_test/` ab. Verwende für den App-Pfad `main()` aus `lib/main.dart` mit dem regulären TCP-Reader und den echten Android-Einstellungen.
- Starte den in `README.md` gepinnten Referenzsimulator auf dem Rechner mit `simulator --host 127.0.0.1 --port 8899`. Gib im Android-Emulator `10.0.2.2` ein. Die Adresse verweist auf den Loopback des Rechners und erfüllt die IPv4-Prüfung der App. Verwende simulierte Anlagendaten. [Android-Emulator-Netzwerk](https://developer.android.com/studio/run/emulator-networking-address)
- Starte den Einrichtungsfall mit einem definierten Zustand in einem Testemulator. Entferne bei Bedarf nur die Einrichtung dieses Tests. Erhalte sie über alle Phasen, die eine Wiederherstellung prüfen.

## Verhalten prüfen

- Prüfe als ersten Ablauf, dass die Einrichtung mit dem Simulator gelingt und die App den erwarteten Live-Wert anzeigt. Der gepinnte Simulator liefert standardmäßig `0 W`. Prüfe, dass die App diesen Messwert anzeigt.
- Prüfe für gespeicherte Einstellungen, dass ein Android-Prozessneustart zur Live-Ansicht zurückführt. Steuere einen echten Neustart von außen in einer eigenen Phase. Eine neu aufgebaute Widget-Instanz belegt nur, dass die App die gespeicherten Werte erneut liest.
- Beende einen für den Test gestarteten Simulator nach dem Lauf. Nutze eine begrenzte Wartezeit auf sichtbare Ergebnisse und dokumentiere Sollwert, Simulator-Version und Zielgerät.

## Ausführen

Ermittle die Geräte-ID mit `flutter devices`. Führe den Test mit `flutter test -d <device-id> integration_test/<datei>_test.dart` aus. Wenn Toolchain, Zielgerät oder Simulator fehlen, benenne das im Ergebnis. [Flutter-Integrationstests](https://docs.flutter.dev/testing/integration-tests)
