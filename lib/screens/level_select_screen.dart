import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../l10n/game_strings.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import 'gameplay_screen.dart';

const String _kMaxPhaseKey = 'knife_max_phase';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  final ValueNotifier<int> _maxPhase = ValueNotifier<int>(1);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _maxPhase.value = prefs.getInt(_kMaxPhaseKey) ?? 1;
  }

  void _start(int phase) {
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => GameplayScreen(startPhase: phase),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: const [
                    AdaptiveBackButton(),
                    SizedBox(width: 12),
                    Text(
                      GameStrings.levelSelectTitle,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(
                  GameStrings.levelSelectHint,
                  style: TextStyle(color: AppColors.text, fontSize: 12),
                ),
              ),
              Expanded(
                child: ValueListenableBuilder<int>(
                  valueListenable: _maxPhase,
                  builder: (_, max, __) {
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1,
                      ),
                      itemCount: 32,
                      itemBuilder: (_, i) {
                        final phase = i + 1;
                        final unlocked = phase <= max;
                        return _LevelTile(
                          phase: phase,
                          unlocked: unlocked,
                          onTap: unlocked ? () => _start(phase) : null,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.phase,
    required this.unlocked,
    required this.onTap,
  });

  final int phase;
  final bool unlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: GameCard(
        padding: const EdgeInsets.all(8),
        child: Center(
          child: unlocked
              ? Text(
                  phase.toString(),
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : const Icon(Icons.lock_outline, color: AppColors.outline),
        ),
      ),
    );
  }
}
