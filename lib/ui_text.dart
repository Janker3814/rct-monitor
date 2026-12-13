import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

extension AppTranslation on BuildContext {
  String readingTime(DateTime time) {
    final localizations = MaterialLocalizations.of(this);
    final local = time.toLocal();
    return '${localizations.formatShortDate(local)} · '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  String number(num value, {int decimals = 0}) =>
      NumberFormat.decimalPatternDigits(
        locale: Localizations.localeOf(this).languageCode,
        decimalDigits: decimals,
      ).format(value);

  String tr(String value) {
    if (Localizations.localeOf(this).languageCode != 'en') return value;
    final translation = _english[value];
    if (translation != null) return translation;
    for (final (source, target) in const [
      ('Verbinden: ', 'Connect: '),
      ('Gerätekennung: ', 'Device ID: '),
      ('Zuletzt gelesen um ', 'Last updated at '),
      ('Zuletzt gelesen am ', 'Last updated on '),
      (' um ', ' at '),
      (' Uhr', ''),
      ('Batteriekapazität: ', 'Battery capacity: '),
      ('Lädt · ', 'Charging · '),
      ('Entlädt · ', 'Discharging · '),
      (' Messungen wiederhergestellt.', ' readings restored.'),
      (' lokale Messungen', ' local readings'),
      ('Archivgröße: ', 'Archive size: '),
      ('Letzter Ladezustand · ', 'Last state of charge · '),
      (' W Einspeisung', ' W export'),
      (' W Bezug', ' W import'),
      (' W Laden', ' W charging'),
      (' W Entladen', ' W discharging'),
    ]) {
      if (value.contains(source)) value = value.replaceFirst(source, target);
    }
    return value;
  }
}

class AppText extends StatelessWidget {
  const AppText(
    this.value, {
    super.key,
    this.style,
    this.textAlign,
    this.semanticsLabel,
  });

