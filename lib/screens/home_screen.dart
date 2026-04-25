import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../l10n/game_strings.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import 'gameplay_screen.dart';
import 'legal_screen.dart';
import 'level_select_screen.dart';
import 'remove_ads_screen.dart';
import 'settings_screen.dart';

const String _kBestKey = 'knife_throw_best';

/// Main menu — hero target sprite, big PLAY button, secondary actions.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<int> _best = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    _best.value = prefs.getInt(_kBestKey) ?? 0;
  }

  void _onPlay() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GameplayScreen()),
    ).then((_) => _loadBest());
  }

  void _push(WidgetBuilder builder) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: builder),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const _Title(),
                          const _HeroTarget(),
                          ValueListenableBuilder<int>(
                            valueListenable: _best,
                            builder: (_, v, __) => _BestCard(best: v),
                          ),
                          PrimaryButton(
                            label: GameStrings.btnPlay,
                            icon: Icons.play_arrow_rounded,
                            onPressed: _onPlay,
                          ),
                          _SecondaryRow(
                            onLevels: () => _push(
                              (_) => const LevelSelectScreen(),
                            ),
                            onSettings: () => _push(
                              (_) => const SettingsScreen(),
                            ),
                            onRemoveAds: () => _push(
                              (_) => const RemoveAdsScreen(),
                            ),
                            onLegal: () => _push(
                              (_) => const GameLegalScreen(),
                            ),
                          ),
                          const LocalStorageNotice(compact: true),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Text(
          GameStrings.appTitle,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 38,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            shadows: [
              Shadow(
                color: AppColors.shadow,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
        SizedBox(height: 6),
        Text(
          GameStrings.appTagline,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 13,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

class _HeroTarget extends StatefulWidget {
  const _HeroTarget();

  @override
  State<_HeroTarget> createState() => _HeroTargetState();
}

class _HeroTargetState extends State<_HeroTarget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _spin,
      child: Image.asset(
        'assets/sprites/target.png',
        width: 200,
        height: 200,
      ),
    );
  }
}

class _BestCard extends StatelessWidget {
  const _BestCard({required this.best});

  final int best;

  @override
  Widget build(BuildContext context) {
    return GameCard(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events, color: AppColors.accent, size: 22),
          const SizedBox(width: 10),
          const Text(
            GameStrings.labelBest,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 14,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            best.toString(),
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryRow extends StatelessWidget {
  const _SecondaryRow({
    required this.onLevels,
    required this.onSettings,
    required this.onRemoveAds,
    required this.onLegal,
  });

  final VoidCallback onLevels;
  final VoidCallback onSettings;
  final VoidCallback onRemoveAds;
  final VoidCallback onLegal;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _SmallBtn(
          icon: Icons.list_alt_rounded,
          label: GameStrings.btnLevels,
          onTap: onLevels,
        ),
        _SmallBtn(
          icon: Icons.settings,
          label: GameStrings.btnSettings,
          onTap: onSettings,
        ),
        _SmallBtn(
          icon: Icons.block,
          label: GameStrings.btnRemoveAds,
          onTap: onRemoveAds,
        ),
        _SmallBtn(
          icon: Icons.gavel,
          label: GameStrings.btnLegal,
          onTap: onLegal,
        ),
      ],
    );
  }
}

class _SmallBtn extends StatelessWidget {
  const _SmallBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outline, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.accent, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 10,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
