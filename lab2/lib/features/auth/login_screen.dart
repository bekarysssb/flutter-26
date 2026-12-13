import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import '../../core/routes.dart';
import 'auth_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthModel>().signIn(
      _username.text,
      _password.text,
    );
    if (!ok || !mounted) return;
    // The returned Future completes only when Home is popped: do not await.
    unawaited(Navigator.of(context).pushReplacementNamed(Routes.home));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _usernameField(),
                const SizedBox(height: 12),
                _passwordField(),
                const SizedBox(height: 24),
                _submitButton(auth.busy),
                if (auth.error case final error?) ...[
                  const SizedBox(height: 16),
                  Text(
                    _message(error),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  Env.useFakes
                      ? 'Demo build: any username, password demo123'
                      : 'Test account: emilys / emilyspass',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _usernameField() => TextFormField(
    controller: _username,
    decoration: const InputDecoration(labelText: 'Username'),
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.username],
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: (v) =>
        (v?.trim().isEmpty ?? true) ? 'Enter your username' : null,
  );

  Widget _passwordField() => TextFormField(
    controller: _password,
    decoration: const InputDecoration(labelText: 'Password'),
    obscureText: true,
    textInputAction: TextInputAction.done,
    onFieldSubmitted: (_) => _submit(),
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: (v) => (v?.isEmpty ?? true) ? 'Enter your password' : null,
  );

  // Disabled while the request is in flight, with a small spinner (R26).
  Widget _submitButton(bool busy) => FilledButton(
    onPressed: busy ? null : _submit,
    child: busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Sign in'),
  );

  // dummyjson answers 400 to wrong credentials, the fake answers 401.
  String _message(ApiException error) => switch (error) {
    UnauthorizedException() ||
    RequestException(statusCode: 400) => 'Wrong username or password',
    NoConnectionException() ||
    NotFoundException() ||
    RequestException() ||
    ServerException() ||
    BadResponseException() => apiErrorText(error),
  };
}
