import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart' show Database;
import 'package:sembast/sembast_memory.dart' as sembast_memory;
import 'package:week_04_notification_manager/features/notifications/notification_manager_page.dart';
import 'package:week_04_notification_manager/features/notifications/notification_service.dart';
import 'package:week_04_notification_manager/main.dart';

Future<Database> _createTestDatabase() =>
    sembast_memory.newDatabaseFactoryMemory().openDatabase('widget-test.db');

Finder _navigationDestination(String label) => find.descendant(
  of: find.byType(NavigationRail),
  matching: find.text(label),
);

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('login-username')), 'admin');
  await tester.enterText(find.byKey(const Key('login-password')), 'campus123');
  await tester.tap(find.byKey(const Key('sign-in-button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('notification form validates and sends through the service', (
    tester,
  ) async {
    final service = _FakeNotificationService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: NotificationManagerPage(service: service)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('send-notification-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a notification title'), findsOneWidget);
    expect(find.text('Enter a notification message'), findsOneWidget);
    expect(service.sentNotifications, isEmpty);

    await tester.enterText(
      find.byKey(const Key('notification-title-field')),
      'Event reminder',
    );
    await tester.enterText(
      find.byKey(const Key('notification-message-field')),
      'The campus event begins soon.',
    );
    await tester.tap(find.byKey(const Key('send-notification-button')));
    await tester.pumpAndSettle();

    expect(service.sentNotifications, [
      ('Event reminder', 'The campus event begins soon.'),
    ]);
    expect(
      find.text('Notification sent to test notifications.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Week 1 login validation is retained', (tester) async {
    final database = await _createTestDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      CampusEventApp(databaseFuture: Future.value(database)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sign-in-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your username'), findsNWidgets(2));
    expect(find.text('Enter your password'), findsNWidgets(2));

    await tester.enterText(find.byKey(const Key('login-username')), 'admin');
    await tester.enterText(find.byKey(const Key('login-password')), 'short');
    await tester.tap(find.byKey(const Key('sign-in-button')));
    await tester.pumpAndSettle();
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('events can be created, updated, deleted, and read again', (
    tester,
  ) async {
    final database = await _createTestDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      CampusEventApp(databaseFuture: Future.value(database)),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    await tester.tap(_navigationDestination('Events'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'No events yet. Add an event to create your first database record.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('add-event-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-event-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter an event name'), findsOneWidget);
    expect(find.text('Enter a valid fee (0 or more)'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('event-name-field')),
      'Campus Workshop',
    );
    await tester.enterText(
      find.byKey(const Key('event-description-field')),
      'Database practical demonstration',
    );
    await tester.enterText(find.byKey(const Key('event-fee-field')), '250');
    await tester.tap(find.byKey(const Key('save-event-button')));
    await tester.pumpAndSettle();
    expect(find.text('Campus Workshop'), findsOneWidget);
    expect(find.text('1 event saved'), findsOneWidget);

    await tester.tap(_navigationDestination('Payments'));
    await tester.pumpAndSettle();
    await tester.tap(_navigationDestination('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Campus Workshop'), findsOneWidget);

    await tester.tap(find.byKey(const Key('edit-event-1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('event-name-field')),
      'Updated Campus Workshop',
    );
    await tester.enterText(find.byKey(const Key('event-fee-field')), '375');
    await tester.tap(find.byKey(const Key('save-event-button')));
    await tester.pumpAndSettle();
    expect(find.text('Updated Campus Workshop'), findsOneWidget);
    expect(find.text('\$375.00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete-event-1')));
    await tester.pumpAndSettle();
    expect(find.text('Delete event?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-delete-event')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'No events yet. Add an event to create your first database record.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Week 2 layout lesson remains available', (tester) async {
    final database = await _createTestDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      CampusEventApp(databaseFuture: Future.value(database)),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    await tester.tap(_navigationDestination('Widgets'));
    await tester.pumpAndSettle();
    expect(find.text('Week 2 builds on your Week 1 workspace'), findsOneWidget);
    expect(find.byKey(const Key('week2-layout-grid')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeNotificationService extends NotificationService {
  final List<(String, String)> sentNotifications = [];

  @override
  String get deliveryTargetLabel => 'test notifications';

  @override
  Future<void> initialize() async {}

  @override
  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    sentNotifications.add((title, body));
  }
}
