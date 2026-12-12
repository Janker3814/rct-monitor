# Produktanforderungen

RCT Monitor soll eine eigenständige Open-Source-Alternative zum RCT Power Portal für Solaranlagen mit RCT-Power-Wechselrichter und gegebenenfalls Batteriespeicher werden. Diese Übersicht hält den ursprünglichen Projektumfang fest. Neue Funktionen erhalten bei der Umsetzung eine eigene Spec-Kit-Spezifikation mit Abnahmekriterien.

Der erste Android-Build richtet sich an einen Haushalt. Eine Hilfsperson gibt die Adresse eines Wechselrichters einmal ein. Danach zeigt die App die aktuelle AC-Leistung und den Verbindungsstatus auf einem Bildschirm. Die [erste Spec-Kit-Spezifikation](../specs/001-local-monitoring/spec.md) beschreibt den nächsten Umfang für lokales Monitoring und Archiv.

## Lokaler Betrieb und Einrichtung

- Die Kernfunktionen arbeiten direkt im eigenen Heimnetz ohne Hersteller-Cloud, Internet, Konto oder zusätzlichen Server. Die App verändert weder Firmware noch Einstellungen oder Betriebsparameter des Wechselrichters. Für den Logger gelten die dokumentierten Grenzen des [Historienabrufs](historical-data.md).
- Ein Einrichtungsassistent findet nach Möglichkeit eigene Wechselrichter anhand lokaler Netzwerk- und Geräteinformationen. Unterstützte Discovery-Verfahren und plattformspezifische Berechtigungen müssen geprüft werden.
- Eine optionale Suche im eigenen lokalen /24-Netz wird ausdrücklich gestartet und kann abgebrochen werden. Gefundene Geräte müssen bestätigt werden. Manuelle IP-Eingabe bleibt verfügbar. Die App speichert die zuletzt bekannte Adresse und berücksichtigt Adresswechsel anhand der Geräteidentität.
- Bereits importierte Historie und daraus berechnete Statistiken bleiben ohne Verbindung verfügbar. Die App zeigt einen ruhigen Offline-Status mit dem letzten erfolgreichen Abgleich, markiert alte Live-Werte und synchronisiert nach Wiederverbindung automatisch. Hintergrundabgleich ist optional und unterliegt den Grenzen von Android und iOS.

## Live-Daten und Bedienung

- Je nach Fähigkeiten des Geräts zeigt die App PV-Leistung, Hausverbrauch, Netzbezug und Netzeinspeisung, Batterielade- und Entladeleistung, Ladezustand, Batteriespannung, Batteriestrom, Batterie- und Wechselrichtertemperatur, Tageserzeugung, Tagesverbrauch, Energiezähler, Betriebszustand, Geräteinformationen und den letzten erfolgreichen Abruf. Einheiten und Vorzeichen werden konsistent normalisiert. Das Abrufintervall ist konfigurierbar, um die Gerätelast zu begrenzen.
- Das responsive Dashboard zeigt animierte, richtungsabhängige Energieflüsse zwischen PV-Anlage, Wechselrichter, Haus, Batterie und Stromnetz. Es unterscheidet Erzeugung, Laden, Entladen, Bezug, Einspeisung und Stillstand. Dazu kommen Akkustand, Tageserzeugung und -verbrauch, Autarkiegrad, Eigenverbrauchsquote, Verbindungsstatus und Aktualisierungszeit.
- In der Historie sind heute, gestern, Woche, Monat, Jahr, der gesamte und ein frei wählbarer Zeitraum verfügbar. Zoombare Diagramme mit Einzelwerten zeigen PV-Erzeugung, Hausverbrauch, Netzbezug und -einspeisung, Ladezustand, Lade- und Entladeleistung, Energieverteilung, Autarkie und Eigenverbrauch.
- Die Batterieansicht zeigt Ladezustand und Verlauf, Lade- und Entladeleistung, Temperatur, Spannung sowie geladene und entladene Energie. Abgeleitete Batteriezyklen sind optional, sofern belastbar berechenbar.
- Die Einstellungen umfassen Geräteverwaltung und -suche, manuelle Verbindung, Synchronisation und Fortschritt, Datenbankgröße, Backup, Wiederherstellung, CSV-Export, Diagnose, Hell- und Dunkelmodus sowie Sprache. Die Oberfläche unterstützt Deutsch und Englisch.

## Historie und Synchronisierung

