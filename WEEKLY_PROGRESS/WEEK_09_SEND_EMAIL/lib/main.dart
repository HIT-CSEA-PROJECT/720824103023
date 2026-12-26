import 'dart:async';

import 'package:sembast/sembast.dart';
import 'package:material_ui/material_ui.dart';

import 'data/event_repository.dart';
import 'data/local_database.dart';
import 'features/background_tasks/background_task_runner.dart';
import 'features/background_tasks/multithreading_page.dart';
import 'features/events/event_manager_page.dart';
import 'features/location/location_manager_page.dart';
import 'features/location/location_service.dart';
import 'features/messages/message_alert_page.dart';
import 'features/messages/message_receiver.dart';
import 'features/notifications/notification_manager_page.dart';
import 'features/notifications/notification_service.dart';
import 'features/rss/rss_feed_repository.dart';
import 'features/rss/rss_feed_page.dart';
import 'features/email/email_composer_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CampusEventApp(databaseFuture: openCampusEventDatabase()));
}

class CampusEventApp extends StatelessWidget {
  const CampusEventApp({
    required this.databaseFuture,
    this.locationService = const LocationService(),
    this.notificationService,
    this.messageReceiver,
    this.rssFeedSource,
    this.emailHandoff,
    super.key,
  });

  final Future<Database> databaseFuture;
  final LocationService locationService;
  final NotificationService? notificationService;
  final SimulatedMessageReceiver? messageReceiver;
  final RssFeedSource? rssFeedSource;
  final EmailComposerHandoff? emailHandoff;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusEvent Finance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF245B52),
          primary: const Color(0xFF245B52),
          secondary: const Color(0xFFD49A52),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAF9),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF245B52), width: 1.5),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFE5ECE8)),
          ),
        ),
      ),
      home: _DatabaseBootstrap(
        databaseFuture: databaseFuture,
        locationService: locationService,
        notificationService: notificationService,
        messageReceiver: messageReceiver,
        rssFeedSource: rssFeedSource,
        emailHandoff: emailHandoff,
      ),
    );
  }
}

class _DatabaseBootstrap extends StatelessWidget {
  const _DatabaseBootstrap({
    required this.databaseFuture,
    required this.locationService,
    required this.notificationService,
    required this.messageReceiver,
    required this.rssFeedSource,
    required this.emailHandoff,
  });

  final Future<Database> databaseFuture;
  final LocationService locationService;
  final NotificationService? notificationService;
  final SimulatedMessageReceiver? messageReceiver;
  final RssFeedSource? rssFeedSource;
  final EmailComposerHandoff? emailHandoff;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Database>(
      future: databaseFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 14),
                  Text('Opening local event database...'),
                ],
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return _DatabaseStartupError(error: snapshot.error.toString());
        }
        final database = snapshot.data;
        if (database == null) {
          return const _DatabaseStartupError(
            error: 'The database did not return a connection.',
          );
        }
        return _CampusEventShell(
          database: database,
          locationService: locationService,
          notificationService: notificationService,
          messageReceiver: messageReceiver,
          rssFeedSource: rssFeedSource,
          emailHandoff: emailHandoff,
        );
      },
    );
  }
}

