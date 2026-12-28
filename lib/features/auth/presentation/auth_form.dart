import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/space_scene.dart';
import '../../../core/widgets.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(BuildContext c, String? v) =>
    _emailPattern.hasMatch(v?.trim() ?? '') ? null : c.tr('vEmail');

String? validatePassword(BuildContext c, String? v) =>
    (v?.length ?? 0) >= 6 ? null : c.tr('vPassword');

class AuthField extends StatelessWidget {
  const AuthField(
    this.controller,
    this.labelKey, {
    super.key,
    this.obscure = false,
    this.validator,
    this.keyboard,
  });

  final TextEditingController controller;
  final String labelKey;
  final bool obscure;
  final String? Function(String?)? validator;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator ?? (v) => (v?.trim().isEmpty ?? true) ? context.tr('vRequired') : null,
      decoration: InputDecoration(labelText: context.tr(labelKey)),
    ),
  );
}

/// Shared layout for Login, Sign up and Verify email, over the planet.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.titleKey,
    required this.bodyKey,
    this.formKey,
    required this.children,
  });

  final String titleKey;
  final String bodyKey;
  final GlobalKey<FormState>? formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => PlanetSpot(
    pose: const PlanetPose(0.5, 0.13, 0.2, -0.38),
    widePose: const PlanetPose(0.27, 0.5, 0.25, -0.38),
    child: Builder(
      builder: (context) {
        final text = Theme.of(context).textTheme;
        final wide = isWide(context);
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(),
          body: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                28,
                box.maxHeight * (wide ? 0.14 : 0.31),
                wide ? box.maxWidth * 0.08 : 28,
                28,
              ),
              child: Align(
                alignment: wide ? Alignment.topRight : Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Reveal(
                          order: 1,
                          child: Text(context.tr(titleKey), style: text.headlineLarge),
                        ),
                        const SizedBox(height: 8),
                        Reveal(order: 2, child: Text(context.tr(bodyKey), style: text.bodyLarge)),
                        const SizedBox(height: 26),
                        for (final (i, child) in children.indexed)
                          Reveal(order: i + 3, child: child),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
