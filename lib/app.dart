import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/firebase/firebase_service.dart' as app_firebase;
import 'core/notifications/reminder_notification_service.dart';
import 'core/state/auth_state.dart';
import 'core/state/theme_state.dart';
import 'core/state/usage_state.dart';
import 'core/router/app_router.dart';

class QuizPrepApp extends StatelessWidget {
  const QuizPrepApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeState>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CS Quiz',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeState.themeMode,
      onGenerateRoute: AppRouter.onGenerateRoute,
      initialRoute: '/',
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return buildWithProviders();
  }

  static Future<void> bootstrap() async {
    WidgetsFlutterBinding.ensureInitialized();
    await app_firebase.FirebaseService.initialize();
    await ReminderNotificationService.instance.initialize();
  }

  static Widget buildWithProviders() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()),
        ChangeNotifierProvider(create: (_) => ThemeState()),
        ChangeNotifierProvider(create: (_) => UsageState()..load()),
      ],
      child: const QuizPrepApp(),
    );
  }
}
