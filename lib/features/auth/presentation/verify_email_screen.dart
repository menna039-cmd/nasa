import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/widgets.dart';
import '../data/auth_repository.dart';
import 'auth_form.dart';

/// Screen: waits until the user opens the verification link.
class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthRepository();
    return AuthLayout(
      titleKey: 'verifyTitle',
      bodyKey: 'verifyBody',
      children: [
        Text(auth.user?.email ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => guard(context, () async {
            await auth.reload();
            final verified = auth.user?.emailVerified ?? false;
            if (!verified && context.mounted) showMessage(context, 'notVerified');
          }),
          child: Text(context.tr('check')),
        ),
        const SizedBox(height: 14),
        OutlinedButton(
          onPressed: () => guard(context, () async {
            await auth.resendVerification();
            if (context.mounted) showMessage(context, 'sent');
          }),
          child: Text(context.tr('resend')),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => guard(context, auth.logout),
          child: Text(context.tr('logout')),
        ),
      ],
    );
  }
}
