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
    _ when id.startsWith('custom_') => l10n.customThemeName(
      int.tryParse(id.substring(7)) ?? 1,
    ),
    _ => l10n.themeUnknown,
  };

  String localizedBackgroundName(String id) => switch (id) {
    'none' => l10n.backgroundNone,
    'dots' => l10n.backgroundDots,
    'lines' => l10n.backgroundLines,
    'paper' => l10n.backgroundPaper,
    'photo' => l10n.backgroundYourPhoto,
    'img_arcos' => l10n.backgroundImageArcos,
    'img_aurora' => l10n.backgroundImageAurora,
    'img_bauhaus' => l10n.backgroundImageBauhaus,
    'img_biblioteca_nogal' => l10n.backgroundImageBibliotecaNogal,
    'img_bokeh' => l10n.backgroundImageBokeh,
    'img_botanico' => l10n.backgroundImageBotanico,
    'img_confeti' => l10n.backgroundImageConfeti,
    'img_cosmos' => l10n.backgroundImageCosmos,
    'img_cuadricula' => l10n.backgroundImageCuadricula,
    'img_curvas_nivel' => l10n.backgroundImageCurvasNivel,
    'img_damero' => l10n.backgroundImageDamero,
    'img_espectro' => l10n.backgroundImageEspectro,
    'img_espiga' => l10n.backgroundImageEspiga,
    'img_estanteria_roble' => l10n.backgroundImageEstanteriaRoble,
    'img_flujo' => l10n.backgroundImageFlujo,
    'img_isometrico' => l10n.backgroundImageIsometrico,
    'img_marmoleado' => l10n.backgroundImageMarmoleado,
    'img_papel' => l10n.backgroundImagePapel,
    'img_pared_ladrillo' => l10n.backgroundImageParedLadrillo,
    'img_pared_yeso' => l10n.backgroundImageParedYeso,
    'img_pergamino' => l10n.backgroundImagePergamino,
    'img_puntos' => l10n.backgroundImagePuntos,
    'img_resplandor' => l10n.backgroundImageResplandor,
    'img_semitono' => l10n.backgroundImageSemitono,
    'img_semitono_2' => l10n.backgroundImageSemitono2,
    'img_tejido' => l10n.backgroundImageTejido,
    'img_terrazo' => l10n.backgroundImageTerrazo,
    _ => l10n.backgroundNone,
  };
}
