import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_first_app/main.dart';

void main() {
  testWidgets('login validates required credentials and has no demo access', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusEventApp());

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(find.text('Explore local demo (not secure)'), findsNothing);
  });

  testWidgets('signup mode validates password length and confirmation', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusEventApp());

    await tester.tap(find.byKey(const Key('auth-mode-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
    expect(find.byKey(const Key('signup-confirm-password')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'new.admin@example.edu',
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'short');
    await tester.enterText(
      find.byKey(const Key('signup-confirm-password')),
      'different',
    );
    await tester.tap(find.byKey(const Key('auth-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Use at least 12 characters'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
