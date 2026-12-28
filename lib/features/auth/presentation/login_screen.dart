import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/widgets.dart';
import '../data/auth_repository.dart';
import 'auth_form.dart';
import 'signup_screen.dart';

/// Screen: email/password, Google and forgot password.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthRepository();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await guard(context, action);
    if (mounted) setState(() => _busy = false);
  }

  void _login() {
    if (_form.currentState!.validate()) {
      _run(() => _auth.login(_email.text.trim(), _password.text));
    }
  }

  void _forgot() {
    if (validateEmail(context, _email.text) != null) return showMessage(context, 'vEmail');
    _run(() async {
      await _auth.resetPassword(_email.text.trim());
      if (mounted) showMessage(context, 'resetSent');
    });
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
        titleKey: 'welcome',
        bodyKey: 'welcomeBody',
        formKey: _form,
        children: [
          AuthField(_email, 'email',
              keyboard: TextInputType.emailAddress,
              validator: (v) => validateEmail(context, v)),
          AuthField(_password, 'password',
              obscure: true, validator: (v) => validatePassword(context, v)),
          TextButton(onPressed: _busy ? null : _forgot, child: Text(context.tr('forgot'))),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _busy ? null : _login,
            child: _busy
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator())
                : Text(context.tr('login')),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _run(_auth.google),
            icon: const Icon(Icons.g_mobiledata, size: 34),
            label: Text(context.tr('google')),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
            child: Text(context.tr('noAccount')),
          ),
        ],
      );
}
