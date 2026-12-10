import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/busy_button.dart';
import 'auth_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  String? _serverError;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthModel>();
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _serverError = null;
    });
    try {
      await auth.signIn(_user.text.trim(), _pass.text);
      unawaited(nav.pushReplacementNamed(Routes.home));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _serverError = ErrorView.describe(e).$2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _serverError;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _user,
              decoration: const InputDecoration(labelText: 'Username'),
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter your username'
                  : null,
            ),
            TextFormField(
              controller: _pass,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (v) =>
                  (v == null || v.length < 6) ? 'At least 6 characters' : null,
              onFieldSubmitted: (_) => unawaited(_submit()),
            ),
            const SizedBox(height: 8),
            const Text('Demo account: emilys / emilyspass (dummyjson.com)'),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            BusyButton(
              saving: _busy,
              label: 'Sign in',
              onSave: () => unawaited(_submit()),
            ),
          ],
        ),
      ),
    );
  }
}
