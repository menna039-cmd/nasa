import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/widgets.dart';
import '../data/auth_repository.dart';
import 'auth_form.dart';

/// Screen: create an account.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(context,
        () => AuthRepository().signUp(_name.text.trim(), _email.text.trim(), _password.text));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
        titleKey: 'join',
        bodyKey: 'joinBody',
        formKey: _form,
        children: [
          AuthField(_name, 'name'),
          AuthField(_email, 'email',
              keyboard: TextInputType.emailAddress,
              validator: (v) => validateEmail(context, v)),
          AuthField(_password, 'password',
              obscure: true, validator: (v) => validatePassword(context, v)),
          AuthField(_confirm, 'confirmPassword',
              obscure: true,
              validator: (v) => v == _password.text ? null : context.tr('vMatch')),
          const SizedBox(height: 8),
          FilledButton(
              onPressed: _busy ? null : _submit, child: Text(context.tr('signup'))),
        ],
      );
}
