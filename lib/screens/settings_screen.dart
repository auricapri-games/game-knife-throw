import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../l10n/game_strings.dart';
import '../widgets/gradient_background.dart';
import 'legal_screen.dart';

const String _kSoundKey = 'knife_sound_on';
const String _kVibKey = 'knife_vib_on';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ValueNotifier<bool> _sound = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _vib = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _sound.value = prefs.getBool(_kSoundKey) ?? true;
    _vib.value = prefs.getBool(_kVibKey) ?? true;
  }

  Future<void> _setSound(bool v) async {
    _sound.value = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSoundKey, v);
  }

  Future<void> _setVib(bool v) async {
    _vib.value = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kVibKey, v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _Header(),
              const SizedBox(height: 20),
              const _SectionLabel(label: GameStrings.settingsSection),
              ValueListenableBuilder<bool>(
                valueListenable: _sound,
                builder: (_, v, __) => SettingsToggle(
                  label: GameStrings.settingsSound,
                  value: v,
                  onChanged: _setSound,
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: _vib,
                builder: (_, v, __) => SettingsToggle(
                  label: GameStrings.settingsVibration,
                  value: v,
                  onChanged: _setVib,
                ),
              ),
              const SizedBox(height: 24),
              const _SectionLabel(label: GameStrings.settingsLegalSection),
              const LocalStorageNotice(),
              LegalLink(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GameLegalScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AdaptiveBackButton(),
        const SizedBox(width: 12),
        const Text(
          GameStrings.btnSettings,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 0, 8),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 12,
          letterSpacing: 1.6,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
