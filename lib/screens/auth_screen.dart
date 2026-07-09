import 'package:flutter/material.dart';

import '../main.dart';

enum AuthMode { login, register, forgot }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _identityController = TextEditingController(text: 'user');
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController(text: 'password');
  AuthMode _mode = AuthMode.login;

  @override
  void dispose() {
    _nameController.dispose();
    _identityController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final title = switch (_mode) {
      AuthMode.login => 'Login',
      AuthMode.register => 'Register',
      AuthMode.forgot => 'Forgot Password',
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.confirmation_number_outlined,
                          size: 54,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 18),
                        SegmentedButton<AuthMode>(
                          segments: const [
                            ButtonSegment(
                              value: AuthMode.login,
                              icon: Icon(Icons.login),
                              label: Text('Login'),
                            ),
                            ButtonSegment(
                              value: AuthMode.register,
                              icon: Icon(Icons.person_add_alt),
                              label: Text('Register'),
                            ),
                            ButtonSegment(
                              value: AuthMode.forgot,
                              icon: Icon(Icons.lock_reset),
                              label: Text('Reset'),
                            ),
                          ],
                          selected: {_mode},
                          onSelectionChanged: (value) {
                            setState(() => _mode = value.first);
                          },
                        ),
                        const SizedBox(height: 18),
                        if (_mode == AuthMode.register) ...[
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nama lengkap',
                              prefixIcon: Icon(Icons.badge_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: _required,
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_mode != AuthMode.forgot) ...[
                          TextFormField(
                            controller: _identityController,
                            decoration: const InputDecoration(
                              labelText: 'Username atau email',
                              prefixIcon: Icon(Icons.alternate_email),
                              border: OutlineInputBorder(),
                            ),
                            validator: _required,
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_mode != AuthMode.login) ...[
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.mail_outline),
                              border: OutlineInputBorder(),
                            ),
                            validator: _email,
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_mode != AuthMode.forgot) ...[
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.key_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: _required,
                          ),
                          const SizedBox(height: 18),
                        ],
                        FilledButton.icon(
                          onPressed: controller.isBusy ? null : _submit,
                          icon: controller.isBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.arrow_forward),
                          label: Text(_mode == AuthMode.forgot
                              ? 'Kirim Reset'
                              : 'Masuk'),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Demo: admin/helpdesk/support/user, password: password',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = AppScope.of(context);
    final error = switch (_mode) {
      AuthMode.login => await controller.login(
          _identityController.text,
          _passwordController.text,
        ),
      AuthMode.register => await controller.register(
          name: _nameController.text,
          username: _identityController.text,
          email: _emailController.text,
          password: _passwordController.text,
        ),
      AuthMode.forgot => await controller.resetPassword(_emailController.text),
    };
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Berhasil.')),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Wajib diisi.';
    return null;
  }

  String? _email(String? value) {
    final required = _required(value);
    if (required != null) return required;
    if (!value!.contains('@')) return 'Format email tidak valid.';
    return null;
  }
}