- Primäre Quelle ist der eingebaute Logger. Die erwarteten Auflösungen von fünf Minuten, Tag, Monat und Jahr sind für die unterstützten Geräte zu prüfen. Die App soll nach einer Pause selbstständig nachladen, beispielsweise nach drei Wochen, soweit der Logger die Daten noch liefert.
- **Erstimport.** Verfügbare Zeiträume ermitteln, aktuelle Daten zuerst laden und ältere nachziehen. Ergebnisse schrittweise dauerhaft speichern, Fortschritt anzeigen und Abbruch sowie Wiederaufnahme ermöglichen.
- **Inkrementeller Abgleich.** Beim Öffnen oder manuellen Aktualisieren den lokalen Bestand prüfen, fehlende Zeiträume abrufen und einen überlappenden aktuellen Zeitraum erneut abgleichen. Messwerte und noch laufende Tages-, Monats- und Jahresintervalle duplikatfrei aktualisieren.
- **Lückenerkennung.** Abdeckung und Abrufstatus je Anlage, Datenreihe und Auflösung speichern. Unvollständige Antworten und fehlende Zeiträume erkennen und mit begrenzten Wiederholungen nachladen. Vorübergehende und dauerhafte Lücken unterscheiden. Datenqualität nachvollziehbar halten. Fehlende Werte bleiben von gemessenen Nullwerten unterscheidbar.
- Wiederholte Importe müssen idempotent sein. Die Synchronisierung berücksichtigt Zeitzonen, Sommerzeit, unvollständige Zeitintervalle, Geräteneustarts, Zählerüberläufe und Zählerresets. Geräteabfragen werden serialisiert, bis paralleler Zugriff nachweislich zuverlässig ist. [Synchronisierung](synchronization.md)

## Lokales Archiv, Backup und Export

- SQLite archiviert Daten dauerhaft und unterstützt mehrere Anlagen und Geräte. Eindeutige Schlüssel, Indizes, effiziente Zeitbereichsabfragen, UPSERT, Transaktionen und Migrationen sind erforderlich. Importierte Historie bleibt erhalten, wenn der Wechselrichter sie aus seinem Logger entfernt. Löschen erfordert eine Nutzerentscheidung.
- Das Schema wird nach der Protokollanalyse festgelegt. Bei der Wahl zwischen Wide Table und normalisiertem Zeitreihenmodell zählen Speicherbedarf, Erweiterbarkeit und Abfrageleistung. Mögliche Entitäten sind Anlagen, Geräte, Messgrößen, Live- und historische Messpunkte, Abdeckungszeiträume, Abgleichstatus, Gerätefähigkeiten und Einstellungen.
- Ein versioniertes, vollständiges Backup muss auch während eines laufenden Abgleichs konsistent sein und sich auf einem anderen Gerät wiederherstellen lassen. CSV-Export unterstützt ausgewählte Reihen und frei wählbare Zeiträume.
- Automatische Backups in eine selbst gewählte Ablage und Abgleich zwischen eigenen Geräten sind optional. Kontobasierte Sicherung und Fernzugriff bleiben offene Produktentscheidungen. [Architektur](architecture.md)

## Architektur, Plattformen und Veröffentlichung

- Bevorzugt sind Flutter, ein nativer Dart-RCT-Client, SQLite mit Drift und `fl_chart` oder eine vergleichbare Bibliothek. Der Referenzsimulator kann in der Entwicklung Python verwenden. Die App läuft ohne Python-Runtime. Abweichungen werden begründet.
- Die Verantwortlichkeiten für Geräteerkennung, RCT-Protokoll und Objektregister, Verbindungsverwaltung, Live- und Historiendaten, Synchronisierung, Datenbank, Auswertung, Oberfläche sowie Backup und Export bleiben getrennt. Die Oberfläche kennt keine Netzwerk- oder Protokolldetails. Die Synchronisierung ist unabhängig von der Oberfläche testbar.
- Android hat Vorrang, danach iOS, Windows und Linux. macOS ist optional. Der Release-Umfang umfasst eine installierbare APK, Dokumentation, automatisierte Unit- und Integrationstests sowie reproduzierbare Builds mit GitHub Actions. [Roadmap](roadmap.md)

## Recherche und Abnahme

- Python RCT Client, OpenAmpere, Home Assistant, RCTMon und ioBroker als Referenzen für Architektur, Protokoll, Datenpunkte und bekannte Einschränkungen auswerten. Vor einer Übernahme Lizenzen und Kompatibilität prüfen. Erkenntnisse aus Dokumentation, Quellcode, Simulation und echter Hardware als solche kennzeichnen. [Recherche](research.md) · [RCT-Protokoll](rct-protocol.md)
- Vorhaltezeit der Fünf-Minuten-Reihen, Seitengröße und Teilantworten, Geräte- und Firmwareunterschiede, parallele Clients, fehlerhafte Messwerte, nächtliche Abschaltung, Zeitstempel, Zählerverhalten, Importdauer und plattformspezifische Netzwerkgrenzen an geeigneten Referenzen oder Geräten prüfen. [Offene Fragen](open-questions.md)
- Den Python-Referenzsimulator für unterstützte Abfragen nutzen. Ein Mock-Gerät soll die gesamte Demo mit plausiblen Messwerten ohne echte Anlage nutzbar machen.
- Die Abnahme deckt normale Live-Daten und Flussrichtungswechsel, Abbruch und Wiederverbindung, vollständigen und inkrementellen Import, Duplikate, Teilantworten, Importabbruch und Wiederaufnahme, Datenlücken, IP-Wechsel, Offline-Betrieb, Sommerzeit, Datenbankmigration sowie Backup und Wiederherstellung ab.
