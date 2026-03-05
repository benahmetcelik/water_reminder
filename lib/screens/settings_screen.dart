import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_reminder/data/settings_repository.dart';
import 'package:water_reminder/data/water_repository.dart';
import 'package:water_reminder/l10n/app_strings.dart';
import 'package:water_reminder/services/notification_service.dart';
import 'package:water_reminder/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.strings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Consumer<SettingsRepository>(
            builder: (context, settings, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Günlük hedef (ml)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton.filled(
                        onPressed: () => settings.goalMl = (settings.goalMl - 250).clamp(500, 5000),
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Slider(
                          value: settings.goalMl.toDouble(),
                          min: 500,
                          max: 5000,
                          divisions: 18,
                          label: '${settings.goalMl} ml',
                          onChanged: (v) => settings.goalMl = v.round(),
                        ),
                      ),
                      IconButton.filled(
                        onPressed: () => settings.goalMl = (settings.goalMl + 250).clamp(500, 5000),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  Center(
                    child: Text(
                      '${settings.goalMl} ml',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Bardak başına (ml)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton.filled(
                        onPressed: () => settings.glassMl = (settings.glassMl - 50).clamp(100, 500),
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Slider(
                          value: settings.glassMl.toDouble(),
                          min: 100,
                          max: 500,
                          divisions: 8,
                          label: '${settings.glassMl} ml',
                          onChanged: (v) => settings.glassMl = v.round(),
                        ),
                      ),
                      IconButton.filled(
                        onPressed: () => settings.glassMl = (settings.glassMl + 50).clamp(100, 500),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  Center(
                    child: Text(
                      '${settings.glassMl} ml',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SwitchListTile(
                    title: Text(context.strings.notifications),
                    subtitle: Text(context.strings.notificationsSubtitle),
                    value: settings.notificationsEnabled,
                    onChanged: (v) async {
                      settings.notificationsEnabled = v;
                      await NotificationService.instance.rescheduleAll(settings);
                    },
                    activeColor: AppTheme.primary,
                  ),
                  if (settings.notificationsEnabled) ...[
                    const SizedBox(height: 8),
                    Text(
                      context.strings.testNotification,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () async {
                              await NotificationService.instance.showTestNotification();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(context.strings.testNotificationSent)),
                                );
                              }
                            },
                            icon: const Icon(Icons.notifications_active, size: 20),
                            label: Text(context.strings.testNotification),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: () async {
                              await NotificationService.instance.scheduleTestInSeconds(5);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(context.strings.testNotificationIn5Hint(5)),
                                    duration: const Duration(seconds: 4),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.schedule, size: 20),
                            label: Text(context.strings.testNotificationIn5),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    context.strings.theme,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.light_mode),
                        label: Text(context.strings.light),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.dark_mode),
                        label: Text(context.strings.dark),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: const Icon(Icons.brightness_auto),
                        label: Text(context.strings.system),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (s) {
                      if (s.isNotEmpty) settings.themeMode = s.first;
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    context.strings.language,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'tr', label: Text('Türkçe')),
                      ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {settings.locale?.languageCode ?? 'tr'},
                    onSelectionChanged: (s) {
                      if (s.isNotEmpty) {
                        settings.locale = Locale(s.first);
                      }
                    },
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(context.strings.resetValues),
                          content: Text(context.strings.resetConfirm),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        final water = context.read<WaterRepository>();
                        await water.clearAllData();
                        await settings.resetToDefaults();
                        await NotificationService.instance.rescheduleAll(settings);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.strings.resetDone)),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.restore),
                    label: Text(context.strings.resetValues),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade300),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
