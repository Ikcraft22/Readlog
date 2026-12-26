// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get addBook => 'Agregar libro';

  @override
  String get library => 'Biblioteca';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get explore => 'Explorar';

  @override
  String get profile => 'Perfil';

  @override
  String get add => 'Agregar';

  @override
  String get save => 'Guardar';

  @override
  String driveSyncTooltip(String state) {
    return 'Drive: $state';
  }

  @override
  String get decoration => 'Decoración';

  @override
  String get shelfDecorationTooltip => 'Añadir decoración al estante';

  @override
  String decorationEditTooltip(String decoration) {
    return '$decoration (toca para editar)';
  }

  @override
  String get searchBooksHint => 'Buscar por título, autor o ISBN...';

  @override
  String selectedCount(int count) {
    return '$count seleccionados';
  }

  @override
  String get selectAll => 'Seleccionar todos';

  @override
  String get cancelSelection => 'Cancelar selección';

  @override
  String get closeSearch => 'Cerrar búsqueda';

  @override
  String get searchInBooks => 'Buscar en tus libros';

  @override
  String get sortAndFilter => 'Ordenar y filtrar';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String get selectBooks => 'Seleccionar libros';

  @override
  String get shelvesAndDisplay => 'Estantería y visualización';

  @override
  String get newShelf => 'Nuevo estante';

  @override
  String get series => 'Series';

  @override
  String get quotesAndNotes => 'Citas y notas';

  @override
  String get purchaseRecords => 'Registros de compra';

  @override
  String quotesCount(int count) {
    return 'Citas y notas ($count)';
  }

  @override
  String purchasesCount(int count) {
    return 'Compras ($count)';
  }

  @override
  String get moveShelf => 'Mover estante';

  @override
  String get format => 'Formato';

  @override
  String get language => 'Idioma';

  @override
  String get addGenre => 'Añadir género';

  @override
  String get addTag => 'Añadir etiqueta';

  @override
  String get stack => 'Apilar';

  @override
  String get delete => 'Eliminar';

  @override
  String get moveSelectedBooksTo => 'Mover libros seleccionados a...';

  @override
  String get changeFormat => 'Cambiar formato';

  @override
  String get assignLanguage => 'Asignar idioma';

  @override
  String get newGenreOptional => 'Nuevo género (opcional)';

  @override
  String get cancel => 'Cancelar';

  @override
  String get create => 'Crear';

  @override
  String get tagName => 'Nombre de etiqueta';

  @override
  String get apply => 'Aplicar';

  @override
  String get newShelfName => 'Nombre del estante';

  @override
  String shelfShareTitle(String shelf, int count) {
    return 'Estante \"$shelf\" en Readlog ($count libros):';
  }

  @override
  String sortShelfTitle(String shelf) {
    return 'Ordenar \"$shelf\"';
  }

  @override
  String get resetManual => 'Restablecer a Manual';

  @override
  String get applyOrder => 'Aplicar orden';

  @override
  String customizeShelfTitle(String shelf) {
    return 'Personalizar \"$shelf\"';
  }

  @override
  String get chooseIcon => 'Elegir icono';

  @override
  String get chooseColor => 'Elegir color';

  @override
  String get chooseShelfBoardColor => 'Elegir color de la balda';

  @override
  String get reset => 'Restablecer';

  @override
  String get saveCustomization => 'Guardar personalización';

  @override
  String bookNooksTitle(String shelf) {
    return 'Rincones de Libro · $shelf';
  }

  @override
  String get bookNooksDescription =>
      'Añade objetos decorativos en la balda de tu estante (todos desbloqueados).';

  @override
  String get editDecoration => 'Editar decoración';

  @override
  String get editCorners => 'Editar rincones';

  @override
  String get cornerEditTitle => 'Modo de edición de rincones';

  @override
  String get cornerEditHint =>
      'Toca + para añadir una decoración. Toca una para cambiar su tamaño o mantenla pulsada para moverla.';

  @override
  String get cornerEditDone => '¡Listo!';

  @override
  String get removeDecoration => 'Quitar decoración';

  @override
  String get horizontalPosition => 'Posición horizontal en la balda';

  @override
  String get size => 'Tamaño';

  @override
  String get remove => 'Quitar';

  @override
  String get clearAll => 'Borrar todo';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get byShelf => 'Por estante';

  @override
  String get byFormat => 'Por formato';

  @override
  String get byAuthors => 'Por autores';

  @override
  String get byGenres => 'Por géneros';

  @override
  String get byDate => 'Por fecha';

  @override
  String get onlyBooksWithoutPageCount =>
      'Mostrar solo libros sin números de página';

  @override
  String get displayMode => 'Modo de visualización';

  @override
  String get layout => 'Disposición';

  @override
  String get bookHeight => 'Altura del libro';

  @override
  String get spacing => 'Espaciado';

  @override
  String get progressAndRatingIndicators =>
      'Indicadores de progreso y calificación';

  @override
  String get progressInReadingBooks => 'Progreso en libros Leyendo';

  @override
  String get progressInToReadBooks => 'Progreso en libros Por Leer';

  @override
  String get ratingInFinishedBooks => 'Calificación en libros Terminados';

  @override
  String get progressInAbandonedBooks => 'Progreso en libros Abandonados';

  @override
  String get visualElements => 'Elementos visuales';

  @override
  String get bookCountPerShelf => 'Conteo de libros por estante';

  @override
  String get goalBadges => 'Insignias de objetivo';

  @override
  String get favoriteBadges => 'Insignias de favoritos';

  @override
  String get shelfColors => 'Colores de estantes';

  @override
  String get shareShelf => 'Compartir estante';

  @override
  String get sortBooks => 'Ordenar libros';

  @override
  String get customizeShelf => 'Personalizar estante';

  @override
  String emptyShelf(String shelf) {
    return 'Aún no hay libros en \"$shelf\".';
  }

  @override
  String get noMatchingBooks =>
      'No hay libros que coincidan con tu búsqueda o filtros.';

  @override
  String pageAbbreviation(int count) {
    return '$count pág.';
  }

  @override
  String bookListStatus(String status) {
    return 'Estado: $status';
  }

  @override
  String bookListGenre(String genre) {
    return 'Género: $genre';
  }

  @override
  String get libraryReady => 'Tu biblioteca está lista';

  @override
  String get libraryEmptyDescription =>
      'Escanea un ISBN, busca en línea o añade tu primer libro manualmente para organizar tus estantes y registrar lecturas.';

  @override
  String get addFirstBook => 'Agregar primer libro';

  @override
  String shareShelfBookLine(String title, String author) {
    return '• $title — $author';
  }

  @override
  String get shelf => 'Estante';

  @override
  String get shelfNotFound => 'Estante no encontrado.';

  @override
  String get filterInShelf => 'Filtrar en este estante...';

  @override
  String get stackBooks => 'Apilar libros';

  @override
  String get exitSelection => 'Salir de selección';

  @override
  String noBooksInShelf(String shelf) {
    return 'No hay libros en \"$shelf\".';
  }

  @override
  String get manualSort => 'Manual';

  @override
  String get createSeries => 'Crear serie';

  @override
  String seriesBooksCount(int count) {
    return '$count libros';
  }

  @override
  String get standaloneBooks => 'Independientes';

  @override
  String standaloneBooksCount(int count) {
    return '$count libros sin serie';
  }

  @override
  String get newSeries => 'Nueva serie';

  @override
  String get seriesName => 'Nombre de la serie';

  @override
  String get quotes => 'Citas';

  @override
  String get quote => 'Cita';

  @override
  String get note => 'Nota';

  @override
  String get notes => 'Notas';

  @override
  String get newQuoteNote => 'Nueva cita/nota';

  @override
  String get searchQuotesHint => 'Buscar en citas, notas o títulos...';

  @override
  String get all => 'Todas';

  @override
  String get noQuotesNotes => 'Aún no hay citas ni notas registradas.';

  @override
  String get deletedBook => 'Libro eliminado';

  @override
  String pageNumber(int page) {
    return 'Pág. $page';
  }

  @override
  String get newQuoteOrNote => 'Nueva cita o nota';

  @override
  String get book => 'Libro';

  @override
  String get content => 'Contenido';

  @override
  String get optionalPage => 'Página (opcional)';

  @override
  String get searchPurchaseHint => 'Buscar por libro o tienda...';

  @override
  String get purchasesTotal => 'Total registrado en compras';

  @override
  String get noPurchaseRecords =>
      'Sin registros aún. Puedes añadir compras, préstamos o regalos desde la ficha de cualquier libro.';

  @override
  String get readingGoals => 'Metas de lectura';

  @override
  String get newGoal => 'Nueva meta';

  @override
  String get createFirstGoal => 'Crear primera meta';

  @override
  String goalTitleFallback(String metric, String period) {
    return 'Meta $metric ($period)';
  }

  @override
  String goalDateRange(String start, String end, String activity) {
    return '$start – $end · $activity';
  }

  @override
  String goalProgress(int current, int target, String metric, int percent) {
    return '$current de $target $metric ($percent%)';
  }

  @override
  String get editGoal => 'Editar meta';

  @override
  String get whatToCount => 'Qué contar';

  @override
  String get period => 'Periodo';

  @override
  String get thisMonth => 'Este mes';

  @override
  String get next30Days => 'Próximos 30 días';

  @override
  String get restOfYear => 'Resto del año';

  @override
  String get targetAndName => 'Cantidad y nombre';

  @override
  String get targetAmount => 'Cantidad objetivo';

  @override
  String estimatedPace(String pace, String metric) {
    return 'Ritmo estimado necesario: ~$pace $metric por mes';
  }

  @override
  String get optionalName => 'Nombre opcional';

  @override
  String get pinToProfile => 'Fijar en el perfil';

  @override
  String get ringColor => 'Color del anillo';

  @override
  String get chooseSpecificBooks => 'Elegir libros específicos (opcional)';

  @override
  String get personalNote => 'Nota personal';

  @override
  String get saveGoal => 'Guardar meta';

  @override
  String get shareProfile => 'Compartir perfil';

  @override
  String get settings => 'Configuración';

  @override
  String get view => 'Ver';

  @override
  String get createReadingGoal => 'Crea tu meta de lectura';

  @override
  String get createGoal => 'Crear meta';

  @override
  String completedPercent(int percent) {
    return '$percent% completado';
  }

  @override
  String get detail => 'Detalle';

  @override
  String get bookNotFound => 'Libro no encontrado.';

  @override
  String get removeFavorite => 'Quitar de favoritos';

  @override
  String get markFavorite => 'Marcar como favorito';

  @override
  String get privateBook => 'Libro privado';

  @override
  String get visibleBook => 'Libro visible';

  @override
  String get editBookDetails => 'Editar detalles';

  @override
  String get startReread => 'Iniciar relectura';

  @override
  String get changeCover => 'Cambiar portada';

  @override
  String get customSpine => 'Subir/ajustar lomo real';

  @override
  String get takeSpinePhoto => 'Tomar foto del lomo';

  @override
  String get editSpinePhoto => 'Ajustar foto del lomo';

  @override
  String get rotateSpinePhoto => 'Girar 90°';

  @override
  String get spineCrop => 'Recorte';

  @override
  String get spineBrightness => 'Brillo';

  @override
  String get spineSaturation => 'Saturación';

  @override
  String get imageCouldNotBeEdited =>
      'No se pudo procesar la imagen seleccionada.';

  @override
  String get spineImagePickFailed =>
      'No se pudo abrir o guardar la foto del lomo.';

  @override
  String get deleteBook => 'Eliminar libro';

  @override
  String readingProgress(int current, int total, int percent) {
    return 'Progreso: $current / $total pág. ($percent%)';
  }

  @override
  String currentPage(int page) {
    return 'Página actual: $page';
  }

  @override
  String get logReading => 'Registrar lectura';

  @override
  String get pause => 'Pausar';

  @override
  String get start => 'Iniciar';

  @override
  String get bookInfoTab => 'Ficha';

  @override
  String get sessionsTab => 'Sesiones';

  @override
  String get purchasesLoansTab => 'Compras / Préstamos';

  @override
  String get readingSessionTitle => 'Registrar sesión de lectura';

  @override
  String get audiobookSession => 'Sesión de escucha (audiolibro)';

  @override
  String get durationMinutes => 'Duración (min)';

  @override
  String pageReached(int page) {
    return 'Página alcanzada (antes: $page)';
  }

  @override
  String get shortNoteOptional => 'Nota breve (opcional)';

  @override
  String get saveSession => 'Guardar sesión';

  @override
  String get addQuoteOrNote => 'Añadir cita o nota';

  @override
  String get text => 'Texto';

  @override
  String get purchaseLoanGiftTitle => 'Registrar compra / préstamo / regalo';

  @override
  String get purchase => 'Compra';

  @override
  String get loan => 'Préstamo';

  @override
  String get gift => 'Regalo';

  @override
  String get priceOptional => 'Precio (opcional)';

  @override
  String get storeOrPerson => 'Tienda o persona';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get description => 'Descripción';

  @override
  String get genres => 'Géneros';

  @override
  String get tags => 'Etiquetas';

  @override
  String get isbn => 'ISBN';

  @override
  String get publisher => 'Editorial';

  @override
  String get publication => 'Publicación';

  @override
  String get seriesNameLabel => 'Serie';

  @override
  String get readingStart => 'Inicio de lectura';

  @override
  String get readingFinish => 'Finalización';

  @override
  String get readingHistory => 'Lecturas y relecturas';

  @override
  String readNumber(int number) {
    return 'Lectura $number';
  }

  @override
  String readStartedAt(String date) {
    return 'Inicio: $date';
  }

  @override
  String readFinishedAt(String date) {
    return 'Fin: $date';
  }

  @override
  String get firstReadingSession => 'Registrar primera sesión';

  @override
  String readingSessionSummary(int pages, int minutes) {
    return '$pages pág. · $minutes min';
  }

  @override
  String get noBookQuotes => 'Sin citas ni notas para este libro.';

  @override
  String pageNumberFull(int page) {
    return 'Página $page';
  }

  @override
  String get registerPurchaseLoan => 'Registrar compra / préstamo';

  @override
  String get noBookPurchases => 'Sin registros de compra o préstamo.';

  @override
  String get title => 'Título';

  @override
  String get authorsSeparatedByComma => 'Autores (separados por coma)';

  @override
  String get pages => 'Páginas';

  @override
  String get scanBarcode => 'Escanear código de barras';

  @override
  String get isbnCameraOrScanner => 'Lectura de ISBN por cámara o lector USB';

  @override
  String get searchOnline => 'Buscar en línea';

  @override
  String get searchTitleAuthorIsbnFilters => 'Título, autor o ISBN con filtros';

  @override
  String get addManually => 'Agregar manualmente';

  @override
  String get recommendations => 'Recomendaciones';

  @override
  String get gutenbergOptionTitle => 'Libros gratuitos (Gutenberg)';

  @override
  String get gutenbergOptionSubtitle =>
      'Dominio público: descarga el EPUB gratis';

  @override
  String get gutenbergSearchTitle => 'Gutenberg';

  @override
  String get gutenbergFreeBadge => 'Dominio público';

  @override
  String gutenbergDownloads(int count) {
    return '$count descargas';
  }

  @override
  String get gutenbergDownload => 'Descargar';

  @override
  String get gutenbergRead => 'Leer';

  @override
  String get gutenbergImporting => 'Añadiendo…';

  @override
  String get gutenbergNoResults =>
      'No hay libros gratuitos que coincidan.\nPrueba otro título o autor.';

  @override
  String get gutenbergSearchError =>
      'No se pudo buscar en Gutenberg. Inténtalo de nuevo.';

  @override
  String get gutenbergImportError =>
      'No se pudo añadir el libro. Inténtalo de nuevo.';

  @override
  String gutenbergAddedToReading(String title) {
    return '\"$title\" añadido a Por leer.';
  }

  @override
  String get done => 'Listo';

  @override
  String get ebookNoEpub => 'Este libro no tiene un archivo EPUB.';

  @override
  String get ebookLoadError => 'No se pudo abrir el ebook. Inténtalo de nuevo.';

  @override
  String get ebookReaderSettings => 'Ajustar lectura';

  @override
  String get ebookFontSize => 'Tamaño de letra';

  @override
  String get ebookLineHeight => 'Interlineado';

  @override
  String get ebookTheme => 'Tema';

  @override
  String get ebookThemeLight => 'Claro';

  @override
  String get ebookThemeSepia => 'Sepia';

  @override
  String get ebookThemeDark => 'Oscuro';

  @override
  String get ebookUseGlobalSettings => 'Usar ajustes globales';

  @override
  String get ebookSaveAsDefaults => 'Guardar como predeterminadas';

  @override
  String get ebookChapters => 'Capítulos';

  @override
  String ebookChapterNumber(int number) {
    return 'Capítulo $number';
  }

  @override
  String ebookChapterOf(int current, int total) {
    return 'Capítulo $current de $total';
  }

  @override
  String get ebookPreviousChapter => 'Capítulo anterior';

  @override
  String get ebookNextChapter => 'Capítulo siguiente';

  @override
  String get ebookAddEbook => 'Agregar Ebook';

  @override
  String get ebookAddEpubFile => 'Elegir archivo EPUB';

  @override
  String get ebookSearchGutenbergForBook => 'Buscar en Gutenberg';

  @override
  String get ebookRemoveEbook => 'Quitar ebook';

  @override
  String get ebookEpubAttached => 'EPUB añadido al libro.';

  @override
  String get ebookEpubRemoved => 'EPUB eliminado del libro.';

  @override
  String get ebookPickEpub => 'Selecciona un archivo .epub';

  @override
  String get ebookInvalidEpub => 'El archivo no es un EPUB válido.';

  @override
  String get ebookAddDocument => 'Añadir EPUB/PDF';

  @override
  String get ebookPickDocument => 'Selecciona un archivo .epub o .pdf';

  @override
  String get ebookPdfAttached => 'PDF añadido al libro.';

  @override
  String get ebookPdfRemoved => 'PDF eliminado del libro.';

  @override
  String get ebookInvalidPdf => 'El archivo no es un PDF válido.';

  @override
  String get ebookReadPdf => 'Leer PDF';

  @override
  String get ebookRemovePdf => 'Quitar PDF';

  @override
  String get ebookImportFile => 'Importar archivo EPUB/PDF';

  @override
  String get ebookImportFileSubtitle => 'EPUB o PDF desde tu dispositivo';

  @override
  String get ebookImportFileError =>
      'No se pudo importar el archivo. Inténtalo de nuevo.';

  @override
  String documentAddedToReading(String title) {
    return '\"$title\" añadido a Por leer.';
  }

  @override
  String get pdfNoFile => 'Este libro no tiene un archivo PDF.';

  @override
  String get pdfLoadError => 'No se pudo abrir el PDF. Inténtalo de nuevo.';

  @override
  String pdfPageOf(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get ebookQuote => 'Guardar cita o nota';

  @override
  String get ebookQuoteCopyFirst =>
      'Selecciona y copia el texto del capítulo antes de guardar la cita.';

  @override
  String get quoteSaved => 'Cita guardada.';

  @override
  String get ebookBookmarkAdd => 'Guardar marcador';

  @override
  String get ebookBookmarkRemove => 'Quitar marcador de este capítulo';

  @override
  String get ebookBookmarks => 'Marcadores';

  @override
  String get noBookmarksYet => 'Aún no hay marcadores en este libro.';

  @override
  String addedToBulkQueue(String title) {
    return 'Añadido a lote: $title';
  }

  @override
  String pageCount(int count) {
    return '$count páginas';
  }

  @override
  String get addToLibrary => 'Agregar a biblioteca';

  @override
  String bookAddedToLibrary(String title) {
    return '\"$title\" añadido a tu biblioteca.';
  }

  @override
  String booksAdded(int count) {
    return '$count libros añadidos.';
  }

  @override
  String get scanIsbn => 'Escanear ISBN';

  @override
  String get flash => 'Flash';

  @override
  String get bulkMode => 'Modo masivo';

  @override
  String get isbnExample => 'Ej. 9788497592208';

  @override
  String get retry => 'Reintentar';

  @override
  String get saveAll => 'Guardar todos';

  @override
  String get scanBarcodeTooltip => 'Escanear código de barras';

  @override
  String get advancedSearchTooltip => 'Búsqueda avanzada';

  @override
  String get searchTitleAuthorIsbn => 'Título, autor o ISBN...';

  @override
  String sortOrder(String sort) {
    return 'Orden: $sort';
  }

  @override
  String addBookNamed(String title) {
    return 'Agregar \"$title\"';
  }

  @override
  String bookSavedToLibrary(String title) {
    return '\"$title\" guardado en tu biblioteca.';
  }

  @override
  String get clear => 'Limpiar';

  @override
  String get allFormats => 'Todos';

  @override
  String get author => 'Autor';

  @override
  String get externalAverageRating => 'Valoración media (0–5)';

  @override
  String get applyFilters => 'Aplicar filtros';

  @override
  String get advancedSearch => 'Búsqueda avanzada';

  @override
  String get unspecified => 'Sin especificar';

  @override
  String get saveToLibrary => 'Guardar en biblioteca';

  @override
  String get exploreRecommendations => 'Explorar y Recomendaciones';

  @override
  String get refresh => 'Actualizar';

  @override
  String get weekly => 'Semanal';

  @override
  String get monthly => 'Mensual';

  @override
  String get lastYear => 'Último año';

  @override
  String milestonesCount(int unlocked, int total) {
    return 'Hitos $unlocked/$total';
  }

  @override
  String get goalsChip => 'Metas';

  @override
  String goalsChipProgress(int current, int target) {
    return 'Metas $current/$target';
  }

  @override
  String get readingSummaries => 'Resúmenes de lectura';

  @override
  String get statisticsFilters => 'Filtros de estadísticas';

  @override
  String monthlySummaryTitle(String month, int year) {
    return 'Resumen de $month $year';
  }

  @override
  String yearlySummaryTitle(int year) {
    return 'Resumen anual $year';
  }

  @override
  String get shareCard => 'Compartir tarjeta';

  @override
  String get shareSummaryImage => 'Compartir imagen';

  @override
  String get saveSummaryImage => 'Guardar imagen';

  @override
  String summaryImageError(String error) {
    return 'No se pudo generar o compartir la imagen: $error';
  }

  @override
  String get includeWishlist => 'Incluir Lista de Deseos';

  @override
  String get applyStatisticsFilters => 'Aplicar filtros';

  @override
  String get booksInMetrics => 'Libros en métricas';

  @override
  String get finished => 'Terminados';

  @override
  String get pagesRead => 'Páginas leídas';

  @override
  String get daysRead => 'Días leídos';

  @override
  String get averagePagesPerDay => 'Promedio pág./día';

  @override
  String get sessionsBestStreak => 'Sesiones / Mejor racha';

  @override
  String levelProgress(int current, int max) {
    return 'Nivel $current/$max';
  }

  @override
  String get averageLength => 'Longitud promedio';

  @override
  String get longestBook => 'Libro más largo';

  @override
  String get booksByGenre => 'Libros por género';

  @override
  String get booksByAuthor => 'Libros por autor';

  @override
  String get formatDistribution => 'Distribución por formato';

  @override
  String get languageDistribution => 'Distribución por idioma';

  @override
  String get pageCountDistribution => 'Distribución por número de páginas';

  @override
  String get ratingDistribution => 'Distribución por calificación';

  @override
  String get averageDaysToFinish => 'Días promedio para terminar';

  @override
  String get fastestFinish => 'Finalización más rápida';

  @override
  String get mostPagesInDay => 'Más páginas en un día';

  @override
  String get shortestBook => 'Libro más corto';

  @override
  String get readingSpeed => 'Velocidad de lectura';

  @override
  String get averageRating => 'Calificación promedio';

  @override
  String get abandonmentRate => 'Tasa de abandono';

  @override
  String get abandonedBooks => 'Libros abandonados';

  @override
  String get notEnoughData => 'Sin datos suficientes todavía.';

  @override
  String get manualBookSubtitle =>
      'Ficha completa, portada y datos editoriales';

  @override
  String get recommendationsSubtitle =>
      'Populares y listas de ficción / no ficción';

  @override
  String isbnNotFound(String isbn) {
    return 'Libro no encontrado ($isbn)';
  }

  @override
  String get noIsbnMatch =>
      'No encontramos coincidencia automática para este código. Puedes reintentar o buscarlo manualmente en línea.';

  @override
  String scannedBooksCount(int count) {
    return 'Escaneados en lote ($count)';
  }

  @override
  String get desktopScannerTitle => 'Modo escritorio / lector USB';

  @override
  String get desktopScannerDescription =>
      'Escanea el código de barras con un lector USB o escribe el ISBN-10 / ISBN-13 y pulsa Enter.';

  @override
  String get isbnCodeDigits => 'Código ISBN (10 o 13 dígitos)';

  @override
  String get flashlight => 'Flash';

  @override
  String get searchLanguage => 'Idioma';

  @override
  String yearRange(int start, int end) {
    return 'Año $start–$end';
  }

  @override
  String get genre => 'Género';

  @override
  String get recentSearches => 'Búsquedas recientes';

  @override
  String get noOnlineResults =>
      'No encontramos resultados con esos criterios.\nPrueba otro término o agrega el libro manualmente.';

  @override
  String get searchFilters => 'Filtros de búsqueda';

  @override
  String get byLanguage => 'Por idioma';

  @override
  String get byGenre => 'Por género';

  @override
  String publicationYearRange(int start, int end) {
    return 'Año de publicación: $start – $end';
  }

  @override
  String get bookType => 'Tipo de libro';

  @override
  String get search => 'Buscar';

  @override
  String get inLibrary => 'EN BIBLIOTECA';

  @override
  String get addCopy => 'Añadir copia';

  @override
  String get bookDetails => 'Detalles del libro';

  @override
  String get coverSelected => 'Portada seleccionada';

  @override
  String get coverFromFile => 'Portada desde archivo';

  @override
  String get coverUrlOptional => 'o URL de portada';

  @override
  String get titleRequired => 'Título *';

  @override
  String get enterTitle => 'Ingresa un título';

  @override
  String get authorsSeparatedByCommaLabel => 'Autor(es), separados por coma';

  @override
  String get totalPages => 'Total de páginas';

  @override
  String get startDate => 'Fecha inicio';

  @override
  String startDateValue(String date) {
    return 'Inicio: $date';
  }

  @override
  String get endDate => 'Fecha fin';

  @override
  String endDateValue(String date) {
    return 'Fin: $date';
  }

  @override
  String get tagsSeparatedByComma => 'Etiquetas (separadas por coma)';

  @override
  String get publicationDetails => 'Datos editoriales';

  @override
  String get publicationDate => 'Fecha de publicación';

  @override
  String get exploreOfflineError =>
      'No se pudieron cargar recomendaciones sin conexión.';

  @override
  String get tabActivity => 'Actividad';

  @override
  String get tabMilestones => 'Hitos';

  @override
  String get tabBooks => 'Libros';

  @override
  String get tabHistory => 'Historial';

  @override
  String get tabInsights => 'Perspectivas';

  @override
  String monthlyPagesRead(int count) {
    return '$count páginas';
  }

  @override
  String monthlySessionsStreak(int sessions, int days) {
    return '$sessions sesiones · Racha actual: $days días';
  }

  @override
  String booksFinishedCount(int count) {
    return '$count libros terminados';
  }

  @override
  String pagesBestStreak(int pages, int days) {
    return '$pages páginas · Mejor racha: $days días';
  }

  @override
  String shareSummaryText(String title, String value, String detail) {
    return 'Readlog · $title: $value ($detail)';
  }

  @override
  String get wishlistMetricNote =>
      'Por defecto se excluye para mantener métricas reales de lectura.';

  @override
  String get shelvesFilter => 'Por estante';

  @override
  String get formatFilter => 'Por formato';

  @override
  String yearComparison(int year, int current, int previous) {
    return 'Comparación con $year: $current pág. vs $previous pág.';
  }

  @override
  String get nextMilestone => 'Próximo logro';

  @override
  String milestoneLevel(int current, int max) {
    return 'Nivel $current/$max';
  }

  @override
  String milestoneCompleted(int current, String unit) {
    return 'Completado ($current $unit)';
  }

  @override
  String daysCount(int count) {
    return '$count días';
  }

  @override
  String pagesCount(int count) {
    return '$count pág.';
  }

  @override
  String get recentlyAdded => 'Agregados recientemente';

  @override
  String pagesPerHour(String count) {
    return '$count pág./h';
  }

  @override
  String ratingStars(String rating) {
    return '$rating ★';
  }

  @override
  String abandonedBooksSummary(int abandoned, int started) {
    return '$abandoned de $started';
  }

  @override
  String daysCountFormatted(String count) {
    return '$count días';
  }

  @override
  String profileShareMessage(
    String name,
    String username,
    int books,
    int pages,
    int days,
  ) {
    return 'Perfil lector de $name ($username) en Readlog: $books libros terminados, $pages páginas leídas, $days días leídos.';
  }

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get profileName => 'Nombre';

  @override
  String get profileUsername => 'Usuario';

  @override
  String get profileBio => 'Biografía';

  @override
  String get changeProfilePhoto => 'Cambiar foto';

  @override
  String get profileCardStats => 'Estadísticas';

  @override
  String get profileCardGoal => 'Meta de lectura';

  @override
  String get profileCardCalendar => 'Calendario';

  @override
  String get profileCardShelves => 'Estantes';

  @override
  String get profileCardReadingNow => 'Leyendo ahora';

  @override
  String get profileCardLibrarySummary => 'Resumen de lectura';

  @override
  String get profileCardReadingIdentity => 'Información rápida';

  @override
  String get profileCardCustomShelf => 'Estantería personalizada';

  @override
  String get profileCardQuoteOfDay => 'Cita del día';

  @override
  String get profileCardFavoriteBooks => 'Libros favoritos';

  @override
  String get librarySummaryTitle => 'Resumen de lectura';

  @override
  String get summaryTotalBooks => 'Total de libros';

  @override
  String get summaryFinishedBooks => 'Terminados';

  @override
  String get summaryTotalPages => 'Páginas';

  @override
  String get summaryDaysRead => 'Días leídos';

  @override
  String get summaryCurrentStreak => 'Racha actual';

  @override
  String get summaryBestStreak => 'Mejor racha';

  @override
  String get readingIdentityTitle => 'Información rápida';

  @override
  String get insufficientData => 'Datos insuficientes';

  @override
  String get bestReadingDay => 'Mejor día de lectura';

  @override
  String get averageSessionDuration => 'Sesión promedio';

  @override
  String get notApplicable => 'N/A';

  @override
  String pagesPerDay(int pages) {
    return '$pages pág./día';
  }

  @override
  String hoursMinutes(int hours, int mins) {
    return '${hours}h ${mins}min';
  }

  @override
  String minutesOnly(int mins) {
    return '${mins}min';
  }

  @override
  String get customShelfTitle => 'Estantería personalizada';

  @override
  String get quoteOfTheDayTitle => 'Cita del día';

  @override
  String get favoriteBooksTitle => 'Libros favoritos';

  @override
  String profilePhotoError(String error) {
    return 'No se pudo seleccionar la foto: $error';
  }

  @override
  String profileSaveError(String error) {
    return 'No se pudo guardar el perfil: $error';
  }

  @override
  String get summaryStatistics => 'Estadísticas resumidas';

  @override
  String get booksReading => 'Libros (lectura)';

  @override
  String libraryTotalWishlist(int count) {
    return 'Total en biblioteca (incluyendo Lista de Deseos): $count';
  }

  @override
  String get goalEmptyDescription =>
      'Define libros, páginas o tiempo para este año o mes.';

  @override
  String get shelves => 'Estantes';

  @override
  String get readingNow => 'Leyendo ahora';

  @override
  String goalYear(int year) {
    return 'Meta $year';
  }

  @override
  String goalCurrentProgress(int current, int target, String metric) {
    return '$current / $target $metric';
  }

  @override
  String goalStartsInDays(int days) {
    return 'Comienza en $days días';
  }

  @override
  String goalUntilDate(String date) {
    return 'Hasta $date';
  }

  @override
  String get readingCalendar => 'Calendario de lectura';

  @override
  String get calendarOptions => 'Opciones del calendario';

  @override
  String get calendarFirstDay => 'Primer día de la semana';

  @override
  String get calendarAdjacentDays => 'Mostrar días de meses adyacentes';

  @override
  String get calendarTimelineLines => 'Mostrar líneas de cronología';

  @override
  String get calendarTimelineSection => 'Líneas de cronología de libros';

  @override
  String get calendarTimelineAlways => 'Siempre';

  @override
  String get calendarTimelineEmptyBooksOnly => 'Solo para libros sin entradas';

  @override
  String get calendarTimelineNever => 'Nunca';

  @override
  String get calendarPreview => 'Vista previa';

  @override
  String get monday => 'Lunes';

  @override
  String get tuesday => 'Martes';

  @override
  String get wednesday => 'Miércoles';

  @override
  String get thursday => 'Jueves';

  @override
  String get friday => 'Viernes';

  @override
  String get saturday => 'Sábado';

  @override
  String get sunday => 'Domingo';

  @override
  String calendarSaveError(String error) {
    return 'No se pudieron guardar las opciones: $error';
  }

  @override
  String pagesReadForYear(int year) {
    return 'Páginas leídas · $year';
  }

  @override
  String get viewCover => 'Ver portada';

  @override
  String get view3dSpine => 'Ver lomo 3D';

  @override
  String get themeMidnight => 'Medianoche';

  @override
  String get themeObsidian => 'Obsidiana cálida';

  @override
  String get themeForest => 'Bosque nocturno';

  @override
  String get themePlum => 'Ciruela profunda';

  @override
  String get themeParchment => 'Pergamino claro';

  @override
  String get themePaper => 'Papel nórdico';

  @override
  String get themeCustom => 'Personalizado';

  @override
  String get themeUnknown => 'Tema';

  @override
  String searchIndexError(String error) {
    return 'No se pudo buscar en la biblioteca: $error';
  }

  @override
  String get driveAvailablePlatforms =>
      'La sincronización de Google Drive está disponible en Android, iOS y Windows.';

  @override
  String driveConnectError(String error) {
    return 'No se pudo conectar Google Drive: $error';
  }

  @override
  String get driveUnsupportedPlatform =>
      'La sincronización de Google Drive no está configurada para esta plataforma.';

  @override
  String get configureGoogleDrive => 'Configurar Google Drive';

  @override
  String get desktopOAuthClientId => 'OAuth Client ID para escritorio';

  @override
  String get googleClientIdHint => '...apps.googleusercontent.com';

  @override
  String get saveAndConnect => 'Guardar y conectar';

  @override
  String get googleBooks => 'Google Books';

  @override
  String get apiKeyOptional => 'API key (opcional)';

  @override
  String get missingLocalImage =>
      'No se encontró una imagen local para exportar.';

  @override
  String get saveReadlogExport => 'Guardar exportación de Readlog';

  @override
  String createBackupError(String error) {
    return 'No se pudo crear la copia: $error';
  }

  @override
  String get cannotAccessSelectedFile =>
      'No se pudo acceder al archivo seleccionado.';

  @override
  String get cannotReadSelectedFile =>
      'No se pudo leer el archivo seleccionado.';

  @override
  String invalidFileError(String error) {
    return 'El archivo no es válido: $error';
  }

  @override
  String importNamedFile(String name) {
    return 'Importar $name';
  }

  @override
  String completeBackupDetails(int books, int sessions, int quotes) {
    return 'La copia contiene $books libros, $sessions sesiones, $quotes citas/notas y el resto de tus datos y ajustes. Se fusionará por ID sin duplicar registros.';
  }

  @override
  String importBookCounts(int books, int duplicates) {
    return '$books libros nuevos y $duplicates duplicados que se omitirán.';
  }

  @override
  String get import => 'Importar';

  @override
  String restoreBackupError(String error) {
    return 'No se pudo restaurar la copia: $error';
  }

  @override
  String get completeBackupRestored => 'Copia completa de Readlog restaurada.';

  @override
  String importResultSummary(String name, int added, int duplicates) {
    return '$name: $added agregados, $duplicates duplicados omitidos.';
  }

  @override
  String get cannotAccessKoboFile => 'No se pudo acceder al archivo de Kobo.';

  @override
  String koboImportSummary(int books, int quotes) {
    return 'Kobo: $books libros procesados, $quotes citas y notas importadas.';
  }

  @override
  String koboImportError(String error) {
    return 'No se pudo importar la base de Kobo: $error';
  }

  @override
  String get configuration => 'Configuración';

  @override
  String get synchronization => 'Sincronización';

  @override
  String get driveNotConnected => 'Google Drive no está conectado.';

  @override
  String driveAccount(String email) {
    return 'Cuenta: $email';
  }

  @override
  String get sync => 'Sincronizar';

  @override
  String get connect => 'Conectar';

  @override
  String get disconnect => 'Desconectar';

  @override
  String get exportLibrary => 'Exportar biblioteca';

  @override
  String get exportLibraryDescription => 'Elige qué incluir y guarda el ZIP.';

  @override
  String get importKoboDatabase => 'Importar base de Kobo';

  @override
  String get importKoboDescription =>
      'Progreso, marcadores y anotaciones desde KoboReader.sqlite.';

  @override
  String get exportSection => 'Exportar';

  @override
  String get importSection => 'Importar';

  @override
  String get exportContentsNote =>
      'Por defecto se incluye todo; lo social no existe en Readlog. Si incluyes Lectura, los libros van siempre con ella.';

  @override
  String get exportGroupBooks => 'Libros e imágenes';

  @override
  String get exportGroupReading => 'Lectura: sesiones, citas, notas y metas';

  @override
  String get exportGroupLibrary =>
      'Biblioteca: estantes, géneros, etiquetas, series, compras y decoraciones';

  @override
  String get exportGroupAccount => 'Cuenta: perfil y ajustes';

  @override
  String get importFromGoodreads => 'Importar desde Goodreads';

  @override
  String get importFromStoryGraph => 'Importar desde StoryGraph';

  @override
  String get importFromBookmory => 'Importar desde Bookmory';

  @override
  String get importFromReadlog => 'Importar copia de Readlog';

  @override
  String get importGoodreadsSubtitle =>
      'CSV o ZIP de tu biblioteca de Goodreads';

  @override
  String get importStoryGraphSubtitle => 'CSV de StoryGraph';

  @override
  String get importBookmorySubtitle => 'CSV de Bookmory';

  @override
  String get importReadlogSubtitle => 'Copia completa readlog_export.zip';

  @override
  String get importInstructionsGoodreads =>
      'En Goodreads ve a Configuración → Importar/Exportar y pulsa «Export Library». Descarga el ZIP y elige aquí el archivo (vale el ZIP o el CSV que contiene).';

  @override
  String get importInstructionsStoryGraph =>
      'En StoryGraph ve a Ajustes → Importar/Exportar y pulsa «Export data» para descargar tu CSV.';

  @override
  String get importInstructionsBookmory =>
      'En Bookmory exporta tu biblioteca a CSV desde la opción de exportación de tu cuenta.';

  @override
  String get importInstructionsReadlog =>
      'En la otra instalación de Readlog: Configuración → Importar y exportar → Exportar biblioteca. Elige el archivo readlog_export.zip.';

  @override
  String get selectFile => 'Seleccionar archivo';

  @override
  String get searchServices => 'Servicios de búsqueda';

  @override
  String get catalogKeys => 'Claves de catálogos';

  @override
  String get googleBooksOptional => 'Google Books (opcional).';

  @override
  String get theme => 'Tema';

  @override
  String get searchSettings => 'Buscar ajustes...';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get customTheme => 'Tema personalizado (4 colores)';

  @override
  String get themeBackgroundColor => 'Fondo';

  @override
  String get themeSurfaceColor => 'Superficie';

  @override
  String get themeAccentColor => 'Acento';

  @override
  String get themeTextColor => 'Texto';

  @override
  String get hexColor => 'Color hexadecimal (RRGGBB o AARRGGBB)';

  @override
  String get invalidHexColor => 'Introduce 6 u 8 dígitos hexadecimales.';

  @override
  String get backgrounds => 'Fondos';

  @override
  String get backgroundPattern => 'Estilo de fondo';

  @override
  String get backgroundNone => 'Ninguno';

  @override
  String get backgroundDots => 'Puntos';

  @override
  String get backgroundLines => 'Líneas';

  @override
  String get backgroundPaper => 'Papel cuadriculado';

  @override
  String get settingsSectionLibrary => 'BIBLIOTECA';

  @override
  String get settingsSectionDevices => 'DISPOSITIVOS';

  @override
  String get settingsSectionHelp => 'AYUDA E INFORMACIÓN';

  @override
  String get settingsSectionHelpSubtitle => 'Consejos, actualizaciones y legal';

  @override
  String get settingsThemeSubtitle => 'Claro, oscuro o personalizado';

  @override
  String get settingsLanguageSubtitle => 'Español';

  @override
  String get settingsProfileDesign => 'Diseño del perfil';

  @override
  String get settingsProfileDesignSubtitle => 'Tarjetas y estanterías';

  @override
  String get profileDesignChooseCards => 'Elige tus tarjetas';

  @override
  String get profileDesignChooseCardsDescription =>
      'Activa las tarjetas que quieres ver en tu perfil. Así se verán.';

  @override
  String get profileDesignShelfStyleTitle => 'Vista de estantes del perfil';

  @override
  String get profileDesignShelfStyleDescription =>
      'Cómo se muestran tus estantes en el widget Estanterías.';

  @override
  String get profileShelfStyleStandard => 'Predeterminada';

  @override
  String get profileShelfStyleMini => 'Miniestantería';

  @override
  String get profileShelfStyleSpine => 'Lomo';

  @override
  String get profileDesignWidgetsTitle => 'Widgets y orden';

  @override
  String get profileDesignWidgetsDescription =>
      'Muestra u oculta cada widget y arrastra para cambiar el orden.';

  @override
  String get profileDesignWidgetProfileCards => 'Tarjetas de perfil';

  @override
  String get profileDesignWidgetGoal => 'Meta anual';

  @override
  String get profileDesignWidgetShelves => 'Estanterías';

  @override
  String get profileDesignDragHandle => 'Arrastrar para reordenar';

  @override
  String get profileDesignReset => 'Restablecer valores predeterminados';

  @override
  String get profileDesignResetDone =>
      'Se restablecieron los valores predeterminados del perfil.';

  @override
  String get profileDesignPreviewEmpty => 'Aún no hay datos para mostrar aquí.';

  @override
  String get settingsCalendarDisplay => 'Visualización del calendario';

  @override
  String get settingsCalendarDisplaySubtitle => 'Líneas de cronología';

  @override
  String get settingsCoverColors => 'Colores de portada';

  @override
  String get settingsCoverColorsSubtitle => 'Anillo de colores';

  @override
  String get coverColorsExtract => 'Extraer color de las portadas';

  @override
  String get coverColorsExtractHint =>
      'Usa el color dominante de cada portada nueva';

  @override
  String get coverColorsAllDone => 'Todos tus libros ya tienen colores';

  @override
  String coverColorsGenerate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Generar colores ($count libros)',
      one: 'Generar colores (1 libro)',
    );
    return '$_temp0';
  }

  @override
  String coverColorsGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Colores generados para $count libros',
      one: 'Color generado para 1 libro',
      zero: 'No se pudo leer ninguna portada',
    );
    return '$_temp0';
  }

  @override
  String get coverColorsRingTitle => 'Tu biblioteca en color';

  @override
  String get coverColorsRingHint =>
      'Cada porción es un libro, según sus páginas. Toca o desliza por el anillo para explorar';

  @override
  String coverColorsPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String get coverColorsOpenBook => 'Ver libro';

  @override
  String get coverColorsToneWarm => 'Tu tono predominante es cálido';

  @override
  String get coverColorsToneCold => 'Tu tono predominante es frío';

  @override
  String get coverColorsToneNeutral => 'Tu tono predominante es neutro';

  @override
  String get colorGroupRed => 'Rojos';

  @override
  String get colorGroupOrange => 'Naranjas';

  @override
  String get colorGroupYellow => 'Amarillos';

  @override
  String get colorGroupGreen => 'Verdes';

  @override
  String get colorGroupBlue => 'Azules';

  @override
  String get colorGroupPurple => 'Morados';

  @override
  String get colorGroupPink => 'Rosas';

  @override
  String get colorGroupLight => 'Claros';

  @override
  String get colorGroupDark => 'Oscuros';

  @override
  String get colorGroupGray => 'Grises';

  @override
  String coverColorsTonePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'promedio de $count páginas',
      one: 'promedio de 1 página',
    );
    return '$_temp0';
  }

  @override
  String get coverColorsEmpty => 'Añade libros para ver el anillo';

  @override
  String coverColorsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros',
      one: '1 libro',
    );
    return '$_temp0';
  }

  @override
  String get settingsSeriesSubtitle => 'Ver todas las series';

  @override
  String get settingsSortLibrary => 'Ordenar biblioteca';

  @override
  String get settingsSortLibrarySubtitle => 'Alfabético, fecha, etc.';

  @override
  String get settingsReadingSpeedSubtitle => 'N páginas/hora';

  @override
  String get readingSpeedPagesPerHour => 'páginas por hora';

  @override
  String get settingsSummaries => 'Resúmenes';

  @override
  String get settingsSummariesSubtitle => 'Mensuales y anuales';

  @override
  String get settingsQuotesAndNotes => 'Citas y notas';

  @override
  String get settingsQuotesAndNotesSubtitle => 'Todas tus citas';

  @override
  String get settingsPurchaseRecords => 'Registros de compra';

  @override
  String get settingsPurchaseRecordsSubtitle => 'Precio y fecha';

  @override
  String get settingsKoboSync => 'Kobo Sync';

  @override
  String get settingsTips => 'Consejos y tours';

  @override
  String get settingsTipsSubtitle => 'Guías rápidas';

  @override
  String get settingsPreviousUpdates => 'Actualizaciones anteriores';

  @override
  String get settingsPreviousUpdatesSubtitle => 'Historial de cambios';

  @override
  String get settingsSuggestions => 'Sugerencias';

  @override
  String get settingsSuggestionsSubtitle => 'Envía feedback';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsAboutSubtitle => 'Versión y licencia';

  @override
  String get settingsTerms => 'Términos de uso';

  @override
  String get settingsTermsSubtitle => 'Condiciones del servicio';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get settingsPrivacySubtitle => 'Tus datos y Drive';

  @override
  String get settingsLegacySubtitle =>
      'Configuración completa (mientras se migran las pantallas)';

  @override
  String get settingsAccountSubtitle => 'Editar perfil, Drive y eliminar datos';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsNotificationsSubtitle =>
      'Recordatorios, batería y resumen mensual';

  @override
  String get settingsRemindersEnabled => 'Recordatorios de lectura';

  @override
  String get settingsRemindersEnabledSubtitle =>
      'Recibir avisos para continuar leyendo';

  @override
  String get settingsReminderDays => 'DÍAS';

  @override
  String get settingsReminderTime => 'HORA';

  @override
  String get settingsBatteryWarning => 'Aviso de optimización de batería';

  @override
  String get settingsBatteryWarningSubtitle =>
      'Mostrado cuando activas recordatorios';

  @override
  String get settingsBatteryOptimization => 'Optimización de batería';

  @override
  String get settingsBatteryOptimizationSubtitle =>
      'Permite que las notificaciones funcionen en segundo plano';

  @override
  String get settingsMonthlySummary => 'Resumen mensual';

  @override
  String get settingsMonthlySummarySubtitle =>
      'El día 1 de cada mes, si hubo actividad';

  @override
  String get monthlySummaryNotificationTitle => 'Tu resumen del mes';

  @override
  String get monthlySummaryNotificationBody =>
      'Mira cómo fue tu lectura el mes pasado.';

  @override
  String get notificationsNotAvailable => 'Notificaciones no disponibles';

  @override
  String get notificationsAndroidOnly =>
      'Esta función solo está disponible en Android';

  @override
  String get notificationsPermissionDenied =>
      'Permiso de notificaciones denegado';

  @override
  String get batterySettingsError => 'Error al abrir ajustes de batería';

  @override
  String get settingsSaved => 'Ajustes guardados';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsAccountName => 'NOMBRE';

  @override
  String get settingsAccountNameLabel => 'Nombre completo';

  @override
  String get settingsAccountUsername => 'USUARIO';

  @override
  String get settingsAccountUsernameLabel => 'Nombre de usuario';

  @override
  String get settingsAccountBio => 'BIOGRAFÍA';

  @override
  String get settingsAccountBioLabel => 'Biografía (opcional)';

  @override
  String get settingsAccountInfo => 'INFORMACIÓN DE CUENTA';

  @override
  String get settingsAccountEmail => 'Correo electrónico';

  @override
  String get settingsAccountEmailNotConnected => 'No conectado';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get signOutConfirm =>
      '¿Cerrar sesión? Tus datos locales quedarán intactos.';

  @override
  String get signOutDescription =>
      'Desconecta Google Drive (tus datos locales quedan)';

  @override
  String get signedOut => 'Sesión cerrada';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountExportWarning =>
      'Por seguridad, exporta primero tus datos antes de eliminar tu cuenta.';

  @override
  String get deleteAccountTypeToConfirm =>
      'Escribe \'eliminar\' para confirmar.';

  @override
  String get deleteAccountConfirmWord => 'eliminar';

  @override
  String get deleteAccountDrive => 'Eliminar cuenta y datos de Drive';

  @override
  String get deleteAccountDriveWarning =>
      '¿Borrar también la copia de tu biblioteca en Google Drive? Si la conservas, se cerrará la sesión de Drive para que no se restaure sola.';

  @override
  String get accountDeleted => 'Cuenta eliminada';

  @override
  String get deleteAccountError => 'Error al eliminar cuenta';

  @override
  String get profileSaved => 'Perfil guardado';

  @override
  String get driveDisconnected => 'Drive desconectado';

  @override
  String get driveDisconnectConfirm =>
      '¿Desconectar Google Drive? Tus datos locales quedarán intactos.';

  @override
  String get readingSpeedAdjustment => 'Ajuste fino (10–120 pág./h)';

  @override
  String get pastSummaries => 'Resúmenes anteriores';

  @override
  String get pastSummariesMonths => 'Meses';

  @override
  String get pastSummariesYears => 'Años';

  @override
  String get pastSummariesEmpty =>
      'Todavía no hay meses ni años anteriores con actividad';

  @override
  String pastMonthDetail(String sessions, String books) {
    return '$sessions sesiones · $books libros terminados';
  }

  @override
  String readingSpeedSubtitle(String pages, String minutes) {
    return '$pages páginas/h · $minutes min/página';
  }

  @override
  String get manageLibraryData => 'Gestionar estantes y catálogos';

  @override
  String get libraryCatalogsTitle => 'Estantes y catálogos';

  @override
  String get shelvesTab => 'Estantes';

  @override
  String get genresTab => 'Géneros';

  @override
  String get tagsTab => 'Etiquetas';

  @override
  String get newGenreName => 'Nombre del género';

  @override
  String get newTagName => 'Nombre de la etiqueta';

  @override
  String get renameShelfTitle => 'Renombrar estante';

  @override
  String get renameGenreTitle => 'Renombrar género';

  @override
  String get renameTagTitle => 'Renombrar etiqueta';

  @override
  String get renameAction => 'Renombrar';

  @override
  String get shelfHiddenStatus => 'Oculto';

  @override
  String get hideShelf => 'Ocultar estante';

  @override
  String get showShelf => 'Mostrar estante';

  @override
  String deleteShelfConfirmation(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sus # libros se moverán a \"Por Leer\".',
      one: 'Su único libro se moverá a \"Por Leer\".',
      zero: 'No contiene libros.',
    );
    return '¿Eliminar \"$name\"? $_temp0';
  }

  @override
  String deleteCatalogConfirmation(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se quitará de # libros.',
      one: 'Se quitará de un libro.',
      zero: 'No está asignado a ningún libro.',
    );
    return '¿Eliminar \"$name\"? $_temp0';
  }

  @override
  String get personalReview => 'Reseña personal';

  @override
  String get chaptersTotalOptional => 'Capítulos totales (opcional)';

  @override
  String get chaptersReadOptional => 'Capítulos leídos (opcional)';

  @override
  String chaptersTotalCount(int count) {
    return 'Capítulos totales: $count';
  }

  @override
  String get chaptersRead => 'Capítulos leídos';

  @override
  String chapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# capítulos',
      one: '1 capítulo',
      zero: '0 capítulos',
    );
    return '$_temp0';
  }

  @override
  String get chapterCountMustBePositive =>
      'El total de capítulos debe ser un número mayor que cero.';

  @override
  String get chaptersReadMustBeNonNegative =>
      'Los capítulos leídos deben ser cero o más.';

  @override
  String get tidyLibraryTitle => 'Ordenar y limpiar biblioteca';

  @override
  String get tidyLibraryIntro =>
      'Revisa los autores y géneros parecidos y unifícalos. Verás los cambios antes de aplicarlos y podrás deshacerlos.';

  @override
  String get tidyLibraryEmpty =>
      'No encontramos autores ni géneros para unificar.';

  @override
  String get tidyKindAuthor => 'Autor';

  @override
  String get tidyKindGenre => 'Género';

  @override
  String tidyAffectedBooks(int count) {
    return 'Libros afectados: $count';
  }

  @override
  String tidyApply(int count) {
    return 'Aplicar cambios ($count)';
  }

  @override
  String get tidyConfirmTitle => '¿Aplicar los cambios?';

  @override
  String get tidyConfirmBody =>
      'Se actualizarán los libros de las sugerencias marcadas. Podrás deshacerlo desde esta pantalla.';

  @override
  String tidyApplied(int count) {
    return 'Libros actualizados: $count';
  }

  @override
  String get tidyUndo => 'Deshacer';

  @override
  String get tidyUndone => 'Cambios deshechos.';

  @override
  String get tidyLibraryMenu => 'Ordenar y limpiar biblioteca';

  @override
  String isbnInvalid(String isbn) {
    return 'El código $isbn no es un ISBN válido. Revisa los dígitos.';
  }

  @override
  String get readingReminders => 'Recordatorios de lectura';

  @override
  String get readingRemindersDescription =>
      'Recibe un aviso diario para continuar tu lectura.';

  @override
  String get readingReminderTime => 'Hora del recordatorio';

  @override
  String get readingReminderPermissionDenied =>
      'Permite las notificaciones para activar los recordatorios.';

  @override
  String get readingReminderNotificationTitle => 'Hora de leer';

  @override
  String get readingReminderNotificationBody =>
      'Dedica unos minutos a tu libro de hoy.';

  @override
  String get reminderBatteryTitle => 'Optimización de batería';

  @override
  String get reminderBatteryMessage =>
      'Para que los recordatorios lleguen puntuales, desactiva la optimización de batería de Readlog en los ajustes de Android.';

  @override
  String get reminderBatteryOpenSettings => 'Abrir ajustes';

  @override
  String get reminderBatteryDismiss => 'Ahora no';

  @override
  String get desktopOAuthClientSecret =>
      'Secreto de cliente (déjalo vacío si ya está guardado)';

  @override
  String get bookshelfSettings => 'Estantería';

  @override
  String get shelfWoodLabel => 'Madera de la estantería';

  @override
  String get shelfLightingLabel => 'Luz de la estantería';

  @override
  String get shelfLightingNone => 'Sin luz';

  @override
  String get shelfLightingWarm => 'Luz cálida';

  @override
  String get shelfLightingCool => 'Luz fría';

  @override
  String get shelfLightingSpotlight => 'Foco suave';

  @override
  String get shelfWallLabel => 'Fondo de pared';

  @override
  String get shelfWallNone => 'Del tema';

  @override
  String get shelfWallPlaster => 'Estuco suave';

  @override
  String get shelfWallWoodPanel => 'Panel de madera';

  @override
  String get shelfWallBrick => 'Ladrillo sutil';

  @override
  String get shelfWallClassic => 'Biblioteca clásica';

  @override
  String get shelfPreview => 'Vista previa';

  @override
  String get settingsSectionAccount => 'Cuenta';

  @override
  String get settingsSectionAppearance => 'Apariencia';

  @override
  String get settingsSectionReading => 'Lectura';

  @override
  String get importExport => 'Importar y exportar';

  @override
  String get importExportSubtitle => 'Copia de seguridad, CSV, ZIP y Kobo';

  @override
  String get settingsKeywordsSync =>
      'drive google nube copia respaldo cuenta sincronizar conectar desconectar';

  @override
  String get settingsKeywordsReminders =>
      'recordatorios notificaciones avisos alarma hora dias';

  @override
  String get settingsKeywordsTheme =>
      'tema colores oscuro claro modo personalizado acento';

  @override
  String get settingsKeywordsBackground => 'fondo patron puntos lineas papel';

  @override
  String get settingsKeywordsShelf =>
      'estanteria estante repisa madera luz pared portada lomo lista altura espaciado indicadores';

  @override
  String get settingsKeywordsImportExport =>
      'exportar importar csv zip kobo goodreads storygraph bookmory copia respaldo';

  @override
  String get settingsKeywordsCatalogKeys =>
      'api clave claves google books catalogo busqueda libros';

  @override
  String get settingsKeywordsReadingSpeed =>
      'velocidad ritmo paginas hora minutos lectura';

  @override
  String settingsNoResults(String query) {
    return 'Sin resultados para «$query»';
  }

  @override
  String settingsVersion(String version) {
    return 'Readlog v$version';
  }

  @override
  String get settingsComingSoon =>
      'Próximamente: esta pantalla se construye en su tarea correspondiente.';

  @override
  String get koboSyncImportOnlyTitle => 'Importación desde Kobo';

  @override
  String get koboSyncImportOnlyDescription =>
      'La sincronización continua bidireccional con Kobo no es viable sin modificar el dispositivo. Esta pantalla permite importar datos de lectura desde KoboReader.sqlite.';

  @override
  String get koboSyncStepsTitle => 'Pasos para importar desde Kobo';

  @override
  String get koboSyncStep1 => 'Conecta tu lector Kobo a tu PC mediante USB.';

  @override
  String get koboSyncStep2 =>
      'Abre el lector en tu PC y copia el archivo KoboReader.sqlite (ubicado en .kobo/KoboReader.sqlite) a una carpeta de tu PC.';

  @override
  String get koboSyncStep3 =>
      'Expulsa el lector de forma segura y desconéctalo del PC.';

  @override
  String get koboSyncStep4 =>
      'Usa el botón de abajo para seleccionar el archivo e importar tus datos.';

  @override
  String get appName => 'Readlog';

  @override
  String get appDescription =>
      'Biblioteca personal, seguimiento de lectura, metas y estadísticas.';

  @override
  String get licenses => 'Licencias';

  @override
  String get deleteAccountContinue => 'Continuar';

  @override
  String get deleteAccountKeepDriveCopy => 'Conservar copia';

  @override
  String get deleteAccountDriveError =>
      'Tus datos locales se borraron, pero no se pudo borrar la copia de Drive.';

  @override
  String get themeAndColors => 'Tema y colores';

  @override
  String get themesTab => 'Temas';

  @override
  String get backgroundTab => 'Fondo';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String customThemeName(int n) {
    return 'Tema propio $n';
  }

  @override
  String get createCustomTheme => 'Crear tema propio';

  @override
  String get editCustomTheme => 'Editar tema';

  @override
  String get deleteCustomTheme => 'Eliminar tema';

  @override
  String get deleteCustomThemeConfirm =>
      '¿Eliminar este tema propio? Si está en uso, se volverá al tema Medianoche.';

  @override
  String get customThemeLimit => 'Máximo 3 temas propios.';

  @override
  String get backgroundYourPhoto => 'Tu foto';

  @override
  String get backgroundPickPhoto => 'Elegir foto';

  @override
  String get backgroundChangePhoto => 'Cambiar foto';

  @override
  String backgroundPhotoError(String error) {
    return 'No se pudo usar la foto: $error';
  }

  @override
  String get backgroundImageArcos => 'Arcos';

  @override
  String get backgroundImageAurora => 'Aurora';

  @override
  String get backgroundImageBauhaus => 'Bauhaus';

  @override
  String get backgroundImageBibliotecaNogal => 'Biblioteca de nogal';

  @override
  String get backgroundImageBokeh => 'Bokeh';

  @override
  String get backgroundImageBotanico => 'Botánico';

  @override
  String get backgroundImageConfeti => 'Confeti';

  @override
  String get backgroundImageCosmos => 'Cosmos';

  @override
  String get backgroundImageCuadricula => 'Cuadrícula';

  @override
  String get backgroundImageCurvasNivel => 'Curvas de nivel';

  @override
  String get backgroundImageDamero => 'Damero';

  @override
  String get backgroundImageEspectro => 'Espectro';

  @override
  String get backgroundImageEspiga => 'Espiga';

  @override
  String get backgroundImageEstanteriaRoble => 'Estantería de roble';

  @override
  String get backgroundImageFlujo => 'Flujo';

  @override
  String get backgroundImageIsometrico => 'Isométrico';

  @override
  String get backgroundImageMarmoleado => 'Marmoleado';

  @override
  String get backgroundImagePapel => 'Papel (textura)';

  @override
  String get backgroundImageParedLadrillo => 'Pared de ladrillo';

  @override
  String get backgroundImageParedYeso => 'Pared de yeso';

  @override
  String get backgroundImagePergamino => 'Pergamino';

  @override
  String get backgroundImagePuntos => 'Puntos (textura)';

  @override
  String get backgroundImageResplandor => 'Resplandor';

  @override
  String get backgroundImageSemitono => 'Semitono';

  @override
  String get backgroundImageSemitono2 => 'Semitono 2';

  @override
  String get backgroundImageTejido => 'Tejido';

  @override
  String get backgroundImageTerrazo => 'Terrazo';

  @override
  String get settingsHomeWidgets => 'Widgets de la pantalla de inicio';

  @override
  String get settingsHomeWidgetsSubtitle =>
      'Estantería, cita, temporizador y más';

  @override
  String get widgetAddInstructions =>
      'Mantén pulsado un hueco de la pantalla de inicio, toca «Widgets», busca Readlog y arrastra el que quieras. Se actualizan al usar la app.';

  @override
  String get widgetShelfName => 'Estantería';

  @override
  String get widgetShelfHelp =>
      'Portadas de tus lecturas actuales o recientes.';

  @override
  String get widgetQuoteHelp =>
      'Tu cita del perfil o, si no hay, una de tus citas guardadas cada día.';

  @override
  String get widgetTimerName => 'Temporizador';

  @override
  String get widgetTimerHelp =>
      'Abre tu libro actual con el temporizador en marcha.';

  @override
  String get widgetProgressName => 'Progreso';

  @override
  String get widgetProgressHelp => 'Avance del libro que estás leyendo.';

  @override
  String get widgetGoalName => 'Meta de lectura';

  @override
  String get widgetGoalHelp =>
      'Tu meta activa, con prioridad para la fijada en el perfil.';

  @override
  String get widgetStreakName => 'Racha';

  @override
  String get widgetStreakHelp => 'Días seguidos leyendo.';

  @override
  String get widgetCalendarName => 'Calendario';

  @override
  String get widgetCalendarHelp => 'Días del mes con lectura registrada.';

  @override
  String get widgetReading => 'Leyendo';

  @override
  String get widgetShelfRecent => 'Recientes';

  @override
  String get widgetNoBooks => 'Aún no hay libros';

  @override
  String get widgetNoQuotes => 'Guarda una cita para verla aquí';

  @override
  String get widgetNoCurrentBook => 'No estás leyendo ningún libro';

  @override
  String get widgetOpenLibrary => 'Abrir biblioteca';

  @override
  String get widgetNoGoal => 'No hay metas activas';

  @override
  String get widgetWeekdays => 'L M X J V S D';

  @override
  String get widgetMonths =>
      'Enero Febrero Marzo Abril Mayo Junio Julio Agosto Septiembre Octubre Noviembre Diciembre';

  @override
  String widgetProgressValue(int percent, int current, int total) {
    return '$percent % · página $current de $total';
  }

  @override
  String widgetGoalBooks(int done, int target) {
    return '$done de $target libros';
  }

  @override
  String widgetGoalPages(int done, int target) {
    return '$done de $target páginas';
  }

  @override
  String widgetGoalMinutes(int done, int target) {
    return '$done de $target minutos';
  }

  @override
  String widgetStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String catalogBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libros',
      one: '1 libro',
      zero: '0 libros',
    );
    return '$_temp0';
  }

  @override
  String get shelfSortTooltip => 'Ordenar estantes';

  @override
  String get shelfSortManual => 'Orden manual';

  @override
  String get shelfSortAlphaAsc => 'Alfabético (A–Z)';

  @override
  String get shelfSortAlphaDesc => 'Alfabético (Z–A)';

  @override
  String get shelfSortBookCount => 'Por cantidad de libros';

  @override
  String get shelfIconLabel => 'Icono';

  @override
  String get shelfColorLabel => 'Color';

  @override
  String get editShelfTitle => 'Editar estante';

  @override
  String get newShelfTitle => 'Nuevo estante';

  @override
  String get editAction => 'Editar';

  @override
  String catalogSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get catalogSelectAll => 'Seleccionar todo';

  @override
  String catalogDeleteSelectedConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '¿Eliminar los $count elementos seleccionados? Se quitarán de los libros que los usen.',
      one: '¿Eliminar el elemento seleccionado? Se quitará de los libros que lo usen.',
    );
    return '$_temp0';
  }

  @override
  String get emptyTagsTitle => 'Aún no tienes etiquetas';

  @override
  String get emptyTagsSubtitle =>
      'Crea etiquetas para organizar tus libros por tema, estado de ánimo o colección.';

  @override
  String get addTagButton => 'Añadir etiqueta';

  @override
  String get emptyGenresTitle => 'Aún no tienes géneros';

  @override
  String get addGenreButton => 'Añadir género';

  @override
  String get openDedicatedCatalogs => 'Abrir vista detallada';

  @override
  String get shelfSystemBadge => 'Del sistema';

  @override
  String get shelfOnlyWithBooks => 'Solo con libros';

  @override
  String shelfReadingProgress(int percent) {
    return 'Progreso promedio: $percent %';
  }

  @override
  String get catalogDuplicateTitle => 'Posible duplicado';

  @override
  String catalogDuplicateBody(String existing, String candidate) {
    return 'Ya existe «$existing», que es similar a «$candidate» (diferencia de tildes o mayúsculas). ¿Quieres añadirlo de todos modos?';
  }

  @override
  String get catalogAddAnyway => 'Añadir de todos modos';

  @override
  String get freeLibrariesTitle => 'Bibliotecas libres';

  @override
  String get freeLibrariesOptionTitle => 'Bibliotecas de libros gratis';

  @override
  String get freeLibrariesOptionSubtitle =>
      'Gutenberg, Open Library, Internet Archive y más';

  @override
  String get bookSources => 'Fuentes de libros';

  @override
  String get bookSourcesSubtitle => 'Bibliotecas y sitios para buscar EPUB';

  @override
  String get settingsKeywordsBookSources =>
      'fuentes bibliotecas gutenberg openlibrary archive internet epub descargar gratis';

  @override
  String get addBookSource => 'Añadir fuente';

  @override
  String get sourceNameLabel => 'Nombre';

  @override
  String get sourceDomainLabel => 'Dominio';

  @override
  String get sourceFieldsRequired =>
      'Escribe el nombre y el dominio de la fuente.';

  @override
  String get sourceDomainInvalid =>
      'Dominio no válido. Usa algo como manybooks.net.';

  @override
  String get sourceKindApi => 'API';

  @override
  String get sourceKindSite => 'Búsqueda web';

  @override
  String get googleCseTitle => 'Google Custom Search';

  @override
  String get googleCseConfigured =>
      'Configurado: los resultados se muestran en la app';

  @override
  String get googleCseNotConfigured =>
      'Sin configurar: la búsqueda web abre Google en el navegador';

  @override
  String get googleCseExplanation =>
      'Opcional. Permite mostrar dentro de Readlog los resultados de las fuentes sin API (site:dominio). Crea un motor en programmablesearchengine.google.com y copia la API key y el CX.';

  @override
  String get googleCseApiKey => 'API key de Google';

  @override
  String get googleCseCx => 'CX del motor de búsqueda';

  @override
  String siteSearchNeedsGoogle(String query, String domain) {
    return 'Esta fuente no tiene API. Para buscar «$query» se abrirá Google con site:$domain.';
  }

  @override
  String get openInBrowser => 'Abrir en el navegador';

  @override
  String get sourceSearchError => 'No se pudo buscar. Inténtalo de nuevo.';

  @override
  String get sourceNoResults => 'Sin resultados en esta fuente.';

  @override
  String sourceAddedToReading(String title) {
    return '\"$title\" añadido a Por leer.';
  }

  @override
  String get sourceImportError =>
      'No se pudo añadir el libro. Inténtalo de nuevo.';

  @override
  String get download => 'Descargar';

  @override
  String get read => 'Leer';

  @override
  String get importing => 'Añadiendo…';

  @override
  String get freeBadge => 'Gratis';

  @override
  String get noBookSourcesEnabled =>
      'No hay fuentes activas. Actívalas en Configuración → Fuentes de libros.';
}
