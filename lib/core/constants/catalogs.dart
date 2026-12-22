import 'package:flutter/material.dart';

/// Catálogos normalizados de Readlog (100% en español, sin duplicados).
class ReadlogCatalogs {
  ReadlogCatalogs._();

  static String defaultGenreId(int index) => 'genre_${index + 1}';

  /// Géneros base normalizados (elimina variantes duplicadas como Clasico/Classics/Fiction).
  static const List<String> defaultGenres = [
    'Ficción',
    'No ficción',
    'Fantasía',
    'Ciencia ficción',
    'Misterio y suspense',
    'Romance',
    'Terror',
    'Novela histórica',
    'Clásicos',
    'Poesía',
    'Ensayo',
    'Biografía y memorias',
    'Historia',
    'Filosofía',
    'Psicología',
    'Ciencia y divulgación',
    'Tecnología',
    'Desarrollo personal',
    'Negocios y economía',
    'Cómic y novela gráfica',
    'Manga',
    'Juvenil (YA)',
    'Infantil',
    'Aventura',
    'Arte y diseño',
    'Viajes',
    'Cocina',
    'Religión y espiritualidad',
    'Teatro',
    'Humor',
  ];

  /// Mapeo para normalizar nombres provenientes de APIs externas (Google Books, Open Library, CSV).
  static String normalizeGenreName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final lower = trimmed.toLowerCase();
    const aliases = <String, String>{
      'fiction': 'Ficción',
      'ficcion': 'Ficción',
      'ficción': 'Ficción',
      'nonfiction': 'No ficción',
      'non-fiction': 'No ficción',
      'no ficcion': 'No ficción',
      'no ficción': 'No ficción',
      'classics': 'Clásicos',
      'classic': 'Clásicos',
      'clasico': 'Clásicos',
      'clásico': 'Clásicos',
      'clasicos': 'Clásicos',
      'clásicos': 'Clásicos',
      'fantasy': 'Fantasía',
      'fantasia': 'Fantasía',
      'science fiction': 'Ciencia ficción',
      'sci-fi': 'Ciencia ficción',
      'mystery': 'Misterio y suspense',
      'thriller': 'Misterio y suspense',
      'suspense': 'Misterio y suspense',
      'horror': 'Terror',
      'historical fiction': 'Novela histórica',
      'history': 'Historia',
      'biography & autobiography': 'Biografía y memorias',
      'biography': 'Biografía y memorias',
      'poetry': 'Poesía',
      'philosophy': 'Filosofía',
      'psychology': 'Psicología',
      'science': 'Ciencia y divulgación',
      'computers': 'Tecnología',
      'technology': 'Tecnología',
      'self-help': 'Desarrollo personal',
      'business & economics': 'Negocios y economía',
      'comics & graphic novels': 'Cómic y novela gráfica',
      'young adult fiction': 'Juvenil (YA)',
      'juvenile fiction': 'Infantil',
      'adventure': 'Aventura',
      'action': 'Aventura',
      'travel': 'Viajes',
      'cooking': 'Cocina',
      'religion': 'Religión y espiritualidad',
      'drama': 'Teatro',
      'humor': 'Humor',
    };
    return aliases[lower] ??
        '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  /// Idiomas soportados con etiqueta legible en español (evita mostrar códigos crudos como "en").
  static const Map<String, String> languages = {
    'es': 'Español',
    'en': 'Inglés',
    'fr': 'Francés',
    'de': 'Alemán',
    'it': 'Italiano',
    'pt': 'Portugués',
    'ca': 'Catalán',
    'gl': 'Gallego',
    'eu': 'Euskera',
    'ja': 'Japonés',
    'ko': 'Coreano',
    'zh': 'Chino',
    'ru': 'Ruso',
    'pl': 'Polaco',
    'nl': 'Neerlandés',
    'lv': 'Letón',
    'la': 'Latín',
    'other': 'Otro',
  };

