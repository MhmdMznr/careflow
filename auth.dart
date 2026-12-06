import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const demoAccounts = [
  ('admin', 'Admin@123', 'Admin', 'Alex Morgan'),
  ('doctor', 'Doctor@123', 'Doctor', 'Dr. Sarah Wilson'),
  ('receptionist', 'Reception@123', 'Receptionist', 'Jamie Taylor'),
  ('patient', 'Patient@123', 'Patient', 'Olivia Rhye'),
];

class Account {
  final String username, role, name;
  final String? doctorId;
  const Account(this.username, this.role, this.name, {this.doctorId});
}

bool canEditAvailability(Account account, String? doctorId) =>
    account.role == 'Admin' ||
    (account.role == 'Doctor' &&
        account.doctorId != null &&
        account.doctorId == doctorId);

class LocalAuth {
  static final algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000,
    bits: 256,
  );
  static Future<String> hash(String password, List<int> salt) async =>
      base64Encode(
        await (await algorithm.deriveKey(
          secretKey: SecretKey(utf8.encode(password)),
          nonce: salt,
        )).extractBytes(),
      );
  static Future<List<Map<String, dynamic>>> accounts() async {
    final prefs = await SharedPreferences.getInstance();
    return (jsonDecode(prefs.getString('careflow_accounts_v1') ?? '[]') as List)
        .map((a) => Map<String, dynamic>.from(a))
        .toList();
  }

  static Future<Account?> login(String username, String password) async {
    final name = username.trim().toLowerCase();
    for (final a in demoAccounts) {
      if (a.$1 == name && a.$2 == password) {
        return Account(
          a.$1,
          a.$3,
          a.$4,
          doctorId: a.$1 == 'doctor' ? 'DOC-001' : null,
        );
      }
    }
    for (final a in await accounts()) {
      if (a['username'] == name &&
          await hash(password, base64Decode(a['salt'])) == a['hash']) {
        return Account(name, 'Patient', a['name']);
      }
    }
    return null;
  }

  static Future<Account> signup(
    String username,
    String password,
    String name,
  ) async {
    final key = username.trim().toLowerCase();
    final all = await accounts();
    if (demoAccounts.any((a) => a.$1 == key) ||
        all.any((a) => a['username'] == key)) {
      throw const FormatException('This username is already taken.');
    }
    final prefs = await SharedPreferences.getInstance();
    final hospital =
        jsonDecode(prefs.getString('careflow_v1') ?? '{}')
            as Map<String, dynamic>;
    final reserved = [
      'Olivia Rhye',
      'Phoenix Baker',
      'Lana Steiner',
      'Demi Wilkinson',
      'Drew Cano',
      ...all.map((a) => a['name']),
      ...(hospital['patients'] as List? ?? []).map((a) => a['name']),
    ];
    if (reserved.any(
      (n) => n.toString().toLowerCase() == name.trim().toLowerCase(),
    )) {
      throw const FormatException(
        'A profile with this name exists. Use a distinct fictional name.',
      );
    }
    final salt = SecretKeyData.random(length: 16).bytes;
    all.add({
      'username': key,
      'name': name.trim(),
      'salt': base64Encode(salt),
      'hash': await hash(password, salt),
    });
    final saved = await prefs.setString(
      'careflow_accounts_v1',
      jsonEncode(all),
    );
    if (!saved) {
      throw const FormatException(
        'Could not save your account. Please try again.',
      );
    }
    return Account(key, 'Patient', name.trim());
  }
}

