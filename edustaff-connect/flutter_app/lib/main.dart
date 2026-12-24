import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api_service.dart';

const blue = Color(0xFF1A56F0),
    ink = Color(0xFF0F172A),
    muted = Color(0xFF64748B),
    border = Color(0xFFD7E0EC);

void main() => runApp(const EduStaffApp());

class EduStaffApp extends StatefulWidget {
  const EduStaffApp({super.key});
  @override
  State<EduStaffApp> createState() => _EduStaffAppState();
}

class _EduStaffAppState extends State<EduStaffApp> {
  final api = ApiService();
  Map<String, dynamic>? user;
  bool loading = true;
  String error = '';
  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    try {
      if ((await api.readToken())?.isNotEmpty == true)
        user = Map<String, dynamic>.from(await api.request('GET', '/auth/me'));
    } catch (e) {
      await api.clearToken();
      error = '$e';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void signedIn(Map<String, dynamic> value) => setState(() {
    user = value;
    error = '';
  });
  Future<void> logout() async {
    try {
      await api.request('POST', '/auth/logout');
    } catch (_) {}
    await api.clearToken();
    if (mounted) setState(() => user = null);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'EduStaff',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue),
      scaffoldBackgroundColor: const Color(0xFFEAF2FF),
      fontFamily: 'Roboto',
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFBFDFF),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 12,
        ),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: blue, width: 1.5),
        ),
      ),
    ),
    home: loading
        ? const Scaffold(
            body: Center(child: CircularProgressIndicator(color: blue)),
          )
        : user == null
        ? LoginPage(api: api, initialError: error, onSuccess: signedIn)
        : AppShell(api: api, user: user!, onLogout: logout),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.api,
    required this.onSuccess,
    this.initialError = '',
  });
  final ApiService api;
  final ValueChanged<Map<String, dynamic>> onSuccess;
  final String initialError;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController(),
      phone = TextEditingController(),
      dob = TextEditingController(text: '1990-01-01');
  bool signup = false, visible = false, busy = false;
  String error = '';
  @override
  void initState() {
    super.initState();
    error = widget.initialError;
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    phone.dispose();
    dob.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final result = signup
          ? await widget.api.signUp({
              'name': name.text.trim(),
              'email': email.text.trim(),
              'phone': phone.text.trim(),
              'dateOfBirth': dob.text.trim(),
              'password': password.text,
            })
          : await widget.api.signIn(email.text, password.text);
      widget.onSuccess(result);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD9E9FF), Color(0xFFF5F9FF), Colors.white],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 44),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          color: blue,
                          borderRadius: BorderRadius.circular(29),
                          boxShadow: [
                            BoxShadow(
                              color: blue.withValues(alpha: .22),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.school_outlined,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'EduStaff',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: ink,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        signup
                            ? 'Create your teacher account'
                            : 'Sign in to your workspace',
                        style: const TextStyle(
                          color: Color(0xFF475569),
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Surface(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (error.isNotEmpty) ...[
                                ErrorBox(error),
                                const SizedBox(height: 12),
                              ],
                              if (signup) ...[
                                const LabelText('FULL NAME'),
                                TextField(
                                  controller: name,
                                  decoration: const InputDecoration(
                                    hintText: 'Your name',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const LabelText('PHONE'),
                                TextField(
                                  controller: phone,
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(
                                    hintText: 'Work phone',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const LabelText('DATE OF BIRTH'),
                                TextField(
                                  controller: dob,
                                  decoration: const InputDecoration(
                                    hintText: 'YYYY-MM-DD',
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              const LabelText('EMAIL'),
                              TextField(
                                controller: email,
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                decoration: const InputDecoration(
                                  hintText: 'name@school.edu',
                                ),
                              ),
                              const SizedBox(height: 15),
                              const LabelText('PASSWORD'),
                              TextField(
                                controller: password,
                                obscureText: !visible,
                                onSubmitted: (_) => submit(),
                                decoration: InputDecoration(
                                  hintText: 'Enter your password',
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => visible = !visible),
                                    icon: Icon(
                                      visible
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: muted,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 21),
                              FilledButton.icon(
                                onPressed: busy ? null : submit,
                                icon: busy
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        signup
                                            ? Icons.person_add_alt_1
                                            : Icons.login,
                                      ),
                                label: Text(
                                  busy
                                      ? 'Please wait…'
                                      : signup
                                      ? 'Create Teacher Account'
                                      : 'Sign In  →',
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: blue,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(52),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  Text(
                                    signup
                                        ? 'Already have an account? '
                                        : 'Don\'t have an account? ',
                                    style: const TextStyle(
                                      color: muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(() {
                                      signup = !signup;
                                      error = '';
                                    }),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      signup ? 'Sign In' : 'Sign Up',
                                      style: const TextStyle(
                                        decoration: TextDecoration.underline,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Secure access · Your school account',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (!widget.api.isConfigured)
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Text(
                            'API URL is not configured for this build.',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.api,
    required this.user,
    required this.onLogout,
  });
  final ApiService api;
  final Map<String, dynamic> user;
  final Future<void> Function() onLogout;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;
  bool get admin => widget.user['role'] == 'admin';
  Future<void> profile() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          ProfilePanel(user: widget.user, onLogout: widget.onLogout),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ContactsPage(
        api: widget.api,
        user: widget.user,
        onUpload: () => setState(() => tab = 1),
      ),
      UploadPage(api: widget.api, user: widget.user),
      CallsPage(api: widget.api, user: widget.user),
      SettingsPage(
        api: widget.api,
        user: widget.user,
        onLogout: widget.onLogout,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F8FF),
        surfaceTintColor: Colors.transparent,
        titleSpacing: 14,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: blue,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.school_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'EduStaff',
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => tab = 3),
            icon: const Icon(Icons.settings_outlined, color: muted),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              tooltip: 'Account details',
              onPressed: profile,
              icon: CircleAvatar(
                radius: 16,
                backgroundColor: blue,
                child: Text(
                  initial(widget.user['name']),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
            colors: [Color(0xFFDFECFF), Color(0xFFF4F8FF), Color(0xFFD9E9FF)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: IndexedStack(index: tab, children: pages),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 66,
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        backgroundColor: const Color(0xFFF7FAFF),
        indicatorColor: const Color(0xFFDCE8FF),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Contacts',
          ),
          NavigationDestination(
            icon: Icon(Icons.upload_outlined),
            selectedIcon: Icon(Icons.upload),
            label: 'Upload',
          ),
          NavigationDestination(
            icon: Icon(Icons.call_outlined),
            selectedIcon: Icon(Icons.call),
            label: 'Calls',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class ContactsPage extends StatefulWidget {
  const ContactsPage({
    super.key,
    required this.api,
    required this.user,
    required this.onUpload,
  });
  final ApiService api;
  final Map<String, dynamic> user;
  final VoidCallback onUpload;
  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final search = TextEditingController();
  List<Map<String, dynamic>> rows = [];
  List<Map<String, dynamic>> teachers = [];
  bool loading = true;
  String error = '', admission = '', department = '', teacher = '';
  bool filters = true;
  int total = 0;
  bool get admin => widget.user['role'] == 'admin';
  @override
  void initState() {
    super.initState();
    load();
    if (admin) loadTeachers();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> loadTeachers() async {
    try {
      teachers = List<Map<String, dynamic>>.from(
        await widget.api.request('GET', '/admin/teachers'),
      );
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> load() async {
    setState(() => {loading = true, error = ''});
    try {
      final r = await widget.api.request(
        'GET',
        '/contacts',
        query: {
          'search': search.text.trim(),
          'admissionType': admission,
          'department': department,
          if (admin) 'assignedTo': teacher,
          'page': 1,
          'pageSize': 50,
        },
      );
      rows = List<Map<String, dynamic>>.from(r['contacts'] ?? []);
      total = r['total'] ?? rows.length;
    } catch (e) {
      error = '$e';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> del(Map<String, dynamic> c) async {
    if (!await confirmBox(
      context,
      'Delete student?',
      'This contact will be permanently removed.',
    ))
      return;
    try {
      await widget.api.request('DELETE', '/contacts/${c['_id']}');
      await load();
    } catch (e) {
      if (mounted) toast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: load,
    color: blue,
    child: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Heading(
          eyebrow: 'CONTACTS',
          title: 'Contacts',
          subtitle: 'Call a student and the attempt is tracked automatically.',
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: search,
                onSubmitted: (_) => load(),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search students...',
                ),
              ),
            ),
            const SizedBox(width: 7),
            FilledButton.icon(
              onPressed:
                  widget.user['permissions']?['canUploadStudents'] == true
                  ? widget.onUpload
                  : null,
              icon: const Icon(Icons.add, size: 17),
              label: const Text('Add Student'),
              style: FilledButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Surface(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.filter_alt_outlined,
                      size: 17,
                      color: blue,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Filter students  $total matching',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(
                        () => {
                          search.clear(),
                          admission = '',
                          department = '',
                          teacher = '',
                        },
                      ),
                      child: const Text('Clear'),
                    ),
                    IconButton(
                      onPressed: () => setState(() => filters = !filters),
                      icon: Icon(
                        filters ? Icons.expand_less : Icons.expand_more,
                      ),
                    ),
                  ],
                ),
                if (filters) ...[
                  TextField(
                    onSubmitted: (_) => load(),
                    onChanged: (v) => search.text = v,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search, size: 16),
                      hintText: 'Search student name...',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      _select('ADMISSION TYPE', admission, [
                        '',
                        'Regular',
                        'Lateral Entry',
                        'Part Time',
                      ], (v) => admission = v),
                      _select('DEPARTMENT', department, [
                        '',
                        'CSE',
                        'Civil',
                        'AI/ML',
                        'Mech',
                        'ECE',
                        'EEE',
                        'Automobile',
                      ], (v) => department = v),
                      if (admin)
                        _select(
                          'ASSIGNED TEACHER',
                          teacher,
                          ['', ...teachers.map((t) => '${t['id']}')],
                          (v) => teacher = v,
                          labels: [
                            'All',
                            ...teachers.map((t) => '${t['name']}'),
                          ],
                        ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: FilledButton(
                        onPressed: load,
                        style: FilledButton.styleFrom(backgroundColor: blue),
                        child: const Text('Apply filters'),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (error.isNotEmpty) ErrorBox(error),
        if (loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: CircularProgressIndicator(color: blue),
            ),
          ),
        if (!loading && rows.isEmpty)
          const Surface(
            child: Padding(
              padding: EdgeInsets.all(22),
              child: Center(
                child: Text(
                  'No students match these filters.',
                  style: TextStyle(color: muted),
                ),
              ),
            ),
          ),
        ...rows.map(
          (c) => ContactCard(
            contact: c,
            admin: admin,
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) =>
                  DetailsPanel(api: widget.api, user: widget.user, contact: c),
            ).then((_) => load()),
            onCall: () async {
              try {
                await widget.api.request(
                  'POST',
                  '/calls',
                  body: {'contactId': c['_id']},
                );
                if (mounted)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Call attempt recorded.')),
                  );
              } catch (e) {
                if (mounted) toast(context, e);
              }
            },
            onDelete: admin ? () => del(c) : null,
          ),
        ),
      ],
    ),
  );
  Widget _select(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> change, {
    List<String>? labels,
  }) => SizedBox(
    width: 165,
    child: DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: List.generate(
        options.length,
        (i) => DropdownMenuItem(
          value: options[i],
          child: Text(labels?[i] ?? (options[i].isEmpty ? 'All' : options[i])),
        ),
      ),
      onChanged: (v) => setState(() => change(v ?? '')),
    ),
  );
}

Future<void> openPhoneApp(String phone, {required bool message}) async {
  final cleaned = phone.trim();
  if (cleaned.isEmpty) return;
  final uri = Uri(scheme: message ? 'sms' : 'tel', path: cleaned);
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.contact,
    required this.admin,
    required this.onTap,
    required this.onCall,
    this.onDelete,
  });
  final Map<String, dynamic> contact;
  final bool admin;
  final VoidCallback onTap, onCall;
  final VoidCallback? onDelete;
  @override
  Widget build(BuildContext context) {
    final s = asMap(contact['student']);
    final name = '${s['name'] ?? contact['name'] ?? 'Student'}';
    final phone = '${contact['phone'] ?? ''}';
    final sub = [
      '${s['admissionType'] ?? ''}',
      '${s['department'] ?? ''}',
    ].where((x) => x.isNotEmpty).join(' · ');
    return Surface(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: const Color(0xFFE5EEFF),
                child: Text(
                  initial(name),
                  style: const TextStyle(
                    color: blue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (sub.isNotEmpty)
                      Text(
                        sub,
                        style: const TextStyle(fontSize: 9, color: muted),
                      ),
                    Text(
                      phone,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => openPhoneApp(phone, message: true),
                icon: const Icon(
                  Icons.message_outlined,
                  color: Colors.white,
                  size: 17,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF10A878),
                  fixedSize: const Size(36, 36),
                ),
              ),
              IconButton(
                onPressed: () async {
                  await openPhoneApp(phone, message: false);
                  onCall();
                },
                icon: const Icon(Icons.call, color: Colors.white, size: 17),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  fixedSize: const Size(36, 36),
                ),
              ),
              if (admin && onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                    size: 17,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFEF3340),
                    fixedSize: const Size(36, 36),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class UploadPage extends StatefulWidget {
  const UploadPage({super.key, required this.api, required this.user});
  final ApiService api;
  final Map<String, dynamic> user;
  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  static const fallbackSchools = [
    'Bishop Fransis Matriculation School',
    'Gov. High School',
    'Don Bosco School',
    'SNS School',
    'Sidhi Intranational School',
  ];
  final name = TextEditingController(),
      phone = TextEditingController(),
      notes = TextEditingController(),
      schoolController = TextEditingController(),
      teacherName = TextEditingController(),
      teacherEmail = TextEditingController(),
      teacherPhone = TextEditingController(),
      teacherDob = TextEditingController(),
      teacherPassword = TextEditingController();
  static const admissionOptions = ['Regular', 'Lateral Entry', 'Part Time'];
  static const departmentOptions = ['CSE', 'Civil', 'AI/ML', 'Mech', 'ECE', 'EEE', 'Automobile'];
  static const partTimeDepartments = ['EEE', 'Mech'];
  String admission = '', department = '', school = '', error = '', message = '';
  bool schoolOther = false;
  List<String> schoolOptions = fallbackSchools;
  bool csv = false, teacherCsv = false, busy = false;
  PlatformFile? file;
  Map<String, dynamic>? preview;
  bool get admin => widget.user['role'] == 'admin';
  @override
  void initState() {
    super.initState();
    loadSchoolOptions();
  }

  Future<void> loadSchoolOptions() async {
    try {
      final fields = await widget.api.request('GET', '/custom-fields');
      final matching = (fields as List).cast<Map>().where((field) => field['key'] == 'school').toList();
      final schoolField = matching.isEmpty ? null : matching.first;
      final options = (schoolField?['options'] as List? ?? const [])
          .map((option) => '${option is Map ? option['value'] : option}')
          .where((value) => value.isNotEmpty)
          .toList();
      if (options.isNotEmpty && mounted) setState(() => schoolOptions = options);
    } catch (_) {}
  }
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    notes.dispose();
    schoolController.dispose();
    teacherName.dispose();
    teacherEmail.dispose();
    teacherPhone.dispose();
    teacherDob.dispose();
    teacherPassword.dispose();
    super.dispose();
  }

  Future<void> submitStudent() async {
    if (schoolOther) school = schoolController.text.trim();
    setState(() => {busy = true, error = ''});
    try {
      if (schoolOther && school.isNotEmpty) {
        final fields = await widget.api.request('GET', '/custom-fields');
        final matching = (fields as List).cast<Map>().where((field) => field['key'] == 'school').toList();
        if (matching.isNotEmpty) {
          final field = matching.first;
          final options = (field['options'] as List? ?? const []).map((option) => Map<String, dynamic>.from(option)).toList();
          if (!options.any((option) => option['value'] == school)) {
            await widget.api.request('PATCH', '/custom-fields/${field['_id']}', body: {'options': [...options, {'value': school, 'label': school}]});
          }
        }
      }
      await widget.api.request(
        'POST',
        '/uploads/manual',
        body: {
          'studentName': name.text.trim(),
          'admissionType': admission,
          'department': department,
          'guardianPhone': phone.text.trim(),
          'notes': notes.text.trim(),
          'customFields': {'school': school},
        },
      );
      setState(() => message = 'Student added successfully.');
      name.clear();
      phone.clear();
      notes.clear();
    } catch (e) {
      setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submitTeacher() async {
    setState(() => {busy = true, error = ''});
    try {
      await widget.api.request(
        'POST',
        '/uploads/teachers/manual',
        body: {
          'name': teacherName.text.trim(),
          'email': teacherEmail.text.trim(),
          'phone': teacherPhone.text.trim(),
          'dateOfBirth': teacherDob.text.trim(),
          'password': teacherPassword.text,
        },
      );
      setState(() => message = 'Teacher account created successfully.');
      teacherName.clear();
      teacherEmail.clear();
      teacherPhone.clear();
      teacherDob.clear();
      teacherPassword.clear();
    } catch (e) {
      setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pick() async {
    final f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (f != null)
      setState(() => {file = f, preview = null, error = '', message = ''});
  }

  Future<void> process(bool import) async {
    if (file == null) return;
    setState(() => {busy = true, error = ''});
    try {
      final bytes = await file!.readAsBytes();
      final r = await widget.api.upload(
        teacherCsv
            ? '/uploads/teachers/csv/${import ? 'import' : 'preview'}'
            : '/uploads/csv/${import ? 'import' : 'preview'}',
        file!.name,
        bytes,
      );
      if (import) {
        setState(
          () => {
            message = 'Created ${r['created'] ?? r['imported'] ?? 0} records.',
            file = null,
            preview = null,
          },
        );
      } else {
        setState(() => preview = Map<String, dynamic>.from(r));
      }
    } catch (e) {
      setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(
    String label,
    TextEditingController c, {
    bool secret = false,
    String? hint,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LabelText(label),
      TextField(
        controller: c,
        obscureText: secret,
        decoration: InputDecoration(hintText: hint),
      ),
      const SizedBox(height: 10),
    ],
  );

  Widget dropdownField(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LabelText(label),
      DropdownButtonFormField<String>(
        value: value.isEmpty ? null : value,
        hint: const Text('Select'),
        items: options
            .map((option) => DropdownMenuItem(value: option, child: Text(option)))
            .toList(),
        onChanged: onChanged,
        decoration: const InputDecoration(),
      ),
      const SizedBox(height: 10),
    ],
  );
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(12),
    children: [
      const Heading(
        eyebrow: 'UPLOAD',
        title: 'Upload',
        subtitle: 'Add students or create teacher accounts.',
      ),
      Surface(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Student Upload',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(height: 12),
              if (admin)
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Student Upload')),
                    ButtonSegment(value: true, label: Text('Teacher Upload')),
                  ],
                  selected: {teacherCsv},
                  onSelectionChanged: (s) => setState(
                    () => {
                      teacherCsv = s.first,
                      csv = false,
                      error = '',
                      message = '',
                    },
                  ),
                ),
              const SizedBox(height: 9),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Manual Entry')),
                  ButtonSegment(value: true, label: Text('CSV Upload')),
                ],
                selected: {csv},
                onSelectionChanged: (s) {
                  if (s.first &&
                      widget.user['permissions']?['canBulkUpload'] != true) {
                    toast(context, 'CSV imports require administrator access.');
                    return;
                  }
                  setState(() => {csv = s.first, error = '', message = ''});
                },
              ),
              if (!csv && !teacherCsv) ...[
                const SizedBox(height: 15),
                field('STUDENT NAME *', name, hint: 'John Doe'),
                dropdownField(
                  'SCHOOL',
                  school,
                  [...schoolOptions, 'Others'],
                  (value) => setState(() {
                    schoolOther = value == 'Others';
                    if (!schoolOther) school = value ?? '';
                  }),
                ),
                if (schoolOther)
                  field('NEW SCHOOL NAME *', schoolController, hint: 'Enter school name'),
                dropdownField(
                  'ADMISSION TYPE *',
                  admission,
                  admissionOptions,
                  (value) => setState(() {
                    admission = value ?? '';
                    final allowed = admission == 'Part Time'
                        ? partTimeDepartments
                        : departmentOptions;
                    if (!allowed.contains(department)) department = '';
                  }),
                ),
                dropdownField(
                  'DEPARTMENT *',
                  department,
                  admission == 'Part Time'
                      ? partTimeDepartments
                      : departmentOptions,
                  (value) => setState(() => department = value ?? ''),
                ),
                field(
                  'PARENT/GUARDIAN PHONE *',
                  phone,
                  hint: '+1 555-123-4567',
                ),
                field('NOTES', notes, hint: 'Additional notes...'),
                FilledButton(
                  onPressed: busy ? null : submitStudent,
                  style: FilledButton.styleFrom(backgroundColor: blue),
                  child: Text(busy ? 'Saving…' : 'Add Student'),
                ),
              ],
              if (!csv && teacherCsv) ...[
                const SizedBox(height: 15),
                field('TEACHER NAME *', teacherName, hint: 'Jane Doe'),
                field('EMAIL *', teacherEmail, hint: 'teacher@school.edu'),
                field('PHONE *', teacherPhone, hint: '+1 555-123-4567'),
                field('DATE OF BIRTH', teacherDob, hint: 'YYYY-MM-DD'),
                field(
                  'PASSWORD *',
                  teacherPassword,
                  secret: true,
                  hint: 'Minimum 6 characters',
                ),
                FilledButton(
                  onPressed: busy ? null : submitTeacher,
                  style: FilledButton.styleFrom(backgroundColor: blue),
                  child: Text(busy ? 'Creating…' : 'Create Teacher Account'),
                ),
              ],
              if (csv) ...[
                const SizedBox(height: 15),
                const Text('Select a CSV file to preview and import.'),
                const SizedBox(height: 9),
                OutlinedButton.icon(
                  onPressed: pick,
                  icon: const Icon(Icons.folder_open),
                  label: Text(file?.name ?? 'Select CSV file'),
                ),
                if (file != null)
                  FilledButton(
                    onPressed: busy ? null : () => process(false),
                    child: Text(busy ? 'Please wait…' : 'Validate CSV'),
                  ),
                if (preview != null) ...[
                  Text(
                    '${preview!['totalRows']} rows · ${preview!['validRows']} valid',
                  ),
                  FilledButton(
                    onPressed: busy ? null : () => process(true),
                    child: const Text('Import CSV'),
                  ),
                ],
              ],
              if (error.isNotEmpty) ErrorBox(error),
              if (message.isNotEmpty)
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
      if (!admin)
        const Padding(
          padding: EdgeInsets.all(10),
          child: Text(
            'Teacher access allows manual student entry. CSV imports and teacher account management are admin-only.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ),
    ],
  );
}

class CallsPage extends StatefulWidget {
  const CallsPage({super.key, required this.api, required this.user});
  final ApiService api;
  final Map<String, dynamic> user;
  @override
  State<CallsPage> createState() => _CallsPageState();
}

class _CallsPageState extends State<CallsPage> {
  List<Map<String, dynamic>> calls = [];
  Map<String, dynamic> summary = {};
  bool loading = true;
  String filter = '', error = '';
  bool get admin => widget.user['role'] == 'admin';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => {loading = true, error = ''});
    try {
      final r = await widget.api.request('GET', '/calls');
      calls = List<Map<String, dynamic>>.from(r['calls'] ?? []);
      summary = asMap(r['summary']);
    } catch (e) {
      error = '$e';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> change(Map<String, dynamic> c, String status) async {
    try {
      await widget.api.request(
        'PATCH',
        '/calls/${c['_id']}',
        body: {'status': status},
      );
      await load();
    } catch (e) {
      if (mounted) toast(context, e);
    }
  }

  Future<void> note(Map<String, dynamic> c) async {
    final t = TextEditingController();
    String interest = '';
    final result = await showDialog<String?>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add call note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: t,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Write a note...'),
              ),
              const SizedBox(height: 10),
              if ((c['notes'] as List? ?? const []).isEmpty)
                Wrap(
                  spacing: 6,
                  children: [
                    ChoiceChip(
                      selectedColor: const Color(0xFFDDF7EA),
                      label: const Text(
                        'Interested',
                        style: TextStyle(color: Color(0xFF087443)),
                      ),
                      selected: interest == 'interested',
                      onSelected: (_) => setDialogState(
                        () => interest = interest == 'interested'
                            ? ''
                            : 'interested',
                      ),
                    ),
                    ChoiceChip(
                      selectedColor: const Color(0xFFFFE4E6),
                      label: const Text(
                        'Not interested',
                        style: TextStyle(color: Color(0xFFB4232E)),
                      ),
                      selected: interest == 'not_interested',
                      onSelected: (_) => setDialogState(
                        () => interest = interest == 'not_interested'
                            ? ''
                            : 'not_interested',
                      ),
                    ),
                  ],
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, interest),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != null && t.text.trim().isNotEmpty) {
      try {
        await widget.api.request(
          'POST',
          '/calls/${c['_id']}/notes',
          body: {'summary': t.text.trim(), 'interest': result},
        );
        await load();
      } catch (e) {
        if (mounted) toast(context, e);
      }
    }
  }

  Future<void> setInterest(
    Map<String, dynamic> c,
    Map<String, dynamic> n,
    String value,
  ) async {
    try {
      await widget.api.request(
        'PATCH',
        '/calls/${c['_id']}/notes/${n['_id']}',
        body: {'interest': value},
      );
      await load();
    } catch (e) {
      if (mounted) toast(context, e);
    }
  }

  void showNotesTable(Map<String, dynamic> call) {
    final notes = List<Map<String, dynamic>>.from(
      (call['notes'] as List? ?? const []).whereType<Map>().map(
        (n) => Map<String, dynamic>.from(n),
      ),
    );
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Messages and notes'),
        content: SizedBox(
          width: double.maxFinite,
          child: notes.isEmpty
              ? const Text('No messages or notes recorded yet.')
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: SingleChildScrollView(
                    child: Table(
                      border: TableBorder.all(color: const Color(0xFFD7DEE8), width: .8),
                      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                      columnWidths: const {
                        0: FixedColumnWidth(88),
                        1: FlexColumnWidth(1),
                      },
                      children: [
                        const TableRow(decoration: BoxDecoration(color: Color(0xFFEAF1FF)), children: [
                          Padding(padding: EdgeInsets.all(9), child: Text('Date', maxLines: 1, softWrap: false, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                          Padding(padding: EdgeInsets.all(9), child: Text('Message', maxLines: 1, softWrap: false, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
                        ]),
                        ...notes.map((n) {
                          return TableRow(children: [
                            Padding(padding: const EdgeInsets.all(10), child: Text(dateText(n['createdAt']), maxLines: 1, softWrap: false, style: const TextStyle(fontSize: 10, color: muted))),
                            Padding(padding: const EdgeInsets.all(10), child: Text('${n['summary'] ?? 'No message text'}', softWrap: true, style: const TextStyle(fontWeight: FontWeight.w700))),
                          ]);
                        }),
                      ],
                    ),
                  ),
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = calls.where((c) {
      if (filter == 'interested' || filter == 'not_interested') {
        return (c['notes'] as List? ?? const []).any(
          (n) => n is Map && n['isFirstNoteForContact'] == true && n['interest'] == filter,
        );
      }
      return filter.isEmpty || '${c['status']}' == filter;
    }).toList()
      ..sort((a, b) {
        int priority(Map<String, dynamic> c) {
          final notes = (c['notes'] as List? ?? const []);
          final first = notes.whereType<Map>().firstWhere(
            (n) => n['isFirstNoteForContact'] == true,
            orElse: () => const {},
          );
          if (first['interest'] == 'interested') return 0;
          if (first['interest'] == 'not_interested') return 2;
          return 1;
        }
        return priority(a).compareTo(priority(b));
      });
    return RefreshIndicator(
      onRefresh: load,
      color: blue,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Heading(
            eyebrow: 'CALLS',
            title: 'Calls',
            subtitle:
                'Every call, its outcome and the notes recorded against it.',
          ),
          Row(
            children: [
              Expanded(
                child: Metric(
                  icon: Icons.call_outlined,
                  value: '${summary['total'] ?? calls.length}',
                  label: 'Total calls',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Metric(
                  icon: Icons.call,
                  value: '${summary['attended'] ?? 0}',
                  label: 'Attended',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Metric(
                  icon: Icons.call_missed_outgoing,
                  value: '${summary['unanswered'] ?? 0}',
                  label: 'Unanswered',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Metric(
                  icon: Icons.trending_up,
                  value: '${summary['attendedRate'] ?? 0}%',
                  label: 'Attend rate',
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children:
                [
                      '',
                      'ringing',
                      'attended',
                      'missed',
                      'no-answer',
                      'busy',
                      'interested',
                      'not_interested',
                    ]
                    .map(
                      (s) => ChoiceChip(
                        label: Text(
                          s.isEmpty
                              ? 'All'
                              : s == 'not_interested'
                              ? 'Not interested'
                              : titleCase(s),
                        ),
                        selected: filter == s,
                        selectedColor: blue,
                        labelStyle: TextStyle(
                          color: filter == s ? Colors.white : ink,
                        ),
                        onSelected: (_) => setState(() => filter = s),
                      ),
                    )
                    .toList(),
          ),
          if (error.isNotEmpty) ErrorBox(error),
          if (loading)
            const Center(child: CircularProgressIndicator(color: blue)),
          ...visible.map(
            (c) => CallCard(
              call: c,
              admin: admin,
              onStatus: (s) => change(c, s),
              onNote: () => note(c),
              onNotes: () => showNotesTable(c),
              onInterest: (n, v) => setInterest(c, n, v),
              onDelete: admin
                  ? () async {
                      if (await confirmBox(
                        context,
                        'Delete call?',
                        'The call and its notes will be removed.',
                      )) {
                        await widget.api.request(
                          'DELETE',
                          '/calls/${c['_id']}',
                        );
                        await load();
                      }
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class CallCard extends StatelessWidget {
  const CallCard({
    super.key,
    required this.call,
    required this.admin,
    required this.onStatus,
    required this.onNote,
    required this.onNotes,
    required this.onInterest,
    this.onDelete,
  });
  final Map<String, dynamic> call;
  final bool admin;
  final ValueChanged<String> onStatus;
  final VoidCallback onNote;
  final VoidCallback onNotes;
  final void Function(Map<String, dynamic>, String) onInterest;
  final VoidCallback? onDelete;
  @override
  Widget build(BuildContext context) {
    final name = '${call['studentName'] ?? call['contactName'] ?? 'Student'}';
    final notes = List<Map<String, dynamic>>.from(
      (call['notes'] as List? ?? const []).whereType<Map>().map(
        (n) => Map<String, dynamic>.from(n),
      ),
    );
    return Surface(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE5EEFF),
                  child: Text(
                    initial(name),
                    style: const TextStyle(color: blue),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      Text(
                        '${call['phone'] ?? ''} · ${dateText(call['startedAt'])}',
                        style: const TextStyle(color: muted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Text(
                  titleCase('${call['status'] ?? ''}'),
                  style: const TextStyle(
                    color: blue,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'note', child: Text('Add note')),
                    if (admin)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete call'),
                      ),
                  ],
                  onSelected: (v) {
                    if (v == 'note') onNote();
                    if (v == 'delete') onDelete?.call();
                  },
                ),
              ],
            ),
            Wrap(
              spacing: 4,
              runSpacing: 3,
              children: [
                for (final s in const [
                  'attended',
                  'missed',
                  'no-answer',
                  'busy',
                ])
                  TextButton(
                    onPressed: () => onStatus(s),
                    child: Text(titleCase(s)),
                  ),
                TextButton.icon(
                  onPressed: onNotes,
                  icon: const Icon(Icons.notes, size: 15),
                  label: Text('Notes ${call['notesCount'] ?? 0}'),
                ),
              ],
            ),
            if (notes.isNotEmpty)
              Builder(builder: (_) {
                final tag = notes.firstWhere(
                  (n) => n['isFirstNoteForContact'] == true,
                  orElse: () => const {},
                )['interest'];
                if (tag != 'interested' && tag != 'not_interested') {
                  return const SizedBox.shrink();
                }
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    label: Text(tag == 'interested' ? 'Interested' : 'Not interested'),
                    backgroundColor: tag == 'interested'
                        ? const Color(0xFFDDF7EA)
                        : const Color(0xFFFFE4E6),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class DetailsPanel extends StatefulWidget {
  const DetailsPanel({
    super.key,
    required this.api,
    required this.user,
    required this.contact,
  });
  final ApiService api;
  final Map<String, dynamic> user, contact;
  @override
  State<DetailsPanel> createState() => _DetailsPanelState();
}

class _DetailsPanelState extends State<DetailsPanel> {
  List<dynamic> history = [];
  List<Map<String, dynamic>> teachers = [];
  bool loading = true;
  bool get admin => widget.user['role'] == 'admin';
  @override
  void initState() {
    super.initState();
    load();
    if (admin) loadTeachers();
  }

  Future<void> loadTeachers() async {
    try {
      teachers = List<Map<String, dynamic>>.from(await widget.api.request('GET', '/admin/teachers'));
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> load() async {
    try {
      history = List<dynamic>.from(
        await widget.api.request(
          'GET',
          '/communications/contact/${widget.contact['_id']}',
        ),
      );
      if (admin)
        teachers = List<Map<String, dynamic>>.from(
          await widget.api.request('GET', '/admin/teachers'),
        );
    } catch (_) {
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> edit() async {
    final student = asMap(widget.contact['student']);
    final n = TextEditingController(
          text: '${student['name'] ?? widget.contact['name'] ?? ''}',
        ),
        p = TextEditingController(text: '${widget.contact['phone'] ?? ''}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit student'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: n,
              decoration: const InputDecoration(labelText: 'Student name'),
            ),
            TextField(
              controller: p,
              decoration: const InputDecoration(labelText: 'Guardian phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await widget.api.request(
          'PATCH',
          '/contacts/${widget.contact['_id']}',
          body: {
            'name': n.text,
            'phone': p.text,
            'student': {...student, 'name': n.text},
          },
        );
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) toast(context, e);
      }
    }
  }

  Future<void> addNote() async {
    final t = TextEditingController();
    String interest = '';
    final result = await showDialog<String?>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: t,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Write a note...'),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: [
                  ChoiceChip(
                    selectedColor: const Color(0xFFDDF7EA),
                    label: const Text(
                      'Interested',
                      style: TextStyle(color: Color(0xFF087443)),
                    ),
                    selected: interest == 'interested',
                    onSelected: (_) => setDialogState(
                      () => interest = interest == 'interested'
                          ? ''
                          : 'interested',
                    ),
                  ),
                  ChoiceChip(
                    selectedColor: const Color(0xFFFFE4E6),
                    label: const Text(
                      'Not interested',
                      style: TextStyle(color: Color(0xFFB4232E)),
                    ),
                    selected: interest == 'not_interested',
                    onSelected: (_) => setDialogState(
                      () => interest = interest == 'not_interested'
                          ? ''
                          : 'not_interested',
                    ),
                  ),
                ],
              ),
              if (admin) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: widget.contact['assignedTo']?['_id']?.toString() ?? widget.contact['assignedTo']?.toString(),
                  decoration: const InputDecoration(labelText: 'Assigned teacher'),
                  items: teachers.map((t) => DropdownMenuItem(value: '${t['id']}', child: Text('${t['name']}'))).toList(),
                  onChanged: (teacherId) async {
                    if (teacherId == null) return;
                    final current = widget.contact['assignedTo'];
                    if (current != null && '${current['_id'] ?? current}' != teacherId) {
                      final ok = await confirmBox(context, 'Change teacher assignment?', 'This student is already assigned. Change to the selected teacher?');
                      if (!ok) return;
                    }
                    try {
                      await widget.api.request('PATCH', '/admin/contacts/${widget.contact['_id']}/assignment', body: {'teacherId': teacherId});
                      if (mounted) toast(context, 'Student assigned to ${teachers.firstWhere((t) => '${t['id']}' == teacherId)['name']}');
                    } catch (e) { if (mounted) toast(context, e); }
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, interest),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != null && t.text.trim().isNotEmpty) {
      try {
        await widget.api.request(
          'POST',
          '/activities',
          body: {
            'contactId': widget.contact['_id'],
            'summary': t.text.trim(),
            'interest': result,
            'type': 'note',
          },
        );
        await load();
      } catch (e) {
        if (mounted) toast(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = asMap(widget.contact['student']),
        name = '${s['name'] ?? widget.contact['name'] ?? 'Student'}';
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: .78,
          maxChildSize: .94,
          builder: (context, scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFFE5EEFF),
                    child: Text(
                      initial(name),
                      style: const TextStyle(color: blue),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                        const Text(
                          'Student details and communication history',
                          style: TextStyle(fontSize: 10, color: muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  InfoCard(
                    label: 'ADMISSION / YEAR',
                    value: '${s['admissionType'] ?? '—'}',
                  ),
                  InfoCard(
                    label: 'DEPARTMENT',
                    value: '${s['department'] ?? '—'}',
                  ),
                  InfoCard(
                    label: 'PARENT / GUARDIAN PHONE',
                    value: '${widget.contact['phone'] ?? '—'}',
                  ),
                  if (admin)
                    InfoCard(
                      label: 'STATUS',
                      value: '${widget.contact['status'] ?? '—'}',
                    ),
                ],
              ),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Communication history',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: addNote,
                    icon: const Icon(Icons.add, size: 15),
                    label: const Text('Add Note'),
                  ),
                  if (widget.user['permissions']?['canEditContacts'] == true)
                    IconButton(
                      onPressed: edit,
                      icon: const Icon(Icons.edit_outlined, color: blue),
                    ),
                ],
              ),
              if (loading)
                const Center(child: CircularProgressIndicator(color: blue)),
              ...history.map(
                (h) => Surface(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.call_outlined, color: blue),
                    title: Text(
                      '${h['kind'] ?? h['type'] ?? 'Activity'}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${h['summary'] ?? h['outcome'] ?? 'Recorded'}',
                    ),
                    trailing: Text(
                      dateText(h['createdAt']),
                      style: const TextStyle(fontSize: 9, color: muted),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.api,
    required this.user,
    required this.onLogout,
  });
  final ApiService api;
  final Map<String, dynamic> user;
  final Future<void> Function() onLogout;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Map<String, dynamic> metrics = {}, db = {};
  List<Map<String, dynamic>> teachers = [];
  String error = '';
  bool loading = true;
  bool get admin => widget.user['role'] == 'admin';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (!admin) {
      setState(() => loading = false);
      return;
    }
    setState(() => loading = true);
    try {
      final r = await Future.wait([
        widget.api.request('GET', '/admin/metrics'),
        widget.api.request('GET', '/admin/teachers'),
        widget.api.request('GET', '/admin/database/status'),
      ]);
      metrics = asMap(r[0]);
      teachers = List<Map<String, dynamic>>.from(r[1]);
      db = asMap(r[2]);
    } catch (e) {
      error = '$e';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> createTeacher() async {
    final n = TextEditingController(),
        e = TextEditingController(),
        p = TextEditingController(),
        d = TextEditingController(text: '1990-01-01'),
        pw = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Create teacher account'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: n,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: e,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: p,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              TextField(
                controller: d,
                decoration: const InputDecoration(labelText: 'Date of birth'),
              ),
              TextField(
                controller: pw,
                decoration: const InputDecoration(
                  labelText: 'Temporary password',
                ),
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
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await widget.api.request(
          'POST',
          '/uploads/teachers/manual',
          body: {
            'name': n.text,
            'email': e.text,
            'phone': p.text,
            'dateOfBirth': d.text,
            'password': pw.text,
          },
        );
        await load();
      } catch (x) {
        if (mounted) toast(context, x);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!admin)
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Heading(
            eyebrow: 'SETTINGS',
            title: 'Account',
            subtitle: 'Your teacher workspace and sign-in details.',
          ),
          Surface(
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE5EEFF),
                    child: Icon(Icons.person, color: blue),
                  ),
                  title: Text(
                    '${widget.user['name']}',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  subtitle: Text('${widget.user['email']}'),
                ),
                const Divider(),
                const ListTile(
                  title: Text('Account type'),
                  trailing: Text('Teacher'),
                ),
                const ListTile(
                  title: Text('Access'),
                  subtitle: Text(
                    'Records are limited to students assigned to or created by your account.',
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      );
    return RefreshIndicator(
      onRefresh: load,
      color: blue,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Heading(
            eyebrow: 'SETTINGS',
            title: 'Administration',
            subtitle: 'Manage teacher accounts and review system metrics.',
          ),
          if (error.isNotEmpty) ErrorBox(error),
          if (loading)
            const Center(child: CircularProgressIndicator(color: blue)),
          Row(
            children: [
              Expanded(
                child: Metric(
                  icon: Icons.bar_chart,
                  value: '${metrics['teacherCount'] ?? '—'}',
                  label: 'Registered teachers',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Metric(
                  icon: Icons.bar_chart,
                  value: '${metrics['contactCount'] ?? '—'}',
                  label: 'Student contacts',
                ),
              ),
            ],
          ),
          Surface(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Teacher accounts',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: createTeacher,
                        icon: const Icon(Icons.person_add_alt_1, color: blue),
                      ),
                    ],
                  ),
                  ...teachers.map(
                    (t) => ListTile(
                      dense: true,
                      title: Text(
                        '${t['name']}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text('${t['email']}'),
                      trailing: IconButton(
                        onPressed: () async {
                          if (await confirmBox(
                            context,
                            'Delete teacher?',
                            'Assigned students become unassigned.',
                          )) {
                            try {
                              await widget.api.request(
                                'DELETE',
                                '/admin/teachers/${t['id']}',
                              );
                              await load();
                            } catch (e) {
                              if (mounted) toast(context, e);
                            }
                          }
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Surface(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Database management',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const Text(
                    'Server-side MongoDB provider',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    children: [
                      InfoCard(
                        label: 'ACTIVE PROVIDER',
                        value: '${db['provider'] ?? '—'}',
                      ),
                      InfoCard(
                        label: 'ACTIVE DATABASE',
                        value: '${db['databaseName'] ?? 'edustaff-connect'}',
                      ),
                      InfoCard(
                        label: 'LAST HEALTH CHECK',
                        value: dateText(db['lastHealthCheck']),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class ProfilePanel extends StatelessWidget {
  const ProfilePanel({super.key, required this.user, required this.onLogout});
  final Map<String, dynamic> user;
  final Future<void> Function() onLogout;
  @override
  Widget build(BuildContext context) {
    final perms = asMap(user['permissions']);
    const labels = {
      'canUploadStudents': 'Manual student entry',
      'canEditContacts': 'Edit permitted contacts',
      'canBulkUpload': 'CSV bulk upload',
      'canAssignContacts': 'Assign students to teachers',
      'canDeleteContacts': 'Delete student contacts',
      'canManageUsers': 'Manage teacher accounts',
      'canViewMetrics': 'View system metrics',
    };
    final admin = user['role'] == 'admin';
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .92,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'ACCOUNT DETAILS',
                    style: TextStyle(
                      color: blue,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              '${user['name'] ?? 'EduStaff user'}',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: ink,
              ),
            ),
            ProfileInfo(
              label: 'ACCOUNT TYPE',
              value: admin ? 'Super Admin' : 'Teacher',
            ),
            ProfileInfo(label: 'EMAIL', value: '${user['email'] ?? '—'}'),
            ProfileInfo(
              label: 'PHONE',
              value: '${user['phone'] ?? 'Not provided'}',
            ),
            ProfileInfo(
              label: 'ACCOUNT CREATED',
              value: dateOnly(user['createdAt']),
            ),
            Surface(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PERMISSIONS',
                      style: TextStyle(
                        fontSize: 9,
                        color: muted,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    ...labels.entries
                        .where((e) => perms[e.key] == true)
                        .map(
                          (e) => Row(
                            children: [
                              const Icon(
                                Icons.check,
                                color: Colors.green,
                                size: 15,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                e.value,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                await onLogout();
              },
              style: FilledButton.styleFrom(backgroundColor: ink),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileInfo extends StatelessWidget {
  const ProfileInfo({super.key, required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Surface(
    margin: const EdgeInsets.only(top: 8),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 8,
              color: muted,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    ),
  );
}

class Heading extends StatelessWidget {
  const Heading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });
  final String eyebrow, title, subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 5, bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 9,
            letterSpacing: 1,
            fontWeight: FontWeight.w900,
            color: blue,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            height: 1.1,
            fontWeight: FontWeight.w900,
            color: ink,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: Color(0xFF334155)),
        ),
      ],
    ),
  );
}

class Surface extends StatelessWidget {
  const Surface({super.key, required this.child, this.margin});
  final Widget child;
  final EdgeInsetsGeometry? margin;
  @override
  Widget build(BuildContext context) => Card(
    margin: margin,
    elevation: 0,
    color: const Color(0xFFF8FBFF),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: border),
    ),
    child: child,
  );
}

class LabelText extends StatelessWidget {
  const LabelText(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        letterSpacing: .7,
        fontWeight: FontWeight.w900,
        color: Color(0xFF475569),
      ),
    ),
  );
}

class ErrorBox extends StatelessWidget {
  const ErrorBox(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1F2),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Color(0xFFB91C1C),
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class Metric extends StatelessWidget {
  const Metric({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final String value, label;
  @override
  Widget build(BuildContext context) => Surface(
    child: Padding(
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: blue, size: 19),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: ink,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Container(
    width: 145,
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8,
            color: muted,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

Map<String, dynamic> asMap(dynamic x) => x is Map<String, dynamic>
    ? x
    : x is Map
    ? Map<String, dynamic>.from(x)
    : <String, dynamic>{};
String initial(dynamic x) {
  final s = '$x'.trim();
  return s.isEmpty ? 'E' : s.substring(0, 1).toUpperCase();
}

String titleCase(String s) => s
    .replaceAll('-', ' ')
    .split(' ')
    .map((x) => x.isEmpty ? x : '${x[0].toUpperCase()}${x.substring(1)}')
    .join(' ');
String dateText(dynamic x) {
  if (x == null) return '—';
  final d = DateTime.tryParse('$x');
  return d == null ? '$x' : '${d.day}/${d.month}/${d.year}';
}

String dateOnly(dynamic x) {
  if (x == null) return '—';
  final d = DateTime.tryParse('$x');
  return d == null ? '$x' : '${d.month}/${d.day}/${d.year}';
}

void toast(BuildContext c, Object e) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('$e')));
Future<bool> confirmBox(BuildContext c, String title, String message) async =>
    await showDialog<bool>(
      context: c,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ??
    false;
