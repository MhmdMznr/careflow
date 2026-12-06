import 'dart:convert';
import 'auth.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const teal = Color(0xFF087F70);
const ink = Color(0xFF172D32);
const muted = Color(0xFF7B8B90);
const line = Color(0xFFE8EEED);
void main() => runApp(const CareflowApp());

class CareflowApp extends StatelessWidget {
  const CareflowApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Careflow • Hospital management',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF6F8F9),
      colorScheme: ColorScheme.fromSeed(seedColor: teal),
      fontFamily: 'Arial',
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: ink, fontSize: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: teal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: line),
        ),
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1),
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Account? account;
  @override
  Widget build(BuildContext context) => account == null
      ? AuthPage(onAuthenticated: (value) => setState(() => account = value))
      : HospitalShell(
          key: ValueKey(account!.username),
          account: account!,
          onSignOut: () => setState(() => account = null),
        );
}

class HospitalShell extends StatefulWidget {
  final Account account;
  final VoidCallback onSignOut;
  const HospitalShell({
    super.key,
    required this.account,
    required this.onSignOut,
  });
  @override
  State<HospitalShell> createState() => _HospitalShellState();
}

class _HospitalShellState extends State<HospitalShell> {
  String get role => widget.account.role;
  String page = 'Overview', query = '', statusFilter = 'All appointments';
  String period = 'This week';
  bool loaded = false;
  final search = TextEditingController();
  List<Map<String, dynamic>> patients = [
    {
      'name': 'Olivia Rhye',
      'id': 'PT-1024',
      'age': '28',
      'gender': 'Female',
      'blood': 'A+',
      'condition': 'Routine checkup',
      'email': 'olivia@example.test',
    },
    {
      'name': 'Phoenix Baker',
      'id': 'PT-1025',
      'age': '34',
      'gender': 'Male',
      'blood': 'O+',
      'condition': 'Hypertension',
      'email': 'phoenix@example.test',
    },
    {
      'name': 'Lana Steiner',
      'id': 'PT-1026',
      'age': '42',
      'gender': 'Female',
      'blood': 'B+',
      'condition': 'Follow-up consultation',
      'email': 'lana@example.test',
    },
    {
      'name': 'Demi Wilkinson',
      'id': 'PT-1027',
      'age': '31',
      'gender': 'Female',
      'blood': 'AB+',
      'condition': 'Annual examination',
      'email': 'demi@example.test',
    },
    {
      'name': 'Drew Cano',
      'id': 'PT-1028',
      'age': '56',
      'gender': 'Male',
      'blood': 'O-',
      'condition': 'Cardiology review',
      'email': 'drew@example.test',
    },
  ];
  List<Map<String, dynamic>> appointments = [
    {
      'patient': 'Olivia Rhye',
      'doctor': 'Dr. Sarah Wilson',
      'department': 'Cardiology',
      'date': '2026-12-06',
      'time': '09:00 AM',
      'status': 'Confirmed',
      'type': 'Consultation',
    },
    {
      'patient': 'Phoenix Baker',
      'doctor': 'Dr. James Miller',
      'department': 'Neurology',
      'date': '2026-12-06',
      'time': '09:30 AM',
      'status': 'In progress',
      'type': 'Follow-up',
    },
    {
      'patient': 'Lana Steiner',
      'doctor': 'Dr. Emily Chen',
      'department': 'General medicine',
      'date': '2026-12-06',
      'time': '10:00 AM',
      'status': 'Pending',
      'type': 'Consultation',
    },
    {
      'patient': 'Demi Wilkinson',
      'doctor': 'Dr. Sarah Wilson',
      'department': 'Cardiology',
      'date': '2026-12-06',
      'time': '10:30 AM',
      'status': 'Confirmed',
      'type': 'Checkup',
    },
    {
      'patient': 'Drew Cano',
      'doctor': 'Dr. Michael Brown',
      'department': 'Orthopedics',
      'date': '2026-12-06',
      'time': '11:00 AM',
      'status': 'Completed',
      'type': 'Follow-up',
    },
  ];
  List<Map<String, dynamic>> doctors = [
    {
      'id': 'DOC-001',
      'name': 'Dr. Sarah Wilson',
      'department': 'Cardiology',
      'available': true,
      'hours': '09:00 – 16:00',
      'patients': 12,
    },
    {
      'id': 'DOC-002',
      'name': 'Dr. James Miller',
      'department': 'Neurology',
      'available': true,
      'hours': '08:00 – 15:00',
      'patients': 8,
    },
    {
      'id': 'DOC-003',
      'name': 'Dr. Emily Chen',
      'department': 'General medicine',
      'available': false,
      'hours': '10:00 – 17:00',
      'patients': 15,
    },
    {
      'id': 'DOC-004',
      'name': 'Dr. Michael Brown',
      'department': 'Orthopedics',
      'available': true,
      'hours': '09:00 – 18:00',
      'patients': 10,
    },
  ];
  List<Map<String, dynamic>> invoices = [
    {
      'id': 'INV-2084',
      'patient': 'Olivia Rhye',
      'service': 'Cardiology consultation',
      'amount': 150,
      'status': 'Paid',
    },
    {
      'id': 'INV-2085',
      'patient': 'Phoenix Baker',
      'service': 'Neurology follow-up',
      'amount': 220,
      'status': 'Pending',
    },
    {
      'id': 'INV-2086',
      'patient': 'Lana Steiner',
      'service': 'General consultation',
      'amount': 80,
      'status': 'Paid',
    },
    {
      'id': 'INV-2087',
      'patient': 'Drew Cano',
      'service': 'Orthopedic consultation',
      'amount': 180,
      'status': 'Pending',
    },
  ];
  List<Map<String, dynamic>> inventory = [
    {
      'name': 'Paracetamol 500 mg',
      'category': 'Analgesic',
      'stock': 240,
      'threshold': 50,
      'price': 4,
    },
    {
      'name': 'Amoxicillin 250 mg',
      'category': 'Antibiotic',
      'stock': 24,
      'threshold': 50,
      'price': 12,
    },
    {
      'name': 'Cetirizine 10 mg',
      'category': 'Antihistamine',
      'stock': 160,
      'threshold': 30,
      'price': 6,
    },
    {
      'name': 'Surgical gloves',
      'category': 'Medical supplies',
      'stock': 18,
      'threshold': 40,
      'price': 8,
    },
  ];
  List<Map<String, dynamic>> prescriptions = [];
  List<Map<String, dynamic>> reports = [];
  List<Map<String, dynamic>> logs = [];
  final Map<String, List<String>> permissions = {
    'Admin': [
      'Overview',
      'Appointments',
      'Patients',
      'Doctors',
      'Medical records',
      'Prescriptions',
      'Billing',
      'Pharmacy',
      'Reports',
      'Audit logs',
    ],
    'Doctor': [
      'Overview',
      'Appointments',
      'Patients',
      'Doctors',
      'Medical records',
      'Prescriptions',
      'Reports',
    ],
    'Receptionist': [
      'Overview',
      'Appointments',
      'Patients',
      'Doctors',
      'Billing',
    ],
    'Patient': [
      'Overview',
      'Appointments',
      'Medical records',
      'Prescriptions',
      'Billing',
      'Reports',
    ],
  };
  final icons = <String, IconData>{
    'Overview': Icons.grid_view_rounded,
    'Appointments': Icons.calendar_today_outlined,
    'Patients': Icons.people_outline,
    'Doctors': Icons.medical_services_outlined,
    'Medical records': Icons.folder_open_outlined,
    'Prescriptions': Icons.description_outlined,
    'Billing': Icons.receipt_long_outlined,
    'Pharmacy': Icons.medication_outlined,
    'Reports': Icons.bar_chart_rounded,
    'Audit logs': Icons.shield_outlined,
  };
  bool get clinician => role == 'Doctor' || role == 'Admin';
  @override
  void initState() {
    super.initState();
    restore();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('careflow_v1');
      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        List<Map<String, dynamic>> read(String key) => (data[key] as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        patients = read('patients');
        appointments = read('appointments');
        final legacyIds = {for (final d in doctors) d['name']: d['id']};
        doctors = read('doctors');
        for (final d in doctors) {
          d['id'] ??= legacyIds[d['name']];
        }
        invoices = read('invoices');
        inventory = read('inventory');
        prescriptions = read('prescriptions');
        reports = read('reports');
        logs = read('logs');
      }
    } catch (_) {
      /* Fall back to fictional seed data if local storage is unavailable. */
    }
    if (role == 'Patient' &&
        !patients.any((p) => p['name'] == widget.account.name)) {
      patients.add({
        'name': widget.account.name,
        'id': 'PT-U-${widget.account.username}',
        'age': 'Not provided',
        'gender': 'Not provided',
        'blood': 'Not provided',
        'condition': 'No clinical notes yet',
        'email': 'Not provided',
      });
    }
    if (mounted) {
      setState(() => loaded = true);
      record('Signed in ${widget.account.username}');
    }
  }

  Future<void> persist() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
        'careflow_v1',
        jsonEncode({
          'patients': patients,
          'appointments': appointments,
          'doctors': doctors,
          'invoices': invoices,
          'inventory': inventory,
          'prescriptions': prescriptions,
          'reports': reports,
          'logs': logs,
        }),
      );
    } catch (_) {
      if (mounted) {
        notice('Changes are in memory. Local storage is unavailable.');
      }
    }
  }

  void record(String action) {
    logs.insert(0, {
      'action': action,
      'role': role,
      'time': DateTime.now().toIso8601String(),
    });
    persist();
  }

  void notice(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  void navigate(String destination) {
    setState(() {
      page = destination;
      query = '';
      search.clear();
    });
  }

  List<Map<String, dynamic>> visible(List<Map<String, dynamic>> data) => data
      .where(
        (r) =>
            (role != 'Patient' ||
                (r['patient'] ?? r['name']) == widget.account.name) &&
            r.values.join(' ').toLowerCase().contains(query.toLowerCase()),
      )
      .toList();
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1100;
    return Scaffold(
      drawer: wide ? null : Drawer(child: sidebar()),
      body: Row(
        children: [
          if (wide) SizedBox(width: 236, child: sidebar()),
          Expanded(
            child: Column(
              children: [
                topbar(wide),
                Expanded(
                  child: loaded
                      ? SingleChildScrollView(
                          padding: EdgeInsets.all(wide ? 30 : 18),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1600),
                            child: content(),
                          ),
                        )
                      : const Center(child: CircularProgressIndicator()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget sidebar() => Container(
    color: Colors.white,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 30, 20, 28),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: teal,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'careflow',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 25,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: muted,
                letterSpacing: 1.7,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: permissions[role]!
                  .map(
                    (name) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        selected: page == name,
                        selectedTileColor: const Color(0xFFE6F4F0),
                        selectedColor: teal,
                        textColor: const Color(0xFF65767B),
                        iconColor: const Color(0xFF75878B),
                        leading: Icon(icons[name], size: 20),
                        title: Text(
                          name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: page == name
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        trailing: name == 'Appointments'
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: page == name
                                      ? Colors.white
                                      : const Color(0xFFF0F4F4),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${appointments.length}',
                                  style: const TextStyle(fontSize: 10),
                                ),
                              )
                            : null,
                        onTap: () {
                          navigate(name);
                          if (MediaQuery.sizeOf(context).width < 1100) {
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(18),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F8F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.favorite_outline, color: teal, size: 23),
                const SizedBox(height: 10),
                const Text(
                  'Better care, together.',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
                const SizedBox(height: 6),
                const Text(
                  'A little more organized.\nA lot more human.',
                  style: TextStyle(color: muted, fontSize: 11, height: 1.6),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => showInfo(
                    'Welcome to Careflow',
                    'Sign out from the profile menu to use another account. Use the sidebar to manage appointments, fictional medical records, invoices, and inventory. Changes are saved on this device.',
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Explore your workspace',
                          style: TextStyle(
                            color: teal,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward, size: 14, color: teal),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(19),
            child: Row(
              children: [
                const Icon(Icons.verified_user_outlined, size: 16, color: teal),
                const SizedBox(width: 8),
                const Text(
                  'Demo workspace',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
                const Spacer(),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: teal,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  Widget topbar(bool wide) => Container(
    height: 88,
    padding: EdgeInsets.symmetric(horizontal: wide ? 30 : 12),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: line)),
    ),
    child: SafeArea(
      bottom: false,
      child: Row(
        children: [
          if (!wide)
            Builder(
              builder: (c) => IconButton(
                onPressed: () => Scaffold.of(c).openDrawer(),
                icon: const Icon(Icons.menu),
              ),
            ),
          if (wide)
            const Text(
              'Workspace',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          if (wide)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.chevron_right, size: 15, color: muted),
            ),
          if (wide)
            Text(
              page,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          const Spacer(),
          if (wide)
            SizedBox(
              width: 240,
              child: TextField(
                controller: search,
                onChanged: (v) => setState(() => query = v),
                style: const TextStyle(fontSize: 12),
                decoration: const InputDecoration(
                  hintText: 'Search patients, appointments…',
                  prefixIcon: Icon(Icons.search, size: 19),
                  contentPadding: EdgeInsets.all(12),
                  isDense: true,
                ),
              ),
            ),
          const SizedBox(width: 16),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => showInfo(
              'Your activity',
              '${appointments.where((a) => a['status'] == 'Pending').length} appointment(s) awaiting confirmation.\n${inventory.where((i) => i['stock'] < i['threshold']).length} items need restocking.\nAll patient information in this workspace is fictional.',
            ),
            icon: Badge(
              smallSize: 6,
              backgroundColor: const Color(0xFFF5A666),
              child: const Icon(Icons.notifications_none, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Container(height: 32, width: 1, color: line),
          const SizedBox(width: 18),
          avatar(widget.account.name, 0, size: 36),
          const SizedBox(width: 10),
          PopupMenuButton<String>(
            tooltip: 'Account menu',
            onSelected: (_) {
              record('Signed out ${widget.account.username}');
              widget.onSignOut();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'logout', child: Text('Sign out')),
            ],
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.account.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$role account',
                      style: const TextStyle(color: muted, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                const Icon(Icons.keyboard_arrow_down, size: 17),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  Widget content() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  page == 'Overview' ? 'A little clarity. Better care.' : page,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.9,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  page == 'Overview'
                      ? 'Welcome back, ${widget.account.name.replaceAll('Dr. ', '').split(' ').first}. Here’s what’s happening at your hospital today.'
                      : 'Manage your hospital’s ${page.toLowerCase()} in one place.',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (MediaQuery.sizeOf(context).width > 750)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                side: const BorderSide(color: line),
                backgroundColor: Colors.white,
                padding: const EdgeInsets.all(17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => showInfo(
                'Workspace date',
                'Sunday, December 6, 2026\nDemo appointments can be booked for any date.',
              ),
              icon: const Icon(Icons.calendar_today_outlined, size: 16),
              label: const Text('Dec 6, 2026', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
      const SizedBox(height: 25),
      if (page == 'Overview')
        dashboard()
      else if (page == 'Appointments')
        appointmentPanel()
      else if (page == 'Patients')
        patientsPanel()
      else if (page == 'Doctors')
        doctorsPanel()
      else if (page == 'Medical records')
        recordsPanel()
      else if (page == 'Prescriptions')
        prescriptionsPanel()
      else if (page == 'Billing')
        billingPanel()
      else if (page == 'Pharmacy')
        pharmacyPanel()
      else if (page == 'Reports')
        reportsPanel()
      else
        auditPanel(),
      const SizedBox(height: 24),
      const Row(
        children: [
          Icon(Icons.lock_outline, size: 12, color: muted),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              'Fictional patient data • Local demo workspace',
              style: TextStyle(color: muted, fontSize: 10),
            ),
          ),
          Text('Careflow © 2026', style: TextStyle(color: muted, fontSize: 10)),
        ],
      ),
    ],
  );
  Widget dashboard() => Column(
    children: [
      LayoutBuilder(
        builder: (c, b) {
          final cols = b.maxWidth > 900
              ? 4
              : b.maxWidth > 520
              ? 2
              : 1;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children:
                [
                      stat(
                        'Total patients',
                        '${visible(patients).length}',
                        'Registered patients',
                        Icons.people_outline,
                        const Color(0xFFE8F4EE),
                        [3, 5, 4, 7, 6, 9, 8],
                      ),
                      stat(
                        'Appointments',
                        '${visible(appointments).length}',
                        '${visible(appointments).where((a) => a['status'] == 'Confirmed').length} confirmed today',
                        Icons.calendar_month_outlined,
                        const Color(0xFFEDF0FC),
                        [5, 3, 7, 5, 8, 6, 9],
                      ),
                      stat(
                        role == 'Patient'
                            ? 'My care team'
                            : 'Available doctors',
                        '${doctors.where((d) => d['available'] == true).length}',
                        'Across 4 departments',
                        Icons.medical_services_outlined,
                        const Color(0xFFFFF3E5),
                        [3, 4, 4, 6, 5, 7, 7],
                      ),
                      stat(
                        'Total revenue',
                        '\$${visible(invoices).where((i) => i['status'] == 'Paid').fold<int>(0, (s, i) => s + (i['amount'] as int))}',
                        'Paid invoices',
                        Icons.payments_outlined,
                        const Color(0xFFECF5F8),
                        [3, 5, 4, 6, 5, 9, 8],
                      ),
                    ]
                    .map(
                      (w) => SizedBox(
                        width: (b.maxWidth - (cols - 1) * 16) / cols,
                        child: w,
                      ),
                    )
                    .toList(),
          );
        },
      ),
      const SizedBox(height: 23),
      LayoutBuilder(
        builder: (c, b) => b.maxWidth > 850
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: activityChart()),
                  const SizedBox(width: 20),
                  Expanded(flex: 4, child: departmentChart()),
                ],
              )
            : Column(
                children: [
                  activityChart(),
                  const SizedBox(height: 20),
                  departmentChart(),
                ],
              ),
      ),
      const SizedBox(height: 23),
      appointmentPanel(compact: true),
      const SizedBox(height: 23),
      LayoutBuilder(
        builder: (c, b) => b.maxWidth > 850
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: doctorSummary()),
                  const SizedBox(width: 20),
                  Expanded(flex: 4, child: quickActions()),
                ],
              )
            : Column(
                children: [
                  doctorSummary(),
                  const SizedBox(height: 20),
                  quickActions(),
                ],
              ),
      ),
    ],
  );
  Widget stat(
    String title,
    String value,
    String caption,
    IconData icon,
    Color color,
    List<double> values,
  ) => panel(
    Padding(
      padding: const EdgeInsets.all(19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: teal),
              ),
              const Spacer(),
              const Icon(Icons.north_east, color: muted, size: 15),
            ],
          ),
          const SizedBox(height: 19),
          Text(title, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 29,
                  letterSpacing: -1,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 86,
                height: 32,
                child: CustomPaint(painter: SparkPainter(values)),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(caption, style: const TextStyle(color: teal, fontSize: 10)),
        ],
      ),
    ),
  );
  Widget panel(Widget child) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
  Widget panelTitle(String title, String subtitle, {Widget? trailing}) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 21, 22, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    subtitle,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      );
  Widget activityChart() => panel(
    Column(
      children: [
        panelTitle(
          'Patient overview',
          'Patient visits throughout the week',
          trailing: DropdownButton<String>(
            value: period,
            underline: const SizedBox(),
            style: const TextStyle(fontSize: 11, color: ink),
            items: [
              'This week',
              'Last week',
            ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (s) => setState(() => period = s!),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 22),
          child: Wrap(
            spacing: 6,
            runSpacing: 8,
            children: [
              CircleAvatar(radius: 3, backgroundColor: teal),
              SizedBox(width: 6),
              Text('Inpatients', style: TextStyle(color: muted, fontSize: 10)),
              SizedBox(width: 20),
              CircleAvatar(radius: 3, backgroundColor: Color(0xFFB7DAD0)),
              SizedBox(width: 6),
              Text('Outpatients', style: TextStyle(color: muted, fontSize: 10)),
              Text(
                'ILLUSTRATIVE DATA',
                style: TextStyle(fontSize: 8, color: muted, letterSpacing: 1),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(19, 25, 24, 20),
          child: SizedBox(
            height: 185,
            width: double.infinity,
            child: CustomPaint(
              painter: VisitPainter(lastWeek: period == 'Last week'),
            ),
          ),
        ),
      ],
    ),
  );
  List<double> get departmentShares {
    final data = visible(
      appointments,
    ).where((a) => a['status'] != 'Cancelled').toList();
    return ['Cardiology', 'Neurology', 'General medicine', 'Orthopedics']
        .map(
          (name) => data.isEmpty
              ? 0.0
              : data.where((a) => a['department'] == name).length / data.length,
        )
        .toList();
  }

  String departmentPercent(int i) => '${(departmentShares[i] * 100).round()}%';
  Widget departmentChart() => panel(
    Column(
      children: [
        panelTitle('Patients by department', 'Appointment distribution'),
        SizedBox(
          height: 190,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                width: 135,
                height: 135,
                child: CustomPaint(
                  painter: DonutPainter(departmentShares),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${visible(appointments).where((a) => a['status'] != 'Cancelled').length}',
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'appointments',
                          style: TextStyle(color: muted, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  legend('Cardiology', departmentPercent(0), teal),
                  legend(
                    'Neurology',
                    departmentPercent(1),
                    const Color(0xFF75B4A6),
                  ),
                  legend(
                    'General',
                    departmentPercent(2),
                    const Color(0xFFB9D8CD),
                  ),
                  legend(
                    'Orthopedics',
                    departmentPercent(3),
                    const Color(0xFFE3EEE8),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 20),
          child: Text(
            'A balanced picture of your daily care',
            style: TextStyle(fontSize: 10, color: muted),
          ),
        ),
      ],
    ),
  );
  Widget legend(String label, String value, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(label, style: const TextStyle(fontSize: 10, color: muted)),
        const SizedBox(width: 12),
        Text(
          value,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
  Widget chip(String label) {
    final color = switch (label) {
      'Confirmed' || 'Paid' || 'Available' || 'Completed' => teal,
      'Pending' || 'Low stock' => const Color(0xFFBD8B28),
      'In progress' => const Color(0xFF6479C5),
      _ => muted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget avatar(String name, int index, {double size = 30}) {
    final colors = [
      const Color(0xFFE1EDE7),
      const Color(0xFFECE7F4),
      const Color(0xFFF5E9DF),
      const Color(0xFFE4EDF7),
    ];
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: colors[index % 4],
      child: Text(
        name.replaceAll('Dr. ', '').split(' ').map((w) => w[0]).take(2).join(),
        style: TextStyle(
          color: [
            teal,
            const Color(0xFF8B709E),
            const Color(0xFFB58660),
            const Color(0xFF6E8DAE),
          ][index % 4],
          fontWeight: FontWeight.bold,
          fontSize: size / 3,
        ),
      ),
    );
  }

  Widget person(String name, int i) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      avatar(name, i),
      const SizedBox(width: 10),
      Text(
        name,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ],
  );
  Widget table(
    List<String> headers,
    List<DataRow> rows, {
    double minWidth = 800,
  }) => LayoutBuilder(
    builder: (c, b) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: math.max(minWidth, b.maxWidth)),
        child: DataTable(
          horizontalMargin: 22,
          columnSpacing: 23,
          headingRowHeight: 43,
          dataRowMinHeight: 64,
          dataRowMaxHeight: 70,
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFA)),
          dividerThickness: 0.5,
          headingTextStyle: const TextStyle(
            color: muted,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          dataTextStyle: const TextStyle(color: ink, fontSize: 11),
          columns: headers.map((s) => DataColumn(label: Text(s))).toList(),
          rows: rows,
        ),
      ),
    ),
  );
  DataCell cell(String text) => DataCell(Text(text));
  Widget empty() => const Padding(
    padding: EdgeInsets.all(30),
    child: Text(
      'No matching records. Try another search or add a record.',
      style: TextStyle(color: muted),
    ),
  );
  Widget appointmentPanel({bool compact = false}) {
    var list = visible(appointments)
        .where(
          (a) =>
              statusFilter == 'All appointments' || a['status'] == statusFilter,
        )
        .toList();
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          panelTitle(
            compact ? 'Today’s appointments' : 'Appointment schedule',
            compact
                ? 'A little planning goes a long way.'
                : 'Book, review, and update patient appointments.',
            trailing: FilledButton.icon(
              onPressed: bookAppointment,
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Book appointment',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 15),
            child: Wrap(
              spacing: 8,
              children:
                  ['All appointments', 'Confirmed', 'Pending', 'Completed']
                      .map(
                        (s) => ChoiceChip(
                          label: Text(s, style: const TextStyle(fontSize: 10)),
                          selected: statusFilter == s,
                          onSelected: (_) => setState(() => statusFilter = s),
                          showCheckmark: false,
                          side: const BorderSide(color: line),
                          selectedColor: const Color(0xFFE7F3EF),
                          backgroundColor: Colors.white,
                        ),
                      )
                      .toList(),
            ),
          ),
          if (list.isEmpty)
            empty()
          else
            table(
              ['Patient name', 'Doctor', 'Date & time', 'Type', 'Status', ''],
              list
                  .map(
                    (a) => DataRow(
                      cells: [
                        DataCell(person(a['patient'], appointments.indexOf(a))),
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a['doctor']),
                              const SizedBox(height: 5),
                              Text(
                                a['department'],
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        cell(
                          compact ? a['time'] : '${a['date']} • ${a['time']}',
                        ),
                        cell(a['type']),
                        DataCell(chip(a['status'])),
                        DataCell(
                          PopupMenuButton<String>(
                            tooltip: 'Appointment actions',
                            onSelected: (s) {
                              if (s == 'Details') {
                                showInfo(
                                  'Appointment details',
                                  '${a['patient']}\n${a['doctor']} • ${a['department']}\n${a['date']} at ${a['time']}\n${a['type']} • ${a['status']}',
                                );
                                return;
                              }
                              setState(() => a['status'] = s);
                              record('Appointment for ${a['patient']}: $s');
                            },
                            itemBuilder: (_) =>
                                [
                                      'Details',
                                      if (role != 'Patient') ...[
                                        'Confirmed',
                                        'In progress',
                                        'Completed',
                                      ],
                                      if (a['status'] != 'Completed')
                                        'Cancelled',
                                    ]
                                    .map(
                                      (s) => PopupMenuItem(
                                        value: s,
                                        child: Text(s),
                                      ),
                                    )
                                    .toList(),
                            icon: const Icon(Icons.more_horiz, size: 18),
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: Wrap(
              spacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Showing ${list.length} appointments',
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
                if (compact)
                  TextButton(
                    onPressed: () => navigate('Appointments'),
                    child: const Text(
                      'View all appointments →',
                      style: TextStyle(fontSize: 11, color: teal),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget doctorSummary() => panel(
    Column(
      children: [
        panelTitle(
          'Doctors on duty',
          'Your care team, at a glance.',
          trailing: role == 'Patient'
              ? null
              : TextButton(
                  onPressed: () => navigate('Doctors'),
                  child: const Text(
                    'View all →',
                    style: TextStyle(fontSize: 11, color: teal),
                  ),
                ),
        ),
        ...doctors
            .take(3)
            .map(
              (d) => Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
                child: Row(
                  children: [
                    avatar(d['name'], doctors.indexOf(d), size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d['name'],
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            d['department'],
                            style: const TextStyle(color: muted, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    chip(d['available'] ? 'Available' : 'Off duty'),
                  ],
                ),
              ),
            ),
      ],
    ),
  );
  Widget quickActions() => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        panelTitle(
          'Make room for better care',
          'Your everyday actions, one click away.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            children: [
              actionTile(
                'Book an appointment',
                'Find the right time for care',
                Icons.add_circle_outline,
                bookAppointment,
              ),
              if (role != 'Patient')
                actionTile(
                  'Register a patient',
                  'A warm welcome starts here',
                  Icons.person_add_alt,
                  addPatient,
                ),
              if (permissions[role]!.contains('Reports'))
                actionTile(
                  'View medical reports',
                  'Keep every detail connected',
                  Icons.description_outlined,
                  () => navigate('Reports'),
                ),
            ],
          ),
        ),
      ],
    ),
  );
  Widget actionTile(
    String title,
    String sub,
    IconData icon,
    VoidCallback action,
  ) => InkWell(
    onTap: action,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F7F4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: teal, size: 18),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(sub, style: const TextStyle(color: muted, fontSize: 9)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 17, color: muted),
        ],
      ),
    ),
  );
  Widget patientsPanel() => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        panelTitle(
          'Patient directory',
          '${patients.length} fictional patient profiles',
          trailing: FilledButton.icon(
            onPressed: addPatient,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Add patient'),
          ),
        ),
        localSearch(),
        if (visible(patients).isEmpty)
          empty()
        else
          table(
            [
              'Patient',
              'Patient ID',
              'Age / Gender',
              'Blood group',
              'Condition',
              '',
            ],
            visible(patients)
                .map(
                  (p) => DataRow(
                    cells: [
                      DataCell(person(p['name'], patients.indexOf(p))),
                      cell(p['id']),
                      cell('${p['age']} / ${p['gender']}'),
                      cell(p['blood']),
                      cell(p['condition']),
                      DataCell(
                        TextButton(
                          onPressed: () => showInfo(
                            p['name'],
                            'Patient ID: ${p['id']}\nAge: ${p['age']} • ${p['gender']}\nBlood group: ${p['blood']}\nEmail: ${p['email']}\nClinical note: ${p['condition']}\n\nFictional demonstration record.',
                          ),
                          child: const Text(
                            'View record',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
      ],
    ),
  );
  Widget localSearch() => Padding(
    padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
    child: SizedBox(
      width: 360,
      child: TextField(
        onChanged: (v) => setState(() => query = v),
        decoration: const InputDecoration(
          hintText: 'Search records…',
          prefixIcon: Icon(Icons.search),
          isDense: true,
        ),
      ),
    ),
  );
  Widget doctorsPanel() => LayoutBuilder(
    builder: (c, b) => Wrap(
      spacing: 18,
      runSpacing: 18,
      children: doctors
          .map(
            (d) => SizedBox(
              width: b.maxWidth > 700 ? (b.maxWidth - 18) / 2 : b.maxWidth,
              child: panel(
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          avatar(d['name'], doctors.indexOf(d), size: 48),
                          const Spacer(),
                          chip(d['available'] ? 'Available' : 'Off duty'),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        d['name'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        d['department'],
                        style: const TextStyle(color: muted),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Schedule: ${d['hours']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${d['patients']} assigned patients',
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                      const Divider(height: 30),
                      Row(
                        children: [
                          if (canEditAvailability(widget.account, d['id']))
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => editDoctor(d),
                                child: const Text('Edit availability'),
                              ),
                            ),
                          if (!canEditAvailability(widget.account, d['id']))
                            const Expanded(
                              child: Text(
                                'View availability only',
                                style: TextStyle(color: teal, fontSize: 11),
                              ),
                            ),
                          const SizedBox(width: 10),
                          IconButton(
                            tooltip: 'Book with doctor',
                            onPressed: () =>
                                bookAppointment(initialDoctor: d['name']),
                            icon: const Icon(Icons.calendar_month, color: teal),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    ),
  );
  Widget recordsPanel() => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        panelTitle(
          'Electronic medical records',
          'Fictional clinical history • select a patient to review',
        ),
        ...visible(patients).map(
          (p) => ExpansionTile(
            title: person(p['name'], patients.indexOf(p)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${p['id']} • ${p['condition']}',
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Blood group: ${p['blood']}   •   Age: ${p['age']}   •   Allergies: None recorded',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 15),
                    Text('Clinical note: ${p['condition']}'),
                    const SizedBox(height: 15),
                    const Text(
                      'Demonstration vitals: BP 120/80 mmHg • Pulse 72 bpm',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    if (clinician)
                      Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: OutlinedButton(
                          onPressed: () => editNote(p),
                          child: const Text('Update clinical note'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (visible(patients).isEmpty) empty(),
      ],
    ),
  );
  Widget prescriptionsPanel() => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        panelTitle(
          'Prescriptions',
          'Fictional medication records for workflow demonstration',
          trailing: clinician
              ? FilledButton.icon(
                  onPressed: addPrescription,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('New prescription'),
                )
              : null,
        ),
        if (visible(prescriptions).isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'No prescriptions yet. A doctor can add a fictional prescription.',
              style: TextStyle(color: muted),
            ),
          )
        else
          table(
            ['Patient', 'Medication', 'Directions', 'Doctor', 'Date'],
            visible(prescriptions)
                .map(
                  (p) => DataRow(
                    cells: [
                      cell(p['patient']),
                      cell(p['medication']),
                      cell(p['directions']),
                      cell(p['doctor']),
                      cell(p['date']),
                    ],
                  ),
                )
                .toList(),
          ),
      ],
    ),
  );
  Widget billingPanel() => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        panelTitle(
          'Billing & invoices',
          'Track payments and create itemized invoices',
          trailing: role != 'Patient'
              ? FilledButton.icon(
                  onPressed: addInvoice,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Create invoice'),
                )
              : null,
        ),
        if (visible(invoices).isEmpty)
          empty()
        else
          table(
            ['Invoice', 'Patient', 'Service', 'Amount', 'Status', 'Actions'],
            visible(invoices)
                .map(
                  (i) => DataRow(
                    cells: [
                      cell(i['id']),
                      cell(i['patient']),
                      cell(i['service']),
                      cell('\$${i['amount']}'),
                      DataCell(chip(i['status'])),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'View invoice',
                              onPressed: () => showInfo(
                                'Invoice ${i['id']}',
                                'CAREFLOW HOSPITAL\nFictional demo invoice\n\nPatient: ${i['patient']}\nService: ${i['service']}\nSubtotal: \$${i['amount']}\nTax: \$0\nTotal: \$${i['amount']}\nStatus: ${i['status']}',
                              ),
                              icon: const Icon(
                                Icons.receipt_long_outlined,
                                size: 18,
                              ),
                            ),
                            if (role != 'Patient' && i['status'] != 'Paid')
                              TextButton(
                                onPressed: () {
                                  setState(() => i['status'] = 'Paid');
                                  record('Marked ${i['id']} as paid');
                                },
                                child: const Text(
                                  'Mark paid',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
      ],
    ),
  );
  Widget pharmacyPanel() => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        panelTitle(
          'Pharmacy inventory',
          '${inventory.where((i) => i['stock'] < i['threshold']).length} items below minimum stock',
          trailing: FilledButton.icon(
            onPressed: addInventory,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Add item'),
          ),
        ),
        table(
          [
            'Medicine / supply',
            'Category',
            'Stock',
            'Unit price',
            'Status',
            'Actions',
          ],
          inventory
              .where(
                (i) => i['name'].toLowerCase().contains(query.toLowerCase()),
              )
              .map(
                (i) => DataRow(
                  cells: [
                    cell(i['name']),
                    cell(i['category']),
                    cell('${i['stock']} units'),
                    cell('\$${i['price']}'),
                    DataCell(
                      chip(
                        i['stock'] < i['threshold'] ? 'Low stock' : 'Available',
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Dispense one unit',
                            onPressed: i['stock'] > 0
                                ? () {
                                    setState(() => i['stock']--);
                                    record('Dispensed one ${i['name']}');
                                  }
                                : null,
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              size: 19,
                            ),
                          ),
                          TextButton(
                            onPressed: () => restock(i),
                            child: const Text(
                              'Restock',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    ),
  );
  Widget reportsPanel() => Column(
    children: [
      if (role != 'Patient') activityChart(),
      const SizedBox(height: 20),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            panelTitle(
              'Medical reports',
              'Patient-specific fictional reports',
              trailing: clinician
                  ? FilledButton.icon(
                      onPressed: addReport,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Write report'),
                    )
                  : null,
            ),
            if (visible(reports).isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'No medical reports have been created.',
                  style: TextStyle(color: muted),
                ),
              ),
            ...visible(reports).map(
              (r) => ListTile(
                leading: const Icon(Icons.description_outlined, color: teal),
                title: Text(r['title']),
                subtitle: Text('${r['patient']} • ${r['date']}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showInfo(
                  r['title'],
                  'Patient: ${r['patient']}\nDate: ${r['date']}\n\n${r['body']}\n\nFictional demonstration report.',
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
  Widget auditPanel() => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        panelTitle(
          'Audit trail',
          'Local activity log • production audit storage requires a backend',
        ),
        if (logs.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Text(
              'Changes to this workspace will appear here.',
              style: TextStyle(color: muted),
            ),
          )
        else
          table(
            ['Action', 'Actor role', 'Timestamp'],
            logs
                .map(
                  (l) => DataRow(
                    cells: [
                      cell(l['action']),
                      cell(l['role']),
                      cell(
                        l['time']
                            .toString()
                            .replaceAll('T', ' ')
                            .split('.')
                            .first,
                      ),
                    ],
                  ),
                )
                .toList(),
            minWidth: 650,
          ),
      ],
    ),
  );
  Future<void> showInfo(String title, String body) => showDialog(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 430,
        child: SelectableText(
          body,
          style: const TextStyle(height: 1.8, fontSize: 14),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Close'),
        ),
      ],
    ),
  );
  Future<Map<String, String>?> form(
    String title,
    List<Field> fields, {
    String submit = 'Save',
  }) async {
    final key = GlobalKey<FormState>();
    final values = {
      for (final f in fields) f.label: f.initial ?? f.options?.first ?? '',
    };
    return showDialog<Map<String, String>>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 450,
            child: Form(
              key: key,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: fields
                      .map(
                        (f) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: f.options != null
                              ? DropdownButtonFormField<String>(
                                  value: values[f.label],
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: f.label,
                                  ),
                                  items: f.options!
                                      .map(
                                        (s) => DropdownMenuItem(
                                          value: s,
                                          child: Text(
                                            s,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) => values[f.label] = v!,
                                )
                              : TextFormField(
                                  initialValue: values[f.label],
                                  maxLines: f.multiline ? 3 : 1,
                                  keyboardType: f.numeric
                                      ? TextInputType.number
                                      : TextInputType.text,
                                  decoration: InputDecoration(
                                    labelText: f.label,
                                    hintText: f.hint,
                                  ),
                                  onChanged: (v) => values[f.label] = v.trim(),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    if (f.numeric &&
                                        (int.tryParse(v) == null ||
                                            int.parse(v) < 0)) {
                                      return 'Enter a positive whole number';
                                    }
                                    if (f.label == 'Date' &&
                                        DateTime.tryParse(v) == null) {
                                      return 'Use YYYY-MM-DD';
                                    }
                                    return null;
                                  },
                                ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (key.currentState!.validate()) Navigator.pop(c, values);
              },
              child: Text(submit),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> bookAppointment({String? initialDoctor}) async {
    final available = doctors
        .where((d) => d['available'] == true)
        .map((d) => d['name'] as String)
        .toList();
    if (available.isEmpty) {
      notice('No doctors are available. Update doctor availability first.');
      return;
    }
    if (initialDoctor != null && !available.contains(initialDoctor)) {
      notice('This doctor is currently off duty.');
      return;
    }
    final p = await form('Book an appointment', [
      Field(
        'Patient',
        options: role == 'Patient'
            ? [widget.account.name]
            : patients.map((p) => p['name'] as String).toList(),
      ),
      Field('Doctor', options: available, initial: initialDoctor),
      Field('Date', initial: '2026-12-06', hint: 'YYYY-MM-DD'),
      Field(
        'Time',
        options: [
          '09:00 AM',
          '09:30 AM',
          '10:00 AM',
          '10:30 AM',
          '11:00 AM',
          '11:30 AM',
          '02:00 PM',
          '02:30 PM',
          '03:00 PM',
        ],
      ),
      Field('Type', options: ['Consultation', 'Follow-up', 'Checkup']),
    ], submit: 'Book appointment');
    if (p == null) return;
    if (appointments.any(
      (a) =>
          a['doctor'] == p['Doctor'] &&
          a['date'] == p['Date'] &&
          a['time'] == p['Time'] &&
          a['status'] != 'Cancelled',
    )) {
      notice(
        'This doctor is already booked at that time. Choose another slot.',
      );
      return;
    }
    setState(
      () => appointments.insert(0, {
        'patient': p['Patient'],
        'doctor': p['Doctor'],
        'department': doctors.firstWhere(
          (d) => d['name'] == p['Doctor'],
        )['department'],
        'date': p['Date'],
        'time': p['Time'],
        'type': p['Type'],
        'status': 'Pending',
      }),
    );
    record('Booked appointment for ${p['Patient']}');
    notice('Appointment booked');
  }

  Future<void> addPatient() async {
    final p = await form('Register patient', [
      Field('Full name'),
      Field('Age', numeric: true),
      Field('Gender', options: ['Female', 'Male', 'Other']),
      Field(
        'Blood group',
        options: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
      ),
      Field('Email'),
      Field('Clinical note', multiline: true),
    ]);
    if (p == null) return;
    if (patients.any((r) => r['name'] == p['Full name'])) {
      notice('A patient with this name already exists. Use a distinct name.');
      return;
    }
    setState(
      () => patients.add({
        'name': p['Full name'],
        'id': 'PT-${1024 + patients.length}',
        'age': p['Age'],
        'gender': p['Gender'],
        'blood': p['Blood group'],
        'email': p['Email'],
        'condition': p['Clinical note'],
      }),
    );
    record('Registered patient ${p['Full name']}');
    notice('Patient registered');
  }

  Future<void> editDoctor(Map<String, dynamic> d) async {
    if (!canEditAvailability(widget.account, d['id'])) {
      notice('You can only edit your own availability.');
      return;
    }
    final p = await form('Doctor availability', [
      Field(
        'Status',
        options: ['Available', 'Off duty'],
        initial: d['available'] ? 'Available' : 'Off duty',
      ),
      Field('Working hours', initial: d['hours']),
    ]);
    if (p == null || !mounted || !canEditAvailability(widget.account, d['id'])) {
      return;
    }
    setState(() {
      d['available'] = p['Status'] == 'Available';
      d['hours'] = p['Working hours'];
    });
    record('Updated availability for ${d['name']}');
  }

  Future<void> editNote(Map<String, dynamic> p) async {
    final v = await form('Update clinical note', [
      Field('Clinical note', initial: p['condition'], multiline: true),
    ]);
    if (v == null) return;
    setState(() => p['condition'] = v['Clinical note']);
    record('Updated medical record for ${p['name']}');
  }

  Future<void> addPrescription() async {
    final p = await form('New fictional prescription', [
      Field(
        'Patient',
        options: patients.map((p) => p['name'] as String).toList(),
      ),
      Field('Medication'),
      Field('Directions', multiline: true),
    ]);
    if (p == null) return;
    setState(
      () => prescriptions.add({
        'patient': p['Patient'],
        'medication': p['Medication'],
        'directions': p['Directions'],
        'doctor': 'Dr. Sarah Wilson',
        'date': DateTime.now().toIso8601String().split('T').first,
      }),
    );
    record('Created prescription for ${p['Patient']}');
  }

  Future<void> addInvoice() async {
    final p = await form('Create invoice', [
      Field(
        'Patient',
        options: patients.map((p) => p['name'] as String).toList(),
      ),
      Field('Service'),
      Field('Amount (USD)', numeric: true),
    ]);
    if (p == null) return;
    setState(
      () => invoices.add({
        'id': 'INV-${2084 + invoices.length}',
        'patient': p['Patient'],
        'service': p['Service'],
        'amount': int.parse(p['Amount (USD)']!),
        'status': 'Pending',
      }),
    );
    record('Created invoice for ${p['Patient']}');
  }

  Future<void> addInventory() async {
    final p = await form('Add pharmacy item', [
      Field('Item name'),
      Field('Category'),
      Field('Stock', numeric: true),
      Field('Minimum stock', numeric: true),
      Field('Unit price (USD)', numeric: true),
    ]);
    if (p == null) return;
    setState(
      () => inventory.add({
        'name': p['Item name'],
        'category': p['Category'],
        'stock': int.parse(p['Stock']!),
        'threshold': int.parse(p['Minimum stock']!),
        'price': int.parse(p['Unit price (USD)']!),
      }),
    );
    record('Added inventory item ${p['Item name']}');
  }

  Future<void> restock(Map<String, dynamic> i) async {
    final p = await form('Restock ${i['name']}', [
      Field('Quantity', numeric: true),
    ]);
    if (p == null) return;
    setState(() => i['stock'] += int.parse(p['Quantity']!));
    record('Restocked ${i['name']} by ${p['Quantity']}');
  }

  Future<void> addReport() async {
    final p = await form('Write medical report', [
      Field(
        'Patient',
        options: patients.map((p) => p['name'] as String).toList(),
      ),
      Field('Title'),
      Field('Report', multiline: true),
    ]);
    if (p == null) return;
    setState(
      () => reports.add({
        'patient': p['Patient'],
        'title': p['Title'],
        'body': p['Report'],
        'date': DateTime.now().toIso8601String().split('T').first,
      }),
    );
    record('Created medical report for ${p['Patient']}');
  }
}

class Field {
  final String label;
  final String? initial, hint;
  final List<String>? options;
  final bool numeric, multiline;
  Field(
    this.label, {
    this.initial,
    this.hint,
    this.options,
    this.numeric = false,
    this.multiline = false,
  });
}

class SparkPainter extends CustomPainter {
  final List<double> values;
  SparkPainter(this.values);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final p = Offset(
        i * size.width / (values.length - 1),
        size.height - values[i] * size.height / 10,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFCCE6DC), Color(0xFFFAFDFC)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF6AAE98)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant SparkPainter old) => old.values != values;
}

class VisitPainter extends CustomPainter {
  final bool lastWeek;
  VisitPainter({required this.lastWeek});
  void label(Canvas c, String s, Offset p, {Color color = muted}) {
    final t = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(color: color, fontSize: 9),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(c, p);
  }

  @override
  void paint(Canvas c, Size s) {
    final w = s.width - 45;
    final h = s.height - 27;
    for (var i = 0; i < 5; i++) {
      final y = h * i / 4;
      label(c, '${80 - i * 20}', Offset(0, y - 5));
      c.drawLine(
        Offset(31, y),
        Offset(s.width, y),
        Paint()
          ..color = line
          ..strokeWidth = 1,
      );
    }
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final a = lastWeek
        ? [28, 40, 34, 52, 46, 40, 30]
        : [32, 46, 39, 60, 48, 65, 42];
    final b = lastWeek
        ? [40, 54, 42, 60, 55, 48, 44]
        : [48, 62, 54, 72, 64, 76, 58];
    for (var i = 0; i < 7; i++) {
      final x = 37 + w * (i + 0.5) / 7;
      final bw = math.min(17.0, w / 25);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - bw - 2, h - a[i] / 80 * h, bw, a[i] / 80 * h),
          const Radius.circular(3),
        ),
        Paint()..color = teal,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 2, h - b[i] / 80 * h, bw, b[i] / 80 * h),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFB7DAD0),
      );
      label(c, names[i], Offset(x - 10, h + 13));
    }
  }

  @override
  bool shouldRepaint(covariant VisitPainter old) => old.lastWeek != lastWeek;
}

class DonutPainter extends CustomPainter {
  final List<double> shares;
  DonutPainter(this.shares);
  @override
  void paint(Canvas c, Size s) {
    final rect = Rect.fromCircle(
      center: s.center(Offset.zero),
      radius: s.width / 2 - 12,
    );
    var start = -math.pi / 2;
    final colors = [
      teal,
      const Color(0xFF75B4A6),
      const Color(0xFFB9D8CD),
      const Color(0xFFE3EEE8),
    ];
    for (var i = 0; i < 4; i++) {
      if (shares[i] == 0) continue;
      final sweep = math.pi * 2 * shares[i];
      c.drawArc(
        rect,
        start + 0.025,
        math.max(0, sweep - 0.05),
        false,
        Paint()
          ..color = colors[i]
          ..strokeWidth = 18
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant DonutPainter old) => true;
}
