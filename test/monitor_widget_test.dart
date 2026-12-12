import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rct_monitor/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('recovers, preserves setup and distinguishes zero from no data', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    var connected = true;
    var watts = 523.0;
    final requests = <String>[];
    final addresses = find.byType(EditableText);
    final connect = find.text('Verbinden und speichern');
    const savedAddress = '192.168.1.25';
    const wrongAddress = '192.168.1.26';
    final app = RctMonitorApp(
      read: (address) async {
        requests.add(address);
        if (address == wrongAddress) throw TimeoutException('No RCT response');
        expect(address, savedAddress);
        if (!connected) throw const SocketException('No route');
        return (serial: 'RCT-test', inverterAcWatts: watts);
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> enterAddress(String address) async {
      await tester.ensureVisible(addresses);
      await tester.enterText(addresses, address);
      await tap(connect);
    }

    await enterAddress('8.8.8.8');
    expect(requests, isEmpty);

    await enterAddress(savedAddress);
    expect(find.text('Aktuelle Leistung'), findsOneWidget);
    expect(find.text('523 W'), findsOneWidget);

    connected = false;
    await tap(find.text('Aktualisieren'));
    expect(find.text('Aktuelle Leistung'), findsNothing);
    expect(find.text('Letzte bekannte Leistung'), findsOneWidget);
    expect(find.textContaining('Prüfen Sie das Heim-WLAN'), findsOneWidget);
    expect(find.text('523 W'), findsOneWidget);
    expect(find.text('Erneut versuchen'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.text('Anlage einrichten'), findsNothing);
    expect(find.text('523 W'), findsNothing);
    expect(find.text('Noch kein Messwert'), findsOneWidget);
    expect(find.text('0 W'), findsNothing);

    connected = true;
    watts = 0;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Aktuelle Leistung'), findsOneWidget);
    expect(find.text('0 W'), findsOneWidget);
    expect(find.textContaining('Zuletzt gelesen'), findsOneWidget);

    await tap(find.text('Verbindung einstellen'));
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
}
