import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'data/daily_record.dart';
import 'data/settings_repository.dart';
import 'data/water_repository.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              details.exceptionAsString(),
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  };

  runApp(const _RootApp());
}

/// Tek runApp: önce splash, init bitince asıl uygulama. İkinci runApp yok.
class _RootApp extends StatelessWidget {
  const _RootApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppTheme.primary),
        useMaterial3: true,
        scaffoldBackgroundColor: AppTheme.scaffoldBackgroundLight,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppTheme.primaryLight, brightness: Brightness.dark),
        useMaterial3: true,
        scaffoldBackgroundColor: AppTheme.scaffoldBackgroundDark,
      ),
      home: const _RootLoader(),
    );
  }
}

class _RootLoader extends StatefulWidget {
  const _RootLoader();

  @override
  State<_RootLoader> createState() => _RootLoaderState();
}

class _RootLoaderState extends State<_RootLoader> {
  bool _loading = true;
  Object? _error;
  SettingsRepository? _settings;
  WaterRepository? _waterRepo;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    const timeoutDuration = Duration(seconds: 20);

    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);

      await _runWithTimeout(timeoutDuration, () async {
        await Hive.initFlutter();
        Hive.registerAdapter(DailyRecordAdapter());
        await Hive.openBox<DailyRecord>('daily_records');
        await Hive.openBox('streaks');
      });

      if (!mounted) return;

      final settings = SettingsRepository();
      await _runWithTimeout(
        const Duration(seconds: 5),
        () => settings.load(),
      );

      if (!mounted) return;

      final waterRepo = WaterRepository();

      if (!mounted) return;
      setState(() {
        _loading = false;
        _settings = settings;
        _waterRepo = waterRepo;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await NotificationService.instance.init(settings);
        } catch (e, st) {
          debugPrint('NotificationService init failed: $e\n$st');
        }
      });
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Bağlantı zaman aşımı. Lütfen yeniden deneyin.';
        });
      }
    } catch (e, st) {
      debugPrint('Startup error: $e\n$st');
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  Future<void> _runWithTimeout(Duration timeout, Future<void> Function() fn) async {
    await fn().timeout(
      timeout,
      onTimeout: () => throw TimeoutException('Init timeout'),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _ErrorScreen(
        message: _error.toString(),
        onRetry: () {
          setState(() {
            _error = null;
            _loading = true;
            _settings = null;
            _waterRepo = null;
          });
          _init();
        },
      );
    }

    if (_loading || _settings == null || _waterRepo == null) {
      return const _SplashScreen();
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsRepository>.value(value: _settings!),
        ChangeNotifierProvider<WaterRepository>.value(value: _waterRepo!),
      ],
      child: const WaterReminderApp(),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.primary,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.water_drop, size: 72, color: Colors.white.withValues(alpha: 0.95)),
              const SizedBox(height: 24),
              const Text(
                'Su Hatırlatıcı',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 32),
              const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Yükleniyor...',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.scaffoldBackgroundLight,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.grey.shade600),
                const SizedBox(height: 24),
                Text(
                  'Başlatılamadı',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Yeniden dene'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
