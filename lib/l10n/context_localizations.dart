import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

extension ContextLocalizations on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String localizedThemePresetName(String id) => switch (id) {
    'midnight' => l10n.themeMidnight,
    'obsidian' => l10n.themeObsidian,
    'forest' => l10n.themeForest,
    'plum' => l10n.themePlum,
    'parchment' => l10n.themeParchment,
    'paper' => l10n.themePaper,
    'custom' => l10n.themeCustom,
    _ => l10n.themeUnknown,
  };
}
