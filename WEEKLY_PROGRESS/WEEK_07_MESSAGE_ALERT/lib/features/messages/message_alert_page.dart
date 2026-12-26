import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../notifications/notification_service.dart';
import 'message_receiver.dart';

class MessageAlertPage extends StatefulWidget {
  const MessageAlertPage({
    required this.receiver,
    required this.notificationService,
    super.key,
  });

  final SimulatedMessageReceiver receiver;
  final NotificationService notificationService;

  @override
  State<MessageAlertPage> createState() => _MessageAlertPageState();
}

class _MessageAlertPageState extends State<MessageAlertPage> {
  final _formKey = GlobalKey<FormState>();
  final _senderController = TextEditingController();
  final _bodyController = TextEditingController();
  late final Future<void> _notificationSetup;
  late final StreamSubscription<IncomingMessage> _messageSubscription;
  IncomingMessage? _latestMessage;
  bool _notificationsReady = false;
  bool _alertOpen = false;
  String? _notificationError;
  String? _notificationStatus;

  @override
  void initState() {
    super.initState();
    _messageSubscription = widget.receiver.messages.listen((message) {
      unawaited(_handleIncomingMessage(message));
    });
    _notificationSetup = _initializeNotifications();
  }

  @override
  void dispose() {
    unawaited(_messageSubscription.cancel());
    _senderController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _initializeNotifications() async {
    try {
      await widget.notificationService.initialize();
      if (!mounted) return;
      setState(() {
        _notificationsReady = true;
        _notificationError = null;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _notificationError = 'Platform notifications are unavailable: $error';
      });
    }
  }

  void _simulateIncomingMessage() {
    if (!_formKey.currentState!.validate() || _alertOpen) return;
    widget.receiver.simulateIncomingMessage(
      sender: _senderController.text.trim(),
      body: _bodyController.text.trim(),
    );
  }

  Future<void> _handleIncomingMessage(IncomingMessage message) async {
    if (!mounted) return;
    setState(() {
      _latestMessage = message;
      _alertOpen = true;
      _notificationStatus = null;
    });
    unawaited(_showPlatformNotification(message));
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('incoming-message-alert'),
        icon: const Icon(Icons.mark_email_unread_outlined),
        title: const Text('Incoming message'),
        content: Text('${message.sender}: ${message.body}'),
        actions: [
          TextButton(
            key: const Key('dismiss-incoming-message-alert'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
    if (mounted) setState(() => _alertOpen = false);
  }

  Future<void> _showPlatformNotification(IncomingMessage message) async {
    await _notificationSetup;
    if (!mounted) return;
    if (!_notificationsReady) {
      setState(
        () => _notificationStatus =
            'The in-app alert was shown, but platform notifications are unavailable: '
            '${_notificationError ?? 'the service is not ready.'}',
      );
      return;
    }

    try {
      await widget.notificationService.showNotification(
        title: 'Message from ${message.sender}',
        body: message.body,
      );
      if (!mounted) return;
      setState(() {
        _notificationError = null;
        _notificationStatus =
            'Notification sent to ${widget.notificationService.deliveryTargetLabel}.';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _notificationError = error.toString();
        _notificationStatus =
            'The in-app alert was shown, but the platform notification failed: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('week7-message-alert-page'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.mark_email_unread_outlined,
                      color: Color(0xFF245B52),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Message receiving alert',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF183D37),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Create a test message event to see it received by the app, '
                  'displayed here, and announced with an alert.',
                  style: TextStyle(color: Color(0xFF65766F), height: 1.45),
                ),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        key: const Key('message-sender-field'),
                        controller: _senderController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Sender',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) => (value?.trim().isNotEmpty ?? false)
                            ? null
                            : 'Enter a sender name',
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('message-body-field'),
                        controller: _bodyController,
                        minLines: 2,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Message body',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.message_outlined),
                        ),
                        validator: (value) => (value?.trim().isNotEmpty ?? false)
                            ? null
                            : 'Enter a message',
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const Key('simulate-incoming-message'),
                        onPressed: _alertOpen ? null : _simulateIncomingMessage,
                        icon: const Icon(Icons.mark_email_unread_outlined),
                        label: const Text('Simulate incoming message'),
                      ),
                    ],
                  ),
                ),
                if (_notificationStatus != null) ...[
                  const SizedBox(height: 14),
                  _MessageStatus(
                    key: const Key('message-notification-status'),
                    text: _notificationStatus!,
                    isError: _notificationError != null,
                  ),
                ] else if (_notificationError != null) ...[
                  const SizedBox(height: 14),
                  _MessageStatus(
                    key: const Key('message-notification-status'),
                    text: _notificationError!,
                    isError: true,
                  ),
                ],
                if (_latestMessage case final message?) ...[
                  const SizedBox(height: 16),
                  _ReceivedMessageCard(message: message),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Simulation only: this app-level event is not an SMS message. '
              'Neither Chrome nor this Android build reads incoming SMS. '
              'A platform/browser notification is attempted only with the '
              'relevant notification permission; the in-app alert remains visible.',
              style: TextStyle(color: Color(0xFF65766F), height: 1.45),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceivedMessageCard extends StatelessWidget {
  const _ReceivedMessageCard({required this.message});

  final IncomingMessage message;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('received-message-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF5F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Received from ${message.sender}',
            style: const TextStyle(
              color: Color(0xFF245B52),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          SelectableText(
            message.body,
            style: const TextStyle(color: Color(0xFF183D37), height: 1.45),
          ),
          const SizedBox(height: 8),
          Text(
            'Received: ${message.receivedAt.toLocal()}',
            style: const TextStyle(color: Color(0xFF65766F), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MessageStatus extends StatelessWidget {
  const _MessageStatus({
    required this.text,
    required this.isError,
    super.key,
  });

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final foreground = isError
        ? const Color(0xFF9B2C2C)
        : const Color(0xFF245B52);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFFFF1F0) : const Color(0xFFEDF5F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: foreground, height: 1.4)),
    );
  }
}