  final String value;
  final TextStyle? style;
  final TextAlign? textAlign;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Text(
    context.tr(value),
    style: style,
    textAlign: textAlign,
    semanticsLabel: semanticsLabel == null ? null : context.tr(semanticsLabel!),
  );
}

const _english = {
  'Startseite': 'Home screen',
  'Mehr Werte': 'More readings',
  'Akku': 'Battery',
  'Solaranlage': 'Solar system',
  'Anlage einrichten': 'Set up your system',
  'Verbinden Sie das Handy mit Ihrem Heim-WLAN.':
      'Connect your phone to your home Wi-Fi.',
  'Wechselrichter suchen': 'Find inverter',
  'Wechselrichter wiederfinden': 'Find inverter again',
  'Manuelle Eingabe ausblenden': 'Hide manual setup',
  'IP-Adresse eingeben': 'Enter IP address',
  'IP-Adresse': 'IP address',
  'IP-Adresse des Wechselrichters': 'Inverter IP address',
  'z. B. 192.168.1.25': 'e.g. 192.168.1.25',
  'Bitte eine IP-Adresse im Heimnetz eingeben.':
      'Enter an IP address on your home network.',
  'Verbinden und speichern': 'Connect and save',
  'Zurück zur Anlage': 'Back to your system',
  'Aktuelle Leistung': 'Current power',
  'Noch kein Messwert': 'No reading yet',
  'Letzte bekannte Leistung': 'Last known power',
  'Leistung am Wechselrichter': 'Inverter power',
  'Suche abbrechen': 'Cancel search',
  'Wechselrichter wird im Heimnetz gesucht …':
      'Looking for your inverter on your home network…',
  'Verbindung wird geprüft …': 'Checking connection…',
  'Mit Ihrer Anlage verbunden': 'Connected to your system',
  'Messwerte neu abrufen': 'Refresh readings',
  'Verbindung erneut versuchen': 'Retry connection',
  'Wechselrichter-Adresse ändern': 'Change inverter address',
  'Die IP-Adresse des Wechselrichters finden Sie in der Geräteliste Ihres Routers.':
      'Find the inverter IP address in your router’s device list.',
  'Hier antwortet ein anderer Wechselrichter. Bitte prüfen Sie die Adresse unter „Wechselrichter-Adresse ändern“.':
      'A different inverter responded. Use Change inverter address to check the address.',
  'Keine Verbindung zur Anlage. Prüfen Sie das Heim-WLAN und die Adresse des Wechselrichters.':
      'No connection. Check your home Wi-Fi and the inverter address.',
  'Der Wechselrichter antwortet nicht. Prüfen Sie, ob er erreichbar ist, und versuchen Sie es erneut.':
      'The inverter did not respond. Check that it is reachable and try again.',
  'Die Anlage sendet keine lesbaren Messwerte. Bitte prüfen Sie, ob die Adresse zum RCT-Wechselrichter gehört.':
      'Could not read the data. Check that the address belongs to your RCT inverter.',
  'Kein privates /24-Heimnetz verfügbar.':
      'No private /24 home network available.',
  'Die Suche im Heimnetz war nicht möglich.':
      'Could not search your home network.',
  'Kein passender Wechselrichter gefunden.': 'No matching inverter found.',
  'Die gespeicherte Einrichtung konnte nicht geladen werden.':
      'Could not load the saved setup.',
  'An dieser Adresse antwortet ein anderer Wechselrichter.':
      'A different inverter responded at this address.',
  'Die Einrichtung konnte nicht gespeichert werden.':
      'Could not save your setup.',
  'Keine Verbindung. Ist das Handy im Heim-WLAN?':
      'No connection. Is your phone on your home Wi-Fi?',
  'Der Wechselrichter antwortet nicht. Bitte später erneut versuchen.':
      'The inverter did not respond. Please try again later.',
  'Vom Wechselrichter kamen keine lesbaren Daten.':
      'The inverter returned unreadable data.',
  'Die Daten konnten nicht abgerufen werden.': 'Could not read the inverter.',
  'Der letzte gespeicherte Messwert konnte nicht geladen werden.':
      'Could not load the last recorded reading.',
  'Der Messwert konnte nicht im Archiv gespeichert werden.':
      'Could not save the reading to the archive.',
  'Netz': 'Grid',
  'Haus': 'Home',
  'Batterie': 'Battery',
  'Kein Austausch': 'No flow',
  'Bezug': 'Import',
  'Einspeisung': 'Export',
  'Nettoüberschuss': 'Net surplus',
  'Nettoverbrauch': 'Net consumption',
  'Kein Speicher': 'No battery',
  'Ruht': 'Idle',
  'Voll': 'Full',
  'Nicht verfügbar': 'Unavailable',
  'Batteriekapazität: nicht verfügbar': 'Battery capacity unavailable',
  'Verlauf': 'History',
  'Lokal aufgezeichnete Messwerte': 'Locally recorded readings',
  'Heute': 'Today',
  'Gestern': 'Yesterday',
  'Letzte 7 Tage': 'Last 7 days',
  'Diesen Monat': 'This month',
  'Dieses Jahr': 'This year',
  'Gesamter Zeitraum': 'All time',
  'Zeitraum wählen': 'Choose date range',
  'Batterieleistung': 'Battery power',
  'Batteriekapazität': 'Battery capacity',
  'Batterie und Verlauf': 'Battery and history',
  'Letzte Batteriewerte': 'Latest battery readings',
  'Netzbezug': 'Grid import',
  'Laden': 'Charging',
  'Entladen': 'Discharging',
  'Ladeleistung': 'Charging power',
  'Entladeleistung': 'Discharging power',
  'Verbindungsdiagnose': 'Connection diagnostics',
  'Gespeicherte Wechselrichter': 'Saved inverters',
  'Messungen wiederhergestellt. Geräteprofile konnten nicht gespeichert werden.':
      'Readings restored. Could not save device profiles.',
  'Seriennummer': 'Serial number',
  'Letzter erfolgreicher Abruf': 'Last successful update',
  'Verbindung prüfen': 'Check connection',
  'Beispielverlauf': 'Sample history',
  'Ladezustand': 'State of charge',
  'Der Verlauf konnte nicht geladen werden.': 'Could not open history.',
  'Keine Messwerte für diesen Zeitraum.': 'No readings in this period.',
  'Messwerte als CSV speichern': 'Save readings as CSV',
  'CSV gespeichert.': 'CSV saved.',
  'CSV konnte nicht gespeichert werden.': 'Could not save CSV.',
  'Einstellungen': 'Settings',
  'Aktualisierungsintervall': 'Refresh interval',
  'Darstellung': 'Appearance',
  'Hell': 'Light',
  'Dunkel': 'Dark',
  'Sprache': 'Language',
  'Sicherung erstellen': 'Create backup',
  'Sicherung wiederherstellen': 'Restore backup',
  'Sicherung gespeichert.': 'Backup saved.',
  'Die Sicherung konnte nicht gelesen werden.': 'Could not read the backup.',
  'Die Sicherung konnte nicht gespeichert werden.':
      'Could not save the backup.',
  'Weitere Messwerte': 'More measurements',
  'PV-Erzeugung heute': 'Total solar generation today',
  'Technische Messwerte': 'Technical readings',
  'Wechselrichter-Abgabe heute': 'Inverter output today',
  'Wechselrichter-Abgabe gesamt': 'Total inverter output',
  'Netzfrequenz': 'Grid frequency',
  'Gerätename': 'Device name',
  'Firmware-Version': 'Firmware version',
  'PV-Eingang A: Leistung': 'PV input A power',
  'PV-Eingang A: Spannung': 'PV input A voltage',
  'PV-Eingang A: Energie heute': 'PV input A energy today',
  'PV-Eingang A: Energie gesamt': 'PV input A total energy',
  'PV-Eingang B: Leistung': 'PV input B power',
  'PV-Eingang B: Spannung': 'PV input B voltage',
  'PV-Eingang B: Energie heute': 'PV input B energy today',
  'PV-Eingang B: Energie gesamt': 'PV input B total energy',
  'PV-Leistung zum Messzeitpunkt': 'Solar power at the selected time',
  'Stromverbrauch heute': 'Electricity use today',
  'Netzbezug heute': 'Grid import today',
  'Einspeisung heute': 'Grid export today',
  'Autarkie (Schätzung)': 'Self-sufficiency (estimate)',
  'Eigenverbrauch (Schätzung)': 'Self-consumption (estimate)',
  'Netzbezug gesamt': 'Total grid import',
  'Einspeisung gesamt': 'Total grid export',
  'Haus gesamt': 'Total household energy',
  'Wechselrichtertemperatur': 'Inverter temperature',
  'Batteriespannung': 'Battery voltage',
  'Batteriestrom': 'Battery current',
  'Batterietemperatur': 'Battery temperature',
  'Batterie geladen gesamt': 'Total battery charge energy',
  'Batterie entladen gesamt': 'Total battery discharge energy',
  'Betriebszustand (Gerätecode)': 'Inverter status (device code)',
  'Demo-Szenario': 'Demo scenario',
  'Wechselhaft mit Akku': 'Variable sun with battery',
  'Sonnig ohne Akku': 'Sunny without a battery',
  'Bewölkt mit Netzbezug': 'Cloudy with grid import',
  'Abends mit Akku': 'Evening with battery',
  'Demo ansehen': 'View demo',
  'Demo mit Beispielwerten': 'Demo using sample data',
  'Gerätedaten': 'Device readings',
  'Sicherungsdatei': 'Backup file',
};
