import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart' show Database;
import 'package:sembast/sembast_memory.dart' as sembast_memory;
import 'package:week_09_send_email/features/background_tasks/background_task_runner.dart';
import 'package:week_09_send_email/features/background_tasks/multithreading_page.dart';
import 'package:week_09_send_email/features/location/location_service.dart';
import 'package:week_09_send_email/features/messages/message_receiver.dart';
import 'package:week_09_send_email/features/notifications/notification_manager_page.dart';
import 'package:week_09_send_email/features/notifications/notification_service.dart';
import 'package:week_09_send_email/features/rss/rss_feed.dart';
import 'package:week_09_send_email/features/rss/rss_feed_repository.dart';
import 'package:week_09_send_email/main.dart';

Future<Database> _createTestDatabase() =>
    sembast_memory.newDatabaseFactoryMemory().openDatabase('widget-test.db');

Finder _navigationDestination(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is NavigationRail || widget is NavigationBar,
  ),
  matching: find.text(label),
);

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('login-username')), 'admin');
  await tester.enterText(find.byKey(const Key('login-password')), 'campus123');
  await tester.tap(find.byKey(const Key('sign-in-button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('background task reports progress and a result', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MultiThreadingPage(
            runner: BackgroundTaskRunner(useWebStrategy: true),
            iterations: 250000,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('start-background-task')));
    await tester.pumpAndSettle();

    expect(find.text('250000 / 250000 iterations'), findsOneWidget);
    expect(find.byKey(const Key('background-task-result')), findsOneWidget);
    expect(find.byKey(const Key('background-task-error')), findsNothing);
    expect(tester.takeException(), isNull);
  });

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

  testWidgets('Week 5 background task is reachable from dashboard', (
    tester,
  ) async {
    final database = await _createTestDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      CampusEventApp(databaseFuture: Future.value(database)),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    await tester.tap(_navigationDestination('Tasks'));
    await tester.pumpAndSettle();

    expect(find.text('Multi-threading'), findsOneWidget);
    expect(find.byKey(const Key('week5-multithreading-page')), findsOneWidget);
    expect(find.byKey(const Key('task-execution-mode')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile navigation reaches the background task section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = await _createTestDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      CampusEventApp(databaseFuture: Future.value(database)),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    final tasksDestination = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Tasks'),
    );
    await tester.ensureVisible(tasksDestination);
    await tester.tap(tasksDestination);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('week5-multithreading-page')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short wide screens avoid overflowing the eight-item rail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 420);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = await _createTestDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      CampusEventApp(databaseFuture: Future.value(database)),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Location'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('week6-location-page')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('requests permission before reading the current location', () async {
    final gateway = _FakeLocationGateway(
      permission: LocationPermission.denied,
      requestedPermission: LocationPermission.whileInUse,
    );

    final result = await LocationService(gateway: gateway).getCurrentLocation();

    expect(result.latitude, 12.345678);
    expect(result.longitude, 76.543210);
    expect(gateway.permissionRequests, 1);
    expect(gateway.locationRequests, 1);
  });

  test(
    'stops and explains when device location services are disabled',
    () async {
      final gateway = _FakeLocationGateway(serviceEnabled: false);

      await expectLater(
        LocationService(gateway: gateway).getCurrentLocation(),
        throwsA(
          isA<LocationAccessException>().having(
            (error) => error.message,
            'message',
            contains('turned off'),
          ),
        ),
      );
      expect(gateway.permissionChecks, 0);
      expect(gateway.locationRequests, 0);
    },
  );

  test('does not fetch a location after the user denies permission', () async {
    final gateway = _FakeLocationGateway(
      permission: LocationPermission.denied,
      requestedPermission: LocationPermission.denied,
    );

    await expectLater(
      LocationService(gateway: gateway).getCurrentLocation(),
      throwsA(
        isA<LocationAccessException>().having(
          (error) => error.message,
          'message',
          contains('permission was denied'),
        ),
      ),
    );
    expect(gateway.permissionRequests, 1);
    expect(gateway.locationRequests, 0);
  });

  testWidgets('location destination displays coordinates from the provider', (
    tester,
  ) async {
    final database = await _createTestDatabase();
    addTearDown(database.close);
    final locationGateway = _FakeLocationGateway(
      permission: LocationPermission.whileInUse,
    );
    await tester.pumpWidget(
      CampusEventApp(
        databaseFuture: Future.value(database),
        locationService: LocationService(gateway: locationGateway),
      ),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    await tester.tap(_navigationDestination('Location'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('week6-location-page')), findsOneWidget);

    await tester.tap(find.byKey(const Key('get-current-location')));
    await tester.pumpAndSettle();

    expect(find.text('12.345678'), findsOneWidget);
    expect(find.text('76.543210'), findsOneWidget);
    expect(find.byKey(const Key('location-result')), findsOneWidget);
    expect(find.byKey(const Key('location-error')), findsNothing);
    expect(locationGateway.locationRequests, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('message destination displays a received-message alert', (
    tester,
  ) async {
    final database = await _createTestDatabase();
    addTearDown(database.close);
    final receiver = SimulatedMessageReceiver();
    addTearDown(receiver.dispose);
    final notificationService = _FakeNotificationService();
    await tester.pumpWidget(
      CampusEventApp(
        databaseFuture: Future.value(database),
        notificationService: notificationService,
        messageReceiver: receiver,
      ),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    await tester.tap(_navigationDestination('Messages'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('week7-message-alert-page')), findsOneWidget);

    await tester.tap(find.byKey(const Key('simulate-incoming-message')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a sender name'), findsOneWidget);
    expect(find.text('Enter a message'), findsOneWidget);
    expect(notificationService.sentNotifications, isEmpty);

    await tester.enterText(
      find.byKey(const Key('message-sender-field')),
      'Campus Events',
    );
    await tester.enterText(
      find.byKey(const Key('message-body-field')),
      'The event schedule has changed.',
    );
    await tester.tap(find.byKey(const Key('simulate-incoming-message')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('incoming-message-alert')), findsOneWidget);
    expect(find.text('Incoming message'), findsOneWidget);
    expect(find.byKey(const Key('received-message-card')), findsOneWidget);
    expect(notificationService.sentNotifications, [
      ('Message from Campus Events', 'The event schedule has changed.'),
    ]);

    await tester.tap(find.byKey(const Key('dismiss-incoming-message-alert')));
    await tester.pumpAndSettle();
    expect(
      find.text('Notification sent to test notifications.'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Neither Chrome nor this Android build reads incoming SMS.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Week 8 RSS feed is reachable from the dependent dashboard', (
    tester,
  ) async {
    final database = await _createTestDatabase();
    addTearDown(database.close);
    final source = _FakeRssFeedSource();
    await tester.pumpWidget(
      CampusEventApp(
        databaseFuture: Future.value(database),
        rssFeedSource: source,
      ),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    await tester.tap(_navigationDestination('RSS Feed'));
    await tester.pumpAndSettle();

    expect(find.text('Campus Tech Updates'), findsOneWidget);
    expect(find.textContaining('Week 8 RSS feed'), findsOneWidget);
    expect(source.fetchCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Week 9 email composer is reachable and hands off a draft', (
    tester,
  ) async {
    final database = await _createTestDatabase();
    addTearDown(database.close);
    Uri? handedOff;
    await tester.pumpWidget(
      CampusEventApp(
        databaseFuture: Future.value(database),
        emailHandoff: (uri) async {
          handedOff = uri;
          return true;
        },
      ),
    );
    await tester.pumpAndSettle();
    await _signIn(tester);

    final emailDestination = _navigationDestination('Email');
    await tester.ensureVisible(emailDestination);
    await tester.tap(emailDestination);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('email-recipient-field')),
      'finance@example.edu',
    );
    await tester.enterText(
      find.byKey(const Key('email-subject-field')),
      'Event fee reminder',
    );
    await tester.enterText(
      find.byKey(const Key('email-message-field')),
      'Please review the campus event fee.',
    );
    final openComposerButton = find.byKey(const Key('open-email-composer'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(openComposerButton);
    await tester.pumpAndSettle();

    expect(handedOff?.scheme, 'mailto');
    expect(handedOff?.path, 'finance@example.edu');
    expect(handedOff?.queryParameters['subject'], 'Event fee reminder');
    expect(
      find.textContaining('did not send the email or verify delivery'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

class _FakeRssFeedSource implements RssFeedSource {
  int fetchCount = 0;

  @override
  Future<RssFeed> fetchFeed() async {
    fetchCount++;
    return const RssFeed(title: 'Campus Tech Updates', items: []);
  }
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

class _FakeLocationGateway implements LocationGateway {
  _FakeLocationGateway({
    this.serviceEnabled = true,
    this.permission = LocationPermission.whileInUse,
    this.requestedPermission = LocationPermission.whileInUse,
  });

  final bool serviceEnabled;
  final LocationPermission permission;
  final LocationPermission requestedPermission;
  int permissionChecks = 0;
  int permissionRequests = 0;
  int locationRequests = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async {
    permissionChecks++;
    return permission;
  }

  @override
  Future<LocationPermission> requestPermission() async {
    permissionRequests++;
    return requestedPermission;
  }

  @override
  Future<LocationFix> getCurrentLocation() async {
    locationRequests++;
    return LocationFix(
      latitude: 12.345678,
      longitude: 76.543210,
      accuracyMeters: 8.5,
      timestamp: DateTime.utc(2026, 12, 1),
    );
  }
}
