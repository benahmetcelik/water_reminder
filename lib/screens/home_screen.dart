import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_reminder/data/settings_repository.dart';
import 'package:water_reminder/data/water_repository.dart';
import 'package:water_reminder/data/water_benefits.dart';
import 'package:water_reminder/l10n/app_strings.dart';
import 'package:water_reminder/theme/app_theme.dart';
import 'package:water_reminder/widgets/celebration_overlay.dart';
import 'package:water_reminder/widgets/benefit_unlocked_card.dart';
import 'package:water_reminder/widgets/todays_gains_section.dart';
import 'package:water_reminder/widgets/thirsty_character.dart';
import 'series_screen.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showCelebration = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  title: Text(context.strings.appTitle),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Consumer2<WaterRepository, SettingsRepository>(
                      builder: (context, water, settings, _) {
                        final today = water.getTodayRecord(settings.goalMl);
                        final waterLevel = today.targetMl > 0
                            ? (today.consumedMl / today.targetMl).clamp(0.0, 1.0)
                            : 0.0;
                        final glasses = settings.glassMl > 0
                            ? (today.consumedMl / settings.glassMl).floor()
                            : 0;
                        final targetGlasses = settings.glassMl > 0
                            ? (settings.goalMl / settings.glassMl).ceil()
                            : 8;
                        return Column(
                          children: [
                            ThirstyCharacter(size: 140, waterLevel: waterLevel),
                            const SizedBox(height: 8),
                            Column(
                              children: [
                                Text(
                                  context.strings.todayGlasses(glasses, targetGlasses),
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primary,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${today.consumedMl} / ${today.targetMl} ml',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey.shade600,
                                      ),
                                ),
                                const SizedBox(height: 20),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                                  child: LinearProgressIndicator(
                                    value: today.targetMl > 0
                                        ? (today.consumedMl / today.targetMl).clamp(0.0, 1.0)
                                        : 0,
                                    minHeight: 12,
                                    backgroundColor: Colors.grey.shade200,
                                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                FilledButton.icon(
                                  onPressed: () async {
                                    final previousMl = today.consumedMl;
                                    await water.addWater(settings.glassMl, settings.goalMl);
                                    if (!context.mounted) return;
                                    final nowToday = water.getTodayRecord(settings.goalMl);
                                    final newBenefit = WaterBenefits.newlyUnlocked(previousMl, nowToday.consumedMl);
                                    if (newBenefit != null && context.mounted) {
                                      showBenefitUnlocked(context, benefit: newBenefit, consumedMl: nowToday.consumedMl);
                                    }
                                    final nowComplete = nowToday.isCompleted;
                                    if (nowComplete && !water.hasCelebratedToday()) {
                                      await water.markCelebratedToday();
                                      if (context.mounted) {
                                        setState(() => _showCelebration = true);
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.add),
                                  label: Text(context.strings.addOneGlass),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.primary,
                                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                if (water.currentStreakDays > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primary.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.local_fire_department,
                                            color: AppTheme.primary, size: 24),
                                        const SizedBox(width: 8),
                                        Text(
                                          context.strings.streakDays(water.currentStreakDays),
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.primary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 20),
                                TodaysGainsSection(consumedMl: today.consumedMl),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showCelebration)
            CelebrationOverlay(
              onDismiss: () => setState(() => _showCelebration = false),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(Icons.water_drop),
            label: context.strings.home,
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: context.strings.navSeries,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: context.strings.navProfile,
          ),
        ],
        onDestinationSelected: (index) {
          if (index == 0) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          } else if (index == 1) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SeriesScreen()),
            );
          } else if (index == 2) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
      ),
    );
  }
}
