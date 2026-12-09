import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'config/app_routes.dart';
import 'config/app_theme.dart';
import 'firebase_options.dart';
import 'models/schedule_model.dart';
import 'models/task_model.dart';
import 'providers/auth_provider.dart';
import 'providers/holiday_provider.dart';
import 'providers/schedule_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/task_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/main/main_navigation_screen.dart';
import 'screens/reminder/reminder_screen.dart';
import 'screens/schedule/schedule_form_screen.dart';
import 'screens/task/task_detail_screen.dart';
import 'screens/task/task_form_screen.dart';
import 'services/notification_service.dart';
import 'utils/app_constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await NotificationService.instance.initialize();

  final SettingsProvider settingsProvider = SettingsProvider();
  await settingsProvider.loadSettings();

  runApp(KampusKuApp(settingsProvider: settingsProvider));
}

class KampusKuApp extends StatelessWidget {
  final SettingsProvider? settingsProvider;

  const KampusKuApp({super.key, this.settingsProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => settingsProvider ?? SettingsProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<ScheduleProvider>(
          create: (_) => ScheduleProvider(),
        ),
        ChangeNotifierProvider<TaskProvider>(create: (_) => TaskProvider()),
        ChangeNotifierProvider<HolidayProvider>(
          create: (_) => HolidayProvider(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (BuildContext context, SettingsProvider settings, _) {
          return MaterialApp(
            title: AppConstants.appFullTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            locale: const Locale('id', 'ID'),
            supportedLocales: const <Locale>[
              Locale('id', 'ID'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute: AppRoutes.splash,
            onGenerateRoute: _onGenerateRoute,
          );
        },
      ),
    );
  }

  static Route<dynamic> _onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SplashScreen(),
        );
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const LoginScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute<Object?>(
          settings: routeSettings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.main:
        final int initialTab = routeSettings.arguments is int
            ? routeSettings.arguments as int
            : 0;
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => MainNavigationScreen(initialIndex: initialTab),
        );
      case AppRoutes.scheduleForm:
        final ScheduleModel? existing = routeSettings.arguments is ScheduleModel
            ? routeSettings.arguments as ScheduleModel
            : null;
        return MaterialPageRoute<Object?>(
          settings: routeSettings,
          builder: (_) => ScheduleFormScreen(existingSchedule: existing),
        );
      case AppRoutes.taskForm:
        final TaskModel? existing = routeSettings.arguments is TaskModel
            ? routeSettings.arguments as TaskModel
            : null;
        return MaterialPageRoute<Object?>(
          settings: routeSettings,
          builder: (_) => TaskFormScreen(existingTask: existing),
        );
      case AppRoutes.taskDetail:
        final TaskModel task = routeSettings.arguments as TaskModel;
        return MaterialPageRoute<Object?>(
          settings: routeSettings,
          builder: (_) => TaskDetailScreen(initialTask: task),
        );
      case AppRoutes.reminders:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const ReminderScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const LoginScreen(),
        );
    }
  }
}
