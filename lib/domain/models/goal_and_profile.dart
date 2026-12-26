import 'book_source.dart';

enum GoalMetric {
  books('books', 'Libros'),
  pages('pages', 'Páginas'),
  minutes('minutes', 'Tiempo (minutos)');

  const GoalMetric(this.code, this.label);
  final String code;
  final String label;

  static GoalMetric fromCode(String? code) => GoalMetric.values.firstWhere(
    (m) => m.code == code,
    orElse: () => GoalMetric.books,
  );
}

enum GoalActivityFilter {
  both('both', 'Lectura y escucha'),
  readingOnly('readingOnly', 'Solo lectura'),
  listeningOnly('listeningOnly', 'Solo escucha');

  const GoalActivityFilter(this.code, this.label);
  final String code;
  final String label;

  static GoalActivityFilter fromCode(String? code) => GoalActivityFilter.values
      .firstWhere((f) => f.code == code, orElse: () => GoalActivityFilter.both);
}

enum GoalPeriodType {
  daily('daily', 'Cada día'),
  weekly('weekly', 'Cada semana'),
  monthly('monthly', 'Cada mes'),
  yearly('yearly', 'Este año'),
  custom('custom', 'Personalizado');

  const GoalPeriodType(this.code, this.label);
  final String code;
  final String label;

  static GoalPeriodType fromCode(String? code) => GoalPeriodType.values
      .firstWhere((p) => p.code == code, orElse: () => GoalPeriodType.yearly);
}

