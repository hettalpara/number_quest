import 'package:flutter/material.dart';

import '../core/theme/theme.dart';
import '../features/home/home_screen.dart';

/// The root application widget for Number Quest.
class NumberQuestApp extends StatelessWidget {
  const NumberQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Number Quest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
