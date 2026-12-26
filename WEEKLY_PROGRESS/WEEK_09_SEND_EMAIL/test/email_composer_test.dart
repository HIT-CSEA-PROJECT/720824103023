import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week_09_send_email/features/email/email_composer_page.dart';

void main() {
  testWidgets('requires a valid recipient before handing off a draft', (
    tester,
  ) async {
    var handoffCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmailComposerPage(
            onHandoff: (uri) async {
              handoffCount++;
              return true;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-email-composer')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a recipient address'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('email-recipient-field')),
      'not-an-email',
    );
    await tester.tap(find.byKey(const Key('open-email-composer')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(handoffCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('passes mailto recipient, subject, and body to the handoff', (
    tester,
  ) async {
    Uri? handedOff;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmailComposerPage(
            onHandoff: (uri) async {
              handedOff = uri;
              return true;
            },
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('email-recipient-field')),
      'finance@example.edu',
    );
    await tester.enterText(
      find.byKey(const Key('email-subject-field')),
      'Event fee update',
    );
    await tester.enterText(
      find.byKey(const Key('email-message-field')),
      'Hello, students!',
    );
    await tester.tap(find.byKey(const Key('open-email-composer')));
    await tester.pumpAndSettle();

    expect(handedOff?.scheme, 'mailto');
    expect(handedOff?.path, 'finance@example.edu');
    expect(handedOff?.queryParameters, {
      'subject': 'Event fee update',
      'body': 'Hello, students!',
    });
    expect(
      find.textContaining('did not send the email or verify delivery'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports when no email app accepts the draft', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmailComposerPage(onHandoff: (uri) async => false),
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const Key('email-recipient-field')),
      'finance@example.edu',
    );
    await tester.tap(find.byKey(const Key('open-email-composer')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No email app accepted the draft. Check that an email app is configured.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
