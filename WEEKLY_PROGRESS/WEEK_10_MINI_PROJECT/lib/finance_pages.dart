import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'api_service.dart';
import 'finance_store.dart';

const _purple = Color(0xFF6846C7);
const _ink = Color(0xFF25164A);
const _background = Color(0xFFF8F7FF);

String money(num amount) => '₹${amount.toStringAsFixed(2)}';

String shortDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String paymentStatusLabel(PaymentStatus status) {
  switch (status) {
    case PaymentStatus.paid:
      return 'Paid';
    case PaymentStatus.pending:
      return 'Pending';
    case PaymentStatus.failed:
      return 'Failed';
    case PaymentStatus.verificationPending:
      return 'Verification pending';
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) {
        final store = financeStore;
        final balance = store.totalCollected - store.totalExpenses;
        final navigation = <_DashboardDestination>[
          _DashboardDestination(
            'Class Management',
            'View students by academic class',
            Icons.groups_outlined,
            const ClassManagementPage(),
          ),
          _DashboardDestination(
            'Student Management',
            'Add, find and update student records',
            Icons.people_alt_outlined,
            const StudentManagementPage(),
          ),
          _DashboardDestination(
            'Event Management',
            'Create events and set participation fees',
            Icons.event_outlined,
            const EventManagementPage(),
          ),
          _DashboardDestination(
            'Payment Collection',
            'Record fees and review payment status',
            Icons.payments_outlined,
            const PaymentCollectionPage(),
          ),
          _DashboardDestination(
            'Expense Management',
            'Track event costs and receipts',
            Icons.receipt_long_outlined,
            const ExpenseManagementPage(),
          ),
          _DashboardDestination(
            'Financial Reports',
            'Review collection and expense totals',
            Icons.bar_chart_outlined,
            const FinancialReportsPage(),
          ),
        ];

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            title: const Text('Campus Event Pro'),
            actions: [
              IconButton(
                tooltip: 'Log out',
                onPressed: () async {
                  await onLogout();
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Welcome, Admin',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text('Finance Department overview'),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 700 ? 4 : 2;
                    return GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: columns == 4 ? 1.1 : 1.15,
                      children: [
                        _SummaryCard(
                          title: 'Total collection',
                          value: money(store.totalCollected),
                          icon: Icons.savings_outlined,
                          color: const Color(0xFF16845B),
                        ),
                        _SummaryCard(
                          title: 'Total expenses',
                          value: money(store.totalExpenses),
                          icon: Icons.receipt_long_outlined,
                          color: const Color(0xFFE18A21),
                        ),
                        _SummaryCard(
                          title: 'Pending amount',
                          value: money(store.pendingAmount),
                          icon: Icons.pending_actions,
                          color: const Color(0xFFD04B5B),
                        ),
                        _SummaryCard(
                          title: 'Remaining balance',
                          value: money(balance),
                          icon: Icons.account_balance_wallet_outlined,
                          color: _purple,
                        ),
                        _SummaryCard(
                          title: 'Total students',
                          value: '${store.activeStudents.length}',
                          icon: Icons.people_outline,
                          color: const Color(0xFF3079B9),
                        ),
                        _SummaryCard(
                          title: 'Total events',
                          value: '${store.events.length}',
                          icon: Icons.event_available_outlined,
                          color: const Color(0xFF7654C8),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Management',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                for (final item in navigation)
                  Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFEDE7F6),
                        child: Icon(item.icon, color: _purple),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(item.subtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => item.page),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DashboardDestination {
  const _DashboardDestination(this.title, this.subtitle, this.icon, this.page);

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget page;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClassManagementPage extends StatelessWidget {
  const ClassManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(title: const Text('Class Management')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final year in academicYears) ...[
              Text(
                year,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final className in classesByYear[year]!)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFEDE7F6),
                      child: Icon(Icons.groups_outlined, color: _purple),
                    ),
                    title: Text(className),
                    subtitle: Text(
                      '${financeStore.studentsFor(year, className).length} students • $year',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StudentManagementPage(
                          year: year,
                          className: className,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class StudentManagementPage extends StatefulWidget {
  const StudentManagementPage({super.key, this.year, this.className});

  final String? year;
  final String? className;

  @override
  State<StudentManagementPage> createState() => _StudentManagementPageState();
}

class _StudentManagementPageState extends State<StudentManagementPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor([Student? student]) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => StudentEditorPage(
          student: student,
          initialYear: widget.year,
          initialClass: widget.className,
        ),
      ),
    );
  }

  Future<void> _archive(Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove student?'),
        content: Text(
          'Remove ${student.name} from active student lists? Existing payment '
          'records will remain in the local ledger.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      try {
        await financeStore.archiveStudent(student.id);
        if (mounted) showMessage(context, 'Student removed from active lists.');
      } on ApiException catch (error) {
        if (mounted) showMessage(context, error.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.className == null
        ? 'Student Management'
        : '${widget.className} Students';
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) {
        final students = financeStore.activeStudents.where((student) {
          final matchesClass =
              (widget.year == null || student.year == widget.year) &&
              (widget.className == null ||
                  student.className == widget.className);
          final search = _query.toLowerCase();
          return matchesClass &&
              (student.name.toLowerCase().contains(search) ||
                  student.registerNumber.toLowerCase().contains(search));
        }).toList()..sort((a, b) => a.name.compareTo(b.name));

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(title: Text(title)),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openEditor,
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add student'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search name or register number',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                  onChanged: (value) => setState(() => _query = value.trim()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Total students: ${students.length}'),
                ),
              ),
              Expanded(
                child: students.isEmpty
                    ? const Center(
                        child: Text(
                          'No students found. Add a student to begin.',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return Card(
                            color: Colors.white,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFEDE7F6),
                                child: Text(
                                  student.name.isEmpty
                                      ? '?'
                                      : student.name[0].toUpperCase(),
                                ),
                              ),
                              title: Text(student.name),
                              subtitle: Text(
                                '${student.registerNumber} • ${student.year} • ${student.className}',
                              ),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      StudentHistoryPage(student: student),
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (action) {
                                  if (action == 'edit') _openEditor(student);
                                  if (action == 'history') {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => StudentHistoryPage(
                                          student: student,
                                        ),
                                      ),
                                    );
                                  }
                                  if (action == 'remove') _archive(student);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'history',
                                    child: Text('Payment history'),
                                  ),
                                  PopupMenuItem(
                                    value: 'remove',
                                    child: Text('Remove'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class StudentEditorPage extends StatefulWidget {
  const StudentEditorPage({
    super.key,
    this.student,
    this.initialYear,
    this.initialClass,
  });

  final Student? student;
  final String? initialYear;
  final String? initialClass;

  @override
  State<StudentEditorPage> createState() => _StudentEditorPageState();
}

class _StudentEditorPageState extends State<StudentEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _registerController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late String _year;
  late String _className;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student?.name);
    _registerController = TextEditingController(
      text: widget.student?.registerNumber,
    );
    _emailController = TextEditingController(text: widget.student?.email);
    _phoneController = TextEditingController(text: widget.student?.phoneNumber);
    _year = widget.student?.year ?? widget.initialYear ?? academicYears.first;
    _className = widget.student?.className ?? widget.initialClass ?? 'CSE-A';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _registerController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await financeStore.saveStudent(
        id: widget.student?.id,
        name: _nameController.text,
        registerNumber: _registerController.text,
        year: _year,
        className: _className,
        email: _emailController.text,
        phoneNumber: _phoneController.text,
      );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } on ArgumentError catch (error) {
      if (mounted) showMessage(context, error.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final classes = classesByYear[_year]!;
    if (!classes.contains(_className)) _className = classes.first;
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: Text(widget.student == null ? 'Add Student' : 'Edit Student'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Student name'),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _registerController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Register number'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a register number'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email (optional)'),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isNotEmpty &&
                    !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number (optional)',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _year,
              decoration: const InputDecoration(labelText: 'Academic year'),
              items: academicYears
                  .map(
                    (year) => DropdownMenuItem(value: year, child: Text(year)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _year = value;
                  _className = classesByYear[value]!.first;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('student-class-$_year-$_className'),
              initialValue: _className,
              decoration: const InputDecoration(labelText: 'Class'),
              items: classes
                  .map(
                    (className) => DropdownMenuItem(
                      value: className,
                      child: Text(className),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _className = value);
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save student'),
            ),
          ],
        ),
      ),
    );
  }
}

class StudentHistoryPage extends StatelessWidget {
  const StudentHistoryPage({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) {
        final records =
            financeStore.payments
                .where((payment) => payment.studentId == student.id)
                .toList()
              ..sort((a, b) => b.date.compareTo(a.date));
        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(title: const Text('Payment History')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: Colors.white,
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(student.name),
                  subtitle: Text(
                    '${student.registerNumber} • ${student.year} • ${student.className}',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (records.isEmpty)
                const Center(child: Text('No payment history yet.')),
              for (final payment in records)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(
                      financeStore.eventById(payment.eventId)?.name ??
                          'Archived event',
                    ),
                    subtitle: Text(
                      '${shortDate(payment.date)} • ${payment.method} • '
                      '${paymentStatusLabel(payment.status)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(money(payment.amount)),
                        if (payment.id != null)
                          PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value != 'delete') return;
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete transaction?'),
                                  content: const Text(
                                    'Remove this payment record from the ledger?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true && context.mounted) {
                                try {
                                  await financeStore.deletePayment(payment.id!);
                                  if (context.mounted) {
                                    showMessage(
                                      context,
                                      'Transaction deleted.',
                                    );
                                  }
                                } on ApiException catch (error) {
                                  if (context.mounted) {
                                    showMessage(context, error.message);
                                  }
                                }
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class EventManagementPage extends StatelessWidget {
  const EventManagementPage({super.key});

  Future<void> _deleteEvent(BuildContext context, CampusEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text(
          'Delete ${event.name}? Events with payments or expenses cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await financeStore.deleteEvent(event.id);
      if (context.mounted) showMessage(context, 'Event deleted.');
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, error.message);
    }
  }

  Future<void> _openEditor(BuildContext context, [CampusEvent? event]) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => EventEditorPage(event: event)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(title: const Text('Event Management')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openEditor(context),
          icon: const Icon(Icons.add),
          label: const Text('Create event'),
        ),
        body: financeStore.events.isEmpty
            ? const Center(
                child: Text('No events yet. Create an event to get started.'),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                itemCount: financeStore.events.length,
                itemBuilder: (context, index) {
                  final event = financeStore.events[index];
                  return Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFEDE7F6),
                        child: Icon(Icons.event, color: _purple),
                      ),
                      title: Text(event.name),
                      subtitle: Text(
                        '${event.year} • ${shortDate(event.date)}\n'
                        '${event.status} • Fee ${money(event.fee)} • '
                        'Budget ${money(event.budget)}',
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') _openEditor(context, event);
                          if (value == 'delete') _deleteEvent(context, event);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class EventEditorPage extends StatefulWidget {
  const EventEditorPage({super.key, this.event});

  final CampusEvent? event;

  @override
  State<EventEditorPage> createState() => _EventEditorPageState();
}

class _EventEditorPageState extends State<EventEditorPage> {
  static const _eventStatuses = [
    'Upcoming',
    'In Progress',
    'Completed',
    'Cancelled',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _feeController;
  late final TextEditingController _budgetController;
  late String _year;
  late String _status;
  late DateTime _date;
  late Set<String> _selectedClasses;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _nameController = TextEditingController(text: event?.name);
    _descriptionController = TextEditingController(text: event?.description);
    _feeController = TextEditingController(text: event?.fee.toString() ?? '');
    _budgetController = TextEditingController(
      text: event?.budget.toString() ?? '',
    );
    _year = event?.year ?? academicYears.first;
    _status = event?.status ?? _eventStatuses.first;
    _date = event?.date ?? DateTime.now();
    _selectedClasses = event == null
        ? <String>{}
        : Set<String>.of(event.classes);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _feeController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  double? _amount(String value) {
    final parsed = double.tryParse(value.trim());
    if (parsed == null || !parsed.isFinite || parsed < 0) return null;
    return parsed;
  }

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClasses.isEmpty) {
      showMessage(context, 'Choose at least one participating class.');
      return;
    }
    try {
      await financeStore.saveEvent(
        id: widget.event?.id,
        name: _nameController.text,
        description: _descriptionController.text,
        date: _date,
        year: _year,
        fee: _amount(_feeController.text)!,
        budget: _amount(_budgetController.text)!,
        classes: _selectedClasses.toList(),
        status: _status,
      );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } on ArgumentError catch (error) {
      if (mounted) showMessage(context, error.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final classOptions = classesByYear[_year]!;
    _selectedClasses.removeWhere((value) => !classOptions.contains(value));
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: Text(widget.event == null ? 'Create Event' : 'Edit Event'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Event name'),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _year,
              decoration: const InputDecoration(labelText: 'Academic year'),
              items: academicYears
                  .map(
                    (year) => DropdownMenuItem(value: year, child: Text(year)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _year = value;
                  _selectedClasses.clear();
                });
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Event date: ${shortDate(_date)}'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Event status'),
              items: _eventStatuses
                  .map(
                    (status) =>
                        DropdownMenuItem(value: status, child: Text(status)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _feeController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Participation fee',
                prefixText: '₹ ',
              ),
              validator: (value) => value == null || _amount(value) == null
                  ? 'Enter a non-negative amount'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _budgetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Event budget',
                prefixText: '₹ ',
              ),
              validator: (value) => value == null || _amount(value) == null
                  ? 'Enter a non-negative amount'
                  : null,
            ),
            const SizedBox(height: 20),
            Text(
              'Participating classes • $_year',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            for (final className in classOptions)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _selectedClasses.contains(className),
                title: Text(className),
                onChanged: (selected) => setState(() {
                  if (selected == true) {
                    _selectedClasses.add(className);
                  } else {
                    _selectedClasses.remove(className);
                  }
                }),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save event'),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentCollectionPage extends StatefulWidget {
  const PaymentCollectionPage({super.key});

  @override
  State<PaymentCollectionPage> createState() => _PaymentCollectionPageState();
}

class _PaymentCollectionPageState extends State<PaymentCollectionPage> {
  int? _eventId;
  String? _className;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) {
        final store = financeStore;
        if (_eventId != null &&
            !store.events.any((event) => event.id == _eventId)) {
          _eventId = null;
          _className = null;
        }
        final event = _eventId == null ? null : store.eventById(_eventId!);
        final availableClasses = event?.classes ?? const <String>[];
        if (event != null &&
            (_className == null || !availableClasses.contains(_className))) {
          _className = availableClasses.isEmpty ? null : availableClasses.first;
        }
        final participants =
            event == null || _className == null
                  ? <Student>[]
                  : store
                        .participantsFor(event)
                        .where((student) => student.className == _className)
                        .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        final collected = event == null ? 0.0 : store.collectedFor(event);
        final expected = event == null ? 0.0 : store.expectedFor(event);
        final pending = (expected - collected).clamp(0, double.infinity);
        final percent = expected <= 0
            ? 0.0
            : (collected / expected * 100).clamp(0, 100).toDouble();

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(title: const Text('Payment Collection')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: const Color(0xFFFFF3DB),
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'Cash entries are recorded as paid by the admin. Online '
                    'entries stay in Verification pending until a gateway '
                    'confirms them; no gateway is connected in this demo.',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (store.events.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Create an event before recording payments.'),
                )
              else ...[
                DropdownButtonFormField<int>(
                  initialValue: _eventId,
                  decoration: const InputDecoration(labelText: 'Event'),
                  items: store.events
                      .map(
                        (event) => DropdownMenuItem(
                          value: event.id,
                          child: Text(event.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() {
                    _eventId = value;
                    _className = null;
                  }),
                ),
                const SizedBox(height: 12),
                if (event != null) ...[
                  DropdownButtonFormField<String>(
                    key: ValueKey('payment-class-$_eventId-$_className'),
                    initialValue: _className,
                    decoration: const InputDecoration(labelText: 'Class'),
                    items: availableClasses
                        .map(
                          (name) =>
                              DropdownMenuItem(value: name, child: Text(name)),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _className = value),
                  ),
                  const SizedBox(height: 12),
                  _InfoPanel(
                    items: [
                      ('Students', '${store.participantsFor(event).length}'),
                      ('Expected', money(expected)),
                      ('Collected', money(collected)),
                      ('Pending', money(pending)),
                    ],
                    progress: percent / 100,
                    progressLabel: '${percent.toStringAsFixed(0)}% collected',
                  ),
                  const SizedBox(height: 8),
                  for (final student in participants)
                    _PaymentStudentCard(
                      event: event,
                      student: student,
                      payment: store.paymentFor(event.id, student.id),
                    ),
                  if (participants.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No active students are enrolled in this class.',
                      ),
                    ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PaymentStudentCard extends StatelessWidget {
  const _PaymentStudentCard({
    required this.event,
    required this.student,
    required this.payment,
  });

  final CampusEvent event;
  final Student student;
  final StudentPayment? payment;

  @override
  Widget build(BuildContext context) {
    final status = payment?.status ?? PaymentStatus.pending;
    final isPaid = status == PaymentStatus.paid;
    final hasReceipt = payment?.receiptNumber.isNotEmpty ?? false;
    final canRecord =
        status == PaymentStatus.pending ||
        status == PaymentStatus.failed ||
        status == PaymentStatus.verificationPending;
    return Card(
      color: Colors.white,
      child: ListTile(
        title: Text(student.name),
        subtitle: Text(
          '${student.registerNumber} • ${paymentStatusLabel(status)}'
          '${payment == null ? '' : ' • ${money(payment!.amount)}'}'
          '${payment == null ? '' : ' • ${shortDate(payment!.date)}'}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isPaid || hasReceipt)
              IconButton(
                tooltip: 'View receipt',
                icon: const Icon(Icons.receipt_outlined, color: _purple),
                onPressed: () => _showReceipt(context, payment!),
              ),
            if (canRecord)
              TextButton(
                onPressed: () =>
                    _openPaymentEntry(context, event, student, payment),
                child: Text(payment == null ? 'Record' : 'Update'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPaymentEntry(
    BuildContext context,
    CampusEvent event,
    Student student,
    StudentPayment? existing,
  ) async {
    final result = await showDialog<_PaymentEntryResult>(
      context: context,
      builder: (_) => _PaymentEntryDialog(event: event, existing: existing),
    );
    if (result == null || !context.mounted) return;
    try {
      await financeStore.recordPayment(
        eventId: event.id,
        studentId: student.id,
        amount: result.amount,
        date: result.date,
        method: result.method,
        classViceName: result.classViceName,
        transactionReference: result.transactionReference,
      );
      if (!context.mounted) return;
      final payment = financeStore.paymentFor(event.id, student.id);
      if (payment == null) {
        showMessage(context, 'Payment was saved, but could not be reloaded.');
      } else if (payment.status == PaymentStatus.paid) {
        _showReceipt(context, payment);
      } else {
        showMessage(
          context,
          'Payment saved as verification pending; it is not counted as collected.',
        );
      }
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, error.message);
    }
  }

  void _showReceipt(BuildContext context, StudentPayment payment) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment receipt'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Receipt: ${payment.receiptNumber}'),
            Text('Student: ${student.name}'),
            Text('Register no: ${student.registerNumber}'),
            Text('Event: ${event.name}'),
            Text('Amount: ${money(payment.amount)}'),
            Text('Date: ${shortDate(payment.date)}'),
            Text('Method: ${payment.method}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _PaymentEntryResult {
  const _PaymentEntryResult({
    required this.amount,
    required this.date,
    required this.method,
    required this.classViceName,
    this.transactionReference,
  });

  final double amount;
  final DateTime date;
  final String method;
  final String classViceName;
  final String? transactionReference;
}

class _PaymentEntryDialog extends StatefulWidget {
  const _PaymentEntryDialog({required this.event, this.existing});

  final CampusEvent event;
  final StudentPayment? existing;

  @override
  State<_PaymentEntryDialog> createState() => _PaymentEntryDialogState();
}

class _PaymentEntryDialogState extends State<_PaymentEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  final _classViceController = TextEditingController();
  final _transactionController = TextEditingController();
  late DateTime _date;
  late String _method;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: (widget.event.fee - (widget.existing?.amount ?? 0)).toString(),
    );
    _date = widget.existing?.date ?? DateTime.now();
    _method = widget.existing?.method == 'Online' ? 'Online' : 'Cash';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _classViceController.dispose();
    _transactionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Record payment'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amountController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Payment installment',
                prefixText: '₹ ',
              ),
              validator: (value) {
                final amount = value == null
                    ? null
                    : double.tryParse(value.trim());
                if (amount == null || !amount.isFinite || amount <= 0) {
                  return 'Enter an amount greater than zero';
                }
                final remaining =
                    widget.event.fee - (widget.existing?.amount ?? 0);
                if (amount > remaining) {
                  return 'Cannot exceed the remaining participation fee';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _classViceController,
              decoration: const InputDecoration(labelText: 'Class Vice name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter the Class Vice name'
                  : null,
            ),
            if (_method == 'Online') ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _transactionController,
                decoration: const InputDecoration(
                  labelText: 'Gateway transaction reference',
                ),
                validator: (value) =>
                    _method == 'Online' &&
                        (value == null || value.trim().isEmpty)
                    ? 'Enter the gateway transaction reference'
                    : null,
              ),
            ],
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _method,
              decoration: const InputDecoration(labelText: 'Payment method'),
              items: const [
                DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                DropdownMenuItem(value: 'Online', child: Text('Online')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _method = value);
              },
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (date != null) setState(() => _date = date);
              },
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Payment date: ${shortDate(_date)}'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _PaymentEntryResult(
                amount: double.parse(_amountController.text.trim()),
                date: _date,
                method: _method,
                classViceName: _classViceController.text.trim(),
                transactionReference: _method == 'Online'
                    ? _transactionController.text.trim()
                    : null,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.items, this.progress, this.progressLabel});

  final List<(String, String)> items;
  final double? progress;
  final String? progressLabel;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Wrap(
              spacing: 18,
              runSpacing: 12,
              children: [
                for (final item in items)
                  SizedBox(
                    width: 140,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$1,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.$2,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(progressLabel ?? ''),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const _expenseCategories = [
  'Food',
  'Decoration',
  'Transportation',
  'Printing',
  'Equipment',
  'Certificates',
  'Other expenses',
];

class ExpenseManagementPage extends StatelessWidget {
  const ExpenseManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(title: const Text('Expense Management')),
          floatingActionButton: financeStore.events.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _showExpenseDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add expense'),
                ),
          body: financeStore.events.isEmpty
              ? const Center(
                  child: Text('Create an event before adding expenses.'),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                  children: [
                    for (final event in financeStore.events) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 12, 8, 2),
                        child: Text(
                          '${event.name} • Total ${money(financeStore.expensesFor(event))}',
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      for (final expense
                          in financeStore.expenses
                              .where((expense) => expense.eventId == event.id)
                              .toList()
                            ..sort((a, b) => b.date.compareTo(a.date)))
                        Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFFFF3DB),
                              child: Icon(
                                Icons.receipt_long_outlined,
                                color: Color(0xFFE18A21),
                              ),
                            ),
                            title: Text(expense.category),
                            subtitle: Text(
                              '${expense.description}\n'
                              '${shortDate(expense.date)} • ${expense.method}'
                              '${expense.receiptReference.isEmpty ? '' : ' • ${expense.receiptReference}'}',
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'delete') {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete expense?'),
                                      content: const Text(
                                        'Remove this expense from the financial ledger?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Cancel'),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true && context.mounted) {
                                    try {
                                      await financeStore.deleteExpense(
                                        expense.id,
                                      );
                                      if (context.mounted) {
                                        showMessage(
                                          context,
                                          'Expense deleted.',
                                        );
                                      }
                                    } on ApiException catch (error) {
                                      if (context.mounted) {
                                        showMessage(context, error.message);
                                      }
                                    }
                                  }
                                }
                                if (value == 'edit') {
                                  if (context.mounted) {
                                    await _showExpenseDialog(context, expense);
                                  }
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  Future<void> _showExpenseDialog(
    BuildContext context, [
    EventExpense? expense,
  ]) async {
    final result = await showDialog<_ExpenseEntryResult>(
      context: context,
      builder: (_) => _ExpenseEntryDialog(expense: expense),
    );
    if (result == null || !context.mounted) return;
    try {
      if (result.id == null) {
        await financeStore.recordExpense(
          eventId: result.eventId,
          category: result.category,
          description: result.description,
          amount: result.amount,
          date: result.date,
          method: result.method,
          receiptReference: result.receiptReference,
        );
        if (context.mounted) showMessage(context, 'Expense recorded.');
      } else {
        await financeStore.updateExpense(
          id: result.id!,
          eventId: result.eventId,
          category: result.category,
          description: result.description,
          amount: result.amount,
          date: result.date,
          method: result.method,
          receiptReference: result.receiptReference,
        );
        if (context.mounted) showMessage(context, 'Expense updated.');
      }
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, error.message);
    }
  }
}

class _ExpenseEntryResult {
  const _ExpenseEntryResult({
    this.id,
    required this.eventId,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    required this.method,
    required this.receiptReference,
  });

  final int? id;

  final int eventId;
  final String category;
  final String description;
  final double amount;
  final DateTime date;
  final String method;
  final String receiptReference;
}

class _ExpenseEntryDialog extends StatefulWidget {
  const _ExpenseEntryDialog({this.expense});

  final EventExpense? expense;

  @override
  State<_ExpenseEntryDialog> createState() => _ExpenseEntryDialogState();
}

class _ExpenseEntryDialogState extends State<_ExpenseEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _receiptController = TextEditingController();
  late int _eventId;
  String _category = _expenseCategories.first;
  String _method = 'Cash';
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _eventId = expense?.eventId ?? financeStore.events.first.id;
    _category = expense?.category ?? _expenseCategories.first;
    _method = expense?.method ?? 'Cash';
    _date = expense?.date ?? DateTime.now();
    _descriptionController.text = expense?.description ?? '';
    _amountController.text = expense == null
        ? ''
        : expense.amount.toStringAsFixed(2);
    _receiptController.text = expense?.receiptReference ?? '';
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _receiptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.expense == null ? 'Record expense' : 'Edit expense'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _eventId,
                decoration: const InputDecoration(labelText: 'Event'),
                items: financeStore.events
                    .map(
                      (event) => DropdownMenuItem(
                        value: event.id,
                        child: Text(event.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _eventId = value);
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _expenseCategories
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a description'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                ),
                validator: (value) {
                  final amount = value == null
                      ? null
                      : double.tryParse(value.trim());
                  if (amount == null || !amount.isFinite || amount <= 0) {
                    return 'Enter an amount greater than zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: const InputDecoration(labelText: 'Payment method'),
                items: const [
                  DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                  DropdownMenuItem(
                    value: 'Bank transfer',
                    child: Text('Bank transfer'),
                  ),
                  DropdownMenuItem(value: 'Card', child: Text('Card')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _method = value);
                },
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) setState(() => _date = date);
                },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('Date: ${shortDate(_date)}'),
              ),
              TextField(
                controller: _receiptController,
                decoration: const InputDecoration(
                  labelText: 'Receipt reference (optional)',
                  helperText: 'File uploads are not available in local demo.',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _ExpenseEntryResult(
                id: widget.expense?.id,
                eventId: _eventId,
                category: _category,
                description: _descriptionController.text.trim(),
                amount: double.parse(_amountController.text.trim()),
                date: _date,
                method: _method,
                receiptReference: _receiptController.text,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class FinancialReportsPage extends StatefulWidget {
  const FinancialReportsPage({super.key});

  @override
  State<FinancialReportsPage> createState() => _FinancialReportsPageState();
}

class _FinancialReportsPageState extends State<FinancialReportsPage> {
  String? _year;
  String? _className;
  int? _eventId;
  DateTime? _startDate;
  DateTime? _endDate;

  bool _withinRange(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    if (_startDate != null && day.isBefore(_startDate!)) return false;
    if (_endDate != null && day.isAfter(_endDate!)) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) {
        final store = financeStore;
        if (_eventId != null &&
            !store.events.any((event) => event.id == _eventId)) {
          _eventId = null;
        }
        final matchedPayments = store.payments.where((payment) {
          final student = store.studentById(payment.studentId);
          final paymentEvent = store.eventById(payment.eventId);
          if (student == null || paymentEvent == null) return false;
          if (_year != null && paymentEvent.year != _year) return false;
          if (_className != null && student.className != _className) {
            return false;
          }
          if (_eventId != null && payment.eventId != _eventId) return false;
          return _withinRange(payment.date);
        }).toList();
        final matchedExpenses = store.expenses.where((expense) {
          final expenseEvent = store.eventById(expense.eventId);
          if (expenseEvent == null) return false;
          if (_year != null && expenseEvent.year != _year) return false;
          if (_eventId != null && expense.eventId != _eventId) return false;
          if (_className != null &&
              !expenseEvent.classes.contains(_className)) {
            return false;
          }
          return _withinRange(expense.date);
        }).toList();
        final collected = matchedPayments
            .where(
              (payment) =>
                  payment.status == PaymentStatus.paid ||
                  (payment.method == 'Cash' &&
                      payment.status == PaymentStatus.pending),
            )
            .fold(0.0, (total, payment) => total + payment.amount);
        final expenses = matchedExpenses.fold(
          0.0,
          (total, expense) => total + expense.amount,
        );
        final eventRows = store.events.where((item) {
          if (_year != null && item.year != _year) return false;
          if (_eventId != null && item.id != _eventId) return false;
          if (_className != null && !item.classes.contains(_className)) {
            return false;
          }
          if (!_withinRange(item.date)) return false;
          return true;
        }).toList();
        final expected = eventRows.fold<double>(0, (total, item) {
          final participants = store
              .participantsFor(item)
              .where(
                (student) =>
                    _className == null || student.className == _className,
              )
              .length;
          return total + participants * item.fee;
        });
        final pending = (expected - collected).clamp(0, double.infinity);

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(title: const Text('Financial Reports')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _year,
                decoration: const InputDecoration(labelText: 'Academic year'),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('All years'),
                  ),
                  ...academicYears.map(
                    (year) => DropdownMenuItem(value: year, child: Text(year)),
                  ),
                ],
                onChanged: (value) => setState(() {
                  _year = value;
                  _className = null;
                }),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey('report-class-$_year-$_className'),
                initialValue: _className,
                decoration: const InputDecoration(labelText: 'Class'),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('All classes'),
                  ),
                  for (final className
                      in classesByYear[_year] ??
                          classesByYear.values.expand((items) => items).toSet())
                    DropdownMenuItem(value: className, child: Text(className)),
                ],
                onChanged: (value) => setState(() => _className = value),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                key: ValueKey('report-event-$_year-$_eventId'),
                initialValue: _eventId,
                decoration: const InputDecoration(labelText: 'Event'),
                items: [
                  const DropdownMenuItem<int>(
                    value: null,
                    child: Text('All events'),
                  ),
                  ...store.events
                      .where((item) => _year == null || item.year == _year)
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(item.name),
                        ),
                      ),
                ],
                onChanged: (value) => setState(() => _eventId = value),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _chooseDateRange,
                icon: const Icon(Icons.date_range_outlined),
                label: Text(
                  _startDate == null && _endDate == null
                      ? 'Date range: all dates'
                      : '${_startDate == null ? 'Any' : shortDate(_startDate!)}'
                            ' – ${_endDate == null ? 'Any' : shortDate(_endDate!)}',
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() {
                    _year = null;
                    _className = null;
                    _eventId = null;
                    _startDate = null;
                    _endDate = null;
                  }),
                  child: const Text('Clear filters'),
                ),
              ),
              _InfoPanel(
                items: [
                  ('Verified collection', money(collected)),
                  ('Recorded expenses', money(expenses)),
                  ('Pending payments', money(pending)),
                  ('Remaining balance', money(collected - expenses)),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Event-wise summary',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              for (final item in eventRows)
                Builder(
                  builder: (context) {
                    final eventCollection = matchedPayments
                        .where(
                          (payment) =>
                              payment.eventId == item.id &&
                              (payment.status == PaymentStatus.paid ||
                                  (payment.method == 'Cash' &&
                                      payment.status == PaymentStatus.pending)),
                        )
                        .fold(0.0, (total, payment) => total + payment.amount);
                    final eventExpenses = matchedExpenses
                        .where((expense) => expense.eventId == item.id)
                        .fold(0.0, (total, expense) => total + expense.amount);
                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        title: Text(item.name),
                        subtitle: Text(
                          '${item.year} • ${item.classes.join(', ')} • '
                          'Expenses ${money(eventExpenses)}',
                        ),
                        trailing: Text(money(eventCollection)),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 8),
              const Text(
                'Student payment status',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              if (matchedPayments.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('No payment records match these filters.'),
                ),
              for (final payment in matchedPayments)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(
                      store.studentById(payment.studentId)?.name ??
                          'Archived student',
                    ),
                    subtitle: Text(
                      '${store.eventById(payment.eventId)?.name ?? 'Event'} • '
                      '${paymentStatusLabel(payment.status)} • '
                      '${shortDate(payment.date)}',
                    ),
                    trailing: Text(money(payment.amount)),
                  ),
                ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _exportReport(context, 'excel'),
                    icon: const Icon(Icons.table_view_outlined),
                    label: const Text('Export Excel'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _exportReport(context, 'pdf'),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Export PDF'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Future<void> _chooseDateRange() async {
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _startDate == null || _endDate == null
          ? null
          : DateTimeRange(start: _startDate!, end: _endDate!),
    );
    if (selected == null) return;
    setState(() {
      _startDate = DateTime(
        selected.start.year,
        selected.start.month,
        selected.start.day,
      );
      _endDate = DateTime(
        selected.end.year,
        selected.end.month,
        selected.end.day,
      );
    });
  }

  Future<void> _exportReport(BuildContext context, String format) async {
    final parameters = <String, String>{};
    if (_year != null) {
      parameters['year'] = _year == '2nd Year' ? 'YEAR_2' : 'YEAR_3';
    }
    if (_className != null && _year != null) {
      final classId = financeStore.classIdFor(_year!, _className!);
      if (classId != null) parameters['classId'] = '$classId';
    }
    if (_eventId != null) parameters['eventId'] = '$_eventId';
    if (_startDate != null) parameters['from'] = _isoDate(_startDate!);
    if (_endDate != null) parameters['to'] = _isoDate(_endDate!);
    final extension = format == 'excel' ? 'xlsx' : 'pdf';
    final mimeType = format == 'excel'
        ? 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
        : 'application/pdf';
    try {
      final bytes = await apiService.getBytes(
        '/api/reports/export/$format',
        queryParameters: parameters,
      );
      if (!context.mounted) return;
      final fileName = 'campus-finance-report.$extension';
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
          fileNameOverrides: [fileName],
          sharePositionOrigin: Rect.fromLTWH(
            MediaQuery.of(context).size.width / 2,
            MediaQuery.of(context).size.height / 2,
            1,
            1,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, error.message);
    } on Exception catch (error) {
      if (context.mounted) showMessage(context, 'Report export failed: $error');
    }
  }

  String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
