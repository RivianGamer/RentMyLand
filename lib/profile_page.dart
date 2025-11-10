// lib/profile_page.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// ProfilePage
/// - reads current_user.json for the logged in user
/// - shows name & email
/// - allows changing password (verifies current password)
/// - writes/updates user_accounts.json (local copy) and current_user.json
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _currentUser;
  bool _loading = true;

  final TextEditingController _currentPwd = TextEditingController();
  final TextEditingController _newPwd = TextEditingController();
  final TextEditingController _confirmPwd = TextEditingController();
  bool _saving = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<File> _sessionFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/current_user.json');
  }

  Future<File> _localAccountsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/user_accounts.json');
  }

  Future<void> _loadCurrentUser() async {
    setState(() => _loading = true);
    try {
      final file = await _sessionFile();
      if (!file.existsSync()) {
        debugPrint('Profile: no current_user.json found');
        setState(() {
          _currentUser = null;
          _loading = false;
        });
        return;
      }
      final raw = await file.readAsString();
      final Map<String, dynamic> u = json.decode(raw) as Map<String, dynamic>;
      setState(() {
        _currentUser = u;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Profile: error loading current user: $e');
      setState(() {
        _currentUser = null;
        _loading = false;
      });
    }
  }

  void _showSnack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red.shade700 : null,
      ),
    );
  }

  /// Read merged accounts: local user_accounts.json first (if exists),
  /// then fallback to baked-in is left intentionally out (we only write to local).
  Future<List<Map<String, dynamic>>> _readLocalAccounts() async {
    final file = await _localAccountsFile();
    if (!file.existsSync()) return [];
    try {
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];
      final List<dynamic> list = json.decode(raw);
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      debugPrint('Profile: error reading local accounts: $e');
      return [];
    }
  }

  Future<void> _writeLocalAccounts(List<Map<String, dynamic>> accounts) async {
    final file = await _localAccountsFile();
    try {
      await file.writeAsString(json.encode(accounts), flush: true);
      debugPrint('Profile: wrote ${accounts.length} local accounts to ${file.path}');
    } catch (e) {
      debugPrint('Profile: failed writing accounts: $e');
      rethrow;
    }
  }

  /// Update the session file so UI reflects the changed password
  Future<void> _updateSession(Map<String, dynamic> updatedUser) async {
    final file = await _sessionFile();
    try {
      await file.writeAsString(json.encode(updatedUser), flush: true);
      debugPrint('Profile: updated session file at ${file.path}');
    } catch (e) {
      debugPrint('Profile: failed updating session: $e');
    }
  }

  /// Main password change routine
  Future<void> _changePassword() async {
    final cur = _currentPwd.text.trim();
    final nw = _newPwd.text.trim();
    final conf = _confirmPwd.text.trim();

    if (_currentUser == null) {
      _showSnack('No logged-in user found', error: true);
      return;
    }
    if (cur.isEmpty || nw.isEmpty || conf.isEmpty) {
      _showSnack('Fill all password fields', error: true);
      return;
    }
    if (nw != conf) {
      _showSnack('New password and confirm password do not match', error: true);
      return;
    }

    setState(() => _saving = true);

    try {
      final email = _currentUser!['email']?.toString() ?? '';
      final username = _currentUser!['name']?.toString() ?? '';

      // We need to check current password: check local accounts first
      final localAccounts = await _readLocalAccounts();

      Map<String, dynamic>? matched;
      for (var a in localAccounts) {
        if (a['email']?.toString().toLowerCase() == email.toLowerCase()) {
          matched = a;
          break;
        }
      }

      // If not found locally, we cannot read baked-in assets here (assets are read-only),
      // but the original login accepted users from assets. We must validate current password
      // against the session user (which contains original password). That's the only reliable
      // source available at runtime.
      final sessionPassword = _currentUser!['password']?.toString() ?? '';

      final currentPasswordMatches = (matched != null)
          ? matched['password'] == cur
          : sessionPassword == cur;

      if (!currentPasswordMatches) {
        _showSnack('Current password is incorrect', error: true);
        setState(() => _saving = false);
        return;
      }

      // Update or insert into local accounts:
      if (matched != null) {
        // update existing local entry
        matched['password'] = nw;
        // replace in list
        final idx = localAccounts.indexWhere(
            (e) => e['email']?.toString().toLowerCase() == email.toLowerCase());
        if (idx >= 0) localAccounts[idx] = matched;
      } else {
        // create a new local entry (copy from session user, but update password)
        final newLocal = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'name': username,
          'email': email,
          'password': nw,
        };
        localAccounts.add(newLocal);
      }

      await _writeLocalAccounts(localAccounts);

      // Update session user object and overwrite session file
      final updatedSession = Map<String, dynamic>.from(_currentUser!);
      updatedSession['password'] = nw;
      await _updateSession(updatedSession);

      // clear input fields
      _currentPwd.clear();
      _newPwd.clear();
      _confirmPwd.clear();

      // reload session
      await _loadCurrentUser();

      _showSnack('Password changed successfully');
    } catch (e) {
      debugPrint('Profile: error changing password: $e');
      _showSnack('Failed to change password', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_currentUser == null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_off, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('No user is currently logged in.'),
            const SizedBox(height: 8),
            const Text('Please login to view profile.', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    } else {
      final name = _currentUser!['name']?.toString() ?? 'Unnamed';
      final email = _currentUser!['email']?.toString() ?? '—';

      body = SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.teal.shade100,
                      child: Text(
                        (name.isNotEmpty) ? name[0].toUpperCase() : '?',
                        style: const TextStyle(fontSize: 24, color: Colors.teal),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text(email, style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),
            const Text('Change Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            TextField(
              controller: _currentPwd,
              obscureText: _obscureCurrent,
              decoration: InputDecoration(
                labelText: 'Current password',
                suffixIcon: IconButton(
                  icon: Icon(_obscureCurrent ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _newPwd,
              obscureText: _obscureNew,
              decoration: InputDecoration(
                labelText: 'New password',
                suffixIcon: IconButton(
                  icon: Icon(_obscureNew ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmPwd,
              obscureText: _obscureConfirm,
              decoration: InputDecoration(
                labelText: 'Confirm new password',
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirm ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _changePassword,
                child: _saving ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Change Password'),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Note: For users from the bundled demo file, password changes are stored locally. Assets are read-only.'),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(child: body),
    );
  }

  @override
  void dispose() {
    _currentPwd.dispose();
    _newPwd.dispose();
    _confirmPwd.dispose();
    super.dispose();
  }
}
