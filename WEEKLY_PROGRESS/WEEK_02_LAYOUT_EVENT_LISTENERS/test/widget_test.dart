import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week_02_layout_event_listeners/main.dart';

void main() {
  testWidgets('Week 1 login validation remains in the Week 2 version', (
    tester,
  ) async {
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

  testWidgets('Week 2 keeps dashboard navigation and logout', (tester) async {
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
      find.text('Payments are not connected in this Week 2 demo.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('logout-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-username')), findsOneWidget);
  });

  testWidgets('layout lab filters and selects events and handles callbacks', (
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

    await tester.tap(find.text('Widgets'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('week2-layout-lab')), findsOneWidget);
    expect(find.text('Row + Column'), findsOneWidget);
    expect(find.text('Stack + Container'), findsOneWidget);
    expect(find.byKey(const Key('week2-layout-grid')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('week2-event-search')));
    await tester.enterText(find.byKey(const Key('week2-event-search')), 'tech');
    await tester.pumpAndSettle();
    expect(find.text('Tech Talk'), findsOneWidget);
    expect(find.text('Spring Showcase'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('week2-event-tech-talk')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week2-event-tech-talk')));
    await tester.pumpAndSettle();
    expect(find.text('Selected event: Tech Talk'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('week2-action-button')));
    await tester.tap(find.byKey(const Key('week2-action-button')));
    await tester.pump();
    expect(find.text('Button pressed 1 times'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('week2-gesture-area')));
    await tester.tap(find.byKey(const Key('week2-gesture-area')));
    await tester.pump();
    expect(find.text('GestureDetector tapped 1 times'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
