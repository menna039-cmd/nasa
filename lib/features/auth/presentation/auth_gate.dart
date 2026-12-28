import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/home_shell.dart';
import '../data/auth_repository.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';

/// Chooses Login, Verify email or Home from the auth state.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _changes = AuthRepository().changes;

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: _changes,
        initialData: FirebaseAuth.instance.currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (user == null) return const LoginScreen();
          final needsVerify = !user.emailVerified &&
              user.providerData.any((p) => p.providerId == 'password');
          return needsVerify ? const VerifyEmailScreen() : HomeShell(key: ValueKey(user.uid));
        },
      );
}
