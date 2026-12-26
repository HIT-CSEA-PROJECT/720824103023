import 'package:material_ui/material_ui.dart';

import '../../data/event_repository.dart';

class EventManagerPage extends StatefulWidget {
  const EventManagerPage({required this.repository, super.key});

  final CampusEventRepository repository;

  @override
  State<EventManagerPage> createState() => _EventManagerPageState();
}

class _EventManagerPageState extends State<EventManagerPage> {
  late Future<List<CampusEventRecord>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    _eventsFuture = widget.repository.readAll();
  }

  void _reloadEvents() {
    setState(() {
      _eventsFuture = widget.repository.readAll();
    });
  }

  Future<void> _openForm([CampusEventRecord? event]) async {
    final savedEvent = await showDialog<CampusEventRecord>(
      context: context,
      builder: (context) => _EventFormDialog(event: event),
    );
    if (savedEvent == null) return;

    try {
      if (savedEvent.id == null) {
        await widget.repository.insert(savedEvent);
      } else {
        await widget.repository.update(savedEvent);
      }
      if (!mounted) return;
      _reloadEvents();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(event == null ? 'Event saved.' : 'Event updated.'),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save event: $error')));
    }
  }

  Future<void> _deleteEvent(CampusEventRecord event) async {
    final id = event.id;
    if (id == null) {
      throw StateError('A saved event must have a database ID.');
    }
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text('Delete "${event.name}" from this device?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm-delete-event'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;

    try {
      await widget.repository.delete(id);
      if (!mounted) return;
      _reloadEvents();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Event deleted.')));
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete event: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('database-event-manager'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Campus events',
                style: TextStyle(
                  color: Color(0xFF183D37),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            FilledButton.icon(
              key: const Key('add-event-button'),
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add event'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Add and maintain event records saved in this app’s local database.',
          style: TextStyle(color: Color(0xFF65766F)),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.storage_outlined, color: Color(0xFF245B52)),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Local storage · records remain after app restart',
                    style: TextStyle(
                      color: Color(0xFF304B42),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('refresh-events-button'),
                  tooltip: 'Reload saved events',
                  onPressed: _reloadEvents,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<CampusEventRecord>>(
          future: _eventsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return _DatabaseStateCard(
                icon: Icons.error_outline,
                message: 'Could not load stored events: ${snapshot.error}',
              );
            }
            final events = snapshot.data;
            if (events == null) {
              return const _DatabaseStateCard(
                icon: Icons.error_outline,
                message: 'The database returned no event list.',
              );
            }
            if (events.isEmpty) {
              return const _DatabaseStateCard(
                icon: Icons.event_note_outlined,
                message: 'No events yet. Add an event to create your first database record.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${events.length} ${events.length == 1 ? 'event' : 'events'} saved',
                  key: const Key('saved-event-count'),
                  style: const TextStyle(
                    color: Color(0xFF65766F),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                for (final event in events)
                  _SavedEventCard(
                    event: event,
                    onEdit: () => _openForm(event),
                    onDelete: () => _deleteEvent(event),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SavedEventCard extends StatelessWidget {
  const _SavedEventCard({
    required this.event,
    required this.onEdit,
    required this.onDelete,
  });

  final CampusEventRecord event;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final id = event.id;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.event_note_outlined, color: Color(0xFF245B52)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    event.name,
                    style: const TextStyle(
                      color: Color(0xFF183D37),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  key: Key('edit-event-$id'),
                  tooltip: 'Edit ${event.name}',
                  onPressed: id == null ? null : onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  key: Key('delete-event-$id'),
                  tooltip: 'Delete ${event.name}',
                  onPressed: id == null ? null : onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                event.description,
                style: const TextStyle(color: Color(0xFF65766F)),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: Color(0xFF65766F),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _formatDate(event.eventDate),
                    style: const TextStyle(
                      color: Color(0xFF65766F),
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  '\$${event.fee.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF245B52),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DatabaseStateCard extends StatelessWidget {
  const _DatabaseStateCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF6A8278), size: 30),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF65766F), height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventFormDialog extends StatefulWidget {
  const _EventFormDialog({this.event});

  final CampusEventRecord? event;

  @override
  State<_EventFormDialog> createState() => _EventFormDialogState();
}

class _EventFormDialogState extends State<_EventFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _feeController;
  late DateTime _eventDate;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _nameController = TextEditingController(text: event?.name ?? '');
    _descriptionController = TextEditingController(
      text: event?.description ?? '',
    );
    _feeController = TextEditingController(
      text: event == null ? '' : event.fee.toStringAsFixed(2),
    );
    _eventDate = event?.eventDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selectedDate != null) {
      setState(() => _eventDate = selectedDate);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      CampusEventRecord(
        id: widget.event?.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        fee: double.parse(_feeController.text.trim()),
        eventDate: DateTime(_eventDate.year, _eventDate.month, _eventDate.day),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.event != null;
    return AlertDialog(
      title: Text(editing ? 'Edit event' : 'Add event'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('event-name-field'),
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Event name',
                    prefixIcon: Icon(Icons.event_outlined),
                  ),
                  validator: (value) => (value?.trim().isNotEmpty ?? false)
                      ? null
                      : 'Enter an event name',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('event-description-field'),
                  controller: _descriptionController,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('event-fee-field'),
                  controller: _feeController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Participation fee',
                    prefixText: '\$ ',
                  ),
                  validator: (value) {
                    final fee = double.tryParse(value?.trim() ?? '');
                    if (fee == null || !fee.isFinite || fee < 0) {
                      return 'Enter a valid fee (0 or more)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  key: const Key('event-date-control'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: const Text('Event date'),
                  subtitle: Text(_formatDate(_eventDate)),
                  trailing: TextButton(
                    key: const Key('choose-event-date'),
                    onPressed: _chooseDate,
                    child: const Text('Choose'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('cancel-event-form'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-event-button'),
          onPressed: _save,
          child: Text(editing ? 'Save changes' : 'Save event'),
        ),
      ],
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
