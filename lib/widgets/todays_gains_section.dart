import 'package:flutter/material.dart';
import 'package:water_reminder/data/water_benefits.dart';
import 'package:water_reminder/l10n/app_strings.dart';
import 'package:water_reminder/theme/app_theme.dart';

/// Ana sayfada "Bugünkü kazanımlar" genişleyen bölümü.
class TodaysGainsSection extends StatefulWidget {
  final int consumedMl;

  const TodaysGainsSection({super.key, required this.consumedMl});

  @override
  State<TodaysGainsSection> createState() => _TodaysGainsSectionState();
}

class _TodaysGainsSectionState extends State<TodaysGainsSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final unlocked = WaterBenefits.unlockedAt(widget.consumedMl);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.eco,
                    color: AppTheme.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.todaysGains,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          '${unlocked.length} / ${WaterBenefits.list.length}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.expand_more),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _GainsList(
              consumedMl: widget.consumedMl,
              isTr: isTr,
            ),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}

class _GainsList extends StatelessWidget {
  final int consumedMl;
  final bool isTr;

  const _GainsList({required this.consumedMl, required this.isTr});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final unlockedSet = WaterBenefits.unlockedAt(consumedMl).map((b) => b.mlThreshold).toSet();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          const Divider(height: 1),
          ...WaterBenefits.list.asMap().entries.map((entry) {
            final index = entry.key;
            final benefit = entry.value;
            final isUnlocked = unlockedSet.contains(benefit.mlThreshold);
            return TweenAnimationBuilder<double>(
              key: ValueKey('${benefit.mlThreshold}_$isUnlocked'),
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 200 + (index * 40)),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 8 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isUnlocked
                            ? AppTheme.primary.withValues(alpha: 0.15)
                            : Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        benefit.icon,
                        size: 22,
                        color: isUnlocked ? AppTheme.primary : Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            benefit.title(isTr),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isUnlocked ? null : Colors.grey.shade600,
                                ),
                          ),
                          if (!isUnlocked)
                            Text(
                              strings.unlocksAtMl(benefit.mlThreshold),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade500,
                                  ),
                            ),
                        ],
                      ),
                    ),
                    if (isUnlocked)
                      Icon(Icons.check_circle, color: AppTheme.primary, size: 24),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
