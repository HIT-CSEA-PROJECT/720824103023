import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xml/xml.dart';

import 'api_service.dart';
import 'finance_pages.dart';
import 'finance_store.dart';

const navy = Color(0xFF101828);
const proBlue = Color(0xFF2563EB);
const proTeal = Color(0xFF14B8A6);
const proBackground = Color(0xFFF5F7FB);

class CampusProShell extends StatefulWidget {
  const CampusProShell({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  State<CampusProShell> createState() => _CampusProShellState();
}

class _CampusProShellState extends State<CampusProShell> {
  int _selectedIndex = 0;
  bool _railExpanded = true;

  static const _destinations = [
    (title: 'Dashboard', icon: Icons.dashboard_outlined),
    (title: 'Events', icon: Icons.event_outlined),
    (title: 'Students', icon: Icons.people_outlined),
    (title: 'Registrations', icon: Icons.how_to_reg_outlined),
    (title: 'Finance', icon: Icons.account_balance_wallet_outlined),
    (title: 'Transactions', icon: Icons.receipt_long_outlined),
    (title: 'Analytics', icon: Icons.analytics_outlined),
    (title: 'Notifications', icon: Icons.notifications_outlined),
    (title: 'Messages', icon: Icons.chat_outlined),
    (title: 'RSS News', icon: Icons.rss_feed_outlined),
    (title: 'Email', icon: Icons.email_outlined),
    (title: 'Settings', icon: Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: financeStore,
      builder: (context, _) {
        final width = MediaQuery.sizeOf(context).width;
        final desktop = width >= 980;
        return Scaffold(
          backgroundColor: proBackground,
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: navy,
            elevation: 0,
            surfaceTintColor: Colors.white,
            leading: desktop
                ? null
                : Builder(
                    builder: (context) => IconButton(
                      tooltip: 'Open navigation',
                      onPressed: () => Scaffold.of(context).openDrawer(),
                      icon: const Icon(Icons.menu),
                    ),
                  ),
            title: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: proBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.school_outlined, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Campus Event Pro',
                        style: TextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Smart campus finance',
                        style: TextStyle(
                          color: Color(0xFF667085),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh data',
                onPressed: () async {
                  await financeStore.initialize();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Data refreshed')),
                    );
                  }
                },
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: 'Log out',
                onPressed: () async {
                  await widget.onLogout();
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.logout),
              ),
              const SizedBox(width: 8),
            ],
          ),
          drawer: desktop ? null : Drawer(child: _buildRail(context, false)),
          body: Row(
            children: [
              if (desktop)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: _railExpanded ? 238 : 82,
                  color: navy,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          tooltip: _railExpanded
                              ? 'Collapse sidebar'
                              : 'Expand sidebar',
                          onPressed: () =>
                              setState(() => _railExpanded = !_railExpanded),
                          color: Colors.white70,
                          icon: Icon(
                            _railExpanded
                                ? Icons.keyboard_double_arrow_left
                                : Icons.keyboard_double_arrow_right,
                          ),
                        ),
                      ),
                      Expanded(child: _buildRail(context, _railExpanded)),
                    ],
                  ),
                ),
              Expanded(child: SafeArea(top: false, child: _buildPage(context))),
            ],
          ),
          bottomNavigationBar: desktop ? null : _buildMobileNavigation(context),
        );
      },
    );
  }

  Widget _buildRail(BuildContext context, bool expanded) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
      itemCount: _destinations.length,
      itemBuilder: (context, index) {
        final item = _destinations[index];
        final selected = index == _selectedIndex;
        return Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() => _selectedIndex = index);
              if (Scaffold.of(context).hasDrawer &&
                  Scaffold.of(context).isDrawerOpen) {
                Navigator.pop(context);
              }
            },
            child: Container(
              height: 48,
              padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 0),
              decoration: BoxDecoration(
                color: selected ? proBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: expanded
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  Icon(
                    item.icon,
                    size: 21,
                    color: selected ? Colors.white : Colors.white70,
                  ),
                  if (expanded) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.title,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileNavigation(BuildContext context) {
    final compact = _destinations.take(5).toList();
    return NavigationBar(
      selectedIndex: _selectedIndex > 4 ? 0 : _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      destinations: [
        for (final item in compact)
          NavigationDestination(icon: Icon(item.icon), label: item.title),
      ],
    );
  }

  Widget _buildPage(BuildContext context) {
    return switch (_selectedIndex) {
      1 => const EventManagementPage(),
      2 => const StudentManagementPage(),
      3 => const PaymentCollectionPage(),
      4 => const ExpenseManagementPage(),
      5 => const FinancialReportsPage(),
      6 => const CampusAnalyticsPage(),
      7 => const CampusNotificationsPage(),
      8 => const CampusMessagesPage(),
      9 => const RssManagerPage(),
      10 => const EmailComposerProPage(),
      11 => const CampusSettingsPage(),
      _ => const ProDashboardPage(),
    };
  }
}

