# Architektur

Android zuerst mit Flutter. Der native Dart-TCP-Client ist unabhängig von Flutter und kann auf dem Desktop und gegen Simulatoren getestet werden. Geräteerkennung, Wiederverbindung und Abfragen laufen über eine gemeinsame Verbindungsschicht. Die UI erhält Live-, Archiv- und Statusdaten vom Anwendungsdienst. Die Abfragen können auf derselben Verbindung serialisiert werden. Flutter unterstützt auch die vorgesehenen nativen Folgeplattformen. [Dart Socket](https://api.dart.dev/dart-io/Socket-class.html) · [Flutter-Plattformen](https://docs.flutter.dev/reference/supported-platforms)

SQLite ist das lokale Archiv. Drift bietet sich an, sobald Historie und Migrationen umgesetzt werden. Ein normalisiertes Modell mit einem Eintrag je Gerät, Reihe, Auflösung und Intervall passt zu unterschiedlichen Datenfähigkeiten und lückenhaften Antworten. Eine Wide Table kann bei festen synchronen Reihen kompakter und bei gemeinsamen Abfragen schneller sein, braucht aber Spaltenmigrationen für weitere Reihen. Für die ersten echten Gerätewerte werden Datenbankgröße und Ladezeit gemessen, bevor dieses Schema endgültig festgelegt wird.

## Webapp-Template

Das Webapp-Template liefert Next.js, Prisma/PostgreSQL, Azure SSO und Rollenverwaltung. Der direkte Gerätezugriff benötigt einen nativen TCP-Socket. Eine klassische Browseroberfläche hat dafür keinen Zugriff. Ein Server im Heimnetz würde das Installationsmodell ändern. Übertragbar sind einzelne Praktiken wie Spec Kit und technische Checks. Für ein späteres separates Webportal kann das Template erneut bewertet werden. [Webapp-Template](https://github.com/TKlerx/webapp-template)

## Konten, Backup und Fernzugriff

Zuerst ein versioniertes konsistentes Backup mit Wiederherstellung sowie CSV-Export für ausgewählte Reihen. Das Betriebssystem kann eine vom Nutzer gewählte synchronisierte Ablage anbieten. Ein eigenes Konto lohnt sich erst bei Bedarf an automatischer geräteübergreifender Synchronisierung. Dafür vorab Konflikte, Export, Löschung und Zugriffsschutz spezifizieren.

Ein Backup kann unterwegs bereits synchronisierte Messungen bereitstellen. Live-Werte von unterwegs erfordern zusätzlich eine Verbindung ins Heimnetz oder einen dort laufenden und autorisierten Datenlieferanten. Das ist eine eigene Produktentscheidung.
