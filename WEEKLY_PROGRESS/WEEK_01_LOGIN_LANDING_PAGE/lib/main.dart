import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CampusEventApp());
}

class CampusEventApp extends StatefulWidget {
  const CampusEventApp({super.key});

  @override
  State<CampusEventApp> createState() => _CampusEventAppState();
}

class _CampusEventAppState extends State<CampusEventApp> {
  String? _username;

  void _signIn(String username) => setState(() => _username = username);

  void _signOut() => setState(() => _username = null);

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
      home: _username == null
          ? LoginPage(onLogin: _signIn)
          : DashboardPage(username: _username!, onLogout: _signOut),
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
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF304B42),
            fontWeight: FontWeight.w600,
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
                        'Week 1 demo only: any username and a password of 6+ characters continue. No account is verified.',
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
    super.key,
  });

  final String username;
  final VoidCallback onLogout;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  static const _sections = [
    (label: 'Overview', icon: Icons.space_dashboard_outlined),
    (label: 'Events', icon: Icons.event_outlined),
    (label: 'Payments', icon: Icons.payments_outlined),
  ];

  void _selectSection(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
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
                if (isWide) ...[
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
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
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
  });

  final String username;
  final int selectedIndex;
  final ValueChanged<int> onSelectSection;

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
            ] else ...[
              const SizedBox(height: 18),
              _SectionPlaceholder(
                section: title,
                onBackToOverview: () => onSelectSection(0),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'Week 1 demonstration · no live finance data is connected',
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
              '$section are not connected in this Week 1 demo.',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: const Color(0xFF183D37),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This page is a navigation example. Data management and storage belong to later project exercises.',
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