class AuthPage extends StatefulWidget {
  final ValueChanged<Account> onAuthenticated;
  const AuthPage({super.key, required this.onAuthenticated});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final username = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController(),
      confirmation = TextEditingController();
  bool signup = false, hidden = true, busy = false;
  String? error;
  @override
  void dispose() {
    username.dispose();
    password.dispose();
    name.dispose();
    confirmation.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final account = signup
          ? await LocalAuth.signup(username.text, password.text, name.text)
          : await LocalAuth.login(username.text, password.text);
      if (!mounted) return;
      if (account == null) {
        setState(() => error = 'Incorrect username or password.');
      } else {
        widget.onAuthenticated(account);
      }
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              error = 'Local account storage is unavailable. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF087F70);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, b) => Row(
            children: [
              if (b.maxWidth >= 1000)
                Expanded(
                  child: Container(
                    color: green,
                    padding: const EdgeInsets.all(64),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'careflow',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.favorite_outline,
                          color: Color(0xFFB9DECF),
                          size: 64,
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'Better care starts\nwith a little clarity.',
                          style: TextStyle(
                            fontSize: 46,
                            height: 1.15,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Your patients, your team, and your daily operations.\nConnected in one thoughtful workspace.',
                          style: TextStyle(
                            color: Color(0xFFD1EAE3),
                            height: 1.8,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'CAREFLOW  /  HOSPITAL MANAGEMENT',
                          style: TextStyle(
                            color: Color(0xFFB9DECF),
                            fontSize: 10,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(b.maxWidth < 600 ? 24 : 48),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: AutofillGroup(
                        child: Form(
                          key: form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (b.maxWidth < 1000)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 32),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.add_box_rounded,
                                        color: green,
                                        size: 32,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'careflow',
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Text(
                                signup ? 'Create your account' : 'Welcome back',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -1,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                signup
                                    ? 'Register as a patient to manage your care.'
                                    : 'Sign in to your hospital workspace.',
                                style: const TextStyle(
                                  color: Color(0xFF7B8B90),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 30),
                              if (signup) ...[
                                TextFormField(
                                  key: const ValueKey('name'),
                                  controller: name,
                                  enabled: !busy,
                                  decoration: const InputDecoration(
                                    labelText: 'Full name',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (v) => (v ?? '').trim().length < 3
                                      ? 'Enter your full fictional name'
                                      : null,
                                ),
                                const SizedBox(height: 18),
                              ],
                              TextFormField(
                                key: const ValueKey('username'),
                                controller: username,
                                enabled: !busy,
                                autofillHints: const [AutofillHints.username],
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Username',
                                  prefixIcon: Icon(Icons.alternate_email),
                                ),
                                validator: (v) =>
                                    !RegExp(
                                      r'^[a-zA-Z0-9_.]{3,30}$',
                                    ).hasMatch((v ?? '').trim())
                                    ? 'Use 3–30 letters, numbers, dots, or underscores'
                                    : null,
                              ),
                              const SizedBox(height: 18),
                              TextFormField(
                                key: const ValueKey('password'),
                                controller: password,
                                enabled: !busy,
                                obscureText: hidden,
                                autofillHints: [
                                  signup
                                      ? AutofillHints.newPassword
                                      : AutofillHints.password,
                                ],
                                onFieldSubmitted: (_) => submit(),
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: hidden
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () =>
                                        setState(() => hidden = !hidden),
                                    icon: Icon(
                                      hidden
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                  ),
                                ),
                                validator: (v) {
                                  if ((v ?? '').isEmpty) {
                                    return 'Enter your password';
                                  }
                                  if (signup &&
                                      ((v ?? '').length < 8 ||
                                          !RegExp(r'[A-Za-z]').hasMatch(v!) ||
                                          !RegExp(r'[0-9]').hasMatch(v))) {
                                    return 'Use at least 8 characters with a letter and number';
                                  }
                                  return null;
                                },
                              ),
                              if (signup) ...[
                                const SizedBox(height: 18),
                                TextFormField(
                                  key: const ValueKey('confirm'),
                                  controller: confirmation,
                                  enabled: !busy,
                                  obscureText: hidden,
                                  decoration: const InputDecoration(
                                    labelText: 'Confirm password',
                                    prefixIcon: Icon(Icons.lock_outline),
                                  ),
                                  validator: (v) => v != password.text
                                      ? 'Passwords do not match'
                                      : null,
                                ),
                              ],
                              if (error != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Text(
                                    error!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 24),
                              FilledButton(
                                onPressed: busy ? null : submit,
                                child: busy
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        signup ? 'Create account' : 'Sign in',
                                      ),
                              ),
                              const SizedBox(height: 16),
                              TextButton(
                                onPressed: busy
                                    ? null
                                    : () => setState(() {
                                        signup = !signup;
                                        error = null;
                                        form.currentState?.reset();
                                        password.clear();
                                        confirmation.clear();
                                      }),
                                child: Text(
                                  signup
                                      ? 'Already have an account? Sign in'
                                      : 'New to Careflow? Create an account',
                                ),
                              ),
                              const SizedBox(height: 20),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF3EF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Explore a demo account',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: demoAccounts
                                          .map(
                                            (a) => ActionChip(
                                              label: Text(
                                                a.$3,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                ),
                                              ),
                                              onPressed: busy
                                                  ? null
                                                  : () {
                                                      setState(() {
                                                        signup = false;
                                                        error = null;
                                                        username.text = a.$1;
                                                        password.text = a.$2;
                                                      });
                                                    },
                                            ),
                                          )
                                          .toList(),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Choose a role to fill its demo credentials, then sign in.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF637A73),
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              const Text(
                                'Local demo • Fictional data only\nAccounts are stored on this device. Staff use assigned demo accounts.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF7B8B90),
                                  fontSize: 10,
                                  height: 1.7,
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
            ],
          ),
        ),
      ),
    );
  }
}
