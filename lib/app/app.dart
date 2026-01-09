import 'package:flutter/material.dart';

import 'package:bioquest/app/router.dart';
import 'package:bioquest/shared/theme/app_theme.dart';

class BioQuestApp extends StatelessWidget {
  const BioQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BioQuest',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRouter.initialRoute,
      onGenerateRoute: AppRouter.generate,
    );
  }
}
