import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import '../l10n/game_strings.dart';

/// Thin wrapper around the shared LegalScreen — keeps the import surface
/// in screens/ and lets us pass the game-specific name in one place.
class GameLegalScreen extends StatelessWidget {
  const GameLegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalScreen(gameName: GameStrings.legalGameName);
  }
}
