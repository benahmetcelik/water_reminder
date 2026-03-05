import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:water_reminder/data/water_repository.dart';
import 'package:water_reminder/l10n/app_strings.dart';
import 'package:water_reminder/theme/app_theme.dart';

class SeriesScreen extends StatelessWidget {
  const SeriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.strings.series),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.strings.seriesIntro,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey.shade700,
                ),
          ),
          const SizedBox(height: 24),
          ...WaterRepository.seriesLengths.map((length) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _SeriesCard(length: length),
            );
          }),
        ],
      ),
    );
  }
}

class _SeriesCard extends StatelessWidget {
  final int length;

  const _SeriesCard({required this.length});

  @override
  Widget build(BuildContext context) {
    final water = context.watch<WaterRepository>();
    final completed = water.isSeriesCompleted(length);
    final progress = water.seriesProgress(length);
    final completedAt = water.seriesCompletedAt(length);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: completed
                        ? AppTheme.primary.withValues(alpha: 0.2)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    completed ? Icons.emoji_events : Icons.local_fire_department,
                    color: completed ? AppTheme.primary : Colors.grey.shade600,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.strings.seriesDays(length),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (completed && completedAt != null)
                        Text(
                          '${context.strings.completed}: ${DateFormat.yMd().format(DateTime.parse(completedAt))}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                        )
                      else
                        Text(
                          context.strings.progress(progress, length),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                    ],
                  ),
                ),
                if (completed)
                  const Icon(Icons.check_circle, color: AppTheme.primary, size: 32),
              ],
            ),
            if (!completed && progress > 0) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress / length,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
