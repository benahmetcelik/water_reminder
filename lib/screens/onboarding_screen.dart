import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_reminder/data/settings_repository.dart';
import 'package:water_reminder/services/notification_service.dart';
import 'package:water_reminder/l10n/app_strings.dart';
import 'package:water_reminder/theme/app_theme.dart';
import 'package:water_reminder/widgets/thirsty_character.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;
  int _goalMl = 2000;
  int _glassMl = 250;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _page++);
    } else {
      _finish();
    }
  }

  void _finish() async {
    final settings = context.read<SettingsRepository>();
    settings.goalMl = _goalMl;
    settings.glassMl = _glassMl;
    settings.hasCompletedOnboarding = true;
    await NotificationService.instance.rescheduleAll(settings);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  _WelcomePage(onNext: _next),
                  _GoalPage(
                    goalMl: _goalMl,
                    glassMl: _glassMl,
                    onGoalChanged: (v) => setState(() => _goalMl = v),
                    onGlassChanged: (v) => setState(() => _glassMl = v),
                    onNext: _next,
                  ),
                  _ReadyPage(
                    goalMl: _goalMl,
                    glassMl: _glassMl,
                    onFinish: _finish,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _page
                          ? AppTheme.primary
                          : Colors.grey.withValues(alpha: 0.3),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  final VoidCallback onNext;

  const _WelcomePage({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ThirstyCharacter(size: 160),
          const SizedBox(height: 32),
          Text(
            context.strings.appTitle,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            context.strings.welcomeSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey.shade700,
                ),
          ),
          const SizedBox(height: 48),
          FilledButton(
            onPressed: onNext,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
              ),
            ),
            child: Text(context.strings.start),
          ),
        ],
      ),
    );
  }
}

class _ReadyPage extends StatelessWidget {
  final int goalMl;
  final int glassMl;
  final VoidCallback onFinish;

  const _ReadyPage({
    required this.goalMl,
    required this.glassMl,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ThirstyCharacter(size: 120),
          const SizedBox(height: 24),
          Text(
            context.strings.readyTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            context.strings.readySubtitle(goalMl, glassMl),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey.shade700,
                ),
          ),
          const SizedBox(height: 48),
          FilledButton(
            onPressed: onFinish,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
              ),
            ),
            child: Text(context.strings.getStarted),
          ),
        ],
      ),
    );
  }
}

class _GoalPage extends StatelessWidget {
  final int goalMl;
  final int glassMl;
  final ValueChanged<int> onGoalChanged;
  final ValueChanged<int> onGlassChanged;
  final VoidCallback onNext;

  const _GoalPage({
    required this.goalMl,
    required this.glassMl,
    required this.onGoalChanged,
    required this.onGlassChanged,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 40),
          Text(
            context.strings.dailyGoal,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            context.strings.dailyGoalHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filled(
                onPressed: () => onGoalChanged((goalMl - 250).clamp(500, 5000)),
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 24),
              Text(
                '$goalMl ml',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
              ),
              const SizedBox(width: 24),
              IconButton.filled(
                onPressed: () => onGoalChanged((goalMl + 250).clamp(500, 5000)),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            context.strings.oneGlassMl,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 200, label: Text('200 ml')),
              ButtonSegment(value: 250, label: Text('250 ml')),
              ButtonSegment(value: 300, label: Text('300 ml')),
            ],
            selected: {
              glassMl < 225 ? 200 : (glassMl < 275 ? 250 : 300),
            },
            onSelectionChanged: (s) {
              if (s.isNotEmpty) onGlassChanged(s.first);
            },
          ),
          const SizedBox(height: 48),
          FilledButton(
            onPressed: onNext,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
              ),
            ),
            child: Text(context.strings.continue_),
          ),
        ],
      ),
    );
  }

}
