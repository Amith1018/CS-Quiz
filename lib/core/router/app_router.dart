import 'package:flutter/material.dart';

import '../../features/home/screens/home_dashboard_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/coding/screens/coding_challenge_screen.dart';
import '../../features/interview/screens/ai_interview_screen.dart';
import '../../features/leaderboard/screens/leaderboard_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/quiz/screens/quiz_categories_screen.dart';
import '../../features/quiz/screens/quiz_screen.dart';
import '../../features/quiz/screens/result_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../data/prep_content.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomeDashboardScreen());
      case '/quiz-categories':
        return MaterialPageRoute(builder: (_) => const QuizCategoriesScreen());
      case '/quiz':
        final category = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => QuizScreen(
            category: category is QuizCategory
                ? category
                : PrepContent.allCategories.first,
          ),
        );
      case '/result':
        final result = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => ResultScreen(
            result: result is Map<String, Object?> ? result : const {},
          ),
        );
      case '/interview':
        return MaterialPageRoute(builder: (_) => const AiInterviewScreen());
      case '/coding':
        return MaterialPageRoute(builder: (_) => const CodingChallengeScreen());
      case '/leaderboard':
        return MaterialPageRoute(builder: (_) => const LeaderboardScreen());
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}


