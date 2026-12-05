
import 'package:flutter/material.dart';
import '../services/skillora_api_service.dart';

Future<String?> showSkilloraAuthDialog(
  BuildContext context, {
  bool initialSignUp = false,
}) async {
  return showDialog<String>(
    context: context,
    builder: (_) => _AuthDialog(initialSignUp: initialSignUp),
  );
}

class _AuthDialog extends StatefulWidget {
  final bool initialSignUp;

  const _AuthDialog({this.initialSignUp = false});

  @override
  State<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<_AuthDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _api = SkilloraApiService();
  late bool _signup;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _signup = widget.initialSignUp;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_signup) {
        await _api.register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        await _api.login(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      final s = await _api.session();
      final token = s['token'];
      final userId = s['userId'];
      if (token == null || token.isEmpty || userId == null || userId.isEmpty) {
        throw Exception('Authentication succeeded, but session storage failed.');
      }
      if (mounted) {
        Navigator.pop(context, s['name'] ?? _name.text.trim());
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(_signup ? 'Create your Skillora account' : 'Sign in to Skillora'),
        content: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_signup)
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                if (_signup) const SizedBox(height: 10),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock),
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _signup = !_signup;
                            _error = null;
                          }),
                  child: Text(
                    _signup
                        ? 'Already have an account? Sign in'
                        : 'New to Skillora? Create account',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _busy
                ? null
                : () {
                    final email = _email.text.trim();
                    final password = _password.text;
                    if (email.isEmpty || password.isEmpty) {
                      setState(() => _error = 'Please enter email and password');
                      return;
                    }
                    if (!email.contains('@') || !email.contains('.')) {
                      setState(() => _error = 'Please enter a valid email address');
                      return;
                    }
                    if (_signup && _name.text.trim().isEmpty) {
                      setState(() => _error = 'Please enter your full name');
                      return;
                    }
                    if (_signup && password.length < 6) {
                      setState(
                        () => _error = 'Password must be at least 6 characters',
                      );
                      return;
                    }
                    _submit();
                  },
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_signup ? 'Sign up' : 'Sign in'),
          ),
        ],
      );
}

