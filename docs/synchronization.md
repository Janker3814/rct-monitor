# Synchronisierung

1. Beim ersten Import je unterstützter Reihe mit dem jüngsten Fenster beginnen. Nacheinander rückwärts abfragen, bis die vereinbarte Grenze oder ein belegtes Ende erreicht ist.
2. Antworttyp, Prüfsumme, OID, Echo und Zeitbereich prüfen. Messpunkte, Abdeckung und Cursor in einer SQLite-Transaktion persistieren. Abbruch lässt abgeschlossene Seiten erhalten.
3. Beim Wiederöffnen jüngste Intervalle erneut abrufen, offene Lücken nachholen und laufende Tages-, Monats- und Jahresintervalle aktualisieren. Stabile Messpunktschlüssel ermöglichen UPSERT ohne Duplikate.
4. Bei leeren, unvollständigen oder wiederholten Seiten verbleibende Lücken offen halten. Begrenzte Wiederholungen und eine Fortschrittsprüfung verhindern Endlosschleifen. Erst Gerätebelege für Ablauf oder fehlende Aufzeichnung erlauben einen dauerhaften Status.

Abdeckung gilt je Gerät, Reihe und Auflösung. Ein offener Zeitraum bleibt auch nach einer erfolgreichen Verbindung offen. Anzeige und Abfragen unterscheiden Lücke, veraltete Live-Daten und gültige Null. Bei mehrdeutiger Gerätezeit während der Sommerzeitumstellung muss die Anwendung Ambiguität erhalten, bis sie sich auflösen lässt. Kalenderintervalle und Zählerresets werden bei Auswertungen berücksichtigt.
