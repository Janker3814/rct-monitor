import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rct_monitor/app_settings.dart';
import 'package:rct_monitor/energy_flow_diagram.dart';
import 'package:rct_monitor/energy_reading.dart';
import 'package:rct_monitor/inverter_discovery.dart';
import 'package:rct_monitor/main.dart';
import 'package:rct_monitor/monitor.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'manual setup interrupts a running search and accepts an address',
    (tester) async {
      // A user who knows the address must be able to leave a slow scan.
      SharedPreferences.setMockInitialValues({});
      var stopped = false;
      final scan = StreamController<InverterCandidate>(
        onCancel: () {
          stopped = true;
        },
      );
      addTearDown(scan.close);
      final visited = <String>[];
      await tester.pumpWidget(
        RctMonitorApp(
          discover: (_) => scan.stream,
          read: (address) async {
            expect(stopped, isTrue);
            visited.add(address);
            return const EnergyReading(serial: 'TEST', inverterAcWatts: 0);
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wechselrichter suchen'));
      await tester.pump();
      expect(
        find.text('Wechselrichter wird im Heimnetz gesucht …'),
        findsOneWidget,
      );
      await tester.tap(find.text('IP-Adresse eingeben'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(stopped, isTrue);
      expect(
        find.text('Wechselrichter wird im Heimnetz gesucht …'),
        findsNothing,
      );
      final input = find.byType(TextFormField);
      expect(input, findsOneWidget);
      await tester.enterText(input, '192.168.10.2');
      final connect = find.text('Verbinden und speichern');
      await tester.ensureVisible(connect);
      await tester.tap(connect);
      await tester.pumpAndSettle();
      expect(visited, ['192.168.10.2']);
      expect(find.text('Anlage einrichten'), findsNothing);
    },
  );

  testWidgets('a failed profile switch explains the error beside the profile', (
    tester,
  ) async {
    // A failed switch must be visible without expanding diagnostics.
    SharedPreferences.setMockInitialValues({
      'inverter': ['192.168.10.2', 'AKTIV', '192.168.10.3', 'OFFLINE'],
    });
    final settings = AppSettings();
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      RctMonitorApp(
        settings: settings,
        read: (address) async {
          if (address.endsWith('.3')) {
            throw TimeoutException('No test response');
          }
          return const EnergyReading(serial: 'AKTIV', inverterAcWatts: 0);
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gespeicherte Wechselrichter'));
    await tester.pumpAndSettle();
    final offline = find.text('OFFLINE');
    await tester.ensureVisible(offline);
    await tester.pumpAndSettle();
    await tester.tap(offline);
    await tester.pumpAndSettle();
    final row = find.ancestor(of: offline, matching: find.byType(ListTile));
    expect(
      find.descendant(
        of: row,
        matching: find.textContaining('Der Wechselrichter antwortet nicht.'),
      ),
      findsOneWidget,
    );
    final restored = Monitor((_) async => throw StateError('Unexpected read'));
    addTearDown(restored.dispose);
    await restored.restoreSetup();
    expect(restored.address, '192.168.10.2');
    expect(restored.serial, 'AKTIV');
  });

  testWidgets('a configured inverter leaves the demo accessible in settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'inverter': ['192.168.10.2', 'TEST'],
    });
    final settings = AppSettings();
    addTearDown(settings.dispose);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      RctMonitorApp(
        settings: settings,
        read: (_) async =>
            const EnergyReading(serial: 'TEST', inverterAcWatts: 450),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Energiefluss'), findsOneWidget);
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    final demo = find.text('Demo ansehen');
    await tester.scrollUntilVisible(demo, 250);
    await tester.tap(demo);
    await tester.pumpAndSettle();
    expect(find.text('Demo-Szenario'), findsOneWidget);
    await tester.tap(find.byTooltip('Startseite'));
    await tester.pumpAndSettle();
    expect(find.text('Energiefluss'), findsOneWidget);
    expect(find.text('450 W'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sets up locally and marks the last reading on disconnect', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    var connected = true;
    var watts = 523.0;
    final requests = <String>[];
    const savedAddress = '192.168.1.25';
    const wrongAddress = '192.168.1.26';
    final app = RctMonitorApp(
      read: (address) async {
        requests.add(address);
        if (address == wrongAddress) throw TimeoutException('No RCT response');
        expect(address, savedAddress);
        if (!connected) throw const SocketException('No route');
        return EnergyReading(
          serial: 'RCT-test',
          inverterAcWatts: watts,
          solarWatts: 4820,
          gridWatts: -1200,
          homeWatts: 1420,
          batteryWatts: -2200,
          batteryCharge: .78,
          batteryCapacityAh: 50,
        );
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final field = find.byType(EditableText);
    final connect = find.text('Verbinden und speichern');
    expect(tester.takeException(), isNull);
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> enterAddress(String address) async {
      await tester.ensureVisible(field);
      await tester.enterText(field, address);
      await tap(connect);
    }

    await tap(find.text('IP-Adresse eingeben'));
    await enterAddress('8.8.8.8');
    expect(requests, isEmpty);
    await enterAddress(savedAddress);
    expect(find.text('Energiefluss'), findsOneWidget);
    expect(find.text('523 W'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EnergyFlowDiagram),
        matching: find.text('4,82 kW'),
      ),
      findsOneWidget,
    );
    expect(find.text('Einspeisung'), findsOneWidget);
    expect(find.text('1,42 kW'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EnergyFlowDiagram),
        matching: find.text('78 %'),
      ),
      findsOneWidget,
    );
    expect(find.text('Lädt · 2,20 kW'), findsOneWidget);
    expect(find.textContaining('Ah'), findsNothing);

    connected = false;
    await tap(find.byTooltip('Startseite'));
    await tester.dragFrom(const Offset(170, 160), const Offset(0, 330));
    await tester.pumpAndSettle();
    expect(find.text('Energiefluss'), findsNothing);
    expect(find.text('Letzte bekannte Leistung'), findsOneWidget);
    expect(find.textContaining('Prüfen Sie das Heim-WLAN'), findsOneWidget);
    expect(find.text('523 W'), findsOneWidget);
    expect(find.text('Verbindung erneut versuchen'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app);
    expect(find.text('Anlage einrichten'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(EnergyFlowDiagram), findsOneWidget);
    expect(find.text('Anlage einrichten'), findsNothing);
    expect(find.text('523 W'), findsNothing);
    expect(find.text('Noch kein Messwert'), findsOneWidget);
    expect(find.text('0 W'), findsNothing);
    expect(requests, hasLength(3));

    connected = true;
    watts = 0;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Energiefluss'), findsOneWidget);
    expect(find.text('0 W'), findsOneWidget);
    expect(find.textContaining('Zuletzt gelesen am'), findsOneWidget);

    await tap(find.text('Wechselrichter-Adresse ändern'));
    expect(field, findsOneWidget);
    await enterAddress(wrongAddress);
    expect(
      find.textContaining('Der Wechselrichter antwortet nicht'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(requests.sublist(requests.length - 2), [wrongAddress, savedAddress]);
    expect(find.text('0 W'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('animates live import and discharge and stops when stale', (
    tester,
  ) async {
    const reading = EnergyReading(
      serial: 'RCT-test',
      inverterAcWatts: 450,
      solarWatts: 0,
      gridWatts: 430,
      homeWatts: 880,
      batteryWatts: 450,
      batteryCharge: .35,
    );

    Widget chart({required bool live}) => MaterialApp(
      locale: const Locale('de'),
      supportedLocales: const [Locale('de'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 312,
            child: EnergyFlowDiagram(reading: reading, live: live),
          ),
        ),
      ),
    );

    await tester.pumpWidget(chart(live: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    expect(find.text('Bezug'), findsOneWidget);
    expect(find.text('Entlädt · 450 W'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(chart(live: false));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Entlädt · 450 W'), findsOneWidget);
  });
}
