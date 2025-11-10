import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'main.dart'; // for HomeScreen

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _accounts = [];

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<File> _sessionFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/current_user.json');
  }

  Future<void> _saveSession(Map<String, dynamic> user) async {
    try {
      final file = await _sessionFile();
      await file.writeAsString(json.encode(user), flush: true);
      debugPrint('✅ Session saved: ${file.path}');
      debugPrint('Session contents: ${json.encode(user)}');
    } catch (e) {
      debugPrint('❌ Failed to save session: $e');
    }
  }

  Future<void> _loadAccounts() async {
    List<Map<String, dynamic>> accounts = [];

    // load baked-in accounts
    try {
      final raw = await rootBundle.loadString('assets/data/users.json');
      final List<dynamic> list = json.decode(raw);
      accounts.addAll(list.map((e) => Map<String, dynamic>.from(e)));
      debugPrint('Loaded ${list.length} baked-in account(s).');
    } catch (e) {
      debugPrint('No baked accounts found: $e');
    }

    // load locally created accounts
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/user_accounts.json');
    if (file.existsSync()) {
      try {
        final localRaw = await file.readAsString();
        if (localRaw.trim().isNotEmpty) {
          final List<dynamic> locals = json.decode(localRaw);
          accounts.addAll(locals.map((e) => Map<String, dynamic>.from(e)));
          debugPrint('Loaded ${locals.length} local account(s) from ${file.path}');
        } else {
          debugPrint('Local accounts file is empty: ${file.path}');
        }
      } catch (e) {
        debugPrint('Error reading local accounts: $e');
      }
    } else {
      debugPrint('No user_accounts.json yet in ${dir.path}');
    }

    _accounts = accounts;
    setState(() {});
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      _showMsg('Please fill all fields');
      return;
    }

    setState(() => _isLoading = true);

    // reload accounts to include recently created accounts
    await _loadAccounts();
    await Future.delayed(const Duration(milliseconds: 250));

    final user = _accounts.firstWhere(
      (u) =>
          u['email'].toString().toLowerCase() == email.toLowerCase() &&
          u['password'] == pass,
      orElse: () => {},
    );

    setState(() => _isLoading = false);

    if (user.isNotEmpty) {
      debugPrint('✅ Login success for $email');

      // Save session (writes current_user.json)
      await _saveSession(user);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      debugPrint('❌ Invalid login for $email');
      _showMsg('Invalid email or password');
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openCreateAccount() async {
    final created = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateAccountPage()),
    );
    // reload accounts if a new account was created
    if (created == true) {
      await _loadAccounts();
      _showMsg('Account list updated.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Image.asset(
  'assets/images/app_icon.png',
  height: 100,
  width: 100,
),
                  const SizedBox(height: 16),
                  const Text('Rent My Land',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2)
                        : const Text('Login'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _openCreateAccount,
                    child: const Text("Create an Account"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _saving = false;

  Future<void> _saveAccount() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final pass = _password.text.trim();

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Fill all fields')));
      return;
    }

    setState(() => _saving = true);

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/user_accounts.json');
    List<dynamic> users = [];

    if (file.existsSync()) {
      try {
        final raw = await file.readAsString();
        if (raw.trim().isNotEmpty) {
          users = json.decode(raw);
        }
      } catch (e) {
        debugPrint('Error reading existing accounts: $e');
      }
    }

    // Check duplicates (case-insensitive)
    if (users.any((u) =>
        u['email']?.toString().toLowerCase() == email.toLowerCase())) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Email already exists')));
      return;
    }

    final newUser = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name,
      'email': email,
      'password': pass,
    };

    users.add(newUser);

    try {
      await file.writeAsString(json.encode(users), flush: true);
      debugPrint('✅ Account saved at ${file.path}');
      debugPrint('Current file content: ${json.encode(users)}');
    } catch (e) {
      debugPrint('❌ Failed to save account: $e');
    }

    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account created successfully!')),
    );

    // Return true so login page knows to refresh
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _email,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _saveAccount,
              style:
                  ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: _saving
                  ? const CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2)
                  : const Text('Create Account'),
            ),
          ],
        ),
      ),
    );
  }
}