  static String languageLabel(String? code) {
    if (code == null || code.trim().isEmpty) return 'Sin especificar';
    final normalized = code.trim().toLowerCase();
    final shortCode = normalized.split('-').first.split('_').first;
    return languages[normalized] ?? languages[shortCode] ?? code.toUpperCase();
  }

  /// Iconos disponibles para personalizar estantes (todos desbloqueados).
  static const Map<String, IconData> shelfIcons = {
    'auto_stories': Icons.auto_stories_rounded,
    'bookmark': Icons.bookmark_rounded,
    'favorite': Icons.favorite_rounded,
    'check_circle': Icons.check_circle_rounded,
    'pause_circle': Icons.pause_circle_rounded,
    'star': Icons.star_rounded,
    'menu_book': Icons.menu_book_rounded,
    'local_library': Icons.local_library_rounded,
    'bolt': Icons.bolt_rounded,
    'coffee': Icons.coffee_rounded,
    'nights_stay': Icons.nights_stay_rounded,
    'explore': Icons.explore_rounded,
    'psychology': Icons.psychology_rounded,
    'rocket_launch': Icons.rocket_launch_rounded,
    'palette': Icons.palette_rounded,
    'workspace_premium': Icons.workspace_premium_rounded,
    'collections_bookmark': Icons.collections_bookmark_rounded,
    'history_edu': Icons.history_edu_rounded,
  };

  /// Paleta de colores para estantes, anillos de metas y baldas.
  static const List<int> accentPalette = [
    0xFF6C8EF5, // Azul índigo
    0xFF4ECDC4, // Turquesa
    0xFFFFB703, // Ámbar dorado
    0xFF52B788, // Verde bosque
    0xFFE76F51, // Terracota
    0xFFB388EB, // Lavanda
    0xFFF28482, // Coral
    0xFF4EA8DE, // Azul cielo
    0xFF90BE6D, // Verde salvia
    0xFFF4A261, // Naranja cálido
    0xFFD96B98, // Rosa ciruela
    0xFF8D99AE, // Gris pizarra
  ];

  static const List<int> shelfBoardColors = [
    0xFF3E2C22, // Nogal oscuro
    0xFF5C4033, // Roble cálido
    0xFF2B2D42, // Pizarra oscura
    0xFF1F2421, // Ébano
    0xFF4A3B32, // Cedro
    0xFF344E41, // Verde musgo oscuro
    0xFF3D344C, // Ciruela oscuro
    0xFF6D594A, // Madera clara
  ];

