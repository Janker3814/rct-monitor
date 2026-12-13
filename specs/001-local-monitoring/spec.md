# Feature Specification: Lokales RCT-Monitoring

**Created**: 2026-12-12
**Status**: Draft
**Input**: Einen eigenen RCT-Wechselrichter lokal auslesen und seine Historie auf einem Android-Gerät archivieren.

Für den langfristigen Projektumfang siehe [Produktanforderungen](../../docs/requirements.md).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Live-Daten im Heimnetz sehen (P1)

Anlagenbesitzer verbinden sich per manueller Adresse im Heimnetz und prüfen, ob sie den richtigen Wechselrichter und aktuelle Leistungswerte sehen. Das funktioniert auch bei getrenntem Internetzugang.

1. **Gegeben** ein unterstütztes Gerät im Heimnetz, **wenn** seine Adresse eingegeben wird, **dann** erscheinen Gerätekennung, verfügbare Live-Werte und Zeitpunkt des Abrufs.
2. **Gegeben** eine unterbrochene Verbindung, **wenn** der Abruf ausfällt, **dann** zeigt die App den Offline-Status und markiert vorhandene Live-Werte als veraltet.
3. **Gegeben** aktuelle Leistungswerte, **wenn** sich die Richtung am Netz oder an der Batterie ändert, **dann** zeigt der Energiefluss Bezug oder Einspeisung beziehungsweise Laden oder Entladen mit der zugehörigen Leistung an.

### User Story 2 - Historie nach einer Pause aufholen (P2)

Anlagenbesitzer öffnen die App nach einer Nutzungspause und sehen die inzwischen erfassten Werte, soweit der Logger diese noch bereitstellt.

1. **Gegeben** ein Logger mit Daten für einen beantragten Zeitraum, **wenn** der erste Import abgebrochen und erneut gestartet wird, **dann** bleiben bisherige Ergebnisse erhalten und der fehlende Teil wird nachgeladen.
2. **Gegeben** ein bereits importierter Zeitraum, **wenn** ein erneuter Abruf dieselben Punkte und eine Korrektur liefert, **dann** erscheint jeder Punkt einmal mit seinem aktualisierten Wert.

### User Story 3 - Archiv ohne Wechselrichter ansehen (P3)

Anlagenbesitzer können importierte Zeiträume nach einem Neustart ohne Netzverbindung ansehen.

1. **Gegeben** ein gefülltes Archiv, **wenn** die App ohne Verbindung geöffnet wird, **dann** bleiben verfügbare Verläufe und der letzte Synchronisationszeitpunkt sichtbar.

### Edge Cases

- Unvollständige Antworten lassen fehlende Intervalle als Lücken stehen.
- Nach einem Adresswechsel darf ein anderes Gerät keine Historie unter der ursprünglichen Gerätekennung erzeugen.
- Nicht unterstützte Batteriewerte und echte Nullwerte sind unterscheidbar. Kalenderintervalle behalten bei Zeitumstellungen ihre Bedeutung.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001** Die App verbindet sich nach manueller Adresse mit einem eigenen bestätigten Gerät und zeigt dessen Kennung, Verbindung und verfügbare Live-Werte.
- **FR-002** Die App funktioniert im Heimnetz ohne Internet, Anmeldung oder zusätzlichen Server und verändert keine Einstellungen des Wechselrichters.
- **FR-003** Die App zeigt den Fortschritt des ersten Historienimports, erlaubt Abbruch und Wiederaufnahme und priorisiert aktuelle Daten.
- **FR-004** Beim Öffnen oder manuellen Aktualisieren schließt die App abrufbare Lücken. Wiederholte Abrufe aktualisieren Punkte ohne Duplikate. Fehlende Werte bleiben als Lücken sichtbar.
- **FR-005** Das lokale Archiv bleibt nach einem Neustart und ohne Netz zugänglich. Die App zeigt den letzten erfolgreichen Abruf an.
- **FR-006** Die Live-Ansicht zeigt PV-Erzeugung, Netzbezug oder Einspeisung, Nettolast im Haus sowie Ladezustand, Kapazität und Ladeleistung der Batterie, soweit das Gerät diese Werte liefert. Aktive Flüsse werden in ihrer Richtung animiert. Bei veralteten Werten oder aktivierter Einstellung für reduzierte Bewegung hält die Animation an.

### Key Entities

- **Gerät** mit stabiler Kennung, Netzwerkadresse und Datenfähigkeiten.
- **Messreihe** mit wohldefinierter Einheit und Zeitauflösung.
- **Messpunkt** mit Gerät, Reihe, Zeit und Wert.
- **Importstatus** mit bestätigter Abdeckung und offenen Lücken je Reihe und Auflösung.

## Success Criteria *(mandatory)*

- **SC-001** Auf Android liefert die Einrichtung bei abgeschaltetem Internet eine Gerätekennung und einen Live-Leistungswert eines unterstützten Modells.
- **SC-002** Für 21 Tage vorgehaltener Referenzdaten ergibt ein unterbrochener und wieder aufgenommener Import dieselben Punkte und Werte wie ein vollständiger Lauf. Jeder vorhandene Punkt erscheint genau einmal.
- **SC-003** Bei entzogenem Netzwerkzugang entsprechen Anzahl und Werte der archivierten Messpunkte dem Stand vor dem Neustart. Ausfall und letzter erfolgreicher Abruf sind sichtbar.

## Assumptions

Eine Anlage und manuelle Adresse sind der erste Umfang. Die 21 Tage beziehen sich auf nachweislich vorhandene Loggerdaten. Automatische Erkennung, weitere Plattformen sowie Backup und Export sind Folgefeatures. Kontobasierte Sicherung und Fernzugriff sind offene Produktentscheidungen.
