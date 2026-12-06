import 'dart:convert';
import 'package:careflow/auth.dart';
import 'package:careflow/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Availability permissions require doctor ownership', () {
    const doctor = Account(
      'doctor',
      'Doctor',
      'Dr. Sarah Wilson',
      doctorId: 'DOC-001',
    );
    expect(canEditAvailability(doctor, 'DOC-001'), isTrue);
    expect(canEditAvailability(doctor, 'DOC-002'), isFalse);
    expect(canEditAvailability(doctor, null), isFalse);
    expect(
      canEditAvailability(
        const Account('unlinked', 'Doctor', 'Unlinked'),
        null,
      ),
      isFalse,
    );
    expect(
      canEditAvailability(const Account('admin', 'Admin', 'Admin'), 'DOC-002'),
      isTrue,
    );
    expect(
      canEditAvailability(
        const Account('receptionist', 'Receptionist', 'Receptionist'),
        'DOC-001',
      ),
      isFalse,
    );
    expect(
      canEditAvailability(
        const Account('patient', 'Patient', 'Patient'),
        'DOC-001',
      ),
      isFalse,
    );
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Assigned demo accounts authenticate to their own roles', () async {
    for (final account in demoAccounts) {
      expect((await LocalAuth.login(account.$1, account.$2))?.role, account.$3);
      expect(await LocalAuth.login(account.$1, 'wrong-password'), isNull);
    }
  });
  test(
    'Signup persists a patient account with a salted hash and rejects duplicates',
    () async {
      final account = await LocalAuth.signup(
        'new_patient',
        'Carepass123',
        'Robin Example',
      );
      expect(account.role, 'Patient');
      expect(
        (await LocalAuth.login('NEW_PATIENT', 'Carepass123'))?.name,
        'Robin Example',
      );
      expect(await LocalAuth.login('new_patient', 'Wrongpass123'), isNull);
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('careflow_accounts_v1')!;
      expect(raw, isNot(contains('Carepass123')));
      expect((jsonDecode(raw) as List).first['salt'], isNotEmpty);
      await expectLater(
        LocalAuth.signup('admin', 'Carepass123', 'Other Example'),
        throwsFormatException,
      );
      await expectLater(
        LocalAuth.signup('new_patient', 'Carepass123', 'Other Example'),
        throwsFormatException,
      );
      await expectLater(
        LocalAuth.signup('different', 'Carepass123', 'Olivia Rhye'),
        throwsFormatException,
      );
    },
  );
  testWidgets(
    'Login rejects invalid credentials and sign out returns to login',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const CareflowApp());
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('username')), 'admin');
      await tester.enterText(
        find.byKey(const ValueKey('password')),
        'incorrect',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect username or password.'), findsOneWidget);
      await tester.tap(find.widgetWithText(ActionChip, 'Admin'));
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('A little clarity. Better care.'), findsOneWidget);
      await tester.tap(find.byTooltip('Account menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('A little clarity. Better care.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Signup checks confirmation and cannot choose a staff role', (
    tester,
  ) async {
    await tester.pumpWidget(const CareflowApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('New to Careflow? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('name')), 'Robin Example');
    await tester.enterText(
      find.byKey(const ValueKey('username')),
      'new_patient',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password')),
      'Carepass123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('confirm')),
      'Different123',
    );
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
