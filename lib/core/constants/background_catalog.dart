/// Fondos disponibles. Los ids `none`, `dots`, `lines` y `paper` los dibuja
/// `_ReadlogBackgroundPainter`; los `img_<nombre>` son los PNG de
/// `assets/fondos/` y `photo` es «Tu foto» (copia local elegida de la galería).
abstract final class BackgroundCatalog {
  static const String photoId = 'photo';

  static const List<String> painterIds = ['none', 'dots', 'lines', 'paper'];

  /// Nombres de archivo (sin extensión) de `assets/fondos/`.
  static const List<String> imageStems = [
    'arcos',
    'aurora',
    'bauhaus',
    'biblioteca_nogal',
    'bokeh',
    'botanico',
    'confeti',
    'cosmos',
    'cuadricula',
    'curvas_nivel',
    'damero',
    'espectro',
    'espiga',
    'estanteria_roble',
    'flujo',
    'isometrico',
    'marmoleado',
    'papel',
    'pared_ladrillo',
    'pared_yeso',
    'pergamino',
    'puntos',
    'resplandor',
    'semitono',
    'semitono_2',
    'tejido',
    'terrazo',
  ];

  static List<String> get imageIds => [
    for (final stem in imageStems) 'img_$stem',
  ];

  /// Ruta del asset si [id] es un fondo de imagen; `null` en otro caso.
  static String? assetFor(String id) {
    if (!id.startsWith('img_')) return null;
    final stem = id.substring(4);
    return imageStems.contains(stem) ? 'assets/fondos/$stem.png' : null;
  }

  static bool isImage(String id) => assetFor(id) != null;

  /// ¿Se dibuja con la capa de imagen (PNG o foto) en vez del painter?
  static bool usesImageLayer(String id) => isImage(id) || id == photoId;
}
