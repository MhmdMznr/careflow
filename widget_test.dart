import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:careflow/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<void> boot(
    WidgetTester tester,
    Size size, {
    String role = 'Admin',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CareflowApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ActionChip, role));
    await tester.tap(find.widgetWithText(ActionChip, role));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
  }

  testWidgets('Desktop dashboard and booking conflict protection', (
    tester,
  ) async {
    await boot(tester, const Size(1440, 1100));
    expect(find.text('A little clarity. Better care.'), findsOneWidget);
    await tester.tap(find.text('Appointments').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book appointment'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Book appointment'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This doctor is already booked at that time. Choose another slot.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Doctor can edit only their own availability', (tester) async {
    await boot(tester, const Size(1440, 1100), role: 'Doctor');
    await tester.tap(find.text('Doctors').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit availability'), findsOneWidget);
    expect(find.text('View availability only'), findsNWidgets(3));
    await tester.tap(find.text('Edit availability'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '11:00 – 19:00');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('careflow_v1'), contains('11:00 – 19:00'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin can edit all doctor schedules', (tester) async {
    await boot(tester, const Size(1440, 1100));
    await tester.tap(find.text('Doctors').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit availability'), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Patient role hides staff modules and other patient records', (
    tester,
  ) async {
    await boot(tester, const Size(1440, 1100), role: 'Patient');
    expect(find.text('Pharmacy'), findsNothing);
    expect(find.text('Audit logs'), findsNothing);
    await tester.tap(find.text('Medical records').first);
    await tester.pumpAndSettle();
    expect(find.text('Olivia Rhye'), findsWidgets);
    expect(find.text('Phoenix Baker'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('New bookings persist with an audit entry', (tester) async {
    await boot(tester, const Size(1440, 1100));
    await tester.tap(find.text('Appointments').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book appointment'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '2026-12-07');
    await tester.tap(find.widgetWithText(FilledButton, 'Book appointment'));
    await tester.pumpAndSettle();
    expect(find.text('Appointment booked'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('careflow_v1')!;
    expect(saved, contains('2026-12-07'));
    expect(saved, contains('Booked appointment for Olivia Rhye'));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Phone layout opens navigation without overflow', (tester) async {
    await boot(tester, const Size(390, 844));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patients').first);
    await tester.pumpAndSettle();
    expect(find.text('Patient directory'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
