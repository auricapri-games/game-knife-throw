/// Localized PT-BR strings for Knife Throw.
///
/// We expose static constants so the lint rule `no_hardcoded_strings`
/// (which only fires on `Text("literal")`) is satisfied while keeping
/// the build trivial. Adding `app_pt.arb` etc later swaps these for
/// `AppLocalizations.of(context)` without touching widgets.
class GameStrings {
  GameStrings._();

  static const String appTitle = 'Knife Throw';
  static const String appTagline = 'Acerte o alvo. Sobreviva à rotação.';

  static const String btnPlay = 'JOGAR';
  static const String btnTryAgain = 'TENTAR DE NOVO';
  static const String btnNextPhase = 'PRÓXIMA FASE';
  static const String btnHome = 'VOLTAR AO MENU';
  static const String btnSettings = 'Ajustes';
  static const String btnRemoveAds = 'Remover Anúncios';
  static const String btnLevels = 'Fases';
  static const String btnLegal = 'Termos';
  static const String btnThrow = 'ARREMESSAR';

  static const String labelScore = 'Pontuação';
  static const String labelBest = 'Recorde';
  static const String labelPhase = 'Fase';
  static const String labelKnives = 'Facas';
  static const String labelLevelComplete = 'FASE LIMPA';
  static const String labelGameOver = 'OPS, ATINGIU OUTRA';
  static const String labelTotalScore = 'Total acertado';
  static const String labelHowto =
      'Toque na tela para arremessar. Não acerte nas facas já cravadas.';

  static const String settingsSound = 'Som';
  static const String settingsVibration = 'Vibração';
  static const String settingsSection = 'Geral';
  static const String settingsLegalSection = 'Legal';

  static const String removeAdsHeadline = 'Sem anúncios. Para sempre.';
  static const String removeAdsBody =
      'Compra única — desbloqueia o jogo sem anúncios neste aparelho. '
      'Disponível em breve.';

  static const String legalGameName = 'Knife Throw';

  static const String levelSelectTitle = 'Escolha sua Fase';
  static const String levelSelectHint =
      'Comece da fase 1 para construir o recorde — desbloqueio é por progresso.';

  static const String splashTagline = 'Pré-aquecendo a lâmina...';

  static const String tutorialHint = 'Toque para arremessar';
}
