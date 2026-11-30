import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';

/// Login and registration. After a successful login the router leaves this
/// page on its own, because AuthService notifies it.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegistering = false;
  bool _isBusy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = ref.read(authServiceProvider);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() => _isBusy = true);
    try {
      if (_isRegistering) {
        await auth.register(
          email: email,
          password: password,
          name: _nameController.text.trim(),
        );
        // The account exists now: if the login below fails, retry only that.
        if (mounted) setState(() => _isRegistering = false);
      }
      await auth.login(email: email, password: password);
    } catch (e) {
      debugPrint('[Login] Failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_errorText(e))));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  String _errorText(Object error) {
    final l10n = context.l10n;
    if (error is! AuthException) return l10n.serverUnreachable;
    return switch (error.statusCode) {
      400 => l10n.emailAlreadyRegistered,
      401 => l10n.invalidCredentials,
      422 => l10n.invalidLoginInput,
      429 => l10n.tooManyAttempts,
      _ => l10n.serverUnreachable,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = _isRegistering ? l10n.register : l10n.login;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (_isRegistering) ...[
                TextField(
                  key: const Key('login_name'),
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.name,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                key: const Key('login_email'),
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: l10n.email,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('login_password'),
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: l10n.password,
                  border: const OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                key: const Key('login_submit'),
                onPressed: _isBusy ? null : _submit,
                child: Text(title),
              ),
              TextButton(
                key: const Key('login_toggle'),
                onPressed: _isBusy
                    ? null
                    : () => setState(() => _isRegistering = !_isRegistering),
                child: Text(
                  _isRegistering ? l10n.alreadyHaveAccount : l10n.noAccountYet,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