  /// Categorías y objetos para "Rincones de Libro" (Decoraciones en estantes).
  static const Map<String, List<DecorationCatalogItem>> decorationCategories = {
    'Plantas': [
      DecorationCatalogItem(
        'plant_monstera',
        'Monstera',
        Icons.eco_rounded,
        0xFF52B788,
        aspect: 0.881,
      ),
      DecorationCatalogItem(
        'plant_cactus',
        'Cactus',
        Icons.park_rounded,
        0xFF74C69D,
        aspect: 0.629,
      ),
      DecorationCatalogItem(
        'plant_bonsai',
        'Bonsái',
        Icons.nature_rounded,
        0xFF40916C,
        aspect: 0.928,
      ),
      DecorationCatalogItem(
        'plant_succulent',
        'Suculenta',
        Icons.spa_rounded,
        0xFF66BB8A,
        aspect: 0.714,
      ),
    ],
    'Comida': [
      DecorationCatalogItem(
        'food_coffee',
        'Taza de café',
        Icons.coffee_rounded,
        0xFFC68B59,
        aspect: 1.202,
      ),
      DecorationCatalogItem(
        'food_tea',
        'Tetera',
        Icons.emoji_food_beverage_rounded,
        0xFF90BE6D,
        aspect: 1.342,
      ),
      DecorationCatalogItem(
        'food_croissant',
        'Croissant',
        Icons.bakery_dining_rounded,
        0xFFF4A261,
        aspect: 1.508,
      ),
      DecorationCatalogItem(
        'food_cookie',
        'Galletas',
        Icons.cookie_rounded,
        0xFFD49A5A,
        aspect: 1.533,
      ),
    ],
    'Relojes': [
      DecorationCatalogItem(
        'clock_vintage',
        'Reloj vintage',
        Icons.access_time_filled_rounded,
        0xFFFFB703,
        aspect: 0.716,
      ),
      DecorationCatalogItem(
        'clock_hourglass',
        'Reloj de arena',
        Icons.hourglass_bottom_rounded,
        0xFFE9C46A,
        aspect: 0.536,
      ),
      DecorationCatalogItem(
        'clock_hourglass_wood',
        'Reloj de arena de madera',
        Icons.hourglass_bottom_rounded,
        0xFFE9C46A,
        aspect: 0.570,
      ),
      DecorationCatalogItem(
        'clock_pocket',
        'Reloj de bolsillo',
        Icons.schedule_rounded,
        0xFFFFB703,
        aspect: 0.866,
      ),
    ],
    'Velas': [
      DecorationCatalogItem(
        'candle_warm',
        'Vela aromática',
        Icons.local_fire_department_rounded,
        0xFFF4A261,
        aspect: 0.732,
      ),
      DecorationCatalogItem(
        'candle_lamp',
        'Lámpara de mesa',
        Icons.light_rounded,
        0xFFFFD166,
        aspect: 0.696,
      ),
      DecorationCatalogItem(
        'candle_lantern',
        'Farolillo',
        Icons.lightbulb_outline_rounded,
        0xFFFFB703,
        aspect: 0.637,
      ),
    ],
    'Vehículos': [
      DecorationCatalogItem(
        'vehicle_train',
        'Tren miniatura',
        Icons.train_rounded,
        0xFF6C8EF5,
        aspect: 1.188,
      ),
      DecorationCatalogItem(
        'vehicle_rocket',
        'Cohete',
        Icons.rocket_launch_rounded,
        0xFFE76F51,
        aspect: 0.603,
      ),
      DecorationCatalogItem(
        'vehicle_steam_train',
        'Locomotora de vapor',
        Icons.directions_railway_rounded,
        0xFF6C8EF5,
        aspect: 1.215,
      ),
    ],
    'Edificios': [
      DecorationCatalogItem(
        'building_castle',
        'Torre / Castillo',
        Icons.castle_rounded,
        0xFF8D99AE,
        aspect: 0.608,
      ),
      DecorationCatalogItem(
        'building_library',
        'Templo clásico',
        Icons.account_balance_rounded,
        0xFFB0A8B9,
        aspect: 1.101,
      ),
    ],
    'Decoración': [
      DecorationCatalogItem(
        'decor_globe',
        'Globo terráqueo',
        Icons.public_rounded,
        0xFF4EA8DE,
        aspect: 0.732,
      ),
      DecorationCatalogItem(
        'decor_glasses',
        'Gafas de lectura',
        Icons.visibility_rounded,
        0xFFB388EB,
        aspect: 1.941,
      ),
      DecorationCatalogItem(
        'decor_cat',
        'Gato lector',
        Icons.pets_rounded,
        0xFFF28482,
        aspect: 1.371,
      ),
      DecorationCatalogItem(
        'decor_bookends',
        'Sujetalibros',
        Icons.view_week_rounded,
        0xFF6C8EF5,
        aspect: 0.923,
      ),
    ],
    'Marcos': [
      DecorationCatalogItem(
        'frame_photo',
        'Marco clásico',
        Icons.crop_portrait_rounded,
        0xFFD4A373,
        aspect: 0.856,
      ),
      DecorationCatalogItem(
        'frame_art',
        'Cuadro',
        Icons.palette_rounded,
        0xFF9B5DE5,
        aspect: 1.16,
      ),
      DecorationCatalogItem(
        'frame_polaroid',
        'Polaroid',
        Icons.photo_camera_back_rounded,
        0xFF5C98CE,
        aspect: 0.786,
      ),
    ],
    'Deportes': [
      DecorationCatalogItem(
        'sport_chess',
        'Ajedrez / Trofeo',
        Icons.emoji_events_rounded,
        0xFFFFB703,
        aspect: 0.897,
      ),
      DecorationCatalogItem(
        'sport_compass',
        'Brújula',
        Icons.explore_rounded,
        0xFF4ECDC4,
        aspect: 0.856,
      ),
    ],
    'Fiestas': [
      DecorationCatalogItem(
        'party_star',
        'Estrella festiva',
        Icons.auto_awesome_rounded,
        0xFFFFD166,
        aspect: 1.048,
      ),
      DecorationCatalogItem(
        'party_gift',
        'Regalo',
        Icons.card_giftcard_rounded,
        0xFFD96B98,
        aspect: 0.969,
      ),
    ],
    'Otros': [
      DecorationCatalogItem(
        'other_feather',
        'Pluma',
        Icons.edit_rounded,
        0xFFA8DADC,
        aspect: 0.747,
      ),
      DecorationCatalogItem(
        'other_music',
        'Gramófono / Música',
        Icons.music_note_rounded,
        0xFFF28482,
        aspect: 0.701,
      ),
      DecorationCatalogItem(
        'other_vinyl',
        'Disco de vinilo',
        Icons.album_rounded,
        0xFF40629E,
        aspect: 1.353,
      ),
    ],
    'Monumentos': [
      DecorationCatalogItem(
        'landmark_eiffel',
        'Torre Eiffel',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 0.586,
      ),
      DecorationCatalogItem(
        'landmark_pisa',
        'Torre de Pisa',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 0.478,
      ),
      DecorationCatalogItem(
        'landmark_big_ben',
        'Big Ben',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 0.327,
      ),
      DecorationCatalogItem(
        'landmark_colosseum',
        'Coliseo',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 1.283,
      ),
      DecorationCatalogItem(
        'landmark_pagoda',
        'Pagoda',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 0.690,
      ),
      DecorationCatalogItem(
        'landmark_liberty',
        'Estatua de la Libertad',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 0.407,
      ),
      DecorationCatalogItem(
        'landmark_pyramid',
        'Pirámide',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 1.417,
      ),
      DecorationCatalogItem(
        'landmark_moai',
        'Moái',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 0.562,
      ),
      DecorationCatalogItem(
        'landmark_arc',
        'Arco del Triunfo',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 1.036,
      ),
      DecorationCatalogItem(
        'landmark_taj_mahal',
        'Taj Mahal',
        Icons.place_rounded,
        0xFFB08968,
        aspect: 1.164,
      ),
    ],
    'Ciencia y exploración': [
      DecorationCatalogItem(
        'science_globe',
        'Globo antiguo',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 0.736,
      ),
      DecorationCatalogItem(
        'science_armillary',
        'Esfera armilar',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 0.838,
      ),
      DecorationCatalogItem(
        'science_telescope',
        'Telescopio',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 0.810,
      ),
      DecorationCatalogItem(
        'science_microscope',
        'Microscopio',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 0.565,
      ),
      DecorationCatalogItem(
        'science_compass',
        'Brújula de bolsillo',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 0.757,
      ),
      DecorationCatalogItem(
        'science_barometer',
        'Barómetro',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 0.761,
      ),
      DecorationCatalogItem(
        'science_orrery',
        'Sistema solar',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 1.220,
      ),
      DecorationCatalogItem(
        'nav_compass_rose',
        'Rosa de los vientos',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 0.989,
      ),
      DecorationCatalogItem(
        'space_astronaut',
        'Astronauta',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 0.762,
      ),
      DecorationCatalogItem(
        'space_saturn',
        'Saturno',
        Icons.science_rounded,
        0xFF2A9D8F,
        aspect: 1.139,
      ),
    ],
    'Arte y cultura': [
      DecorationCatalogItem(
        'culture_typewriter',
        'Máquina de escribir',
        Icons.brush_rounded,
        0xFF9D4EDD,
        aspect: 1.066,
      ),
      DecorationCatalogItem(
        'culture_mask',
        'Máscara veneciana',
        Icons.brush_rounded,
        0xFF9D4EDD,
        aspect: 1.139,
      ),
      DecorationCatalogItem(
        'culture_clapperboard',
        'Claqueta',
        Icons.brush_rounded,
        0xFF9D4EDD,
        aspect: 0.925,
      ),
      DecorationCatalogItem(
        'culture_camera',
        'Cámara antigua',
        Icons.brush_rounded,
        0xFF9D4EDD,
        aspect: 0.936,
      ),
      DecorationCatalogItem(
        'culture_guitar',
        'Guitarra',
        Icons.brush_rounded,
        0xFF9D4EDD,
        aspect: 0.898,
      ),
      DecorationCatalogItem(
        'culture_fountain_pen',
        'Pluma y tintero',
        Icons.brush_rounded,
        0xFF9D4EDD,
        aspect: 0.880,
      ),
      DecorationCatalogItem(
        'culture_music_box',
        'Caja de música',
        Icons.brush_rounded,
        0xFF9D4EDD,
        aspect: 0.869,
      ),
    ],
    'Curiosidades': [
      DecorationCatalogItem(
        'curio_skull',
        'Calavera',
        Icons.auto_awesome_rounded,
        0xFFD4A373,
        aspect: 0.821,
      ),
      DecorationCatalogItem(
        'curio_ship_bottle',
        'Barco en botella',
        Icons.auto_awesome_rounded,
        0xFFD4A373,
        aspect: 1.439,
      ),
      DecorationCatalogItem(
        'curio_sand_bottle',
        'Botella de arena',
        Icons.auto_awesome_rounded,
        0xFFD4A373,
        aspect: 0.502,
      ),
      DecorationCatalogItem(
        'curio_icosahedron',
        'Icosaedro',
        Icons.auto_awesome_rounded,
        0xFFD4A373,
        aspect: 0.630,
      ),
      DecorationCatalogItem(
        'curio_chest',
        'Cofre del tesoro',
        Icons.auto_awesome_rounded,
        0xFFD4A373,
        aspect: 1.051,
      ),
      DecorationCatalogItem(
        'curio_bell',
        'Campana de latón',
        Icons.auto_awesome_rounded,
        0xFFD4A373,
        aspect: 0.560,
      ),
      DecorationCatalogItem(
        'curio_fossil',
        'Fósil de ammonites',
        Icons.auto_awesome_rounded,
        0xFFD4A373,
        aspect: 0.922,
      ),
      DecorationCatalogItem(
        'curio_layered_jar',
        'Frasco de capas',
        Icons.auto_awesome_rounded,
        0xFFD4A373,
        aspect: 0.573,
      ),
    ],
    'Hogar y naturaleza': [
      DecorationCatalogItem(
        'nature_bonsai',
        'Bonsái',
        Icons.local_florist_rounded,
        0xFF52B788,
        aspect: 0.929,
      ),
      DecorationCatalogItem(
        'decor_vase',
        'Jarrón',
        Icons.local_florist_rounded,
        0xFF52B788,
        aspect: 0.683,
      ),
      DecorationCatalogItem(
        'decor_origami_crane',
        'Grulla de papel',
        Icons.local_florist_rounded,
        0xFF52B788,
        aspect: 1.233,
      ),
      DecorationCatalogItem(
        'decor_lantern',
        'Farol de campo',
        Icons.local_florist_rounded,
        0xFF52B788,
        aspect: 0.506,
      ),
      DecorationCatalogItem(
        'decor_rose_dome',
        'Rosa bajo campana',
        Icons.local_florist_rounded,
        0xFF52B788,
        aspect: 0.662,
      ),
      DecorationCatalogItem(
        'decor_lighthouse',
        'Faro',
        Icons.local_florist_rounded,
        0xFF52B788,
        aspect: 0.449,
      ),
    ],
    'Juegos y juguetes': [
      DecorationCatalogItem(
        'toy_figure',
        'Figura coleccionable',
        Icons.sports_esports_rounded,
        0xFFF28482,
        aspect: 0.596,
      ),
      DecorationCatalogItem(
        'game_block',
        'Bloque de césped',
        Icons.sports_esports_rounded,
        0xFFF28482,
        aspect: 0.978,
      ),
      DecorationCatalogItem(
        'game_handheld',
        'Consola portátil',
        Icons.sports_esports_rounded,
        0xFFF28482,
        aspect: 0.798,
      ),
      DecorationCatalogItem(
        'game_cube',
        'Cubo de colores',
        Icons.sports_esports_rounded,
        0xFFF28482,
        aspect: 0.939,
      ),
      DecorationCatalogItem(
        'game_chess_knight',
        'Caballo de ajedrez',
        Icons.sports_esports_rounded,
        0xFFF28482,
        aspect: 0.552,
      ),
      DecorationCatalogItem(
        'toy_dinosaur',
        'Dinosaurio',
        Icons.sports_esports_rounded,
        0xFFF28482,
        aspect: 1.051,
      ),
    ],
  };