class _DatabaseStartupError extends StatelessWidget {
  const _DatabaseStartupError({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.storage_outlined,
                      color: Color(0xFF245B52),
                      size: 36,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Could not open the local database',
                      style: TextStyle(
                        color: Color(0xFF183D37),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    SelectableText(
                      error,
                      style: const TextStyle(color: Color(0xFF65766F)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CampusEventShell extends StatefulWidget {
  const _CampusEventShell({
    required this.database,
    required this.locationService,
    required this.notificationService,
    required this.messageReceiver,
    required this.rssFeedSource,
    required this.emailHandoff,
  });

  final Database database;
  final LocationService locationService;
  final NotificationService? notificationService;
  final SimulatedMessageReceiver? messageReceiver;
  final RssFeedSource? rssFeedSource;
  final EmailComposerHandoff? emailHandoff;

  @override
  State<_CampusEventShell> createState() => _CampusEventShellState();
}

class _CampusEventShellState extends State<_CampusEventShell> {
  String? _username;
  late final NotificationService _notificationService =
      widget.notificationService ?? NotificationService();
  late final SimulatedMessageReceiver _messageReceiver =
      widget.messageReceiver ?? SimulatedMessageReceiver();
  late final RssFeedSource _rssFeedSource =
      widget.rssFeedSource ?? const RssFeedRepository();
  final BackgroundTaskRunner _backgroundTaskRunner = BackgroundTaskRunner();

  void _signIn(String username) => setState(() => _username = username);

  void _signOut() => setState(() => _username = null);

  @override
  void dispose() {
    if (widget.messageReceiver == null) {
      unawaited(_messageReceiver.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _username == null
        ? LoginPage(onLogin: _signIn)
        : DashboardPage(
            username: _username!,
            onLogout: _signOut,
            eventRepository: CampusEventRepository(widget.database),
            notificationService: _notificationService,
            backgroundTaskRunner: _backgroundTaskRunner,
            locationService: widget.locationService,
            messageReceiver: _messageReceiver,
            rssFeedSource: _rssFeedSource,
            emailHandoff: widget.emailHandoff,
          );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({required this.onLogin, super.key});

  final ValueChanged<String> onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onLogin(_usernameController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEDF4F0), Color(0xFFF8F7F1)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 48 : 22,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: isWide
                      ? Row(
                          children: [
                            const Expanded(child: _WelcomePanel()),
                            const SizedBox(width: 56),
                            SizedBox(
                              width: 440,
                              child: _LoginCard(
                                formKey: _formKey,
                                usernameController: _usernameController,
                                passwordController: _passwordController,
                                hidePassword: _hidePassword,
                                onTogglePassword: () => setState(
                                  () => _hidePassword = !_hidePassword,
                                ),
                                onSubmit: _submit,
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const _CompactBrand(),
                                const SizedBox(height: 24),
                                _LoginCard(
                                  formKey: _formKey,
                                  usernameController: _usernameController,
                                  passwordController: _passwordController,
                                  hidePassword: _hidePassword,
                                  onTogglePassword: () => setState(
                                    () => _hidePassword = !_hidePassword,
                                  ),
                                  onSubmit: _submit,
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BrandMark(),
          const SizedBox(height: 58),
          Text(
            'A clearer view of\ncampus finances.',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: const Color(0xFF183D37),
              fontWeight: FontWeight.w700,
              height: 1.12,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Manage event fees, payments, and expenses from one organized workspace.',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: const Color(0xFF53665F), height: 1.55),
          ),
          const SizedBox(height: 34),
          const _WelcomeFeature(
            icon: Icons.event_note_outlined,
            text: 'Keep event activity easy to follow',
          ),
          const SizedBox(height: 16),
          const _WelcomeFeature(
            icon: Icons.account_balance_wallet_outlined,
            text: 'See fees and expenses in one place',
          ),
        ],
      ),
    );
  }
}

class _CompactBrand extends StatelessWidget {
  const _CompactBrand();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _BrandMark(),
        SizedBox(height: 14),
        Text(
          'CampusEvent Finance',
          style: TextStyle(
            color: Color(0xFF183D37),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFF245B52),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(
        Icons.account_balance_outlined,
        color: Colors.white,
        size: 30,
      ),
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 21, color: const Color(0xFF245B52)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF304B42),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.formKey,
    required this.usernameController,
    required this.passwordController,
    required this.hidePassword,
    required this.onTogglePassword,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool hidePassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welcome back',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF183D37),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Sign in to continue to your workspace.',
                style: TextStyle(color: Color(0xFF65766F)),
              ),
              const SizedBox(height: 26),
              TextFormField(
                key: const Key('login-username'),
                controller: usernameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  hintText: 'Enter your username',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) => (value?.trim().isNotEmpty ?? false)
                    ? null
                    : 'Enter your username',
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('login-password'),
                controller: passwordController,
                obscureText: hidePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => onSubmit(),
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Enter your password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    key: const Key('toggle-password-visibility'),
                    tooltip: hidePassword ? 'Show password' : 'Hide password',
                    onPressed: onTogglePassword,
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 52,
                child: FilledButton(
                  key: const Key('sign-in-button'),
                  onPressed: onSubmit,
                  child: const Text('Sign in'),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F6F3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: Color(0xFF526B61),
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Demo login carried forward from Week 1: any username and password of 6+ characters continue. No account is verified.',
                        style: TextStyle(
                          color: Color(0xFF526B61),
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    required this.username,
    required this.onLogout,
    required this.eventRepository,
    required this.notificationService,
    required this.backgroundTaskRunner,
    required this.locationService,
    required this.messageReceiver,
    required this.rssFeedSource,
    required this.emailHandoff,
    super.key,
  });

  final String username;
  final VoidCallback onLogout;
  final CampusEventRepository eventRepository;
  final NotificationService notificationService;
  final BackgroundTaskRunner backgroundTaskRunner;
  final LocationService locationService;
  final SimulatedMessageReceiver messageReceiver;
  final RssFeedSource rssFeedSource;
  final EmailComposerHandoff? emailHandoff;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  static const _sections = [
    (label: 'Overview', icon: Icons.space_dashboard_outlined),
    (label: 'Events', icon: Icons.event_outlined),
    (label: 'Payments', icon: Icons.payments_outlined),
    (label: 'Widgets', icon: Icons.widgets_outlined),
    (label: 'Notifications', icon: Icons.notifications_outlined),
    (label: 'Tasks', icon: Icons.memory_outlined),
    (label: 'Location', icon: Icons.my_location_outlined),
    (label: 'Messages', icon: Icons.mark_email_unread_outlined),
    (label: 'RSS Feed', icon: Icons.rss_feed_outlined),
    (label: 'Email', icon: Icons.email_outlined),
  ];

  void _selectSection(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useNavigationRail =
            constraints.maxWidth >= 760 && constraints.maxHeight >= 740;
        final minimumNavigationWidth = _sections.length * 88.0;
        final navigationWidth = constraints.maxWidth < minimumNavigationWidth
            ? minimumNavigationWidth
            : constraints.maxWidth;
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'CampusEvent Finance',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton(
                  key: const Key('logout-button'),
                  tooltip: 'Log out',
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout),
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Row(
              children: [
                if (useNavigationRail) ...[
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _selectSection,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final section in _sections)
                        NavigationRailDestination(
                          icon: Icon(section.icon),
                          label: Text(section.label),
                        ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                ],
                Expanded(
                  child: _DashboardSection(
                    username: widget.username,
                    selectedIndex: _selectedIndex,
                    onSelectSection: _selectSection,
                    eventRepository: widget.eventRepository,
                    notificationService: widget.notificationService,
                    backgroundTaskRunner: widget.backgroundTaskRunner,
                    locationService: widget.locationService,
                    messageReceiver: widget.messageReceiver,
                    rssFeedSource: widget.rssFeedSource,
                    emailHandoff: widget.emailHandoff,
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: useNavigationRail
              ? null
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: navigationWidth,
                    child: NavigationBar(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: _selectSection,
                      destinations: [
                        for (final section in _sections)
                          NavigationDestination(
                            icon: Icon(section.icon),
                            label: section.label,
                          ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _DashboardSection extends StatelessWidget {
  const _DashboardSection({
    required this.username,
    required this.selectedIndex,
    required this.onSelectSection,
    required this.eventRepository,
    required this.notificationService,
    required this.backgroundTaskRunner,
    required this.locationService,
    required this.messageReceiver,
    required this.rssFeedSource,
    required this.emailHandoff,
  });

  final String username;
  final int selectedIndex;
  final ValueChanged<int> onSelectSection;
  final CampusEventRepository eventRepository;
  final NotificationService notificationService;
  final BackgroundTaskRunner backgroundTaskRunner;
  final LocationService locationService;
  final SimulatedMessageReceiver messageReceiver;
  final RssFeedSource rssFeedSource;
  final EmailComposerHandoff? emailHandoff;

  @override
  Widget build(BuildContext context) {
    final title = _sectionTitle(selectedIndex);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              title,
              key: const Key('dashboard-section-title'),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF183D37),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (selectedIndex == 0) ...[
              Text(
                'Hello, $username. Your finance workspace starts here.',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: const Color(0xFF65766F)),
              ),
              const SizedBox(height: 28),
              _WorkspaceWelcome(onSelectSection: onSelectSection),
            ] else if (selectedIndex == 3) ...[
              const _LayoutEventLab(),
            ] else if (selectedIndex == 1) ...[
              EventManagerPage(repository: eventRepository),
            ] else if (selectedIndex == 4) ...[
              NotificationManagerPage(service: notificationService),
            ] else if (selectedIndex == 5) ...[
              MultiThreadingPage(runner: backgroundTaskRunner),
            ] else if (selectedIndex == 6) ...[
              LocationManagerPage(service: locationService),
            ] else if (selectedIndex == 7) ...[
              MessageAlertPage(
                receiver: messageReceiver,
                notificationService: notificationService,
              ),
            ] else if (selectedIndex == 8) ...[
              RssFeedPage(source: rssFeedSource),
            ] else if (selectedIndex == 9) ...[
              EmailComposerPage(onHandoff: emailHandoff),
            ] else ...[
              const SizedBox(height: 18),
              _SectionPlaceholder(
                section: title,
                onBackToOverview: () => onSelectSection(0),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              selectedIndex == 1
                  ? 'Week 3 local database · event records are stored on this device'
                  : selectedIndex == 3
                  ? 'Week 2 layout lesson · widget samples are temporary'
                  : selectedIndex == 4
                  ? 'Week 4 notifications · browser and Android delivery are platform-specific'
                  : selectedIndex == 5
                  ? 'Week 5 background work · Android isolates and Web event-loop slices'
                  : selectedIndex == 6
                  ? 'Week 6 location · browser geolocation and Android location permissions'
                  : selectedIndex == 7
                  ? 'Week 7 message alert · simulated app-level event, not SMS reception'
                  : selectedIndex == 8
                  ? 'Week 8 RSS feed · fetched feed content and externally opened articles'
                  : selectedIndex == 9
                  ? 'Week 9 email · hands a draft to an email app; delivery is not verified'
                  : 'CampusEvent Finance demonstration · login is not account authentication',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF7A8983), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String _sectionTitle(int index) => switch (index) {
    1 => 'Events',
    2 => 'Payments',
    3 => 'Layout & Event Listeners',
    4 => 'Notification Manager',
    5 => 'Multi-threading',
    6 => 'GPS Location',
    7 => 'Message Alert',
    8 => 'RSS Feed',
    9 => 'Send Email',
    _ => 'Overview',
  };
}

class _WorkspaceWelcome extends StatelessWidget {
  const _WorkspaceWelcome({required this.onSelectSection});

  final ValueChanged<int> onSelectSection;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF245B52),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.waving_hand_outlined, color: Colors.white, size: 30),
              SizedBox(height: 18),
              Text(
                'Welcome to your workspace',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Use the sections below to explore the CampusEvent Finance experience.',
                style: TextStyle(color: Color(0xFFE0ECE7), height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth >= 700
                ? (constraints.maxWidth - 28) / 3
                : constraints.maxWidth;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: itemWidth,
                  child: _QuickLinkCard(
                    icon: Icons.event_outlined,
                    title: 'Events',
                    description: 'Open event management',
                    onTap: () => onSelectSection(1),
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _QuickLinkCard(
                    icon: Icons.payments_outlined,
                    title: 'Payments',
                    description: 'Review payment workflow',
                    onTap: () => onSelectSection(2),
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _QuickLinkCard(
                    icon: Icons.insights_outlined,
                    title: 'Overview',
                    description: 'Return to this welcome page',
                    onTap: () => onSelectSection(0),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LayoutEventLab extends StatefulWidget {
  const _LayoutEventLab();

  @override
  State<_LayoutEventLab> createState() => _LayoutEventLabState();
}

class _LayoutEventLabState extends State<_LayoutEventLab> {
  String _query = '';
  String? _selectedEvent;
  int _buttonPresses = 0;
  int _gestureTaps = 0;

  static const _sampleEvents = [
    (
      title: 'Spring Showcase',
      description: 'Student performances and exhibitions',
      fee: 250,
    ),
    (
      title: 'Tech Talk',
      description: 'Guest speaker and student Q&A',
      fee: 100,
    ),
    (
      title: 'Arts Festival',
      description: 'A day of campus art and creativity',
      fee: 150,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final events = _sampleEvents
        .where(
          (event) => event.title.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return Column(
      key: const Key('week2-layout-lab'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: const Color(0xFF245B52),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                const Icon(Icons.widgets_outlined, color: Colors.white),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Week 2 builds on your Week 1 workspace',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Explore Flutter layouts and try event-driven controls with sample campus events.',
                        style: TextStyle(
                          color: Color(0xFFE0ECE7),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Layout managers',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: const Color(0xFF183D37),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'The responsive GridView below contains small examples of common building blocks.',
          style: TextStyle(color: Color(0xFF65766F)),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 700 ? 3 : 1;
            return GridView.count(
              key: const Key('week2-layout-grid'),
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: columns == 1 ? 1.8 : 1.15,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                _WeekTwoLayoutCard(
                  title: 'Row + Column',
                  caption: 'Arrange content on two axes',
                  child: _RowColumnExample(),
                ),
                _WeekTwoLayoutCard(
                  title: 'Stack + Container',
                  caption: 'Layer and decorate a card',
                  child: _StackContainerExample(),
                ),
                _WeekTwoLayoutCard(
                  title: 'Expanded',
                  caption: 'Share available row space',
                  child: _ExpandedExample(),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Event listeners',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: const Color(0xFF183D37),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Search sample events, select a row, and try the button and gesture area.',
          style: TextStyle(color: Color(0xFF65766F)),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            final list = _WeekTwoEventList(
              events: events,
              selectedEvent: _selectedEvent,
              query: _query,
              onEventSelected: (title) =>
                  setState(() => _selectedEvent = title),
            );
            final controls = _WeekTwoEventControls(
              onPressed: () => setState(() => _buttonPresses += 1),
              buttonPresses: _buttonPresses,
              gestureTaps: _gestureTaps,
              onGestureTap: () => setState(() => _gestureTaps += 1),
              onQueryChanged: (value) => setState(() => _query = value),
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: list),
                  const SizedBox(width: 14),
                  Expanded(child: controls),
                ],
              );
            }
            return Column(
              children: [list, const SizedBox(height: 14), controls],
            );
          },
        ),
      ],
    );
  }
}

class _WeekTwoLayoutCard extends StatelessWidget {
  const _WeekTwoLayoutCard({
    required this.title,
    required this.caption,
    required this.child,
  });

  final String title;
  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF183D37),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              caption,
              style: const TextStyle(color: Color(0xFF65766F), fontSize: 12),
            ),
            const SizedBox(height: 12),
            Expanded(child: Center(child: child)),
          ],
        ),
      ),
    );
  }
}

class _RowColumnExample extends StatelessWidget {
  const _RowColumnExample();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ExampleDot(color: const Color(0xFF245B52)),
            const SizedBox(width: 8),
            _ExampleDot(color: const Color(0xFF76A99B)),
            const SizedBox(width: 8),
            _ExampleDot(color: const Color(0xFFC1D9D0)),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Row inside Column',
          style: TextStyle(color: Color(0xFF65766F), fontSize: 11),
        ),
      ],
    );
  }
}

class _ExampleDot extends StatelessWidget {
  const _ExampleDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _StackContainerExample extends StatelessWidget {
  const _StackContainerExample();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 116,
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFFE7F1EC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: 8,
            right: 8,
            child: Icon(Icons.event, color: Color(0xFF568A7B), size: 18),
          ),
          const Positioned(
            left: 10,
            bottom: 10,
            child: Text(
              'Event card',
              style: TextStyle(
                color: Color(0xFF245B52),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          Positioned(
            right: 9,
            bottom: 10,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFD49A52),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandedExample extends StatelessWidget {
  const _ExpandedExample();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFFDCEAE4),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE7F1EC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Expanded child',
                style: TextStyle(
                  color: Color(0xFF245B52),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekTwoEventList extends StatelessWidget {
  const _WeekTwoEventList({
    required this.events,
    required this.selectedEvent,
    required this.query,
    required this.onEventSelected,
  });

  final List<({String title, String description, int fee})> events;
  final String? selectedEvent;
  final String query;
  final ValueChanged<String> onEventSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ListView + InkWell',
              style: TextStyle(
                color: Color(0xFF183D37),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap a sample event row to select it.',
              style: TextStyle(color: Color(0xFF65766F), fontSize: 12),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 218,
              child: events.isEmpty
                  ? Center(
                      child: Text(
                        'No sample events match "$query".',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF65766F)),
                      ),
                    )
                  : ListView.separated(
                      key: const Key('week2-event-list'),
                      itemCount: events.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1, indent: 42),
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final selected = event.title == selectedEvent;
                        final eventKey = event.title.toLowerCase().replaceAll(
                          ' ',
                          '-',
                        );
                        return InkWell(
                          key: Key('week2-event-$eventKey'),
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => onEventSelected(event.title),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected
                                      ? Icons.radio_button_checked
                                      : Icons.event_outlined,
                                  color: const Color(0xFF245B52),
                                  size: 19,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        event.title,
                                        style: const TextStyle(
                                          color: Color(0xFF304B42),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        event.description,
                                        style: const TextStyle(
                                          color: Color(0xFF65766F),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '\$${event.fee}',
                                  style: const TextStyle(
                                    color: Color(0xFF245B52),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              selectedEvent == null
                  ? 'Selected event: none'
                  : 'Selected event: $selectedEvent',
              key: const Key('week2-selected-event'),
              style: const TextStyle(
                color: Color(0xFF245B52),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekTwoEventControls extends StatelessWidget {
  const _WeekTwoEventControls({
    required this.onPressed,
    required this.buttonPresses,
    required this.gestureTaps,
    required this.onGestureTap,
    required this.onQueryChanged,
  });

  final VoidCallback onPressed;
  final int buttonPresses;
  final int gestureTaps;
  final VoidCallback onGestureTap;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'TextField.onChanged + callbacks',
              style: TextStyle(
                color: Color(0xFF183D37),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('week2-event-search'),
              onChanged: onQueryChanged,
              decoration: const InputDecoration(
                labelText: 'Filter sample events',
                hintText: 'Type an event name',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('week2-action-button'),
              onPressed: onPressed,
              icon: const Icon(Icons.touch_app_outlined),
              label: Text('Button pressed $buttonPresses times'),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              key: const Key('week2-gesture-area'),
              onTap: onGestureTap,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F1E7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.ads_click_outlined,
                      color: Color(0xFFB77C37),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'GestureDetector tapped $gestureTaps times',
                        key: const Key('week2-gesture-count'),
                        style: const TextStyle(
                          color: Color(0xFF79582E),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLinkCard extends StatelessWidget {
  const _QuickLinkCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('quick-link-${title.toLowerCase()}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF245B52), size: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF65766F),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionPlaceholder extends StatelessWidget {
  const _SectionPlaceholder({
    required this.section,
    required this.onBackToOverview,
  });

  final String section;
  final VoidCallback onBackToOverview;

  @override
  Widget build(BuildContext context) {
    final isEvents = section == 'Events';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isEvents
                  ? Icons.event_busy_outlined
                  : Icons.receipt_long_outlined,
              color: const Color(0xFF245B52),
              size: 32,
            ),
            const SizedBox(height: 18),
            Text(
              '$section are not connected in this Week 2 demo.',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: const Color(0xFF183D37),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Payment workflows are a later exercise. Week 3 persistence is currently implemented for campus event records.',
              style: TextStyle(color: Color(0xFF65766F), height: 1.5),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onBackToOverview,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to overview'),
            ),
          ],
        ),
      ),
    );
  }
}
