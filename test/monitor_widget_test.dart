import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rct_monitor/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('sets up locally and marks the last reading on disconnect', (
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
    var requests = 0;
    final app = RctMonitorApp(
      read: (address) async {
        expect(address, '192.168.1.25');
        requests++;
        if (!connected) throw const SocketException('No route');
        return (serial: 'RCT-test', inverterAcWatts: 523.0);
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final field = find.byType(EditableText);
    final connect = find.text('Verbinden und speichern');
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(field);
    await tester.enterText(field, '8.8.8.8');
    await tester.ensureVisible(connect);
    await tester.tap(connect);
    await tester.pumpAndSettle();
    expect(requests, 0);

    await tester.ensureVisible(field);
    await tester.enterText(field, '192.168.1.25');
    await tester.ensureVisible(connect);
    await tester.tap(connect);
    await tester.pumpAndSettle();
    expect(find.text('Aktuelle Leistung'), findsOneWidget);
    expect(find.text('523 W'), findsOneWidget);

    connected = false;
    final refresh = find.text('Aktualisieren');
    await tester.ensureVisible(refresh);
    await tester.tap(refresh);
    await tester.pumpAndSettle();
    expect(find.text('Aktuelle Leistung'), findsNothing);
    expect(find.text('Letzte bekannte Leistung'), findsOneWidget);
    expect(
      find.text('Keine Verbindung. Ist das Handy im Heim-WLAN?'),
      findsOneWidget,
    );
    expect(find.text('523 W'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.text('Anlage einrichten'), findsNothing);
    expect(find.text('523 W'), findsNothing);
    expect(requests, 3);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