  static final Map<String, DecorationCatalogItem> _decorationsByKey = {
    for (final list in decorationCategories.values)
      for (final item in list) item.key: item,
  };

  /// Busca una decoración del catálogo por su clave.
  static DecorationCatalogItem? decorationByKey(String key) =>
      _decorationsByKey[key];

  /// Velocidades predefinidas de lectura (páginas por hora).
  static const List<ReadingSpeedPreset> readingSpeedPresets = [
    ReadingSpeedPreset('Tranquilo', 20),
    ReadingSpeedPreset('Relajado', 30),
    ReadingSpeedPreset('Constante', 40),
    ReadingSpeedPreset('Ágil', 50),
    ReadingSpeedPreset('Veloz', 65),
  ];

  /// Estilos globales de madera para las tablas de estantería.
  static const List<ShelfWoodPreset> shelfWoodPresets = [
    ShelfWoodPreset('per_shelf', 'Por estante', 0xFF3E2C22),
    ShelfWoodPreset('walnut', 'Nogal oscuro', 0xFF3E2C22),
    ShelfWoodPreset('oak', 'Roble cálido', 0xFF6D4C3D),
    ShelfWoodPreset('pine', 'Pino natural', 0xFFA97C50),
    ShelfWoodPreset('cedar', 'Cedro', 0xFF5C3A2E),
    ShelfWoodPreset('ebony', 'Ébano', 0xFF1F2421),
    ShelfWoodPreset('birch', 'Abedul claro', 0xFFB89A78),
  ];

  static int resolveBoardColorHex(String woodStyle, int perShelfColorHex) {
    if (woodStyle == 'per_shelf') return perShelfColorHex;
    for (final preset in shelfWoodPresets) {
      if (preset.id == woodStyle) return preset.colorHex;
    }
    return perShelfColorHex;
  }
}

class ShelfWoodPreset {
  const ShelfWoodPreset(this.id, this.label, this.colorHex);
  final String id;
  final String label;
  final int colorHex;
}

class DecorationCatalogItem {
  const DecorationCatalogItem(
    this.key,
    this.label,
    this.icon,
    this.colorHex, {
    this.aspect = 1.0,
  });
  final String key;
  final String label;
  final IconData icon;
  final int colorHex;

  /// Proporción ancho/alto del PNG recortado al dibujo visible.
  final double aspect;

  /// Ilustración de la decoración (si falta, se usa el icono).
  String get assetPath => 'assets/decorations/$key.png';
}

class ReadingSpeedPreset {
  const ReadingSpeedPreset(this.label, this.pagesPerHour);
  final String label;
  final int pagesPerHour;
}
