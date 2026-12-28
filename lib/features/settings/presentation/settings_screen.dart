import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/app_settings.dart';
import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/widgets.dart';
import '../../auth/data/auth_repository.dart';

/// Screen: profile, language, theme, image quality, notifications, logout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _toggleNotifications(BuildContext context, bool value) =>
      guard(context, () async {
        final settings = context.read<AppSettings>();
        final messaging = FirebaseMessaging.instance;
        if (value) {
          final permission = await messaging.requestPermission();
          if (permission.authorizationStatus == AuthorizationStatus.denied) return;
          await messaging.subscribeToTopic('daily_picture');
        } else {
          await messaging.unsubscribeFromTopic('daily_picture');
        }
        await settings.setNotifications(value);
      });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final auth = AuthRepository();
    final name = auth.user?.displayName ?? '';
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settings'))),
      body: PageWidth(
        max: 640,
        child: ListView(padding: pagePadding(context), children: [
          Reveal(
            child: Row(children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.gold, AppTheme.rust],
                  ),
                ),
                child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                    style: text.headlineMedium?.copyWith(color: AppTheme.space)),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (name.isNotEmpty) Text(name, style: text.titleLarge),
                  Text(auth.user?.email ?? '',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 28),
          _Choice<String>(
            order: 1,
            titleKey: 'language',
            options: const {'en': 'English', 'ar': 'العربية'},
            value: settings.locale.languageCode,
            onChanged: settings.setLanguage,
          ),
          _Choice<ThemeMode>(
            order: 2,
            titleKey: 'theme',
            options: {for (final mode in ThemeMode.values) mode: context.tr(mode.name)},
            value: settings.themeMode,
            onChanged: settings.setTheme,
          ),
          _Choice<bool>(
            order: 3,
            titleKey: 'imageQuality',
            options: {true: context.tr('qualityHigh'), false: context.tr('qualitySaver')},
            value: settings.highQualityImages,
            onChanged: settings.setHighQualityImages,
          ),
          // Topic notifications are not available in browsers.
          if (!kIsWeb)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Panel(
                child: SwitchListTile(
                  title: Text(context.tr('notifications')),
                  value: settings.notifications,
                  onChanged: (v) => _toggleNotifications(context, v),
                ),
              ),
            ),
          Reveal(
            order: 4,
            child: Panel(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(context.tr('about'), style: text.titleMedium),
                const SizedBox(height: 6),
                Text(context.tr('credits')),
              ]),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => guard(context, auth.logout),
            icon: const Icon(Icons.logout),
            label: Text(context.tr('logout')),
          ),
        ]),
      ),
    );
  }
}

/// A setting with a few options in one row.
class _Choice<T> extends StatelessWidget {
  const _Choice(
      {required this.order,
      required this.titleKey,
      required this.options,
      required this.value,
      required this.onChanged});

  final int order;
  final String titleKey;
  final Map<T, String> options;
  final T value;
  final void Function(T) onChanged;

  @override
  Widget build(BuildContext context) => Reveal(
        order: order,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Panel(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(context.tr(titleKey), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 14),
              SegmentedButton<T>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  selectedBackgroundColor: Theme.of(context).colorScheme.primary,
                  selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                segments: [
                  for (final MapEntry(:key, value: label) in options.entries)
                    ButtonSegment(value: key, label: Text(label)),
                ],
                selected: {value},
                onSelectionChanged: (s) => onChanged(s.first),
              ),
            ]),
          ),
        ),
      );
}
