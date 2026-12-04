import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/study_quest_app.dart';
import 'state/game_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final gameState = GameState();
  await gameState.load();
  runApp(ChangeNotifierProvider.value(value: gameState, child: const StudyQuestApp()));
}
