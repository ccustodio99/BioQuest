import 'package:flutter/material.dart';

import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/splash/splash_screen.dart';

class AppRouter {
  AppRouter._();

  static const String initialRoute = SplashScreen.routeName;

  static Route<dynamic> generate(RouteSettings settings) {
    switch (settings.name) {
      case SplashScreen.routeName:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case MapScreen.routeName:
        return MaterialPageRoute(builder: (_) => const MapScreen());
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
