import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week_01_login_landing_page/main.dart';

void main() {
  testWidgets('login validates username and password', (tester) async {
    await tester.pumpWidget(const CampusEventApp());

    await tester.tap(find.byKey(const Key('sign-in-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your username'), findsNWidgets(2));
    expect(find.text('Enter your password'), findsNWidgets(2));

    await tester.enterText(find.byKey(const Key('login-username')), 'admin');
    await tester.enterText(find.byKey(const Key('login-password')), 'short');
    await tester.tap(find.byKey(const Key('sign-in-button')));
    await tester.pumpAndSettle();
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(find.text('Welcome to your workspace'), findsNothing);
  });

  testWidgets('sign in, navigate between sections, and log out', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusEventApp());

    await tester.enterText(find.byKey(const Key('login-username')), 'admin');
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'campus123',
    );
    await tester.tap(find.byKey(const Key('sign-in-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Hello, admin. Your finance workspace starts here.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('quick-link-payments')));
    await tester.pumpAndSettle();
    expect(
      find.text('Payments are not connected in this Week 1 demo.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Back to overview'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to your workspace'), findsOneWidget);

    await tester.tap(find.byKey(const Key('logout-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-username')), findsOneWidget);
    expect(find.text('Welcome to your workspace'), findsNothing);
  });
}