class EmailComposerProPage extends StatefulWidget {
  const EmailComposerProPage({super.key});

  @override
  State<EmailComposerProPage> createState() => _EmailComposerProPageState();
}

class _EmailComposerProPageState extends State<EmailComposerProPage> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  String? _status;

  @override
  void dispose() {
    _recipientController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _openEmail() async {
    if (!_formKey.currentState!.validate()) return;
    final uri = Uri(
      scheme: 'mailto',
      path: _recipientController.text.trim(),
      queryParameters: {
        if (_subjectController.text.trim().isNotEmpty)
          'subject': _subjectController.text.trim(),
        if (_bodyController.text.trim().isNotEmpty)
          'body': _bodyController.text.trim(),
      },
    );
    final opened = await launchUrl(uri, mode: LaunchMode.platformDefault);
    if (!mounted) return;
    setState(() {
      _status = opened
          ? 'Email draft handed off to a platform email app. Delivery is not verified.'
          : 'No email app accepted the draft.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Email Communication',
          style: TextStyle(
            color: navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Compose event invitations and faculty messages. No email is sent directly by this app.',
          style: TextStyle(color: Color(0xFF667085)),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _recipientController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Recipient address',
                    ),
                    validator: (value) {
                      final recipient = value?.trim() ?? '';
                      if (recipient.isEmpty) {
                        return 'Enter a recipient address';
                      }
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(recipient)) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _subjectController,
                    decoration: const InputDecoration(labelText: 'Subject'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bodyController,
                    minLines: 6,
                    maxLines: 10,
                    decoration: const InputDecoration(
                      alignLabelWithHint: true,
                      labelText: 'Message',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _openEmail,
                    icon: const Icon(Icons.send_outlined),
                    label: const Text('Open email app'),
                  ),
                  if (_status != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _status!,
                      style: const TextStyle(
                        color: Color(0xFF667085),
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CampusSettingsPage extends StatefulWidget {
  const CampusSettingsPage({super.key});

  @override
  State<CampusSettingsPage> createState() => _CampusSettingsPageState();
}

class _CampusSettingsPageState extends State<CampusSettingsPage> {
  Position? _position;
  String? _locationError;
  bool _loading = false;

  Future<void> _getLocation() async {
    setState(() {
      _loading = true;
      _locationError = null;
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission was denied.');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );
      if (!mounted) return;
      setState(() {
        _position = position;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _locationError = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            color: navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          elevation: 0,
          color: Colors.white,
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFEFF4FF),
              child: Icon(Icons.admin_panel_settings_outlined, color: proBlue),
            ),
            title: const Text(
              'Administrator',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Full event, finance, student, reports, and settings access',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Venue GPS',
                  style: TextStyle(color: navy, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Retrieve the current browser or Android location for a campus venue.',
                  style: TextStyle(color: Color(0xFF667085)),
                ),
                const SizedBox(height: 12),
                if (_loading) const LinearProgressIndicator(),
                if (_locationError != null)
                  Text(
                    _locationError!,
                    style: const TextStyle(color: Color(0xFFB42318)),
                  ),
                if (_position != null)
                  Text(
                    'Latitude ${_position!.latitude.toStringAsFixed(6)} • '
                    'Longitude ${_position!.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _getLocation,
                  icon: const Icon(Icons.my_location_outlined),
                  label: const Text('Get current location'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          elevation: 0,
          color: Colors.white,
          child: ListTile(
            leading: Icon(Icons.storage_outlined, color: proBlue),
            title: Text(
              'Shared database',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              'Events, students, payments, expenses, reports, and audit logs use the existing Spring backend.',
            ),
          ),
        ),
      ],
    );
  }
}

class ProDashboardPage extends StatelessWidget {
  const ProDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = financeStore;
    final now = DateTime.now();
    final upcoming =
        store.events
            .where(
              (event) =>
                  event.status != 'Completed' && event.status != 'Cancelled',
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final balance = store.totalCollected - store.totalExpenses;
    final utilization = store.events.isEmpty
        ? 0.0
        : store.events.fold<double>(0, (sum, event) {
                if (event.budget <= 0) return sum;
                return sum +
                    (store.expensesFor(event) / event.budget)
                        .clamp(0, 1)
                        .toDouble();
              }) /
              store.events
                  .where((event) => event.budget > 0)
                  .length
                  .clamp(1, 999);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Good morning, Admin',
          style: TextStyle(
            color: navy,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Here is your campus event and finance overview.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1100
                ? 4
                : constraints.maxWidth >= 700
                ? 3
                : 2;
            final cards = [
              (
                'Total events',
                '${store.events.length}',
                Icons.event_outlined,
                proBlue,
              ),
              (
                'Students',
                '${store.activeStudents.length}',
                Icons.groups_outlined,
                proTeal,
              ),
              (
                'Total income',
                money(store.totalCollected),
                Icons.trending_up,
                const Color(0xFF16A34A),
              ),
              (
                'Total expenses',
                money(store.totalExpenses),
                Icons.receipt_long_outlined,
                const Color(0xFFF59E0B),
              ),
              (
                'Available balance',
                money(balance),
                Icons.account_balance_wallet_outlined,
                const Color(0xFF2563EB),
              ),
              (
                'Pending approvals',
                '${store.payments.where((p) => p.status == PaymentStatus.verificationPending).length}',
                Icons.pending_actions_outlined,
                const Color(0xFFEF4444),
              ),
              (
                'Upcoming events',
                '${upcoming.where((event) => event.date.isAfter(now)).length}',
                Icons.calendar_month_outlined,
                const Color(0xFF7C3AED),
              ),
              (
                'Budget utilization',
                '${(utilization * 100).toStringAsFixed(1)}%',
                Icons.pie_chart_outline,
                const Color(0xFF0F766E),
              ),
            ];
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: columns == 4 ? 1.55 : 1.25,
              children: [
                for (final card in cards)
                  _ProMetricCard(
                    title: card.$1,
                    value: card.$2,
                    icon: card.$3,
                    color: card.$4,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final content = [
              Expanded(child: _FinanceOverviewCard(store: store)),
              Expanded(
                child: _UpcomingEventsCard(events: upcoming.take(5).toList()),
              ),
            ];
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      content[0],
                      const SizedBox(width: 12),
                      content[1],
                    ],
                  )
                : Column(
                    children: [
                      _FinanceOverviewCard(store: store),
                      const SizedBox(height: 12),
                      _UpcomingEventsCard(events: upcoming.take(5).toList()),
                    ],
                  );
          },
        ),
      ],
    );
  }
}

class _ProMetricCard extends StatelessWidget {
  const _ProMetricCard({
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
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE7ECF3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(color: Color(0xFF667085), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinanceOverviewCard extends StatelessWidget {
  const _FinanceOverviewCard({required this.store});

  final FinanceStore store;

  @override
  Widget build(BuildContext context) {
    final income = store.totalCollected;
    final expenses = store.totalExpenses;
    final max = [income, expenses, 1].reduce((a, b) => a > b ? a : b);
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE7ECF3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Income vs expenses',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 18),
            _BarRow(
              label: 'Income',
              value: income.toDouble(),
              max: max.toDouble(),
              color: proTeal,
            ),
            const SizedBox(height: 14),
            _BarRow(
              label: 'Expenses',
              value: expenses.toDouble(),
              max: max.toDouble(),
              color: const Color(0xFFF59E0B),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Net balance',
                    style: TextStyle(color: Color(0xFF667085)),
                  ),
                  Text(
                    money(income - expenses),
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  final String label;
  final double value;
  final double max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 0.0 : (value / max).clamp(0, 1).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF667085))),
            Text(
              money(value),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: ratio,
            backgroundColor: const Color(0xFFECEFF4),
            color: color,
          ),
        ),
      ],
    );
  }
}

class _UpcomingEventsCard extends StatelessWidget {
  const _UpcomingEventsCard({required this.events});

  final List<CampusEvent> events;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE7ECF3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upcoming events',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            if (events.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Text('No upcoming events'),
              ),
            for (final event in events)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${event.date.day}',
                    style: const TextStyle(
                      color: proBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(
                  event.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${shortDate(event.date)} • ${event.status}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CampusAnalyticsPage extends StatelessWidget {
  const CampusAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = financeStore;
    final eventRows = store.events.map((event) {
      return (
        label: event.name,
        income: store.collectedFor(event),
        expense: store.expensesFor(event),
      );
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Financial Analytics',
          style: TextStyle(
            color: navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Charts are calculated from current stored application data.',
          style: TextStyle(color: Color(0xFF667085)),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 850;
            final cards = [
              _AnalyticsCard(
                title: 'Income vs expenses',
                rows: [
                  ('Income', store.totalCollected, proTeal),
                  ('Expenses', store.totalExpenses, const Color(0xFFF59E0B)),
                ],
                isCurrency: true,
              ),
              _AnalyticsCard(
                title: 'Event-wise balance',
                rows: [
                  for (final row in eventRows)
                    (row.label, row.income - row.expense, proBlue),
                ],
                isCurrency: true,
              ),
            ];
            return wide
                ? Row(
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: 12),
                      Expanded(child: cards[1]),
                    ],
                  )
                : Column(
                    children: [cards[0], const SizedBox(height: 12), cards[1]],
                  );
          },
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE7ECF3)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Event registration statistics',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                for (final event in store.events)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${store.participantsFor(event).length} participants',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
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

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.title,
    required this.rows,
    required this.isCurrency,
  });

  final String title;
  final List<(String, double, Color)> rows;
  final bool isCurrency;

  @override
  Widget build(BuildContext context) {
    final maximum = rows.isEmpty
        ? 1.0
        : rows.map((row) => row.$2.abs()).reduce((a, b) => a > b ? a : b);
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE7ECF3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 14),
            if (rows.isEmpty) const Text('No data available'),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            row.$1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF667085),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Text(
                          isCurrency ? money(row.$2) : '${row.$2}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 7,
                        value: maximum <= 0
                            ? 0
                            : (row.$2.abs() / maximum).clamp(0, 1).toDouble(),
                        backgroundColor: const Color(0xFFECEFF4),
                        color: row.$3,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CampusNotificationsPage extends StatefulWidget {
  const CampusNotificationsPage({super.key});

  @override
  State<CampusNotificationsPage> createState() =>
      _CampusNotificationsPageState();
}

class _CampusNotificationsPageState extends State<CampusNotificationsPage> {
  final List<_CampusNotification> _notifications = [
    _CampusNotification(
      title: 'Welcome to Campus Event Pro',
      message: 'The finance workspace is ready.',
      type: 'System',
    ),
  ];

  void _addNotification() {
    setState(() {
      _notifications.insert(
        0,
        _CampusNotification(
          title: 'Campus event reminder',
          message: 'Review upcoming events and registrations.',
          type: 'Reminder',
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Notifications',
          style: TextStyle(
            color: navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < _notifications.length; index++)
          Card(
            elevation: 0,
            color: Colors.white,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFEFF4FF),
                child: Icon(
                  _notifications[index].type == 'Reminder'
                      ? Icons.event_outlined
                      : Icons.notifications_outlined,
                  color: proBlue,
                ),
              ),
              title: Text(
                _notifications[index].title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(_notifications[index].message),
              trailing: IconButton(
                tooltip: 'Mark read',
                onPressed: () {
                  setState(() => _notifications.removeAt(index));
                },
                icon: const Icon(Icons.done_all),
              ),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _addNotification,
          icon: const Icon(Icons.add_alert_outlined),
          label: const Text('Create reminder'),
        ),
      ],
    );
  }
}

class _CampusNotification {
  const _CampusNotification({
    required this.title,
    required this.message,
    required this.type,
  });

  final String title;
  final String message;
  final String type;
}

class CampusMessagesPage extends StatefulWidget {
  const CampusMessagesPage({super.key});

  @override
  State<CampusMessagesPage> createState() => _CampusMessagesPageState();
}

class _CampusMessagesPageState extends State<CampusMessagesPage> {
  final _senderController = TextEditingController();
  final _messageController = TextEditingController();
  final List<_CampusMessage> _messages = [];

  @override
  void dispose() {
    _senderController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _simulateMessage() {
    final sender = _senderController.text.trim();
    final body = _messageController.text.trim();
    if (sender.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a sender and message')),
      );
      return;
    }
    setState(() {
      _messages.insert(
        0,
        _CampusMessage(sender: sender, body: body, receivedAt: DateTime.now()),
      );
    });
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Message from $sender'),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Campus Messages',
          style: TextStyle(
            color: navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Browser messages are app-level simulations, not SMS.',
          style: TextStyle(color: Color(0xFF667085)),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                TextField(
                  controller: _senderController,
                  decoration: const InputDecoration(labelText: 'Sender'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _messageController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Message'),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _simulateMessage,
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Simulate incoming message'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_messages.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('No received messages yet'),
            ),
          ),
        for (final message in _messages)
          Card(
            elevation: 0,
            color: Colors.white,
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text(
                message.sender,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(message.body),
              trailing: Text(
                '${message.receivedAt.hour}:${message.receivedAt.minute.toString().padLeft(2, '0')}',
              ),
            ),
          ),
      ],
    );
  }
}

class _CampusMessage {
  const _CampusMessage({
    required this.sender,
    required this.body,
    required this.receivedAt,
  });

  final String sender;
  final String body;
  final DateTime receivedAt;
}

class RssSource {
  RssSource({required this.id, required this.name, required this.url});

  final String id;
  String name;
  String url;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'url': url};

  static RssSource fromJson(Map<String, dynamic> json) => RssSource(
    id: json['id'] as String,
    name: json['name'] as String,
    url: json['url'] as String,
  );
}

class RssArticle {
  const RssArticle({
    required this.title,
    required this.description,
    required this.link,
    required this.date,
  });

  final String title;
  final String description;
  final Uri? link;
  final DateTime? date;
}

class RssManagerPage extends StatefulWidget {
  const RssManagerPage({super.key});

  @override
  State<RssManagerPage> createState() => _RssManagerPageState();
}

class _RssManagerPageState extends State<RssManagerPage> {
  static const _keySources = 'campus_pro_rss_sources';
  static const _keyActive = 'campus_pro_rss_active';
  static const _keyDefault = 'campus_pro_rss_default';

  final List<RssSource> _sources = [];
  String? _activeId;
  String? _defaultId;
  List<RssArticle> _articles = [];
  bool _loading = false;
  String? _error;
  DateTime? _updatedAt;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_keySources);
    if (stored != null) {
      final decoded = jsonDecode(stored);
      if (decoded is List) {
        _sources.addAll(
          decoded.whereType<Map>().map(
            (item) => RssSource.fromJson(
              item.map((key, value) => MapEntry('$key', value)),
            ),
          ),
        );
      }
    }
    if (_sources.isEmpty) {
      _sources.addAll([
        RssSource(
          id: 'hacker-news',
          name: 'Hacker News',
          url: 'https://hnrss.org/frontpage',
        ),
        RssSource(
          id: 'bbc-news',
          name: 'BBC News',
          url: 'https://feeds.bbci.co.uk/news/rss.xml',
        ),
        RssSource(
          id: 'nasa',
          name: 'NASA',
          url: 'https://www.nasa.gov/rss/dyn/breaking_news.rss',
        ),
      ]);
    }
    _activeId =
        preferences.getString(_keyActive) ??
        preferences.getString(_keyDefault) ??
        _sources.first.id;
    _defaultId = preferences.getString(_keyDefault) ?? _sources.first.id;
    if (!_sources.any((source) => source.id == _activeId)) {
      _activeId = _sources.first.id;
    }
    await _save();
    if (mounted) await _refresh();
  }

  RssSource? get _active =>
      _sources.where((source) => source.id == _activeId).firstOrNull;

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _keySources,
      jsonEncode(_sources.map((source) => source.toJson()).toList()),
    );
    await preferences.setString(_keyActive, _activeId ?? '');
    await preferences.setString(_keyDefault, _defaultId ?? '');
  }

  Future<void> _refresh() async {
    final source = _active;
    if (source == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      String body;
      if (kIsWeb) {
        final response = await apiService.getJson(
          '/api/rss/fetch?url=${Uri.encodeComponent(source.url)}',
        );
        final value = response['body'];
        if (value is! String) {
          throw Exception('RSS proxy returned invalid data');
        }
        body = value;
      } else {
        final response = await http
            .get(Uri.parse(source.url))
            .timeout(const Duration(seconds: 20));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception('HTTP ${response.statusCode}');
        }
        body = response.body;
      }
      final document = XmlDocument.parse(body);
      final channel = document.rootElement.getElement('channel');
      if (channel == null) {
        throw Exception('The response is not an RSS channel');
      }
      final articles = <RssArticle>[];
      for (final item in channel.findAllElements('item')) {
        final title = _rssText(item, 'title').trim();
        if (title.isEmpty) continue;
        final rawLink = _rssText(item, 'link').trim();
        final link = Uri.tryParse(rawLink);
        articles.add(
          RssArticle(
            title: title,
            description: _rssText(item, 'description')
                .replaceAll(RegExp(r'<[^>]*>'), ' ')
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim(),
            link:
                link != null &&
                    (link.scheme == 'http' || link.scheme == 'https')
                ? link
                : null,
            date: _parseRssDate(_rssText(item, 'pubDate')),
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _articles = articles;
        _updatedAt = DateTime.now();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  String _rssText(XmlElement parent, String name) {
    for (final child in parent.childElements) {
      if (child.name.local == name) return child.innerText;
    }
    return '';
  }

  DateTime? _parseRssDate(String value) =>
      value.trim().isEmpty ? null : DateTime.tryParse(value);

  Future<void> _openEditor([RssSource? source]) async {
    final nameController = TextEditingController(text: source?.name ?? '');
    final urlController = TextEditingController(text: source?.url ?? '');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(source == null ? 'Add RSS source' : 'Edit RSS source'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Feed name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a feed name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: urlController,
                decoration: const InputDecoration(labelText: 'RSS URL'),
                validator: (value) {
                  final uri = Uri.tryParse(value?.trim() ?? '');
                  if (uri == null ||
                      uri.host.isEmpty ||
                      (uri.scheme != 'http' && uri.scheme != 'https')) {
                    return 'Enter a valid HTTP(S) RSS URL';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    setState(() {
      if (source == null) {
        final id = 'rss-${DateTime.now().millisecondsSinceEpoch}';
        _sources.add(
          RssSource(
            id: id,
            name: nameController.text.trim(),
            url: urlController.text.trim(),
          ),
        );
        _activeId = id;
      } else {
        source.name = nameController.text.trim();
        source.url = urlController.text.trim();
      }
    });
    await _save();
    await _refresh();
  }

  Future<void> _delete(RssSource source) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete RSS source?'),
        content: Text('Remove ${source.name} from your feed sources?'),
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
    if (confirmed != true) return;
    setState(() {
      _sources.remove(source);
      if (_activeId == source.id) {
        _activeId = _sources.isEmpty ? null : _sources.first.id;
      }
      if (_defaultId == source.id) {
        _defaultId = _sources.isEmpty ? null : _sources.first.id;
      }
      if (_sources.isEmpty) _articles = [];
    });
    await _save();
    if (_activeId != null) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'RSS News',
          style: TextStyle(
            color: navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          elevation: 0,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _activeId,
                  decoration: const InputDecoration(
                    labelText: 'Active RSS source',
                  ),
                  items: [
                    for (final source in _sources)
                      DropdownMenuItem(
                        value: source.id,
                        child: Text(source.name),
                      ),
                  ],
                  onChanged: (value) async {
                    setState(() => _activeId = value);
                    await _save();
                    await _refresh();
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openEditor(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add source'),
                    ),
                    if (active != null)
                      OutlinedButton.icon(
                        onPressed: () => _openEditor(active),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    if (active != null)
                      OutlinedButton.icon(
                        onPressed: () async {
                          setState(() => _defaultId = active.id);
                          await _save();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${active.name} set as default'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.push_pin_outlined),
                        label: const Text('Set default'),
                      ),
                    if (active != null)
                      OutlinedButton.icon(
                        onPressed: () => _delete(active),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete'),
                      ),
                    OutlinedButton.icon(
                      onPressed: _loading ? null : _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
                if (active != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    active.url,
                    style: const TextStyle(
                      color: Color(0xFF667085),
                      fontSize: 12,
                    ),
                  ),
                  if (_updatedAt != null)
                    Text(
                      'Last updated ${_updatedAt!.toLocal()}',
                      style: const TextStyle(
                        color: Color(0xFF667085),
                        fontSize: 12,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null)
          Card(
            color: const Color(0xFFFFF1F0),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _error!,
                style: const TextStyle(color: Color(0xFFB42318)),
              ),
            ),
          ),
        if (!_loading && _error == null && _articles.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('This feed contains no articles'),
            ),
          ),
        for (final article in _articles)
          Card(
            elevation: 0,
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (article.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      article.description,
                      style: const TextStyle(
                        color: Color(0xFF667085),
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          article.date == null
                              ? 'Publication date unavailable'
                              : article.date!.toLocal().toString(),
                          style: const TextStyle(
                            color: Color(0xFF667085),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: article.link == null
                            ? null
                            : () => launchUrl(
                                article.link!,
                                mode: LaunchMode.externalApplication,
                              ),
                        icon: const Icon(Icons.open_in_new, size: 17),
                        label: const Text('Open'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
