import 'package:material_ui/material_ui.dart';

import 'notification_service.dart';

class NotificationManagerPage extends StatefulWidget {
  const NotificationManagerPage({required this.service, super.key});

  final NotificationService service;

  @override
  State<NotificationManagerPage> createState() =>
      _NotificationManagerPageState();
}

class _NotificationManagerPageState extends State<NotificationManagerPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  bool _ready = false;
  bool _sending = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _initializeService() async {
    try {
      await widget.service.initialize();
      if (!mounted) return;
      setState(() {
        _ready = true;
        _errorMessage = null;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not initialize notifications: $error';
      });
    }
  }

  Future<void> _sendNotification() async {
    if (!_formKey.currentState!.validate() || !_ready || _sending) return;
    setState(() {
      _sending = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await widget.service.showNotification(
        title: _titleController.text.trim(),
        body: _messageController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _successMessage =
            'Notification sent to ${widget.service.deliveryTargetLabel}.';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not show notification: $error';
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final targetLabel = widget.service.deliveryTargetLabel;
    return Column(
      key: const Key('notification-manager'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Send a local notification',
          style: TextStyle(
            color: Color(0xFF183D37),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Create an alert for this device using $targetLabel.',
          style: const TextStyle(color: Color(0xFF65766F)),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('notification-title-field'),
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Notification title',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) => (value?.trim().isNotEmpty ?? false)
                        ? null
                        : 'Enter a notification title',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('notification-message-field'),
                    controller: _messageController,
                    minLines: 2,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.message_outlined),
                    ),
                    validator: (value) => (value?.trim().isNotEmpty ?? false)
                        ? null
                        : 'Enter a notification message',
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    key: const Key('send-notification-button'),
                    onPressed: _ready && !_sending ? _sendNotification : null,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.notifications_active_outlined),
                    label: Text(
                      _sending ? 'Sending...' : 'Request permission and send',
                    ),
                  ),
                  if (!_ready && _errorMessage == null) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    const Text(
                      'Preparing notification service...',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF65766F)),
                    ),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    _StatusMessage(
                      key: const Key('notification-error'),
                      message: _errorMessage!,
                      isError: true,
                    ),
                  ],
                  if (_successMessage != null) ...[
                    const SizedBox(height: 12),
                    _StatusMessage(
                      key: const Key('notification-success'),
                      message: _successMessage!,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Platform behavior',
                  style: TextStyle(
                    color: Color(0xFF183D37),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  targetLabel == 'Chrome browser notifications'
                      ? 'Chrome uses this site’s browser notification permission. '
                            'The permission prompt is requested only after you press '
                            'the send button; the alert is a browser notification, '
                            'not an Android notification or a push-message service.'
                      : 'Android uses the Campus Event Alerts notification channel. '
                            'On Android 13 and newer, the notification permission '
                            'prompt is requested only after you press the send button.',
                  style: const TextStyle(
                    color: Color(0xFF65766F),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({
    required this.message,
    this.isError = false,
    super.key,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? const Color(0xFF9B2C2C) : const Color(0xFF245B52);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFFFF1F0) : const Color(0xFFEDF5F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        key: const Key('notification-status-message'),
        style: TextStyle(color: color),
      ),
    );
  }
}