class ReadingGoal {
  const ReadingGoal({
    required this.id,
    this.title,
    this.metric = GoalMetric.books,
    this.activityFilter = GoalActivityFilter.both,
    this.periodType = GoalPeriodType.yearly,
    required this.startDate,
    required this.endDate,
    required this.targetAmount,
    this.ringColorHex = 0xFF6C8EF5,
    this.isPinnedToProfile = true,
    this.selectedBookIds = const [],
    this.personalNote,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String? title;
  final GoalMetric metric;
  final GoalActivityFilter activityFilter;
  final GoalPeriodType periodType;
  final DateTime startDate;
  final DateTime endDate;
  final int targetAmount;
  final int ringColorHex;
  final bool isPinnedToProfile;
  final List<String> selectedBookIds;
  final String? personalNote;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  ReadingGoal copyWith({
    String? id,
    String? title,
    GoalMetric? metric,
    GoalActivityFilter? activityFilter,
    GoalPeriodType? periodType,
    DateTime? startDate,
    DateTime? endDate,
    int? targetAmount,
    int? ringColorHex,
    bool? isPinnedToProfile,
    List<String>? selectedBookIds,
    String? personalNote,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return ReadingGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      metric: metric ?? this.metric,
      activityFilter: activityFilter ?? this.activityFilter,
      periodType: periodType ?? this.periodType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      targetAmount: targetAmount ?? this.targetAmount,
      ringColorHex: ringColorHex ?? this.ringColorHex,
      isPinnedToProfile: isPinnedToProfile ?? this.isPinnedToProfile,
      selectedBookIds: selectedBookIds ?? this.selectedBookIds,
      personalNote: personalNote ?? this.personalNote,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'metric': metric.code,
    'activityFilter': activityFilter.code,
    'periodType': periodType.code,
    'startDate': startDate.toUtc().toIso8601String(),
    'endDate': endDate.toUtc().toIso8601String(),
    'targetAmount': targetAmount,
    'ringColorHex': ringColorHex,
    'isPinnedToProfile': isPinnedToProfile,
    'selectedBookIds': selectedBookIds,
    'personalNote': personalNote,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  factory ReadingGoal.fromJson(Map<String, dynamic> json) => ReadingGoal(
    id: json['id'] as String,
    title: json['title'] as String?,
    metric: GoalMetric.fromCode(json['metric'] as String?),
    activityFilter: GoalActivityFilter.fromCode(
      json['activityFilter'] as String?,
    ),
    periodType: GoalPeriodType.fromCode(json['periodType'] as String?),
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    targetAmount: (json['targetAmount'] as num).toInt(),
    ringColorHex: (json['ringColorHex'] as num?)?.toInt() ?? 0xFF6C8EF5,
    isPinnedToProfile: json['isPinnedToProfile'] as bool? ?? true,
    selectedBookIds: (json['selectedBookIds'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
    personalNote: json['personalNote'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] != null
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
  );
}

/// Cómo se pintan los estantes en la tarjeta Estantes del Perfil.
enum ProfileShelfStyle {
  /// Lista de estantes con icono, nombre y número de libros.
  standard('standard'),

  /// Miniestantería: portadas pequeñas apoyadas sobre una tabla.
  mini('mini'),

  /// Lomos de los libros apoyados sobre una tabla.
  spine('spine');

  const ProfileShelfStyle(this.code);
  final String code;

  static ProfileShelfStyle fromCode(String? code) => ProfileShelfStyle.values
      .firstWhere(
        (style) => style.code == code,
        orElse: () => ProfileShelfStyle.standard,
      );
}

class UserProfile {
  const UserProfile({
    this.displayName = 'Lector de Readlog',
    this.username = '@lector',
    this.bio = 'Organizando mi biblioteca personal y metas de lectura.',
    this.avatarPath,
    this.quoteOfTheDay,
    this.customShelfBookIds = const [],
    this.profileCardsOrder = const [
      'quick_stats',
      'goal',
      'calendar',
      'shelves',
      'reading_now',
      'library_summary',
      'reading_identity',
      'custom_shelf',
      'quote_of_day',
      'favorite_books',
    ],
    this.hiddenProfileCards = const [],
    this.profileShelfStyle = ProfileShelfStyle.standard,
  });

  final String displayName;
  final String username;
  final String bio;
  final String? avatarPath;
  final String? quoteOfTheDay;
  final List<String> customShelfBookIds;
  final List<String> profileCardsOrder;
  final List<String> hiddenProfileCards;
  final ProfileShelfStyle profileShelfStyle;

  UserProfile copyWith({
    String? displayName,
    String? username,
    String? bio,
    String? avatarPath,
    String? quoteOfTheDay,
    List<String>? customShelfBookIds,
    List<String>? profileCardsOrder,
    List<String>? hiddenProfileCards,
    ProfileShelfStyle? profileShelfStyle,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      avatarPath: avatarPath ?? this.avatarPath,
      quoteOfTheDay: quoteOfTheDay ?? this.quoteOfTheDay,
      customShelfBookIds: customShelfBookIds ?? this.customShelfBookIds,
      profileCardsOrder: profileCardsOrder ?? this.profileCardsOrder,
      hiddenProfileCards: hiddenProfileCards ?? this.hiddenProfileCards,
      profileShelfStyle: profileShelfStyle ?? this.profileShelfStyle,
    );
  }

  Map<String, dynamic> toJson() => {
    'displayName': displayName,
    'username': username,
    'bio': bio,
    'avatarPath': avatarPath,
    'quoteOfTheDay': quoteOfTheDay,
    'customShelfBookIds': customShelfBookIds,
    'profileCardsOrder': profileCardsOrder,
    'hiddenProfileCards': hiddenProfileCards,
    'profileShelfStyle': profileShelfStyle.code,
  };

  /// Todas las tarjetas conocidas, en el orden por defecto.
  static const _allCardIds = [
    'quick_stats',
    'goal',
    'calendar',
    'shelves',
    'reading_now',
    'library_summary',
    'reading_identity',
    'custom_shelf',
    'quote_of_day',
    'favorite_books',
  ];

  /// Añade al final las tarjetas nuevas que un orden guardado no conoce,
  /// para que los usuarios existentes también las vean.
  static List<String> _withNewCards(List<String> saved) => [
    ...saved,
    for (final id in _allCardIds)
      if (!saved.contains(id)) id,
  ];

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    displayName: json['displayName'] as String? ?? 'Lector de Readlog',
    username: json['username'] as String? ?? '@lector',
    bio: json['bio'] as String? ?? '',
    avatarPath: json['avatarPath'] as String?,
    quoteOfTheDay: json['quoteOfTheDay'] as String?,
    customShelfBookIds:
        (json['customShelfBookIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
    profileCardsOrder: _withNewCards(
        (json['profileCardsOrder'] as List<dynamic>? ??
                const [
                  'quick_stats',
                  'goal',
                  'calendar',
                  'shelves',
                  'reading_now',
                  'library_summary',
                  'reading_identity',
                  'custom_shelf',
                  'quote_of_day',
                  'favorite_books',
                ])
            .map((e) => e.toString())
            .toList()),
    hiddenProfileCards:
        (json['hiddenProfileCards'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
    profileShelfStyle: ProfileShelfStyle.fromCode(
      json['profileShelfStyle'] as String?,
    ),
  );
}

enum ShelfViewMode {
  cover('cover', 'Portada'),
  spine3d('spine3d', 'Lomo 3D'),
  spineFlat('spineFlat', 'Lomo plano'),
  mixed('mixed', 'Mezclar portadas y lomos');

  const ShelfViewMode(this.code, this.label);
  final String code;
  final String label;

  static ShelfViewMode fromCode(String? code) => ShelfViewMode.values
      .firstWhere((v) => v.code == code, orElse: () => ShelfViewMode.cover);
}

enum ShelfLayoutMode {
  shelf('shelf', 'Estante'),
  list('list', 'Lista');

  const ShelfLayoutMode(this.code, this.label);
  final String code;
  final String label;

  static ShelfLayoutMode fromCode(String? code) => ShelfLayoutMode.values
      .firstWhere((l) => l.code == code, orElse: () => ShelfLayoutMode.shelf);
}

enum BookHeightSize {
  small('small', 'S', 132.0),
  medium('medium', 'M', 158.0),
  large('large', 'L', 186.0);

  const BookHeightSize(this.code, this.label, this.height);
  final String code;
  final String label;
  final double height;

  static BookHeightSize fromCode(String? code) => BookHeightSize.values
      .firstWhere((s) => s.code == code, orElse: () => BookHeightSize.medium);
}

enum ShelfSpacing {
  tight('tight', 'Ajustado', 6.0),
  small('small', 'Pequeño', 10.0),
  medium('medium', 'Mediano', 14.0),
  large('large', 'Grande', 20.0);

  const ShelfSpacing(this.code, this.label, this.gap);
  final String code;
  final String label;
  final double gap;

  static ShelfSpacing fromCode(String? code) => ShelfSpacing.values.firstWhere(
    (s) => s.code == code,
    orElse: () => ShelfSpacing.small,
  );
}

/// Tema propio del usuario: cuatro colores (fondo, superficie, acento y texto).
class CustomTheme {
  const CustomTheme({
    required this.id,
    required this.colors,
    required this.isDark,
  });

  /// `custom_1`, `custom_2` o `custom_3`.
  final String id;
  final List<int> colors;
  final bool isDark;

  int get number => int.tryParse(id.replaceFirst('custom_', '')) ?? 1;

  CustomTheme copyWith({List<int>? colors, bool? isDark}) => CustomTheme(
    id: id,
    colors: colors ?? this.colors,
    isDark: isDark ?? this.isDark,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'colors': colors,
    'isDark': isDark,
  };

  factory CustomTheme.fromJson(Map<String, dynamic> json) {
    final colors = (json['colors'] as List<dynamic>? ?? const [])
        .map((e) => (e as num).toInt())
        .toList();
    return CustomTheme(
      id: json['id'] as String? ?? 'custom_1',
      colors: colors.length >= 4 ? colors : List.of(AppSettings.defaultCustomColors),
      isDark: json['isDark'] as bool? ?? true,
    );
  }
}

/// Cuándo dibujar la línea de cronología en cada día del calendario.
enum CalendarTimelineLines { always, emptyBooksOnly, never }

class AppSettings {
  /// Máximo de temas propios que se pueden guardar.
  static const int maxCustomThemes = 3;

  static const List<int> defaultCustomColors = [
    0xFF0E1117,
    0xFF171C26,
    0xFF6C8EF5,
    0xFFE6EAF2,
  ];

  const AppSettings({
    this.themePreset = 'midnight',
    this.isDarkMode = true,
    this.customColors = const [0xFF0E1117, 0xFF171C26, 0xFF6C8EF5, 0xFFE6EAF2],
    this.backgroundPattern = 'none',
    this.localeCode = 'es',
    this.viewMode = ShelfViewMode.cover,
    this.layoutMode = ShelfLayoutMode.shelf,
    this.bookHeight = BookHeightSize.medium,
    this.shelfSpacing = ShelfSpacing.small,
    this.showProgressReading = true,
    this.showProgressToRead = false,
    this.showRatingFinished = true,
    this.showProgressAbandoned = true,
    this.showShelfBookCount = true,
    this.showGoalBadges = true,
    this.showFavoriteBadges = true,
    this.showShelfColors = true,
    this.shelfWoodStyle = 'per_shelf',
    this.shelfLighting = 'none',
    this.shelfWallStyle = 'none',
    this.extractCoverColors = true,
    this.calendarTimelineLines = CalendarTimelineLines.always,
    this.calendarShowAdjacentDays = false,
    this.calendarFirstDayOfWeek = DateTime.monday,
    this.readingSpeedPagesPerHour = 35,
    this.googleBooksApiKey = '',
    this.remindersEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 30,
    this.reminderDays = const [1, 2, 3, 4, 5, 6, 7],
    this.monthlySummaryNotification = true,
    this.ebookFontScale = 1.0,
    this.ebookLineHeight = 1.5,
    this.ebookTheme = 'sepia',
    this.customThemes = const [],
    this.backgroundPhotoPath = '',
    this.bookSources = BookSource.defaultList,
    this.googleCseApiKey = '',
    this.googleCseCx = '',
  });

  final String themePreset;
  final bool isDarkMode;
  final List<int> customColors;
  final String backgroundPattern;
  final String localeCode;
  final ShelfViewMode viewMode;
  final ShelfLayoutMode layoutMode;
  final BookHeightSize bookHeight;
  final ShelfSpacing shelfSpacing;
  final bool showProgressReading;
  final bool showProgressToRead;
  final bool showRatingFinished;
  final bool showProgressAbandoned;
  final bool showShelfBookCount;
  final bool showGoalBadges;
  final bool showFavoriteBadges;
  final bool showShelfColors;
  final String shelfWoodStyle;
  final String shelfLighting;
  final String shelfWallStyle;
  final bool extractCoverColors;
  final CalendarTimelineLines calendarTimelineLines;
  final bool calendarShowAdjacentDays;
  final int calendarFirstDayOfWeek;
  final int readingSpeedPagesPerHour;
  final String googleBooksApiKey;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final List<int> reminderDays;
  final bool monthlySummaryNotification;

  /// Ajustes globales del lector de ebooks; cada libro puede sobreescribirlos
  /// en `ebookReaderPrefsJson`.
  final double ebookFontScale;
  final double ebookLineHeight;

  /// `light`, `sepia` u `dark`.
  final String ebookTheme;

  /// Hasta [maxCustomThemes] temas propios. `themePreset` los referencia por id.
  final List<CustomTheme> customThemes;

  /// Ruta local de «Tu foto» (fondo `photo`); vacía si no hay foto.
  final String backgroundPhotoPath;

  /// Fuentes del buscador de libros gratuitos (predefinidas + personalizadas).
  final List<BookSource> bookSources;

  /// Credenciales de Google Custom Search para las fuentes tipo `site:`.
  /// Vacías = la búsqueda web se abre en el navegador.
  final String googleCseApiKey;
  final String googleCseCx;

  /// Primer id libre entre `custom_1` y `custom_3`, o vacío si ya hay tres.
  String nextCustomThemeId() {
    for (var n = 1; n <= maxCustomThemes; n++) {
      if (!customThemes.any((theme) => theme.id == 'custom_$n')) {
        return 'custom_$n';
      }
    }
    return '';
  }

  AppSettings copyWith({
    String? themePreset,
    bool? isDarkMode,
    List<int>? customColors,
    String? backgroundPattern,
    String? localeCode,
    ShelfViewMode? viewMode,
    ShelfLayoutMode? layoutMode,
    BookHeightSize? bookHeight,
    ShelfSpacing? shelfSpacing,
    bool? showProgressReading,
    bool? showProgressToRead,
    bool? showRatingFinished,
    bool? showProgressAbandoned,
    bool? showShelfBookCount,
    bool? showGoalBadges,
    bool? showFavoriteBadges,
    bool? showShelfColors,
    String? shelfWoodStyle,
    String? shelfLighting,
    String? shelfWallStyle,
    bool? extractCoverColors,
    CalendarTimelineLines? calendarTimelineLines,
    bool? calendarShowAdjacentDays,
    int? calendarFirstDayOfWeek,
    int? readingSpeedPagesPerHour,
    String? googleBooksApiKey,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    List<int>? reminderDays,
    bool? monthlySummaryNotification,
    double? ebookFontScale,
    double? ebookLineHeight,
    String? ebookTheme,
    List<CustomTheme>? customThemes,
    String? backgroundPhotoPath,
    List<BookSource>? bookSources,
    String? googleCseApiKey,
    String? googleCseCx,
  }) {
    return AppSettings(
      themePreset: themePreset ?? this.themePreset,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      customColors: customColors ?? this.customColors,
      backgroundPattern: backgroundPattern ?? this.backgroundPattern,
      localeCode: localeCode ?? this.localeCode,
      viewMode: viewMode ?? this.viewMode,
      layoutMode: layoutMode ?? this.layoutMode,
      bookHeight: bookHeight ?? this.bookHeight,
      shelfSpacing: shelfSpacing ?? this.shelfSpacing,
      showProgressReading: showProgressReading ?? this.showProgressReading,
      showProgressToRead: showProgressToRead ?? this.showProgressToRead,
      showRatingFinished: showRatingFinished ?? this.showRatingFinished,
      showProgressAbandoned:
          showProgressAbandoned ?? this.showProgressAbandoned,
      showShelfBookCount: showShelfBookCount ?? this.showShelfBookCount,
      showGoalBadges: showGoalBadges ?? this.showGoalBadges,
      showFavoriteBadges: showFavoriteBadges ?? this.showFavoriteBadges,
      showShelfColors: showShelfColors ?? this.showShelfColors,
      shelfWoodStyle: shelfWoodStyle ?? this.shelfWoodStyle,
      shelfLighting: shelfLighting ?? this.shelfLighting,
      shelfWallStyle: shelfWallStyle ?? this.shelfWallStyle,
      extractCoverColors: extractCoverColors ?? this.extractCoverColors,
      calendarTimelineLines:
          calendarTimelineLines ?? this.calendarTimelineLines,
      calendarShowAdjacentDays:
          calendarShowAdjacentDays ?? this.calendarShowAdjacentDays,
      calendarFirstDayOfWeek:
          calendarFirstDayOfWeek ?? this.calendarFirstDayOfWeek,
      readingSpeedPagesPerHour:
          readingSpeedPagesPerHour ?? this.readingSpeedPagesPerHour,
      googleBooksApiKey: googleBooksApiKey ?? this.googleBooksApiKey,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderDays: reminderDays ?? this.reminderDays,
      monthlySummaryNotification:
          monthlySummaryNotification ?? this.monthlySummaryNotification,
      ebookFontScale: ebookFontScale ?? this.ebookFontScale,
      ebookLineHeight: ebookLineHeight ?? this.ebookLineHeight,
      ebookTheme: ebookTheme ?? this.ebookTheme,
      customThemes: customThemes ?? this.customThemes,
      backgroundPhotoPath: backgroundPhotoPath ?? this.backgroundPhotoPath,
      bookSources: bookSources ?? this.bookSources,
      googleCseApiKey: googleCseApiKey ?? this.googleCseApiKey,
      googleCseCx: googleCseCx ?? this.googleCseCx,
    );
  }

  Map<String, dynamic> toJson() => {
    'themePreset': themePreset,
    'isDarkMode': isDarkMode,
    'customColors': customColors,
    'backgroundPattern': backgroundPattern,
    'localeCode': localeCode,
    'viewMode': viewMode.code,
    'layoutMode': layoutMode.code,
    'bookHeight': bookHeight.code,
    'shelfSpacing': shelfSpacing.code,
    'showProgressReading': showProgressReading,
    'showProgressToRead': showProgressToRead,
    'showRatingFinished': showRatingFinished,
    'showProgressAbandoned': showProgressAbandoned,
    'showShelfBookCount': showShelfBookCount,
    'showGoalBadges': showGoalBadges,
    'showFavoriteBadges': showFavoriteBadges,
    'showShelfColors': showShelfColors,
    'shelfWoodStyle': shelfWoodStyle,
    'shelfLighting': shelfLighting,
    'shelfWallStyle': shelfWallStyle,
    'extractCoverColors': extractCoverColors,
    'calendarTimelineLines': calendarTimelineLines.name,
    'calendarShowAdjacentDays': calendarShowAdjacentDays,
    'calendarFirstDayOfWeek': calendarFirstDayOfWeek,
    'readingSpeedPagesPerHour': readingSpeedPagesPerHour,
    'googleBooksApiKey': googleBooksApiKey,
    'remindersEnabled': remindersEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'reminderDays': reminderDays,
    'monthlySummaryNotification': monthlySummaryNotification,
    'ebookFontScale': ebookFontScale,
    'ebookLineHeight': ebookLineHeight,
    'ebookTheme': ebookTheme,
    'customThemes': [for (final theme in customThemes) theme.toJson()],
    'backgroundPhotoPath': backgroundPhotoPath,
    'bookSources': [for (final source in bookSources) source.toJson()],
    'googleCseApiKey': googleCseApiKey,
    'googleCseCx': googleCseCx,
  };

  /// Lee los ajustes. Si el JSON es anterior a los temas propios (no tiene
  /// `customThemes`), el tema `custom` de entonces pasa a ser `custom_1`.
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final raw = AppSettings._fromJsonRaw(json);
    final themesJson = json['customThemes'];
    if (themesJson is List) {
      return raw.copyWith(
        customThemes: [
          for (final item in themesJson)
            CustomTheme.fromJson(item as Map<String, dynamic>),
        ].take(maxCustomThemes).toList(),
      );
    }
    final edited = !_sameColors(raw.customColors, defaultCustomColors);
    if (raw.themePreset != 'custom' && !edited) return raw;
    final colors = raw.customColors.length >= 4
        ? raw.customColors
        : List.of(defaultCustomColors);
    return raw.copyWith(
      themePreset: raw.themePreset == 'custom' ? 'custom_1' : raw.themePreset,
      customThemes: [
        CustomTheme(id: 'custom_1', colors: colors, isDark: raw.isDarkMode),
      ],
    );
  }

  static bool _sameColors(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Lee el modo nuevo; si falta, migra el booleano antiguo
  /// `calendarShowTimelineLines` (true → siempre, false → nunca).
  static CalendarTimelineLines _timelineLinesFromJson(
    Map<String, dynamic> json,
  ) {
    final name = json['calendarTimelineLines'] as String?;
    if (name != null) {
      return CalendarTimelineLines.values.firstWhere(
        (value) => value.name == name,
        orElse: () => CalendarTimelineLines.always,
      );
    }
    final legacy = json['calendarShowTimelineLines'] as bool?;
    if (legacy == null) return CalendarTimelineLines.always;
    return legacy ? CalendarTimelineLines.always : CalendarTimelineLines.never;
  }

  factory AppSettings._fromJsonRaw(Map<String, dynamic> json) => AppSettings(
    themePreset: json['themePreset'] as String? ?? 'midnight',
    isDarkMode: json['isDarkMode'] as bool? ?? true,
    customColors:
        (json['customColors'] as List<dynamic>? ??
                const [0xFF0E1117, 0xFF171C26, 0xFF6C8EF5, 0xFFE6EAF2])
            .map((e) => (e as num).toInt())
            .toList(),
    backgroundPattern: json['backgroundPattern'] as String? ?? 'none',
    localeCode: json['localeCode'] as String? ?? 'es',
    viewMode: ShelfViewMode.fromCode(json['viewMode'] as String?),
    layoutMode: ShelfLayoutMode.fromCode(json['layoutMode'] as String?),
    bookHeight: BookHeightSize.fromCode(json['bookHeight'] as String?),
    shelfSpacing: ShelfSpacing.fromCode(json['shelfSpacing'] as String?),
    showProgressReading: json['showProgressReading'] as bool? ?? true,
    showProgressToRead: json['showProgressToRead'] as bool? ?? false,
    showRatingFinished: json['showRatingFinished'] as bool? ?? true,
    showProgressAbandoned: json['showProgressAbandoned'] as bool? ?? true,
    showShelfBookCount: json['showShelfBookCount'] as bool? ?? true,
    showGoalBadges: json['showGoalBadges'] as bool? ?? true,
    showFavoriteBadges: json['showFavoriteBadges'] as bool? ?? true,
    showShelfColors: json['showShelfColors'] as bool? ?? true,
    shelfWoodStyle: json['shelfWoodStyle'] as String? ?? 'per_shelf',
    shelfLighting: json['shelfLighting'] as String? ?? 'none',
    shelfWallStyle: json['shelfWallStyle'] as String? ?? 'none',
    extractCoverColors: json['extractCoverColors'] as bool? ?? true,
    calendarTimelineLines: _timelineLinesFromJson(json),
    calendarShowAdjacentDays:
        json['calendarShowAdjacentDays'] as bool? ?? false,
    calendarFirstDayOfWeek:
        (json['calendarFirstDayOfWeek'] as num?)?.toInt() ?? DateTime.monday,
    readingSpeedPagesPerHour:
        (json['readingSpeedPagesPerHour'] as num?)?.toInt() ?? 35,
    googleBooksApiKey: json['googleBooksApiKey'] as String? ?? '',
    remindersEnabled: json['remindersEnabled'] as bool? ?? false,
    reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 20,
    reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 30,
    reminderDays:
        (json['reminderDays'] as List<dynamic>? ?? const [1, 2, 3, 4, 5, 6, 7])
            .map((day) => (day as num).toInt())
            .toList(),
    monthlySummaryNotification:
        json['monthlySummaryNotification'] as bool? ?? true,
    ebookFontScale: (json['ebookFontScale'] as num?)?.toDouble() ?? 1.0,
    ebookLineHeight: (json['ebookLineHeight'] as num?)?.toDouble() ?? 1.5,
    ebookTheme: json['ebookTheme'] as String? ?? 'sepia',
    backgroundPhotoPath: json['backgroundPhotoPath'] as String? ?? '',
    bookSources: _bookSourcesFromJson(json),
    googleCseApiKey: json['googleCseApiKey'] as String? ?? '',
    googleCseCx: json['googleCseCx'] as String? ?? '',
  );

  /// Si el JSON es anterior a las fuentes de libros, devuelve las
  /// predefinidas; si la lista existe pero está vacía, se respeta.
  static List<BookSource> _bookSourcesFromJson(Map<String, dynamic> json) {
    final raw = json['bookSources'];
    if (raw is! List) return BookSource.defaultList;
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>) BookSource.fromJson(item),
    ];
  }
}

enum BookSortOption {
  manual('manual', 'Manual'),
  title('title', 'Título'),
  authorLast('author_last', 'Autor'),
  authorFirst('author_first', 'Autor (nombre)'),
  dateAdded('date_added', 'Fecha agregada'),
  dateStarted('date_started', 'Fecha de inicio'),
  dateFinished('date_finished', 'Fecha de finalización'),
  lastRead('last_read', 'Última fecha de lectura'),
  rating('rating', 'Calificación'),
  publishedDate('published_date', 'Fecha de publicación'),
  tags('tags', 'Etiquetas'),
  pages('pages', 'Páginas'),
  genres('genres', 'Géneros');

  const BookSortOption(this.code, this.label);
  final String code;
  final String label;

  static BookSortOption fromCode(String? code) => BookSortOption.values
      .firstWhere((s) => s.code == code, orElse: () => BookSortOption.manual);
}

enum FilterDateField {
  none('none', 'Ninguna'),
  added('added', 'Libro agregado'),
  started('started', 'Inicio'),
  finished('finished', 'Finalización');

  const FilterDateField(this.code, this.label);
  final String code;
  final String label;
}

class LibraryFilter {
  const LibraryFilter({
    this.shelfIds = const {},
    this.genres = const {},
    this.authors = const {},
    this.formats = const {},
    this.tags = const {},
    this.dateField = FilterDateField.none,
    this.dateFrom,
    this.dateTo,
    this.onlyWithoutPageCount = false,
  });

  final Set<String> shelfIds;
  final Set<String> genres;
  final Set<String> authors;
  final Set<String> formats;
  final Set<String> tags;
  final FilterDateField dateField;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final bool onlyWithoutPageCount;

  bool get isEmpty =>
      shelfIds.isEmpty &&
      genres.isEmpty &&
      authors.isEmpty &&
      formats.isEmpty &&
      tags.isEmpty &&
      dateField == FilterDateField.none &&
      !onlyWithoutPageCount;

  LibraryFilter copyWith({
    Set<String>? shelfIds,
    Set<String>? genres,
    Set<String>? authors,
    Set<String>? formats,
    Set<String>? tags,
    FilterDateField? dateField,
    DateTime? dateFrom,
    DateTime? dateTo,
    bool? onlyWithoutPageCount,
  }) {
    return LibraryFilter(
      shelfIds: shelfIds ?? this.shelfIds,
      genres: genres ?? this.genres,
      authors: authors ?? this.authors,
      formats: formats ?? this.formats,
      tags: tags ?? this.tags,
      dateField: dateField ?? this.dateField,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      onlyWithoutPageCount: onlyWithoutPageCount ?? this.onlyWithoutPageCount,
    );
  }
}
