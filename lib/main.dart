import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/game_services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize offline local persistence repository
  await GameServices.initialize();

  // Lock preferred orientations to portrait mode for optimal crossword play
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const NumberQuestApp());
}
