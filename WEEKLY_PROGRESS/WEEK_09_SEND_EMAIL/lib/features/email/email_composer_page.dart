import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

typedef EmailComposerHandoff = Future<bool> Function(Uri uri);

class EmailComposerPage extends StatefulWidget {
  const EmailComposerPage({this.onHandoff, super.key});

  final EmailComposerHandoff? onHandoff;

  @override
  State<EmailComposerPage> createState() => _EmailComposerPageState();
}

class _EmailComposerPageState extends State<EmailComposerPage> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isOpening = false;
  bool _statusIsError = false;
  String? _statusMessage;

  static final _emailPattern = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$",
  );

  @override
  void dispose() {
    _recipientController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final uri = Uri(
      scheme: 'mailto',
      path: _recipientController.text.trim(),
      queryParameters: {
        if (_subjectController.text.trim().isNotEmpty)
          'subject': _subjectController.text.trim(),
        if (_messageController.text.trim().isNotEmpty)
          'body': _messageController.text.trim(),
      },
    );

    setState(() {
      _isOpening = true;
      _statusMessage = null;
    });

    try {
      final opened = await (widget.onHandoff ?? _openEmailComposer)(uri);
      if (!mounted) return;
      setState(() {
        _isOpening = false;
        _statusIsError = !opened;
        _statusMessage = opened
            ? 'The draft was handed off to an email app. This app did not send the email or verify delivery.'
            : 'No email app accepted the draft. Check that an email app is configured.';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isOpening = false;
        _statusIsError = true;
        _statusMessage = 'Could not open an email app: $error';
      });
    }
  }

  Future<bool> _openEmailComposer(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.platformDefault);

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusIsError
        ? Theme.of(context).colorScheme.error
        : const Color(0xFF245B52);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Compose an email',
                style: TextStyle(
                  color: Color(0xFF183D37),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'The draft is handed to an email application. This app does not send email or confirm delivery.',
                style: TextStyle(color: Color(0xFF65766F), height: 1.4),
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('email-recipient-field'),
                controller: _recipientController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Recipient address',
                  hintText: 'name@example.com',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  final address = value?.trim() ?? '';
                  if (address.isEmpty) return 'Enter a recipient address';
                  if (!_emailPattern.hasMatch(address)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('email-subject-field'),
                controller: _subjectController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  prefixIcon: Icon(Icons.short_text),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('email-message-field'),
                controller: _messageController,
                minLines: 5,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  alignLabelWithHint: true,
                  labelText: 'Message',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const Key('open-email-composer'),
                onPressed: _isOpening ? null : _submit,
                icon: _isOpening
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(
                  _isOpening ? 'Opening email app...' : 'Open email app',
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 14),
                Text(
                  _statusMessage!,
                  key: const Key('email-handoff-status'),
                  style: TextStyle(color: statusColor, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
