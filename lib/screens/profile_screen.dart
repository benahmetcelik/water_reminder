import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_reminder/data/water_repository.dart';
import 'package:water_reminder/l10n/app_strings.dart';
import 'package:water_reminder/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.strings.profile),
      ),
      body: Consumer<WaterRepository>(
        builder: (context, water, _) {
          final total = water.totalDaysCompleted();
          final current = water.currentStreakDays;
          final longest = water.longestStreakEver;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _StatRow(
                        icon: Icons.calendar_today,
                        label: context.strings.totalDaysCompleted,
                        value: '$total',
                      ),
                      const Divider(height: 24),
                      _StatRow(
                        icon: Icons.local_fire_department,
                        label: context.strings.currentStreak,
                        value: context.strings.days(current),
                      ),
                      const Divider(height: 24),
                      _StatRow(
                        icon: Icons.emoji_events,
                        label: context.strings.longestStreak,
                        value: context.strings.days(longest),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                context.strings.series,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              ...WaterRepository.seriesLengths.map((length) {
                final done = water.isSeriesCompleted(length);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: done ? AppTheme.primary : Colors.grey,
                    ),
                    title: Text(context.strings.seriesDays(length)),
                    trailing: done
                        ? const Icon(Icons.emoji_events, color: AppTheme.primary)
                        : Text(
                            context.strings.progress(water.seriesProgress(length), length),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
        ),
      ],
    );
  }
}
