import 'package:flutter/material.dart';

import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/quiz/domain/quiz_attempt.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/features/results/results_screen.dart';
import 'package:bioquest/features/settings/settings_screen.dart';
import 'package:bioquest/features/splash/splash_screen.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/features/worlds/world_select_screen.dart';
import 'package:bioquest/features/map/learning_materials_screen.dart';
import 'package:bioquest/features/daily_challenge/daily_challenge_screen.dart';

class AppRouter {
  AppRouter._();

  static const String initialRoute = SplashScreen.routeName;

  static Route<dynamic> generate(RouteSettings settings) {
    switch (settings.name) {
      case SplashScreen.routeName:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case MapScreen.routeName:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MapScreen(),
        );
      case SettingsScreen.routeName:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        );
      case WorldSelectScreen.routeName:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const WorldSelectScreen(),
        );
      case LearningMaterialsScreen.routeName:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LearningMaterialsScreen(),
        );
      case DailyChallengeScreen.routeName:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DailyChallengeScreen(),
        );
      case StationPreviewScreen.routeName:
        final stationId = settings.arguments;
        if (stationId is String) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => StationPreviewScreen(stationId: stationId),
          );
        }
        return MaterialPageRoute(
          builder: (_) => UnknownRouteScreen(routeName: settings.name),
        );
      case QuizScreen.routeName:
        final session = settings.arguments;
        if (session is QuizSession) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => QuizScreen(session: session),
          );
        }
        return MaterialPageRoute(
          builder: (_) => UnknownRouteScreen(routeName: settings.name),
        );
      case ResultsScreen.routeName:
        final attempt = settings.arguments;
        if (attempt is QuizAttempt) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ResultsScreen(attempt: attempt),
          );
        }
        return MaterialPageRoute(
          builder: (_) => UnknownRouteScreen(routeName: settings.name),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => UnknownRouteScreen(routeName: settings.name),
        );
    }
  }
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key, this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Route error')),
      body: Center(
        child: Text(
          'No screen configured for "${routeName ?? 'unknown'}".',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
