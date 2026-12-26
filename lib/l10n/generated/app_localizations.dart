import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @addBook.
  ///
  /// In es, this message translates to:
  /// **'Agregar libro'**
  String get addBook;

  /// No description provided for @library.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca'**
  String get library;

  /// No description provided for @statistics.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get statistics;

  /// No description provided for @explore.
  ///
  /// In es, this message translates to:
  /// **'Explorar'**
  String get explore;

  /// No description provided for @profile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profile;

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get add;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @driveSyncTooltip.
  ///
  /// In es, this message translates to:
  /// **'Drive: {state}'**
  String driveSyncTooltip(String state);

  /// No description provided for @decoration.
  ///
  /// In es, this message translates to:
  /// **'Decoración'**
  String get decoration;

  /// No description provided for @shelfDecorationTooltip.
  ///
  /// In es, this message translates to:
  /// **'Añadir decoración al estante'**
  String get shelfDecorationTooltip;

  /// No description provided for @decorationEditTooltip.
  ///
  /// In es, this message translates to:
  /// **'{decoration} (toca para editar)'**
  String decorationEditTooltip(String decoration);

  /// No description provided for @searchBooksHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por título, autor o ISBN...'**
  String get searchBooksHint;

  /// No description provided for @selectedCount.
  ///
  /// In es, this message translates to:
  /// **'{count} seleccionados'**
  String selectedCount(int count);

  /// No description provided for @selectAll.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar todos'**
  String get selectAll;

  /// No description provided for @cancelSelection.
  ///
  /// In es, this message translates to:
  /// **'Cancelar selección'**
  String get cancelSelection;

  /// No description provided for @closeSearch.
  ///
  /// In es, this message translates to:
  /// **'Cerrar búsqueda'**
  String get closeSearch;

  /// No description provided for @searchInBooks.
  ///
  /// In es, this message translates to:
  /// **'Buscar en tus libros'**
  String get searchInBooks;

  /// No description provided for @sortAndFilter.
  ///
  /// In es, this message translates to:
  /// **'Ordenar y filtrar'**
  String get sortAndFilter;

  /// No description provided for @moreOptions.
  ///
  /// In es, this message translates to:
  /// **'Más opciones'**
  String get moreOptions;

  /// No description provided for @selectBooks.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar libros'**
  String get selectBooks;

  /// No description provided for @shelvesAndDisplay.
  ///
  /// In es, this message translates to:
  /// **'Estantería y visualización'**
  String get shelvesAndDisplay;

  /// No description provided for @newShelf.
  ///
  /// In es, this message translates to:
  /// **'Nuevo estante'**
  String get newShelf;

  /// No description provided for @series.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get series;

  /// No description provided for @quotesAndNotes.
  ///
  /// In es, this message translates to:
  /// **'Citas y notas'**
  String get quotesAndNotes;

  /// No description provided for @purchaseRecords.
  ///
  /// In es, this message translates to:
  /// **'Registros de compra'**
  String get purchaseRecords;

  /// No description provided for @quotesCount.
  ///
  /// In es, this message translates to:
  /// **'Citas y notas ({count})'**
  String quotesCount(int count);

  /// No description provided for @purchasesCount.
  ///
  /// In es, this message translates to:
  /// **'Compras ({count})'**
  String purchasesCount(int count);

  /// No description provided for @moveShelf.
  ///
  /// In es, this message translates to:
  /// **'Mover estante'**
  String get moveShelf;

  /// No description provided for @format.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get format;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @addGenre.
  ///
  /// In es, this message translates to:
  /// **'Añadir género'**
  String get addGenre;

  /// No description provided for @addTag.
  ///
  /// In es, this message translates to:
  /// **'Añadir etiqueta'**
  String get addTag;

  /// No description provided for @stack.
  ///
  /// In es, this message translates to:
  /// **'Apilar'**
  String get stack;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @moveSelectedBooksTo.
  ///
  /// In es, this message translates to:
  /// **'Mover libros seleccionados a...'**
  String get moveSelectedBooksTo;

  /// No description provided for @changeFormat.
  ///
  /// In es, this message translates to:
  /// **'Cambiar formato'**
  String get changeFormat;

  /// No description provided for @assignLanguage.
  ///
  /// In es, this message translates to:
  /// **'Asignar idioma'**
  String get assignLanguage;

  /// No description provided for @newGenreOptional.
  ///
  /// In es, this message translates to:
  /// **'Nuevo género (opcional)'**
  String get newGenreOptional;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @create.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get create;

  /// No description provided for @tagName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de etiqueta'**
  String get tagName;

  /// No description provided for @apply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get apply;

  /// No description provided for @newShelfName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del estante'**
  String get newShelfName;

  /// No description provided for @shelfShareTitle.
  ///
  /// In es, this message translates to:
  /// **'Estante \"{shelf}\" en Readlog ({count} libros):'**
  String shelfShareTitle(String shelf, int count);

  /// No description provided for @sortShelfTitle.
  ///
  /// In es, this message translates to:
  /// **'Ordenar \"{shelf}\"'**
  String sortShelfTitle(String shelf);

  /// No description provided for @resetManual.
  ///
  /// In es, this message translates to:
  /// **'Restablecer a Manual'**
  String get resetManual;

  /// No description provided for @applyOrder.
  ///
  /// In es, this message translates to:
  /// **'Aplicar orden'**
  String get applyOrder;

  /// No description provided for @customizeShelfTitle.
  ///
  /// In es, this message translates to:
  /// **'Personalizar \"{shelf}\"'**
  String customizeShelfTitle(String shelf);

  /// No description provided for @chooseIcon.
  ///
  /// In es, this message translates to:
  /// **'Elegir icono'**
  String get chooseIcon;

  /// No description provided for @chooseColor.
  ///
  /// In es, this message translates to:
  /// **'Elegir color'**
  String get chooseColor;

  /// No description provided for @chooseShelfBoardColor.
  ///
  /// In es, this message translates to:
  /// **'Elegir color de la balda'**
  String get chooseShelfBoardColor;

  /// No description provided for @reset.
  ///
  /// In es, this message translates to:
  /// **'Restablecer'**
  String get reset;

  /// No description provided for @saveCustomization.
  ///
  /// In es, this message translates to:
  /// **'Guardar personalización'**
  String get saveCustomization;

  /// No description provided for @bookNooksTitle.
  ///
  /// In es, this message translates to:
  /// **'Rincones de Libro · {shelf}'**
  String bookNooksTitle(String shelf);

  /// No description provided for @bookNooksDescription.
  ///
  /// In es, this message translates to:
  /// **'Añade objetos decorativos en la balda de tu estante (todos desbloqueados).'**
  String get bookNooksDescription;

  /// No description provided for @editDecoration.
  ///
  /// In es, this message translates to:
  /// **'Editar decoración'**
  String get editDecoration;

  /// No description provided for @editCorners.
  ///
  /// In es, this message translates to:
  /// **'Editar rincones'**
  String get editCorners;

  /// No description provided for @cornerEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Modo de edición de rincones'**
  String get cornerEditTitle;

  /// No description provided for @cornerEditHint.
  ///
  /// In es, this message translates to:
  /// **'Toca + para añadir una decoración. Toca una para cambiar su tamaño o mantenla pulsada para moverla.'**
  String get cornerEditHint;

  /// No description provided for @cornerEditDone.
  ///
  /// In es, this message translates to:
  /// **'¡Listo!'**
  String get cornerEditDone;

  /// No description provided for @removeDecoration.
  ///
  /// In es, this message translates to:
  /// **'Quitar decoración'**
  String get removeDecoration;

  /// No description provided for @horizontalPosition.
  ///
  /// In es, this message translates to:
  /// **'Posición horizontal en la balda'**
  String get horizontalPosition;

  /// No description provided for @size.
  ///
  /// In es, this message translates to:
  /// **'Tamaño'**
  String get size;

  /// No description provided for @remove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get remove;

  /// No description provided for @clearAll.
  ///
  /// In es, this message translates to:
  /// **'Borrar todo'**
  String get clearAll;

  /// No description provided for @sortBy.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por'**
  String get sortBy;

  /// No description provided for @byShelf.
  ///
  /// In es, this message translates to:
  /// **'Por estante'**
  String get byShelf;

  /// No description provided for @byFormat.
  ///
  /// In es, this message translates to:
  /// **'Por formato'**
  String get byFormat;

  /// No description provided for @byAuthors.
  ///
  /// In es, this message translates to:
  /// **'Por autores'**
  String get byAuthors;

  /// No description provided for @byGenres.
  ///
  /// In es, this message translates to:
  /// **'Por géneros'**
  String get byGenres;

  /// No description provided for @byDate.
  ///
  /// In es, this message translates to:
  /// **'Por fecha'**
  String get byDate;

  /// No description provided for @onlyBooksWithoutPageCount.
  ///
  /// In es, this message translates to:
  /// **'Mostrar solo libros sin números de página'**
  String get onlyBooksWithoutPageCount;

  /// No description provided for @displayMode.
  ///
  /// In es, this message translates to:
  /// **'Modo de visualización'**
  String get displayMode;

  /// No description provided for @layout.
  ///
  /// In es, this message translates to:
  /// **'Disposición'**
  String get layout;

  /// No description provided for @bookHeight.
  ///
  /// In es, this message translates to:
  /// **'Altura del libro'**
  String get bookHeight;

  /// No description provided for @spacing.
  ///
  /// In es, this message translates to:
  /// **'Espaciado'**
  String get spacing;

  /// No description provided for @progressAndRatingIndicators.
  ///
  /// In es, this message translates to:
  /// **'Indicadores de progreso y calificación'**
  String get progressAndRatingIndicators;

  /// No description provided for @progressInReadingBooks.
  ///
  /// In es, this message translates to:
  /// **'Progreso en libros Leyendo'**
  String get progressInReadingBooks;

  /// No description provided for @progressInToReadBooks.
  ///
  /// In es, this message translates to:
  /// **'Progreso en libros Por Leer'**
  String get progressInToReadBooks;

  /// No description provided for @ratingInFinishedBooks.
  ///
  /// In es, this message translates to:
  /// **'Calificación en libros Terminados'**
  String get ratingInFinishedBooks;

  /// No description provided for @progressInAbandonedBooks.
  ///
  /// In es, this message translates to:
  /// **'Progreso en libros Abandonados'**
  String get progressInAbandonedBooks;

  /// No description provided for @visualElements.
  ///
  /// In es, this message translates to:
  /// **'Elementos visuales'**
  String get visualElements;

  /// No description provided for @bookCountPerShelf.
  ///
  /// In es, this message translates to:
  /// **'Conteo de libros por estante'**
  String get bookCountPerShelf;

  /// No description provided for @goalBadges.
  ///
  /// In es, this message translates to:
  /// **'Insignias de objetivo'**
  String get goalBadges;

  /// No description provided for @favoriteBadges.
  ///
  /// In es, this message translates to:
  /// **'Insignias de favoritos'**
  String get favoriteBadges;

  /// No description provided for @shelfColors.
  ///
  /// In es, this message translates to:
  /// **'Colores de estantes'**
  String get shelfColors;

  /// No description provided for @shareShelf.
  ///
  /// In es, this message translates to:
  /// **'Compartir estante'**
  String get shareShelf;

  /// No description provided for @sortBooks.
  ///
  /// In es, this message translates to:
  /// **'Ordenar libros'**
  String get sortBooks;

  /// No description provided for @customizeShelf.
  ///
  /// In es, this message translates to:
  /// **'Personalizar estante'**
  String get customizeShelf;

  /// No description provided for @emptyShelf.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay libros en \"{shelf}\".'**
  String emptyShelf(String shelf);

  /// No description provided for @noMatchingBooks.
  ///
  /// In es, this message translates to:
  /// **'No hay libros que coincidan con tu búsqueda o filtros.'**
  String get noMatchingBooks;

  /// No description provided for @pageAbbreviation.
  ///
  /// In es, this message translates to:
  /// **'{count} pág.'**
  String pageAbbreviation(int count);

  /// No description provided for @bookListStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado: {status}'**
  String bookListStatus(String status);

  /// No description provided for @bookListGenre.
  ///
  /// In es, this message translates to:
  /// **'Género: {genre}'**
  String bookListGenre(String genre);

  /// No description provided for @libraryReady.
  ///
  /// In es, this message translates to:
  /// **'Tu biblioteca está lista'**
  String get libraryReady;

  /// No description provided for @libraryEmptyDescription.
  ///
  /// In es, this message translates to:
  /// **'Escanea un ISBN, busca en línea o añade tu primer libro manualmente para organizar tus estantes y registrar lecturas.'**
  String get libraryEmptyDescription;

  /// No description provided for @addFirstBook.
  ///
  /// In es, this message translates to:
  /// **'Agregar primer libro'**
  String get addFirstBook;

  /// No description provided for @shareShelfBookLine.
  ///
  /// In es, this message translates to:
  /// **'• {title} — {author}'**
  String shareShelfBookLine(String title, String author);

  /// No description provided for @shelf.
  ///
  /// In es, this message translates to:
  /// **'Estante'**
  String get shelf;

  /// No description provided for @shelfNotFound.
  ///
  /// In es, this message translates to:
  /// **'Estante no encontrado.'**
  String get shelfNotFound;

  /// No description provided for @filterInShelf.
  ///
  /// In es, this message translates to:
  /// **'Filtrar en este estante...'**
  String get filterInShelf;

  /// No description provided for @stackBooks.
  ///
  /// In es, this message translates to:
  /// **'Apilar libros'**
  String get stackBooks;

  /// No description provided for @exitSelection.
  ///
  /// In es, this message translates to:
  /// **'Salir de selección'**
  String get exitSelection;

  /// No description provided for @noBooksInShelf.
  ///
  /// In es, this message translates to:
  /// **'No hay libros en \"{shelf}\".'**
  String noBooksInShelf(String shelf);

  /// No description provided for @manualSort.
  ///
  /// In es, this message translates to:
  /// **'Manual'**
  String get manualSort;

  /// No description provided for @createSeries.
  ///
  /// In es, this message translates to:
  /// **'Crear serie'**
  String get createSeries;

  /// No description provided for @seriesBooksCount.
  ///
  /// In es, this message translates to:
  /// **'{count} libros'**
  String seriesBooksCount(int count);

  /// No description provided for @standaloneBooks.
  ///
  /// In es, this message translates to:
  /// **'Independientes'**
  String get standaloneBooks;

  /// No description provided for @standaloneBooksCount.
  ///
  /// In es, this message translates to:
  /// **'{count} libros sin serie'**
  String standaloneBooksCount(int count);

  /// No description provided for @newSeries.
  ///
  /// In es, this message translates to:
  /// **'Nueva serie'**
  String get newSeries;

  /// No description provided for @seriesName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la serie'**
  String get seriesName;

  /// No description provided for @quotes.
  ///
  /// In es, this message translates to:
  /// **'Citas'**
  String get quotes;

  /// No description provided for @quote.
  ///
  /// In es, this message translates to:
  /// **'Cita'**
  String get quote;

  /// No description provided for @note.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get note;

  /// No description provided for @notes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get notes;

  /// No description provided for @newQuoteNote.
  ///
  /// In es, this message translates to:
  /// **'Nueva cita/nota'**
  String get newQuoteNote;

  /// No description provided for @searchQuotesHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar en citas, notas o títulos...'**
  String get searchQuotesHint;

  /// No description provided for @all.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get all;

  /// No description provided for @noQuotesNotes.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay citas ni notas registradas.'**
  String get noQuotesNotes;

  /// No description provided for @deletedBook.
  ///
  /// In es, this message translates to:
  /// **'Libro eliminado'**
  String get deletedBook;

  /// No description provided for @pageNumber.
  ///
  /// In es, this message translates to:
  /// **'Pág. {page}'**
  String pageNumber(int page);

  /// No description provided for @newQuoteOrNote.
  ///
  /// In es, this message translates to:
  /// **'Nueva cita o nota'**
  String get newQuoteOrNote;

  /// No description provided for @book.
  ///
  /// In es, this message translates to:
  /// **'Libro'**
  String get book;

  /// No description provided for @content.
  ///
  /// In es, this message translates to:
  /// **'Contenido'**
  String get content;

  /// No description provided for @optionalPage.
  ///
  /// In es, this message translates to:
  /// **'Página (opcional)'**
  String get optionalPage;

  /// No description provided for @searchPurchaseHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por libro o tienda...'**
  String get searchPurchaseHint;

  /// No description provided for @purchasesTotal.
  ///
  /// In es, this message translates to:
  /// **'Total registrado en compras'**
  String get purchasesTotal;

  /// No description provided for @noPurchaseRecords.
  ///
  /// In es, this message translates to:
  /// **'Sin registros aún. Puedes añadir compras, préstamos o regalos desde la ficha de cualquier libro.'**
  String get noPurchaseRecords;

  /// No description provided for @readingGoals.
  ///
  /// In es, this message translates to:
  /// **'Metas de lectura'**
  String get readingGoals;

  /// No description provided for @newGoal.
  ///
  /// In es, this message translates to:
  /// **'Nueva meta'**
  String get newGoal;

  /// No description provided for @createFirstGoal.
  ///
  /// In es, this message translates to:
  /// **'Crear primera meta'**
  String get createFirstGoal;

  /// No description provided for @goalTitleFallback.
  ///
  /// In es, this message translates to:
  /// **'Meta {metric} ({period})'**
  String goalTitleFallback(String metric, String period);

  /// No description provided for @goalDateRange.
  ///
  /// In es, this message translates to:
  /// **'{start} – {end} · {activity}'**
  String goalDateRange(String start, String end, String activity);

  /// No description provided for @goalProgress.
  ///
  /// In es, this message translates to:
  /// **'{current} de {target} {metric} ({percent}%)'**
  String goalProgress(int current, int target, String metric, int percent);

  /// No description provided for @editGoal.
  ///
  /// In es, this message translates to:
  /// **'Editar meta'**
  String get editGoal;

  /// No description provided for @whatToCount.
  ///
  /// In es, this message translates to:
  /// **'Qué contar'**
  String get whatToCount;

  /// No description provided for @period.
  ///
  /// In es, this message translates to:
  /// **'Periodo'**
  String get period;

  /// No description provided for @thisMonth.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get thisMonth;

  /// No description provided for @next30Days.
  ///
  /// In es, this message translates to:
  /// **'Próximos 30 días'**
  String get next30Days;

  /// No description provided for @restOfYear.
  ///
  /// In es, this message translates to:
  /// **'Resto del año'**
  String get restOfYear;

  /// No description provided for @targetAndName.
  ///
  /// In es, this message translates to:
  /// **'Cantidad y nombre'**
  String get targetAndName;

  /// No description provided for @targetAmount.
  ///
  /// In es, this message translates to:
  /// **'Cantidad objetivo'**
  String get targetAmount;

  /// No description provided for @estimatedPace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo estimado necesario: ~{pace} {metric} por mes'**
  String estimatedPace(String pace, String metric);

  /// No description provided for @optionalName.
  ///
  /// In es, this message translates to:
  /// **'Nombre opcional'**
  String get optionalName;

  /// No description provided for @pinToProfile.
  ///
  /// In es, this message translates to:
  /// **'Fijar en el perfil'**
  String get pinToProfile;

  /// No description provided for @ringColor.
  ///
  /// In es, this message translates to:
  /// **'Color del anillo'**
  String get ringColor;

  /// No description provided for @chooseSpecificBooks.
  ///
  /// In es, this message translates to:
  /// **'Elegir libros específicos (opcional)'**
  String get chooseSpecificBooks;

  /// No description provided for @personalNote.
  ///
  /// In es, this message translates to:
  /// **'Nota personal'**
  String get personalNote;

  /// No description provided for @saveGoal.
  ///
  /// In es, this message translates to:
  /// **'Guardar meta'**
  String get saveGoal;

  /// No description provided for @shareProfile.
  ///
  /// In es, this message translates to:
  /// **'Compartir perfil'**
  String get shareProfile;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get settings;

  /// No description provided for @view.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get view;

  /// No description provided for @createReadingGoal.
  ///
  /// In es, this message translates to:
  /// **'Crea tu meta de lectura'**
  String get createReadingGoal;

  /// No description provided for @createGoal.
  ///
  /// In es, this message translates to:
  /// **'Crear meta'**
  String get createGoal;

  /// No description provided for @completedPercent.
  ///
  /// In es, this message translates to:
  /// **'{percent}% completado'**
  String completedPercent(int percent);

  /// No description provided for @detail.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get detail;

  /// No description provided for @bookNotFound.
  ///
  /// In es, this message translates to:
  /// **'Libro no encontrado.'**
  String get bookNotFound;

  /// No description provided for @removeFavorite.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get removeFavorite;

  /// No description provided for @markFavorite.
  ///
  /// In es, this message translates to:
  /// **'Marcar como favorito'**
  String get markFavorite;

  /// No description provided for @privateBook.
  ///
  /// In es, this message translates to:
  /// **'Libro privado'**
  String get privateBook;

  /// No description provided for @visibleBook.
  ///
  /// In es, this message translates to:
  /// **'Libro visible'**
  String get visibleBook;

  /// No description provided for @editBookDetails.
  ///
  /// In es, this message translates to:
  /// **'Editar detalles'**
  String get editBookDetails;

  /// No description provided for @startReread.
  ///
  /// In es, this message translates to:
  /// **'Iniciar relectura'**
  String get startReread;

  /// No description provided for @changeCover.
  ///
  /// In es, this message translates to:
  /// **'Cambiar portada'**
  String get changeCover;

  /// No description provided for @customSpine.
  ///
  /// In es, this message translates to:
  /// **'Subir/ajustar lomo real'**
  String get customSpine;

  /// No description provided for @takeSpinePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto del lomo'**
  String get takeSpinePhoto;

  /// No description provided for @editSpinePhoto.
  ///
  /// In es, this message translates to:
  /// **'Ajustar foto del lomo'**
  String get editSpinePhoto;

  /// No description provided for @rotateSpinePhoto.
  ///
  /// In es, this message translates to:
  /// **'Girar 90°'**
  String get rotateSpinePhoto;

  /// No description provided for @spineCrop.
  ///
  /// In es, this message translates to:
  /// **'Recorte'**
  String get spineCrop;

  /// No description provided for @spineBrightness.
  ///
  /// In es, this message translates to:
  /// **'Brillo'**
  String get spineBrightness;

  /// No description provided for @spineSaturation.
  ///
  /// In es, this message translates to:
  /// **'Saturación'**
  String get spineSaturation;

  /// No description provided for @imageCouldNotBeEdited.
  ///
  /// In es, this message translates to:
  /// **'No se pudo procesar la imagen seleccionada.'**
  String get imageCouldNotBeEdited;

  /// No description provided for @spineImagePickFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir o guardar la foto del lomo.'**
  String get spineImagePickFailed;

  /// No description provided for @deleteBook.
  ///
  /// In es, this message translates to:
  /// **'Eliminar libro'**
  String get deleteBook;

  /// No description provided for @readingProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso: {current} / {total} pág. ({percent}%)'**
  String readingProgress(int current, int total, int percent);

  /// No description provided for @currentPage.
  ///
  /// In es, this message translates to:
  /// **'Página actual: {page}'**
  String currentPage(int page);

  /// No description provided for @logReading.
  ///
  /// In es, this message translates to:
  /// **'Registrar lectura'**
  String get logReading;

  /// No description provided for @pause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get pause;

  /// No description provided for @start.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get start;

  /// No description provided for @bookInfoTab.
  ///
  /// In es, this message translates to:
  /// **'Ficha'**
  String get bookInfoTab;

  /// No description provided for @sessionsTab.
  ///
  /// In es, this message translates to:
  /// **'Sesiones'**
  String get sessionsTab;

  /// No description provided for @purchasesLoansTab.
  ///
  /// In es, this message translates to:
  /// **'Compras / Préstamos'**
  String get purchasesLoansTab;

  /// No description provided for @readingSessionTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar sesión de lectura'**
  String get readingSessionTitle;

  /// No description provided for @audiobookSession.
  ///
  /// In es, this message translates to:
  /// **'Sesión de escucha (audiolibro)'**
  String get audiobookSession;

  /// No description provided for @durationMinutes.
  ///
  /// In es, this message translates to:
  /// **'Duración (min)'**
  String get durationMinutes;

  /// No description provided for @pageReached.
  ///
  /// In es, this message translates to:
  /// **'Página alcanzada (antes: {page})'**
  String pageReached(int page);

  /// No description provided for @shortNoteOptional.
  ///
  /// In es, this message translates to:
  /// **'Nota breve (opcional)'**
  String get shortNoteOptional;

  /// No description provided for @saveSession.
  ///
  /// In es, this message translates to:
  /// **'Guardar sesión'**
  String get saveSession;

  /// No description provided for @addQuoteOrNote.
  ///
  /// In es, this message translates to:
  /// **'Añadir cita o nota'**
  String get addQuoteOrNote;

  /// No description provided for @text.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get text;

  /// No description provided for @purchaseLoanGiftTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar compra / préstamo / regalo'**
  String get purchaseLoanGiftTitle;

  /// No description provided for @purchase.
  ///
  /// In es, this message translates to:
  /// **'Compra'**
  String get purchase;

  /// No description provided for @loan.
  ///
  /// In es, this message translates to:
  /// **'Préstamo'**
  String get loan;

  /// No description provided for @gift.
  ///
  /// In es, this message translates to:
  /// **'Regalo'**
  String get gift;

  /// No description provided for @priceOptional.
  ///
  /// In es, this message translates to:
  /// **'Precio (opcional)'**
  String get priceOptional;

  /// No description provided for @storeOrPerson.
  ///
  /// In es, this message translates to:
  /// **'Tienda o persona'**
  String get storeOrPerson;

  /// No description provided for @saveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get saveChanges;

  /// No description provided for @description.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get description;

  /// No description provided for @genres.
  ///
  /// In es, this message translates to:
  /// **'Géneros'**
  String get genres;

  /// No description provided for @tags.
  ///
  /// In es, this message translates to:
  /// **'Etiquetas'**
  String get tags;

  /// No description provided for @isbn.
  ///
  /// In es, this message translates to:
  /// **'ISBN'**
  String get isbn;

  /// No description provided for @publisher.
  ///
  /// In es, this message translates to:
  /// **'Editorial'**
  String get publisher;

  /// No description provided for @publication.
  ///
  /// In es, this message translates to:
  /// **'Publicación'**
  String get publication;

  /// No description provided for @seriesNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Serie'**
  String get seriesNameLabel;

  /// No description provided for @readingStart.
  ///
  /// In es, this message translates to:
  /// **'Inicio de lectura'**
  String get readingStart;

  /// No description provided for @readingFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalización'**
  String get readingFinish;

  /// No description provided for @readingHistory.
  ///
  /// In es, this message translates to:
  /// **'Lecturas y relecturas'**
  String get readingHistory;

  /// No description provided for @readNumber.
  ///
  /// In es, this message translates to:
  /// **'Lectura {number}'**
  String readNumber(int number);

  /// No description provided for @readStartedAt.
  ///
  /// In es, this message translates to:
  /// **'Inicio: {date}'**
  String readStartedAt(String date);

  /// No description provided for @readFinishedAt.
  ///
  /// In es, this message translates to:
  /// **'Fin: {date}'**
  String readFinishedAt(String date);

  /// No description provided for @firstReadingSession.
  ///
  /// In es, this message translates to:
  /// **'Registrar primera sesión'**
  String get firstReadingSession;

  /// No description provided for @readingSessionSummary.
  ///
  /// In es, this message translates to:
  /// **'{pages} pág. · {minutes} min'**
  String readingSessionSummary(int pages, int minutes);

  /// No description provided for @noBookQuotes.
  ///
  /// In es, this message translates to:
  /// **'Sin citas ni notas para este libro.'**
  String get noBookQuotes;

  /// No description provided for @pageNumberFull.
  ///
  /// In es, this message translates to:
  /// **'Página {page}'**
  String pageNumberFull(int page);

  /// No description provided for @registerPurchaseLoan.
  ///
  /// In es, this message translates to:
  /// **'Registrar compra / préstamo'**
  String get registerPurchaseLoan;

  /// No description provided for @noBookPurchases.
  ///
  /// In es, this message translates to:
  /// **'Sin registros de compra o préstamo.'**
  String get noBookPurchases;

  /// No description provided for @title.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get title;

  /// No description provided for @authorsSeparatedByComma.
  ///
  /// In es, this message translates to:
  /// **'Autores (separados por coma)'**
  String get authorsSeparatedByComma;

  /// No description provided for @pages.
  ///
  /// In es, this message translates to:
  /// **'Páginas'**
  String get pages;

  /// No description provided for @scanBarcode.
  ///
  /// In es, this message translates to:
  /// **'Escanear código de barras'**
  String get scanBarcode;

  /// No description provided for @isbnCameraOrScanner.
  ///
  /// In es, this message translates to:
  /// **'Lectura de ISBN por cámara o lector USB'**
  String get isbnCameraOrScanner;

  /// No description provided for @searchOnline.
  ///
  /// In es, this message translates to:
  /// **'Buscar en línea'**
  String get searchOnline;

  /// No description provided for @searchTitleAuthorIsbnFilters.
  ///
  /// In es, this message translates to:
  /// **'Título, autor o ISBN con filtros'**
  String get searchTitleAuthorIsbnFilters;

  /// No description provided for @addManually.
  ///
  /// In es, this message translates to:
  /// **'Agregar manualmente'**
  String get addManually;

  /// No description provided for @recommendations.
  ///
  /// In es, this message translates to:
  /// **'Recomendaciones'**
  String get recommendations;

  /// No description provided for @gutenbergOptionTitle.
  ///
  /// In es, this message translates to:
  /// **'Libros gratuitos (Gutenberg)'**
  String get gutenbergOptionTitle;

  /// No description provided for @gutenbergOptionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Dominio público: descarga el EPUB gratis'**
  String get gutenbergOptionSubtitle;

  /// No description provided for @gutenbergSearchTitle.
  ///
  /// In es, this message translates to:
  /// **'Gutenberg'**
  String get gutenbergSearchTitle;

  /// No description provided for @gutenbergFreeBadge.
  ///
  /// In es, this message translates to:
  /// **'Dominio público'**
  String get gutenbergFreeBadge;

  /// No description provided for @gutenbergDownloads.
  ///
  /// In es, this message translates to:
  /// **'{count} descargas'**
  String gutenbergDownloads(int count);

  /// No description provided for @gutenbergDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get gutenbergDownload;

  /// No description provided for @gutenbergRead.
  ///
  /// In es, this message translates to:
  /// **'Leer'**
  String get gutenbergRead;

  /// No description provided for @gutenbergImporting.
  ///
  /// In es, this message translates to:
  /// **'Añadiendo…'**
  String get gutenbergImporting;

  /// No description provided for @gutenbergNoResults.
  ///
  /// In es, this message translates to:
  /// **'No hay libros gratuitos que coincidan.\nPrueba otro título o autor.'**
  String get gutenbergNoResults;

  /// No description provided for @gutenbergSearchError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo buscar en Gutenberg. Inténtalo de nuevo.'**
  String get gutenbergSearchError;

  /// No description provided for @gutenbergImportError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo añadir el libro. Inténtalo de nuevo.'**
  String get gutenbergImportError;

  /// No description provided for @gutenbergAddedToReading.
  ///
  /// In es, this message translates to:
  /// **'\"{title}\" añadido a Por leer.'**
  String gutenbergAddedToReading(String title);

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get done;

  /// No description provided for @ebookNoEpub.
  ///
  /// In es, this message translates to:
  /// **'Este libro no tiene un archivo EPUB.'**
  String get ebookNoEpub;

  /// No description provided for @ebookLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el ebook. Inténtalo de nuevo.'**
  String get ebookLoadError;

  /// No description provided for @ebookReaderSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustar lectura'**
  String get ebookReaderSettings;

  /// No description provided for @ebookFontSize.
  ///
  /// In es, this message translates to:
  /// **'Tamaño de letra'**
  String get ebookFontSize;

  /// No description provided for @ebookLineHeight.
  ///
  /// In es, this message translates to:
  /// **'Interlineado'**
  String get ebookLineHeight;

  /// No description provided for @ebookTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get ebookTheme;

  /// No description provided for @ebookThemeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get ebookThemeLight;

  /// No description provided for @ebookThemeSepia.
  ///
  /// In es, this message translates to:
  /// **'Sepia'**
  String get ebookThemeSepia;

  /// No description provided for @ebookThemeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get ebookThemeDark;

  /// No description provided for @ebookUseGlobalSettings.
  ///
  /// In es, this message translates to:
  /// **'Usar ajustes globales'**
  String get ebookUseGlobalSettings;

  /// No description provided for @ebookSaveAsDefaults.
  ///
  /// In es, this message translates to:
  /// **'Guardar como predeterminadas'**
  String get ebookSaveAsDefaults;

  /// No description provided for @ebookChapters.
  ///
  /// In es, this message translates to:
  /// **'Capítulos'**
  String get ebookChapters;

  /// No description provided for @ebookChapterNumber.
  ///
  /// In es, this message translates to:
  /// **'Capítulo {number}'**
  String ebookChapterNumber(int number);

  /// No description provided for @ebookChapterOf.
  ///
  /// In es, this message translates to:
  /// **'Capítulo {current} de {total}'**
  String ebookChapterOf(int current, int total);

  /// No description provided for @ebookPreviousChapter.
  ///
  /// In es, this message translates to:
  /// **'Capítulo anterior'**
  String get ebookPreviousChapter;

  /// No description provided for @ebookNextChapter.
  ///
  /// In es, this message translates to:
  /// **'Capítulo siguiente'**
  String get ebookNextChapter;

  /// No description provided for @ebookAddEbook.
  ///
  /// In es, this message translates to:
  /// **'Agregar Ebook'**
  String get ebookAddEbook;

  /// No description provided for @ebookAddEpubFile.
  ///
  /// In es, this message translates to:
  /// **'Elegir archivo EPUB'**
  String get ebookAddEpubFile;

  /// No description provided for @ebookSearchGutenbergForBook.
  ///
  /// In es, this message translates to:
  /// **'Buscar en Gutenberg'**
  String get ebookSearchGutenbergForBook;

  /// No description provided for @ebookRemoveEbook.
  ///
  /// In es, this message translates to:
  /// **'Quitar ebook'**
  String get ebookRemoveEbook;

  /// No description provided for @ebookEpubAttached.
  ///
  /// In es, this message translates to:
  /// **'EPUB añadido al libro.'**
  String get ebookEpubAttached;

  /// No description provided for @ebookEpubRemoved.
  ///
  /// In es, this message translates to:
  /// **'EPUB eliminado del libro.'**
  String get ebookEpubRemoved;

  /// No description provided for @ebookPickEpub.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un archivo .epub'**
  String get ebookPickEpub;

  /// No description provided for @ebookInvalidEpub.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es un EPUB válido.'**
  String get ebookInvalidEpub;

  /// No description provided for @ebookAddDocument.
  ///
  /// In es, this message translates to:
  /// **'Añadir EPUB/PDF'**
  String get ebookAddDocument;

  /// No description provided for @ebookPickDocument.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un archivo .epub o .pdf'**
  String get ebookPickDocument;

  /// No description provided for @ebookPdfAttached.
  ///
  /// In es, this message translates to:
  /// **'PDF añadido al libro.'**
  String get ebookPdfAttached;

  /// No description provided for @ebookPdfRemoved.
  ///
  /// In es, this message translates to:
  /// **'PDF eliminado del libro.'**
  String get ebookPdfRemoved;

  /// No description provided for @ebookInvalidPdf.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es un PDF válido.'**
  String get ebookInvalidPdf;

  /// No description provided for @ebookReadPdf.
  ///
  /// In es, this message translates to:
  /// **'Leer PDF'**
  String get ebookReadPdf;

  /// No description provided for @ebookRemovePdf.
  ///
  /// In es, this message translates to:
  /// **'Quitar PDF'**
  String get ebookRemovePdf;

  /// No description provided for @ebookImportFile.
  ///
  /// In es, this message translates to:
  /// **'Importar archivo EPUB/PDF'**
  String get ebookImportFile;

  /// No description provided for @ebookImportFileSubtitle.
  ///
  /// In es, this message translates to:
  /// **'EPUB o PDF desde tu dispositivo'**
  String get ebookImportFileSubtitle;

  /// No description provided for @ebookImportFileError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo importar el archivo. Inténtalo de nuevo.'**
  String get ebookImportFileError;

  /// No description provided for @documentAddedToReading.
  ///
  /// In es, this message translates to:
  /// **'\"{title}\" añadido a Por leer.'**
  String documentAddedToReading(String title);

  /// No description provided for @pdfNoFile.
  ///
  /// In es, this message translates to:
  /// **'Este libro no tiene un archivo PDF.'**
  String get pdfNoFile;

  /// No description provided for @pdfLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el PDF. Inténtalo de nuevo.'**
  String get pdfLoadError;

  /// No description provided for @pdfPageOf.
  ///
  /// In es, this message translates to:
  /// **'Página {current} de {total}'**
  String pdfPageOf(int current, int total);

  /// No description provided for @ebookQuote.
  ///
  /// In es, this message translates to:
  /// **'Guardar cita o nota'**
  String get ebookQuote;

  /// No description provided for @ebookQuoteCopyFirst.
  ///
  /// In es, this message translates to:
  /// **'Selecciona y copia el texto del capítulo antes de guardar la cita.'**
  String get ebookQuoteCopyFirst;

  /// No description provided for @quoteSaved.
  ///
  /// In es, this message translates to:
  /// **'Cita guardada.'**
  String get quoteSaved;

  /// No description provided for @ebookBookmarkAdd.
  ///
  /// In es, this message translates to:
  /// **'Guardar marcador'**
  String get ebookBookmarkAdd;

  /// No description provided for @ebookBookmarkRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar marcador de este capítulo'**
  String get ebookBookmarkRemove;

  /// No description provided for @ebookBookmarks.
  ///
  /// In es, this message translates to:
  /// **'Marcadores'**
  String get ebookBookmarks;

  /// No description provided for @noBookmarksYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay marcadores en este libro.'**
  String get noBookmarksYet;

  /// No description provided for @addedToBulkQueue.
  ///
  /// In es, this message translates to:
  /// **'Añadido a lote: {title}'**
  String addedToBulkQueue(String title);

  /// No description provided for @pageCount.
  ///
  /// In es, this message translates to:
  /// **'{count} páginas'**
  String pageCount(int count);

  /// No description provided for @addToLibrary.
  ///
  /// In es, this message translates to:
  /// **'Agregar a biblioteca'**
  String get addToLibrary;

  /// No description provided for @bookAddedToLibrary.
  ///
  /// In es, this message translates to:
  /// **'\"{title}\" añadido a tu biblioteca.'**
  String bookAddedToLibrary(String title);

  /// No description provided for @booksAdded.
  ///
  /// In es, this message translates to:
  /// **'{count} libros añadidos.'**
  String booksAdded(int count);

  /// No description provided for @scanIsbn.
  ///
  /// In es, this message translates to:
  /// **'Escanear ISBN'**
  String get scanIsbn;

  /// No description provided for @flash.
  ///
  /// In es, this message translates to:
  /// **'Flash'**
  String get flash;

  /// No description provided for @bulkMode.
  ///
  /// In es, this message translates to:
  /// **'Modo masivo'**
  String get bulkMode;

  /// No description provided for @isbnExample.
  ///
  /// In es, this message translates to:
  /// **'Ej. 9788497592208'**
  String get isbnExample;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @saveAll.
  ///
  /// In es, this message translates to:
  /// **'Guardar todos'**
  String get saveAll;

  /// No description provided for @scanBarcodeTooltip.
  ///
  /// In es, this message translates to:
  /// **'Escanear código de barras'**
  String get scanBarcodeTooltip;

  /// No description provided for @advancedSearchTooltip.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda avanzada'**
  String get advancedSearchTooltip;

  /// No description provided for @searchTitleAuthorIsbn.
  ///
  /// In es, this message translates to:
  /// **'Título, autor o ISBN...'**
  String get searchTitleAuthorIsbn;

  /// No description provided for @sortOrder.
  ///
  /// In es, this message translates to:
  /// **'Orden: {sort}'**
  String sortOrder(String sort);

  /// No description provided for @addBookNamed.
  ///
  /// In es, this message translates to:
  /// **'Agregar \"{title}\"'**
  String addBookNamed(String title);

  /// No description provided for @bookSavedToLibrary.
  ///
  /// In es, this message translates to:
  /// **'\"{title}\" guardado en tu biblioteca.'**
  String bookSavedToLibrary(String title);

  /// No description provided for @clear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get clear;

  /// No description provided for @allFormats.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get allFormats;

  /// No description provided for @author.
  ///
  /// In es, this message translates to:
  /// **'Autor'**
  String get author;

  /// No description provided for @externalAverageRating.
  ///
  /// In es, this message translates to:
  /// **'Valoración media (0–5)'**
  String get externalAverageRating;

  /// No description provided for @applyFilters.
  ///
  /// In es, this message translates to:
  /// **'Aplicar filtros'**
  String get applyFilters;

  /// No description provided for @advancedSearch.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda avanzada'**
  String get advancedSearch;

  /// No description provided for @unspecified.
  ///
  /// In es, this message translates to:
  /// **'Sin especificar'**
  String get unspecified;

  /// No description provided for @saveToLibrary.
  ///
  /// In es, this message translates to:
  /// **'Guardar en biblioteca'**
  String get saveToLibrary;

  /// No description provided for @exploreRecommendations.
  ///
  /// In es, this message translates to:
  /// **'Explorar y Recomendaciones'**
  String get exploreRecommendations;

  /// No description provided for @refresh.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get refresh;

  /// No description provided for @weekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get monthly;

  /// No description provided for @lastYear.
  ///
  /// In es, this message translates to:
  /// **'Último año'**
  String get lastYear;

  /// No description provided for @milestonesCount.
  ///
  /// In es, this message translates to:
  /// **'Hitos {unlocked}/{total}'**
  String milestonesCount(int unlocked, int total);

  /// No description provided for @goalsChip.
  ///
  /// In es, this message translates to:
  /// **'Metas'**
  String get goalsChip;

  /// No description provided for @goalsChipProgress.
  ///
  /// In es, this message translates to:
  /// **'Metas {current}/{target}'**
  String goalsChipProgress(int current, int target);

  /// No description provided for @readingSummaries.
  ///
  /// In es, this message translates to:
  /// **'Resúmenes de lectura'**
  String get readingSummaries;

  /// No description provided for @statisticsFilters.
  ///
  /// In es, this message translates to:
  /// **'Filtros de estadísticas'**
  String get statisticsFilters;

  /// No description provided for @monthlySummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen de {month} {year}'**
  String monthlySummaryTitle(String month, int year);

  /// No description provided for @yearlySummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen anual {year}'**
  String yearlySummaryTitle(int year);

  /// No description provided for @shareCard.
  ///
  /// In es, this message translates to:
  /// **'Compartir tarjeta'**
  String get shareCard;

  /// No description provided for @shareSummaryImage.
  ///
  /// In es, this message translates to:
  /// **'Compartir imagen'**
  String get shareSummaryImage;

  /// No description provided for @saveSummaryImage.
  ///
  /// In es, this message translates to:
  /// **'Guardar imagen'**
  String get saveSummaryImage;

  /// No description provided for @summaryImageError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar o compartir la imagen: {error}'**
  String summaryImageError(String error);

  /// No description provided for @includeWishlist.
  ///
  /// In es, this message translates to:
  /// **'Incluir Lista de Deseos'**
  String get includeWishlist;

  /// No description provided for @applyStatisticsFilters.
  ///
  /// In es, this message translates to:
  /// **'Aplicar filtros'**
  String get applyStatisticsFilters;

  /// No description provided for @booksInMetrics.
  ///
  /// In es, this message translates to:
  /// **'Libros en métricas'**
  String get booksInMetrics;

  /// No description provided for @finished.
  ///
  /// In es, this message translates to:
  /// **'Terminados'**
  String get finished;

  /// No description provided for @pagesRead.
  ///
  /// In es, this message translates to:
  /// **'Páginas leídas'**
  String get pagesRead;

  /// No description provided for @daysRead.
  ///
  /// In es, this message translates to:
  /// **'Días leídos'**
  String get daysRead;

  /// No description provided for @averagePagesPerDay.
  ///
  /// In es, this message translates to:
  /// **'Promedio pág./día'**
  String get averagePagesPerDay;

  /// No description provided for @sessionsBestStreak.
  ///
  /// In es, this message translates to:
  /// **'Sesiones / Mejor racha'**
  String get sessionsBestStreak;

  /// No description provided for @levelProgress.
  ///
  /// In es, this message translates to:
  /// **'Nivel {current}/{max}'**
  String levelProgress(int current, int max);

  /// No description provided for @averageLength.
  ///
  /// In es, this message translates to:
  /// **'Longitud promedio'**
  String get averageLength;

  /// No description provided for @longestBook.
  ///
  /// In es, this message translates to:
  /// **'Libro más largo'**
  String get longestBook;

  /// No description provided for @booksByGenre.
  ///
  /// In es, this message translates to:
  /// **'Libros por género'**
  String get booksByGenre;

  /// No description provided for @booksByAuthor.
  ///
  /// In es, this message translates to:
  /// **'Libros por autor'**
  String get booksByAuthor;

  /// No description provided for @formatDistribution.
  ///
  /// In es, this message translates to:
  /// **'Distribución por formato'**
  String get formatDistribution;

  /// No description provided for @languageDistribution.
  ///
  /// In es, this message translates to:
  /// **'Distribución por idioma'**
  String get languageDistribution;

  /// No description provided for @pageCountDistribution.
  ///
  /// In es, this message translates to:
  /// **'Distribución por número de páginas'**
  String get pageCountDistribution;

  /// No description provided for @ratingDistribution.
  ///
  /// In es, this message translates to:
  /// **'Distribución por calificación'**
  String get ratingDistribution;

  /// No description provided for @averageDaysToFinish.
  ///
  /// In es, this message translates to:
  /// **'Días promedio para terminar'**
  String get averageDaysToFinish;

  /// No description provided for @fastestFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalización más rápida'**
  String get fastestFinish;

  /// No description provided for @mostPagesInDay.
  ///
  /// In es, this message translates to:
  /// **'Más páginas en un día'**
  String get mostPagesInDay;

  /// No description provided for @shortestBook.
  ///
  /// In es, this message translates to:
  /// **'Libro más corto'**
  String get shortestBook;

  /// No description provided for @readingSpeed.
  ///
  /// In es, this message translates to:
  /// **'Velocidad de lectura'**
  String get readingSpeed;

  /// No description provided for @averageRating.
  ///
  /// In es, this message translates to:
  /// **'Calificación promedio'**
  String get averageRating;

  /// No description provided for @abandonmentRate.
  ///
  /// In es, this message translates to:
  /// **'Tasa de abandono'**
  String get abandonmentRate;

  /// No description provided for @abandonedBooks.
  ///
  /// In es, this message translates to:
  /// **'Libros abandonados'**
  String get abandonedBooks;

  /// No description provided for @notEnoughData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos suficientes todavía.'**
  String get notEnoughData;

  /// No description provided for @manualBookSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ficha completa, portada y datos editoriales'**
  String get manualBookSubtitle;

  /// No description provided for @recommendationsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Populares y listas de ficción / no ficción'**
  String get recommendationsSubtitle;

  /// No description provided for @isbnNotFound.
  ///
  /// In es, this message translates to:
  /// **'Libro no encontrado ({isbn})'**
  String isbnNotFound(String isbn);

  /// No description provided for @noIsbnMatch.
  ///
  /// In es, this message translates to:
  /// **'No encontramos coincidencia automática para este código. Puedes reintentar o buscarlo manualmente en línea.'**
  String get noIsbnMatch;

  /// No description provided for @scannedBooksCount.
  ///
  /// In es, this message translates to:
  /// **'Escaneados en lote ({count})'**
  String scannedBooksCount(int count);

  /// No description provided for @desktopScannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Modo escritorio / lector USB'**
  String get desktopScannerTitle;

  /// No description provided for @desktopScannerDescription.
  ///
  /// In es, this message translates to:
  /// **'Escanea el código de barras con un lector USB o escribe el ISBN-10 / ISBN-13 y pulsa Enter.'**
  String get desktopScannerDescription;

  /// No description provided for @isbnCodeDigits.
  ///
  /// In es, this message translates to:
  /// **'Código ISBN (10 o 13 dígitos)'**
  String get isbnCodeDigits;

  /// No description provided for @flashlight.
  ///
  /// In es, this message translates to:
  /// **'Flash'**
  String get flashlight;

  /// No description provided for @searchLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get searchLanguage;

  /// No description provided for @yearRange.
  ///
  /// In es, this message translates to:
  /// **'Año {start}–{end}'**
  String yearRange(int start, int end);

  /// No description provided for @genre.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get genre;

  /// No description provided for @recentSearches.
  ///
  /// In es, this message translates to:
  /// **'Búsquedas recientes'**
  String get recentSearches;

  /// No description provided for @noOnlineResults.
  ///
  /// In es, this message translates to:
  /// **'No encontramos resultados con esos criterios.\nPrueba otro término o agrega el libro manualmente.'**
  String get noOnlineResults;

  /// No description provided for @searchFilters.
  ///
  /// In es, this message translates to:
  /// **'Filtros de búsqueda'**
  String get searchFilters;

  /// No description provided for @byLanguage.
  ///
  /// In es, this message translates to:
  /// **'Por idioma'**
  String get byLanguage;

  /// No description provided for @byGenre.
  ///
  /// In es, this message translates to:
  /// **'Por género'**
  String get byGenre;

  /// No description provided for @publicationYearRange.
  ///
  /// In es, this message translates to:
  /// **'Año de publicación: {start} – {end}'**
  String publicationYearRange(int start, int end);

  /// No description provided for @bookType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de libro'**
  String get bookType;

  /// No description provided for @search.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get search;

  /// No description provided for @inLibrary.
  ///
  /// In es, this message translates to:
  /// **'EN BIBLIOTECA'**
  String get inLibrary;

  /// No description provided for @addCopy.
  ///
  /// In es, this message translates to:
  /// **'Añadir copia'**
  String get addCopy;

  /// No description provided for @bookDetails.
  ///
  /// In es, this message translates to:
  /// **'Detalles del libro'**
  String get bookDetails;

  /// No description provided for @coverSelected.
  ///
  /// In es, this message translates to:
  /// **'Portada seleccionada'**
  String get coverSelected;

  /// No description provided for @coverFromFile.
  ///
  /// In es, this message translates to:
  /// **'Portada desde archivo'**
  String get coverFromFile;

  /// No description provided for @coverUrlOptional.
  ///
  /// In es, this message translates to:
  /// **'o URL de portada'**
  String get coverUrlOptional;

  /// No description provided for @titleRequired.
  ///
  /// In es, this message translates to:
  /// **'Título *'**
  String get titleRequired;

  /// No description provided for @enterTitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un título'**
  String get enterTitle;

  /// No description provided for @authorsSeparatedByCommaLabel.
  ///
  /// In es, this message translates to:
  /// **'Autor(es), separados por coma'**
  String get authorsSeparatedByCommaLabel;

  /// No description provided for @totalPages.
  ///
  /// In es, this message translates to:
  /// **'Total de páginas'**
  String get totalPages;

  /// No description provided for @startDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha inicio'**
  String get startDate;

  /// No description provided for @startDateValue.
  ///
  /// In es, this message translates to:
  /// **'Inicio: {date}'**
  String startDateValue(String date);

  /// No description provided for @endDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha fin'**
  String get endDate;

  /// No description provided for @endDateValue.
  ///
  /// In es, this message translates to:
  /// **'Fin: {date}'**
  String endDateValue(String date);

  /// No description provided for @tagsSeparatedByComma.
  ///
  /// In es, this message translates to:
  /// **'Etiquetas (separadas por coma)'**
  String get tagsSeparatedByComma;

  /// No description provided for @publicationDetails.
  ///
  /// In es, this message translates to:
  /// **'Datos editoriales'**
  String get publicationDetails;

  /// No description provided for @publicationDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de publicación'**
  String get publicationDate;

  /// No description provided for @exploreOfflineError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar recomendaciones sin conexión.'**
  String get exploreOfflineError;

  /// No description provided for @tabActivity.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get tabActivity;

  /// No description provided for @tabMilestones.
  ///
  /// In es, this message translates to:
  /// **'Hitos'**
  String get tabMilestones;

  /// No description provided for @tabBooks.
  ///
  /// In es, this message translates to:
  /// **'Libros'**
  String get tabBooks;

  /// No description provided for @tabHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get tabHistory;

  /// No description provided for @tabInsights.
  ///
  /// In es, this message translates to:
  /// **'Perspectivas'**
  String get tabInsights;

  /// No description provided for @monthlyPagesRead.
  ///
  /// In es, this message translates to:
  /// **'{count} páginas'**
  String monthlyPagesRead(int count);

  /// No description provided for @monthlySessionsStreak.
  ///
  /// In es, this message translates to:
  /// **'{sessions} sesiones · Racha actual: {days} días'**
  String monthlySessionsStreak(int sessions, int days);

  /// No description provided for @booksFinishedCount.
  ///
  /// In es, this message translates to:
  /// **'{count} libros terminados'**
  String booksFinishedCount(int count);

  /// No description provided for @pagesBestStreak.
  ///
  /// In es, this message translates to:
  /// **'{pages} páginas · Mejor racha: {days} días'**
  String pagesBestStreak(int pages, int days);

  /// No description provided for @shareSummaryText.
  ///
  /// In es, this message translates to:
  /// **'Readlog · {title}: {value} ({detail})'**
  String shareSummaryText(String title, String value, String detail);

  /// No description provided for @wishlistMetricNote.
  ///
  /// In es, this message translates to:
  /// **'Por defecto se excluye para mantener métricas reales de lectura.'**
  String get wishlistMetricNote;

  /// No description provided for @shelvesFilter.
  ///
  /// In es, this message translates to:
  /// **'Por estante'**
  String get shelvesFilter;

  /// No description provided for @formatFilter.
  ///
  /// In es, this message translates to:
  /// **'Por formato'**
  String get formatFilter;

  /// No description provided for @yearComparison.
  ///
  /// In es, this message translates to:
  /// **'Comparación con {year}: {current} pág. vs {previous} pág.'**
  String yearComparison(int year, int current, int previous);

  /// No description provided for @nextMilestone.
  ///
  /// In es, this message translates to:
  /// **'Próximo logro'**
  String get nextMilestone;

  /// No description provided for @milestoneLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {current}/{max}'**
  String milestoneLevel(int current, int max);

  /// No description provided for @milestoneCompleted.
  ///
  /// In es, this message translates to:
  /// **'Completado ({current} {unit})'**
  String milestoneCompleted(int current, String unit);

  /// No description provided for @daysCount.
  ///
  /// In es, this message translates to:
  /// **'{count} días'**
  String daysCount(int count);

  /// No description provided for @pagesCount.
  ///
  /// In es, this message translates to:
  /// **'{count} pág.'**
  String pagesCount(int count);

  /// No description provided for @recentlyAdded.
  ///
  /// In es, this message translates to:
  /// **'Agregados recientemente'**
  String get recentlyAdded;

  /// No description provided for @pagesPerHour.
  ///
  /// In es, this message translates to:
  /// **'{count} pág./h'**
  String pagesPerHour(String count);

  /// No description provided for @ratingStars.
  ///
  /// In es, this message translates to:
  /// **'{rating} ★'**
  String ratingStars(String rating);

  /// No description provided for @abandonedBooksSummary.
  ///
  /// In es, this message translates to:
  /// **'{abandoned} de {started}'**
  String abandonedBooksSummary(int abandoned, int started);

  /// No description provided for @daysCountFormatted.
  ///
  /// In es, this message translates to:
  /// **'{count} días'**
  String daysCountFormatted(String count);

  /// No description provided for @profileShareMessage.
  ///
  /// In es, this message translates to:
  /// **'Perfil lector de {name} ({username}) en Readlog: {books} libros terminados, {pages} páginas leídas, {days} días leídos.'**
  String profileShareMessage(
    String name,
    String username,
    int books,
    int pages,
    int days,
  );

  /// No description provided for @editProfile.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get editProfile;

  /// No description provided for @profileName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get profileName;

  /// No description provided for @profileUsername.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get profileUsername;

  /// No description provided for @profileBio.
  ///
  /// In es, this message translates to:
  /// **'Biografía'**
  String get profileBio;

  /// No description provided for @changeProfilePhoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get changeProfilePhoto;

  /// No description provided for @profileCardStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get profileCardStats;

  /// No description provided for @profileCardGoal.
  ///
  /// In es, this message translates to:
  /// **'Meta de lectura'**
  String get profileCardGoal;

  /// No description provided for @profileCardCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get profileCardCalendar;

  /// No description provided for @profileCardShelves.
  ///
  /// In es, this message translates to:
  /// **'Estantes'**
  String get profileCardShelves;

  /// No description provided for @profileCardReadingNow.
  ///
  /// In es, this message translates to:
  /// **'Leyendo ahora'**
  String get profileCardReadingNow;

  /// No description provided for @profileCardLibrarySummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen de lectura'**
  String get profileCardLibrarySummary;

  /// No description provided for @profileCardReadingIdentity.
  ///
  /// In es, this message translates to:
  /// **'Información rápida'**
  String get profileCardReadingIdentity;

  /// No description provided for @profileCardCustomShelf.
  ///
  /// In es, this message translates to:
  /// **'Estantería personalizada'**
  String get profileCardCustomShelf;

  /// No description provided for @profileCardQuoteOfDay.
  ///
  /// In es, this message translates to:
  /// **'Cita del día'**
  String get profileCardQuoteOfDay;

  /// No description provided for @profileCardFavoriteBooks.
  ///
  /// In es, this message translates to:
  /// **'Libros favoritos'**
  String get profileCardFavoriteBooks;

  /// No description provided for @librarySummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen de lectura'**
  String get librarySummaryTitle;

  /// No description provided for @summaryTotalBooks.
  ///
  /// In es, this message translates to:
  /// **'Total de libros'**
  String get summaryTotalBooks;

  /// No description provided for @summaryFinishedBooks.
  ///
  /// In es, this message translates to:
  /// **'Terminados'**
  String get summaryFinishedBooks;

  /// No description provided for @summaryTotalPages.
  ///
  /// In es, this message translates to:
  /// **'Páginas'**
  String get summaryTotalPages;

  /// No description provided for @summaryDaysRead.
  ///
  /// In es, this message translates to:
  /// **'Días leídos'**
  String get summaryDaysRead;

  /// No description provided for @summaryCurrentStreak.
  ///
  /// In es, this message translates to:
  /// **'Racha actual'**
  String get summaryCurrentStreak;

  /// No description provided for @summaryBestStreak.
  ///
  /// In es, this message translates to:
  /// **'Mejor racha'**
  String get summaryBestStreak;

  /// No description provided for @readingIdentityTitle.
  ///
  /// In es, this message translates to:
  /// **'Información rápida'**
  String get readingIdentityTitle;

  /// No description provided for @insufficientData.
  ///
  /// In es, this message translates to:
  /// **'Datos insuficientes'**
  String get insufficientData;

  /// No description provided for @bestReadingDay.
  ///
  /// In es, this message translates to:
  /// **'Mejor día de lectura'**
  String get bestReadingDay;

  /// No description provided for @averageSessionDuration.
  ///
  /// In es, this message translates to:
  /// **'Sesión promedio'**
  String get averageSessionDuration;

  /// No description provided for @notApplicable.
  ///
  /// In es, this message translates to:
  /// **'N/A'**
  String get notApplicable;

  /// No description provided for @pagesPerDay.
  ///
  /// In es, this message translates to:
  /// **'{pages} pág./día'**
  String pagesPerDay(int pages);

  /// No description provided for @hoursMinutes.
  ///
  /// In es, this message translates to:
  /// **'{hours}h {mins}min'**
  String hoursMinutes(int hours, int mins);

  /// No description provided for @minutesOnly.
  ///
  /// In es, this message translates to:
  /// **'{mins}min'**
  String minutesOnly(int mins);

  /// No description provided for @customShelfTitle.
  ///
  /// In es, this message translates to:
  /// **'Estantería personalizada'**
  String get customShelfTitle;

  /// No description provided for @quoteOfTheDayTitle.
  ///
  /// In es, this message translates to:
  /// **'Cita del día'**
  String get quoteOfTheDayTitle;

  /// No description provided for @favoriteBooksTitle.
  ///
  /// In es, this message translates to:
  /// **'Libros favoritos'**
  String get favoriteBooksTitle;

  /// No description provided for @profilePhotoError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo seleccionar la foto: {error}'**
  String profilePhotoError(String error);

  /// No description provided for @profileSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el perfil: {error}'**
  String profileSaveError(String error);

  /// No description provided for @summaryStatistics.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas resumidas'**
  String get summaryStatistics;

  /// No description provided for @booksReading.
  ///
  /// In es, this message translates to:
  /// **'Libros (lectura)'**
  String get booksReading;

  /// No description provided for @libraryTotalWishlist.
  ///
  /// In es, this message translates to:
  /// **'Total en biblioteca (incluyendo Lista de Deseos): {count}'**
  String libraryTotalWishlist(int count);

  /// No description provided for @goalEmptyDescription.
  ///
  /// In es, this message translates to:
  /// **'Define libros, páginas o tiempo para este año o mes.'**
  String get goalEmptyDescription;

  /// No description provided for @shelves.
  ///
  /// In es, this message translates to:
  /// **'Estantes'**
  String get shelves;

  /// No description provided for @readingNow.
  ///
  /// In es, this message translates to:
  /// **'Leyendo ahora'**
  String get readingNow;

  /// No description provided for @goalYear.
  ///
  /// In es, this message translates to:
  /// **'Meta {year}'**
  String goalYear(int year);

  /// No description provided for @goalCurrentProgress.
  ///
  /// In es, this message translates to:
  /// **'{current} / {target} {metric}'**
  String goalCurrentProgress(int current, int target, String metric);

  /// No description provided for @goalStartsInDays.
  ///
  /// In es, this message translates to:
  /// **'Comienza en {days} días'**
  String goalStartsInDays(int days);

  /// No description provided for @goalUntilDate.
  ///
  /// In es, this message translates to:
  /// **'Hasta {date}'**
  String goalUntilDate(String date);

  /// No description provided for @readingCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario de lectura'**
  String get readingCalendar;

  /// No description provided for @calendarOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones del calendario'**
  String get calendarOptions;

  /// No description provided for @calendarFirstDay.
  ///
  /// In es, this message translates to:
  /// **'Primer día de la semana'**
  String get calendarFirstDay;

  /// No description provided for @calendarAdjacentDays.
  ///
  /// In es, this message translates to:
  /// **'Mostrar días de meses adyacentes'**
  String get calendarAdjacentDays;

  /// No description provided for @calendarTimelineLines.
  ///
  /// In es, this message translates to:
  /// **'Mostrar líneas de cronología'**
  String get calendarTimelineLines;

  /// No description provided for @calendarTimelineSection.
  ///
  /// In es, this message translates to:
  /// **'Líneas de cronología de libros'**
  String get calendarTimelineSection;

  /// No description provided for @calendarTimelineAlways.
  ///
  /// In es, this message translates to:
  /// **'Siempre'**
  String get calendarTimelineAlways;

  /// No description provided for @calendarTimelineEmptyBooksOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo para libros sin entradas'**
  String get calendarTimelineEmptyBooksOnly;

  /// No description provided for @calendarTimelineNever.
  ///
  /// In es, this message translates to:
  /// **'Nunca'**
  String get calendarTimelineNever;

  /// No description provided for @calendarPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get calendarPreview;

  /// No description provided for @monday.
  ///
  /// In es, this message translates to:
  /// **'Lunes'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In es, this message translates to:
  /// **'Martes'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In es, this message translates to:
  /// **'Miércoles'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In es, this message translates to:
  /// **'Jueves'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In es, this message translates to:
  /// **'Viernes'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In es, this message translates to:
  /// **'Sábado'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In es, this message translates to:
  /// **'Domingo'**
  String get sunday;

  /// No description provided for @calendarSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron guardar las opciones: {error}'**
  String calendarSaveError(String error);

  /// No description provided for @pagesReadForYear.
  ///
  /// In es, this message translates to:
  /// **'Páginas leídas · {year}'**
  String pagesReadForYear(int year);

  /// No description provided for @viewCover.
  ///
  /// In es, this message translates to:
  /// **'Ver portada'**
  String get viewCover;

  /// No description provided for @view3dSpine.
  ///
  /// In es, this message translates to:
  /// **'Ver lomo 3D'**
  String get view3dSpine;

  /// No description provided for @themeMidnight.
  ///
  /// In es, this message translates to:
  /// **'Medianoche'**
  String get themeMidnight;

  /// No description provided for @themeObsidian.
  ///
  /// In es, this message translates to:
  /// **'Obsidiana cálida'**
  String get themeObsidian;

  /// No description provided for @themeForest.
  ///
  /// In es, this message translates to:
  /// **'Bosque nocturno'**
  String get themeForest;

  /// No description provided for @themePlum.
  ///
  /// In es, this message translates to:
  /// **'Ciruela profunda'**
  String get themePlum;

  /// No description provided for @themeParchment.
  ///
  /// In es, this message translates to:
  /// **'Pergamino claro'**
  String get themeParchment;

  /// No description provided for @themePaper.
  ///
  /// In es, this message translates to:
  /// **'Papel nórdico'**
  String get themePaper;

  /// No description provided for @themeCustom.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get themeCustom;

  /// No description provided for @themeUnknown.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get themeUnknown;

  /// No description provided for @searchIndexError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo buscar en la biblioteca: {error}'**
  String searchIndexError(String error);

  /// No description provided for @driveAvailablePlatforms.
  ///
  /// In es, this message translates to:
  /// **'La sincronización de Google Drive está disponible en Android, iOS y Windows.'**
  String get driveAvailablePlatforms;

  /// No description provided for @driveConnectError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar Google Drive: {error}'**
  String driveConnectError(String error);

  /// No description provided for @driveUnsupportedPlatform.
  ///
  /// In es, this message translates to:
  /// **'La sincronización de Google Drive no está configurada para esta plataforma.'**
  String get driveUnsupportedPlatform;

  /// No description provided for @configureGoogleDrive.
  ///
  /// In es, this message translates to:
  /// **'Configurar Google Drive'**
  String get configureGoogleDrive;

  /// No description provided for @desktopOAuthClientId.
  ///
  /// In es, this message translates to:
  /// **'OAuth Client ID para escritorio'**
  String get desktopOAuthClientId;

  /// No description provided for @googleClientIdHint.
  ///
  /// In es, this message translates to:
  /// **'...apps.googleusercontent.com'**
  String get googleClientIdHint;

  /// No description provided for @saveAndConnect.
  ///
  /// In es, this message translates to:
  /// **'Guardar y conectar'**
  String get saveAndConnect;

  /// No description provided for @googleBooks.
  ///
  /// In es, this message translates to:
  /// **'Google Books'**
  String get googleBooks;

  /// No description provided for @apiKeyOptional.
  ///
  /// In es, this message translates to:
  /// **'API key (opcional)'**
  String get apiKeyOptional;

  /// No description provided for @missingLocalImage.
  ///
  /// In es, this message translates to:
  /// **'No se encontró una imagen local para exportar.'**
  String get missingLocalImage;

  /// No description provided for @saveReadlogExport.
  ///
  /// In es, this message translates to:
  /// **'Guardar exportación de Readlog'**
  String get saveReadlogExport;

  /// No description provided for @createBackupError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear la copia: {error}'**
  String createBackupError(String error);

  /// No description provided for @cannotAccessSelectedFile.
  ///
  /// In es, this message translates to:
  /// **'No se pudo acceder al archivo seleccionado.'**
  String get cannotAccessSelectedFile;

  /// No description provided for @cannotReadSelectedFile.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el archivo seleccionado.'**
  String get cannotReadSelectedFile;

  /// No description provided for @invalidFileError.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es válido: {error}'**
  String invalidFileError(String error);

  /// No description provided for @importNamedFile.
  ///
  /// In es, this message translates to:
  /// **'Importar {name}'**
  String importNamedFile(String name);

  /// No description provided for @completeBackupDetails.
  ///
  /// In es, this message translates to:
  /// **'La copia contiene {books} libros, {sessions} sesiones, {quotes} citas/notas y el resto de tus datos y ajustes. Se fusionará por ID sin duplicar registros.'**
  String completeBackupDetails(int books, int sessions, int quotes);

  /// No description provided for @importBookCounts.
  ///
  /// In es, this message translates to:
  /// **'{books} libros nuevos y {duplicates} duplicados que se omitirán.'**
  String importBookCounts(int books, int duplicates);

  /// No description provided for @import.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get import;

  /// No description provided for @restoreBackupError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo restaurar la copia: {error}'**
  String restoreBackupError(String error);

  /// No description provided for @completeBackupRestored.
  ///
  /// In es, this message translates to:
  /// **'Copia completa de Readlog restaurada.'**
  String get completeBackupRestored;

  /// No description provided for @importResultSummary.
  ///
  /// In es, this message translates to:
  /// **'{name}: {added} agregados, {duplicates} duplicados omitidos.'**
  String importResultSummary(String name, int added, int duplicates);

  /// No description provided for @cannotAccessKoboFile.
  ///
  /// In es, this message translates to:
  /// **'No se pudo acceder al archivo de Kobo.'**
  String get cannotAccessKoboFile;

  /// No description provided for @koboImportSummary.
  ///
  /// In es, this message translates to:
  /// **'Kobo: {books} libros procesados, {quotes} citas y notas importadas.'**
  String koboImportSummary(int books, int quotes);

  /// No description provided for @koboImportError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo importar la base de Kobo: {error}'**
  String koboImportError(String error);

  /// No description provided for @configuration.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get configuration;

  /// No description provided for @synchronization.
  ///
  /// In es, this message translates to:
  /// **'Sincronización'**
  String get synchronization;

  /// No description provided for @driveNotConnected.
  ///
  /// In es, this message translates to:
  /// **'Google Drive no está conectado.'**
  String get driveNotConnected;

  /// No description provided for @driveAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta: {email}'**
  String driveAccount(String email);

  /// No description provided for @sync.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar'**
  String get sync;

  /// No description provided for @connect.
  ///
  /// In es, this message translates to:
  /// **'Conectar'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In es, this message translates to:
  /// **'Desconectar'**
  String get disconnect;

  /// No description provided for @exportLibrary.
  ///
  /// In es, this message translates to:
  /// **'Exportar biblioteca'**
  String get exportLibrary;

  /// No description provided for @exportLibraryDescription.
  ///
  /// In es, this message translates to:
  /// **'Elige qué incluir y guarda el ZIP.'**
  String get exportLibraryDescription;

  /// No description provided for @importKoboDatabase.
  ///
  /// In es, this message translates to:
  /// **'Importar base de Kobo'**
  String get importKoboDatabase;

  /// No description provided for @importKoboDescription.
  ///
  /// In es, this message translates to:
  /// **'Progreso, marcadores y anotaciones desde KoboReader.sqlite.'**
  String get importKoboDescription;

  /// No description provided for @exportSection.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get exportSection;

  /// No description provided for @importSection.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get importSection;

  /// No description provided for @exportContentsNote.
  ///
  /// In es, this message translates to:
  /// **'Por defecto se incluye todo; lo social no existe en Readlog. Si incluyes Lectura, los libros van siempre con ella.'**
  String get exportContentsNote;

  /// No description provided for @exportGroupBooks.
  ///
  /// In es, this message translates to:
  /// **'Libros e imágenes'**
  String get exportGroupBooks;

  /// No description provided for @exportGroupReading.
  ///
  /// In es, this message translates to:
  /// **'Lectura: sesiones, citas, notas y metas'**
  String get exportGroupReading;

  /// No description provided for @exportGroupLibrary.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca: estantes, géneros, etiquetas, series, compras y decoraciones'**
  String get exportGroupLibrary;

  /// No description provided for @exportGroupAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta: perfil y ajustes'**
  String get exportGroupAccount;

  /// No description provided for @importFromGoodreads.
  ///
  /// In es, this message translates to:
  /// **'Importar desde Goodreads'**
  String get importFromGoodreads;

  /// No description provided for @importFromStoryGraph.
  ///
  /// In es, this message translates to:
  /// **'Importar desde StoryGraph'**
  String get importFromStoryGraph;

  /// No description provided for @importFromBookmory.
  ///
  /// In es, this message translates to:
  /// **'Importar desde Bookmory'**
  String get importFromBookmory;

  /// No description provided for @importFromReadlog.
  ///
  /// In es, this message translates to:
  /// **'Importar copia de Readlog'**
  String get importFromReadlog;

  /// No description provided for @importGoodreadsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'CSV o ZIP de tu biblioteca de Goodreads'**
  String get importGoodreadsSubtitle;

  /// No description provided for @importStoryGraphSubtitle.
  ///
  /// In es, this message translates to:
  /// **'CSV de StoryGraph'**
  String get importStoryGraphSubtitle;

  /// No description provided for @importBookmorySubtitle.
  ///
  /// In es, this message translates to:
  /// **'CSV de Bookmory'**
  String get importBookmorySubtitle;

  /// No description provided for @importReadlogSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Copia completa readlog_export.zip'**
  String get importReadlogSubtitle;

  /// No description provided for @importInstructionsGoodreads.
  ///
  /// In es, this message translates to:
  /// **'En Goodreads ve a Configuración → Importar/Exportar y pulsa «Export Library». Descarga el ZIP y elige aquí el archivo (vale el ZIP o el CSV que contiene).'**
  String get importInstructionsGoodreads;

  /// No description provided for @importInstructionsStoryGraph.
  ///
  /// In es, this message translates to:
  /// **'En StoryGraph ve a Ajustes → Importar/Exportar y pulsa «Export data» para descargar tu CSV.'**
  String get importInstructionsStoryGraph;

  /// No description provided for @importInstructionsBookmory.
  ///
  /// In es, this message translates to:
  /// **'En Bookmory exporta tu biblioteca a CSV desde la opción de exportación de tu cuenta.'**
  String get importInstructionsBookmory;

  /// No description provided for @importInstructionsReadlog.
  ///
  /// In es, this message translates to:
  /// **'En la otra instalación de Readlog: Configuración → Importar y exportar → Exportar biblioteca. Elige el archivo readlog_export.zip.'**
  String get importInstructionsReadlog;

  /// No description provided for @selectFile.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar archivo'**
  String get selectFile;

  /// No description provided for @searchServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios de búsqueda'**
  String get searchServices;

  /// No description provided for @catalogKeys.
  ///
  /// In es, this message translates to:
  /// **'Claves de catálogos'**
  String get catalogKeys;

  /// No description provided for @googleBooksOptional.
  ///
  /// In es, this message translates to:
  /// **'Google Books (opcional).'**
  String get googleBooksOptional;

  /// No description provided for @theme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @searchSettings.
  ///
  /// In es, this message translates to:
  /// **'Buscar ajustes...'**
  String get searchSettings;

  /// No description provided for @clearSearch.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get clearSearch;

  /// No description provided for @customTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema personalizado (4 colores)'**
  String get customTheme;

  /// No description provided for @themeBackgroundColor.
  ///
  /// In es, this message translates to:
  /// **'Fondo'**
  String get themeBackgroundColor;

  /// No description provided for @themeSurfaceColor.
  ///
  /// In es, this message translates to:
  /// **'Superficie'**
  String get themeSurfaceColor;

  /// No description provided for @themeAccentColor.
  ///
  /// In es, this message translates to:
  /// **'Acento'**
  String get themeAccentColor;

  /// No description provided for @themeTextColor.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get themeTextColor;

  /// No description provided for @hexColor.
  ///
  /// In es, this message translates to:
  /// **'Color hexadecimal (RRGGBB o AARRGGBB)'**
  String get hexColor;

  /// No description provided for @invalidHexColor.
  ///
  /// In es, this message translates to:
  /// **'Introduce 6 u 8 dígitos hexadecimales.'**
  String get invalidHexColor;

  /// No description provided for @backgrounds.
  ///
  /// In es, this message translates to:
  /// **'Fondos'**
  String get backgrounds;

  /// No description provided for @backgroundPattern.
  ///
  /// In es, this message translates to:
  /// **'Estilo de fondo'**
  String get backgroundPattern;

  /// No description provided for @backgroundNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get backgroundNone;

  /// No description provided for @backgroundDots.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get backgroundDots;

  /// No description provided for @backgroundLines.
  ///
  /// In es, this message translates to:
  /// **'Líneas'**
  String get backgroundLines;

  /// No description provided for @backgroundPaper.
  ///
  /// In es, this message translates to:
  /// **'Papel cuadriculado'**
  String get backgroundPaper;

  /// No description provided for @settingsSectionLibrary.
  ///
  /// In es, this message translates to:
  /// **'BIBLIOTECA'**
  String get settingsSectionLibrary;

  /// No description provided for @settingsSectionDevices.
  ///
  /// In es, this message translates to:
  /// **'DISPOSITIVOS'**
  String get settingsSectionDevices;

  /// No description provided for @settingsSectionHelp.
  ///
  /// In es, this message translates to:
  /// **'AYUDA E INFORMACIÓN'**
  String get settingsSectionHelp;

  /// No description provided for @settingsSectionHelpSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Consejos, actualizaciones y legal'**
  String get settingsSectionHelpSubtitle;

  /// No description provided for @settingsThemeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Claro, oscuro o personalizado'**
  String get settingsThemeSubtitle;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsProfileDesign.
  ///
  /// In es, this message translates to:
  /// **'Diseño del perfil'**
  String get settingsProfileDesign;

  /// No description provided for @settingsProfileDesignSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas y estanterías'**
  String get settingsProfileDesignSubtitle;

  /// No description provided for @profileDesignChooseCards.
  ///
  /// In es, this message translates to:
  /// **'Elige tus tarjetas'**
  String get profileDesignChooseCards;

  /// No description provided for @profileDesignChooseCardsDescription.
  ///
  /// In es, this message translates to:
  /// **'Activa las tarjetas que quieres ver en tu perfil. Así se verán.'**
  String get profileDesignChooseCardsDescription;

  /// No description provided for @profileDesignShelfStyleTitle.
  ///
  /// In es, this message translates to:
  /// **'Vista de estantes del perfil'**
  String get profileDesignShelfStyleTitle;

  /// No description provided for @profileDesignShelfStyleDescription.
  ///
  /// In es, this message translates to:
  /// **'Cómo se muestran tus estantes en el widget Estanterías.'**
  String get profileDesignShelfStyleDescription;

  /// No description provided for @profileShelfStyleStandard.
  ///
  /// In es, this message translates to:
  /// **'Predeterminada'**
  String get profileShelfStyleStandard;

  /// No description provided for @profileShelfStyleMini.
  ///
  /// In es, this message translates to:
  /// **'Miniestantería'**
  String get profileShelfStyleMini;

  /// No description provided for @profileShelfStyleSpine.
  ///
  /// In es, this message translates to:
  /// **'Lomo'**
  String get profileShelfStyleSpine;

  /// No description provided for @profileDesignWidgetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Widgets y orden'**
  String get profileDesignWidgetsTitle;

  /// No description provided for @profileDesignWidgetsDescription.
  ///
  /// In es, this message translates to:
  /// **'Muestra u oculta cada widget y arrastra para cambiar el orden.'**
  String get profileDesignWidgetsDescription;

  /// No description provided for @profileDesignWidgetProfileCards.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas de perfil'**
  String get profileDesignWidgetProfileCards;

  /// No description provided for @profileDesignWidgetGoal.
  ///
  /// In es, this message translates to:
  /// **'Meta anual'**
  String get profileDesignWidgetGoal;

  /// No description provided for @profileDesignWidgetShelves.
  ///
  /// In es, this message translates to:
  /// **'Estanterías'**
  String get profileDesignWidgetShelves;

  /// No description provided for @profileDesignDragHandle.
  ///
  /// In es, this message translates to:
  /// **'Arrastrar para reordenar'**
  String get profileDesignDragHandle;

  /// No description provided for @profileDesignReset.
  ///
  /// In es, this message translates to:
  /// **'Restablecer valores predeterminados'**
  String get profileDesignReset;

  /// No description provided for @profileDesignResetDone.
  ///
  /// In es, this message translates to:
  /// **'Se restablecieron los valores predeterminados del perfil.'**
  String get profileDesignResetDone;

  /// No description provided for @profileDesignPreviewEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos para mostrar aquí.'**
  String get profileDesignPreviewEmpty;

  /// No description provided for @settingsCalendarDisplay.
  ///
  /// In es, this message translates to:
  /// **'Visualización del calendario'**
  String get settingsCalendarDisplay;

  /// No description provided for @settingsCalendarDisplaySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Líneas de cronología'**
  String get settingsCalendarDisplaySubtitle;

  /// No description provided for @settingsCoverColors.
  ///
  /// In es, this message translates to:
  /// **'Colores de portada'**
  String get settingsCoverColors;

  /// No description provided for @settingsCoverColorsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Anillo de colores'**
  String get settingsCoverColorsSubtitle;

  /// No description provided for @coverColorsExtract.
  ///
  /// In es, this message translates to:
  /// **'Extraer color de las portadas'**
  String get coverColorsExtract;

  /// No description provided for @coverColorsExtractHint.
  ///
  /// In es, this message translates to:
  /// **'Usa el color dominante de cada portada nueva'**
  String get coverColorsExtractHint;

  /// No description provided for @coverColorsAllDone.
  ///
  /// In es, this message translates to:
  /// **'Todos tus libros ya tienen colores'**
  String get coverColorsAllDone;

  /// No description provided for @coverColorsGenerate.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Generar colores (1 libro)} other{Generar colores ({count} libros)}}'**
  String coverColorsGenerate(int count);

  /// No description provided for @coverColorsGenerated.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No se pudo leer ninguna portada} =1{Color generado para 1 libro} other{Colores generados para {count} libros}}'**
  String coverColorsGenerated(int count);

  /// No description provided for @coverColorsRingTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu biblioteca en color'**
  String get coverColorsRingTitle;

  /// No description provided for @coverColorsRingHint.
  ///
  /// In es, this message translates to:
  /// **'Cada porción es un libro, según sus páginas. Toca o desliza por el anillo para explorar'**
  String get coverColorsRingHint;

  /// No description provided for @coverColorsPages.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 página} other{{count} páginas}}'**
  String coverColorsPages(int count);

  /// No description provided for @coverColorsOpenBook.
  ///
  /// In es, this message translates to:
  /// **'Ver libro'**
  String get coverColorsOpenBook;

  /// No description provided for @coverColorsToneWarm.
  ///
  /// In es, this message translates to:
  /// **'Tu tono predominante es cálido'**
  String get coverColorsToneWarm;

  /// No description provided for @coverColorsToneCold.
  ///
  /// In es, this message translates to:
  /// **'Tu tono predominante es frío'**
  String get coverColorsToneCold;

  /// No description provided for @coverColorsToneNeutral.
  ///
  /// In es, this message translates to:
  /// **'Tu tono predominante es neutro'**
  String get coverColorsToneNeutral;

  /// No description provided for @colorGroupRed.
  ///
  /// In es, this message translates to:
  /// **'Rojos'**
  String get colorGroupRed;

  /// No description provided for @colorGroupOrange.
  ///
  /// In es, this message translates to:
  /// **'Naranjas'**
  String get colorGroupOrange;

  /// No description provided for @colorGroupYellow.
  ///
  /// In es, this message translates to:
  /// **'Amarillos'**
  String get colorGroupYellow;

  /// No description provided for @colorGroupGreen.
  ///
  /// In es, this message translates to:
  /// **'Verdes'**
  String get colorGroupGreen;

  /// No description provided for @colorGroupBlue.
  ///
  /// In es, this message translates to:
  /// **'Azules'**
  String get colorGroupBlue;

  /// No description provided for @colorGroupPurple.
  ///
  /// In es, this message translates to:
  /// **'Morados'**
  String get colorGroupPurple;

  /// No description provided for @colorGroupPink.
  ///
  /// In es, this message translates to:
  /// **'Rosas'**
  String get colorGroupPink;

  /// No description provided for @colorGroupLight.
  ///
  /// In es, this message translates to:
  /// **'Claros'**
  String get colorGroupLight;

  /// No description provided for @colorGroupDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuros'**
  String get colorGroupDark;

  /// No description provided for @colorGroupGray.
  ///
  /// In es, this message translates to:
  /// **'Grises'**
  String get colorGroupGray;

  /// No description provided for @coverColorsTonePages.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{promedio de 1 página} other{promedio de {count} páginas}}'**
  String coverColorsTonePages(int count);

  /// No description provided for @coverColorsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Añade libros para ver el anillo'**
  String get coverColorsEmpty;

  /// No description provided for @coverColorsTotal.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 libro} other{{count} libros}}'**
  String coverColorsTotal(int count);

  /// No description provided for @settingsSeriesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ver todas las series'**
  String get settingsSeriesSubtitle;

  /// No description provided for @settingsSortLibrary.
  ///
  /// In es, this message translates to:
  /// **'Ordenar biblioteca'**
  String get settingsSortLibrary;

  /// No description provided for @settingsSortLibrarySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Alfabético, fecha, etc.'**
  String get settingsSortLibrarySubtitle;

  /// No description provided for @settingsReadingSpeedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'N páginas/hora'**
  String get settingsReadingSpeedSubtitle;

  /// No description provided for @readingSpeedPagesPerHour.
  ///
  /// In es, this message translates to:
  /// **'páginas por hora'**
  String get readingSpeedPagesPerHour;

  /// No description provided for @settingsSummaries.
  ///
  /// In es, this message translates to:
  /// **'Resúmenes'**
  String get settingsSummaries;

  /// No description provided for @settingsSummariesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Mensuales y anuales'**
  String get settingsSummariesSubtitle;

  /// No description provided for @settingsQuotesAndNotes.
  ///
  /// In es, this message translates to:
  /// **'Citas y notas'**
  String get settingsQuotesAndNotes;

  /// No description provided for @settingsQuotesAndNotesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Todas tus citas'**
  String get settingsQuotesAndNotesSubtitle;

  /// No description provided for @settingsPurchaseRecords.
  ///
  /// In es, this message translates to:
  /// **'Registros de compra'**
  String get settingsPurchaseRecords;

  /// No description provided for @settingsPurchaseRecordsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Precio y fecha'**
  String get settingsPurchaseRecordsSubtitle;

  /// No description provided for @settingsKoboSync.
  ///
  /// In es, this message translates to:
  /// **'Kobo Sync'**
  String get settingsKoboSync;

  /// No description provided for @settingsTips.
  ///
  /// In es, this message translates to:
  /// **'Consejos y tours'**
  String get settingsTips;

  /// No description provided for @settingsTipsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Guías rápidas'**
  String get settingsTipsSubtitle;

  /// No description provided for @settingsPreviousUpdates.
  ///
  /// In es, this message translates to:
  /// **'Actualizaciones anteriores'**
  String get settingsPreviousUpdates;

  /// No description provided for @settingsPreviousUpdatesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de cambios'**
  String get settingsPreviousUpdatesSubtitle;

  /// No description provided for @settingsSuggestions.
  ///
  /// In es, this message translates to:
  /// **'Sugerencias'**
  String get settingsSuggestions;

  /// No description provided for @settingsSuggestionsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Envía feedback'**
  String get settingsSuggestionsSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get settingsAbout;

  /// No description provided for @settingsAboutSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Versión y licencia'**
  String get settingsAboutSubtitle;

  /// No description provided for @settingsTerms.
  ///
  /// In es, this message translates to:
  /// **'Términos de uso'**
  String get settingsTerms;

  /// No description provided for @settingsTermsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Condiciones del servicio'**
  String get settingsTermsSubtitle;

  /// No description provided for @settingsPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tus datos y Drive'**
  String get settingsPrivacySubtitle;

  /// No description provided for @settingsLegacySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración completa (mientras se migran las pantallas)'**
  String get settingsLegacySubtitle;

  /// No description provided for @settingsAccountSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil, Drive y eliminar datos'**
  String get settingsAccountSubtitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios, batería y resumen mensual'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsRemindersEnabled.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios de lectura'**
  String get settingsRemindersEnabled;

  /// No description provided for @settingsRemindersEnabledSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Recibir avisos para continuar leyendo'**
  String get settingsRemindersEnabledSubtitle;

  /// No description provided for @settingsReminderDays.
  ///
  /// In es, this message translates to:
  /// **'DÍAS'**
  String get settingsReminderDays;

  /// No description provided for @settingsReminderTime.
  ///
  /// In es, this message translates to:
  /// **'HORA'**
  String get settingsReminderTime;

  /// No description provided for @settingsBatteryWarning.
  ///
  /// In es, this message translates to:
  /// **'Aviso de optimización de batería'**
  String get settingsBatteryWarning;

  /// No description provided for @settingsBatteryWarningSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Mostrado cuando activas recordatorios'**
  String get settingsBatteryWarningSubtitle;

  /// No description provided for @settingsBatteryOptimization.
  ///
  /// In es, this message translates to:
  /// **'Optimización de batería'**
  String get settingsBatteryOptimization;

  /// No description provided for @settingsBatteryOptimizationSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Permite que las notificaciones funcionen en segundo plano'**
  String get settingsBatteryOptimizationSubtitle;

  /// No description provided for @settingsMonthlySummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen mensual'**
  String get settingsMonthlySummary;

  /// No description provided for @settingsMonthlySummarySubtitle.
  ///
  /// In es, this message translates to:
  /// **'El día 1 de cada mes, si hubo actividad'**
  String get settingsMonthlySummarySubtitle;

  /// No description provided for @monthlySummaryNotificationTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu resumen del mes'**
  String get monthlySummaryNotificationTitle;

  /// No description provided for @monthlySummaryNotificationBody.
  ///
  /// In es, this message translates to:
  /// **'Mira cómo fue tu lectura el mes pasado.'**
  String get monthlySummaryNotificationBody;

  /// No description provided for @notificationsNotAvailable.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones no disponibles'**
  String get notificationsNotAvailable;

  /// No description provided for @notificationsAndroidOnly.
  ///
  /// In es, this message translates to:
  /// **'Esta función solo está disponible en Android'**
  String get notificationsAndroidOnly;

  /// No description provided for @notificationsPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Permiso de notificaciones denegado'**
  String get notificationsPermissionDenied;

  /// No description provided for @batterySettingsError.
  ///
  /// In es, this message translates to:
  /// **'Error al abrir ajustes de batería'**
  String get batterySettingsError;

  /// No description provided for @settingsSaved.
  ///
  /// In es, this message translates to:
  /// **'Ajustes guardados'**
  String get settingsSaved;

  /// No description provided for @settingsAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get settingsAccount;

  /// No description provided for @settingsAccountName.
  ///
  /// In es, this message translates to:
  /// **'NOMBRE'**
  String get settingsAccountName;

  /// No description provided for @settingsAccountNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get settingsAccountNameLabel;

  /// No description provided for @settingsAccountUsername.
  ///
  /// In es, this message translates to:
  /// **'USUARIO'**
  String get settingsAccountUsername;

  /// No description provided for @settingsAccountUsernameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de usuario'**
  String get settingsAccountUsernameLabel;

  /// No description provided for @settingsAccountBio.
  ///
  /// In es, this message translates to:
  /// **'BIOGRAFÍA'**
  String get settingsAccountBio;

  /// No description provided for @settingsAccountBioLabel.
  ///
  /// In es, this message translates to:
  /// **'Biografía (opcional)'**
  String get settingsAccountBioLabel;

  /// No description provided for @settingsAccountInfo.
  ///
  /// In es, this message translates to:
  /// **'INFORMACIÓN DE CUENTA'**
  String get settingsAccountInfo;

  /// No description provided for @settingsAccountEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get settingsAccountEmail;

  /// No description provided for @settingsAccountEmailNotConnected.
  ///
  /// In es, this message translates to:
  /// **'No conectado'**
  String get settingsAccountEmailNotConnected;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar sesión? Tus datos locales quedarán intactos.'**
  String get signOutConfirm;

  /// No description provided for @signOutDescription.
  ///
  /// In es, this message translates to:
  /// **'Desconecta Google Drive (tus datos locales quedan)'**
  String get signOutDescription;

  /// No description provided for @signedOut.
  ///
  /// In es, this message translates to:
  /// **'Sesión cerrada'**
  String get signedOut;

  /// No description provided for @deleteAccount.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get deleteAccount;

  /// No description provided for @deleteAccountExportWarning.
  ///
  /// In es, this message translates to:
  /// **'Por seguridad, exporta primero tus datos antes de eliminar tu cuenta.'**
  String get deleteAccountExportWarning;

  /// No description provided for @deleteAccountTypeToConfirm.
  ///
  /// In es, this message translates to:
  /// **'Escribe \'eliminar\' para confirmar.'**
  String get deleteAccountTypeToConfirm;

  /// No description provided for @deleteAccountConfirmWord.
  ///
  /// In es, this message translates to:
  /// **'eliminar'**
  String get deleteAccountConfirmWord;

  /// No description provided for @deleteAccountDrive.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta y datos de Drive'**
  String get deleteAccountDrive;

  /// No description provided for @deleteAccountDriveWarning.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar también la copia de tu biblioteca en Google Drive? Si la conservas, se cerrará la sesión de Drive para que no se restaure sola.'**
  String get deleteAccountDriveWarning;

  /// No description provided for @accountDeleted.
  ///
  /// In es, this message translates to:
  /// **'Cuenta eliminada'**
  String get accountDeleted;

  /// No description provided for @deleteAccountError.
  ///
  /// In es, this message translates to:
  /// **'Error al eliminar cuenta'**
  String get deleteAccountError;

  /// No description provided for @profileSaved.
  ///
  /// In es, this message translates to:
  /// **'Perfil guardado'**
  String get profileSaved;

  /// No description provided for @driveDisconnected.
  ///
  /// In es, this message translates to:
  /// **'Drive desconectado'**
  String get driveDisconnected;

  /// No description provided for @driveDisconnectConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Desconectar Google Drive? Tus datos locales quedarán intactos.'**
  String get driveDisconnectConfirm;

  /// No description provided for @readingSpeedAdjustment.
  ///
  /// In es, this message translates to:
  /// **'Ajuste fino (10–120 pág./h)'**
  String get readingSpeedAdjustment;

  /// No description provided for @pastSummaries.
  ///
  /// In es, this message translates to:
  /// **'Resúmenes anteriores'**
  String get pastSummaries;

  /// No description provided for @pastSummariesMonths.
  ///
  /// In es, this message translates to:
  /// **'Meses'**
  String get pastSummariesMonths;

  /// No description provided for @pastSummariesYears.
  ///
  /// In es, this message translates to:
  /// **'Años'**
  String get pastSummariesYears;

  /// No description provided for @pastSummariesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay meses ni años anteriores con actividad'**
  String get pastSummariesEmpty;

  /// No description provided for @pastMonthDetail.
  ///
  /// In es, this message translates to:
  /// **'{sessions} sesiones · {books} libros terminados'**
  String pastMonthDetail(String sessions, String books);

  /// No description provided for @readingSpeedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{pages} páginas/h · {minutes} min/página'**
  String readingSpeedSubtitle(String pages, String minutes);

  /// No description provided for @manageLibraryData.
  ///
  /// In es, this message translates to:
  /// **'Gestionar estantes y catálogos'**
  String get manageLibraryData;

  /// No description provided for @libraryCatalogsTitle.
  ///
  /// In es, this message translates to:
  /// **'Estantes y catálogos'**
  String get libraryCatalogsTitle;

  /// No description provided for @shelvesTab.
  ///
  /// In es, this message translates to:
  /// **'Estantes'**
  String get shelvesTab;

  /// No description provided for @genresTab.
  ///
  /// In es, this message translates to:
  /// **'Géneros'**
  String get genresTab;

  /// No description provided for @tagsTab.
  ///
  /// In es, this message translates to:
  /// **'Etiquetas'**
  String get tagsTab;

  /// No description provided for @newGenreName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del género'**
  String get newGenreName;

  /// No description provided for @newTagName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la etiqueta'**
  String get newTagName;

  /// No description provided for @renameShelfTitle.
  ///
  /// In es, this message translates to:
  /// **'Renombrar estante'**
  String get renameShelfTitle;

  /// No description provided for @renameGenreTitle.
  ///
  /// In es, this message translates to:
  /// **'Renombrar género'**
  String get renameGenreTitle;

  /// No description provided for @renameTagTitle.
  ///
  /// In es, this message translates to:
  /// **'Renombrar etiqueta'**
  String get renameTagTitle;

  /// No description provided for @renameAction.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get renameAction;

  /// No description provided for @shelfHiddenStatus.
  ///
  /// In es, this message translates to:
  /// **'Oculto'**
  String get shelfHiddenStatus;

  /// No description provided for @hideShelf.
  ///
  /// In es, this message translates to:
  /// **'Ocultar estante'**
  String get hideShelf;

  /// No description provided for @showShelf.
  ///
  /// In es, this message translates to:
  /// **'Mostrar estante'**
  String get showShelf;

  /// No description provided for @deleteShelfConfirmation.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\"? {count, plural, =0{No contiene libros.} one{Su único libro se moverá a \"Por Leer\".} other{Sus # libros se moverán a \"Por Leer\".}}'**
  String deleteShelfConfirmation(String name, int count);

  /// No description provided for @deleteCatalogConfirmation.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{name}\"? {count, plural, =0{No está asignado a ningún libro.} one{Se quitará de un libro.} other{Se quitará de # libros.}}'**
  String deleteCatalogConfirmation(String name, int count);

  /// No description provided for @personalReview.
  ///
  /// In es, this message translates to:
  /// **'Reseña personal'**
  String get personalReview;

  /// No description provided for @chaptersTotalOptional.
  ///
  /// In es, this message translates to:
  /// **'Capítulos totales (opcional)'**
  String get chaptersTotalOptional;

  /// No description provided for @chaptersReadOptional.
  ///
  /// In es, this message translates to:
  /// **'Capítulos leídos (opcional)'**
  String get chaptersReadOptional;

  /// No description provided for @chaptersTotalCount.
  ///
  /// In es, this message translates to:
  /// **'Capítulos totales: {count}'**
  String chaptersTotalCount(int count);

  /// No description provided for @chaptersRead.
  ///
  /// In es, this message translates to:
  /// **'Capítulos leídos'**
  String get chaptersRead;

  /// No description provided for @chapterCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{0 capítulos} one{1 capítulo} other{# capítulos}}'**
  String chapterCount(int count);

  /// No description provided for @chapterCountMustBePositive.
  ///
  /// In es, this message translates to:
  /// **'El total de capítulos debe ser un número mayor que cero.'**
  String get chapterCountMustBePositive;

  /// No description provided for @chaptersReadMustBeNonNegative.
  ///
  /// In es, this message translates to:
  /// **'Los capítulos leídos deben ser cero o más.'**
  String get chaptersReadMustBeNonNegative;

  /// No description provided for @tidyLibraryTitle.
  ///
  /// In es, this message translates to:
  /// **'Ordenar y limpiar biblioteca'**
  String get tidyLibraryTitle;

  /// No description provided for @tidyLibraryIntro.
  ///
  /// In es, this message translates to:
  /// **'Revisa los autores y géneros parecidos y unifícalos. Verás los cambios antes de aplicarlos y podrás deshacerlos.'**
  String get tidyLibraryIntro;

  /// No description provided for @tidyLibraryEmpty.
  ///
  /// In es, this message translates to:
  /// **'No encontramos autores ni géneros para unificar.'**
  String get tidyLibraryEmpty;

  /// No description provided for @tidyKindAuthor.
  ///
  /// In es, this message translates to:
  /// **'Autor'**
  String get tidyKindAuthor;

  /// No description provided for @tidyKindGenre.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get tidyKindGenre;

  /// No description provided for @tidyAffectedBooks.
  ///
  /// In es, this message translates to:
  /// **'Libros afectados: {count}'**
  String tidyAffectedBooks(int count);

  /// No description provided for @tidyApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar cambios ({count})'**
  String tidyApply(int count);

  /// No description provided for @tidyConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Aplicar los cambios?'**
  String get tidyConfirmTitle;

  /// No description provided for @tidyConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se actualizarán los libros de las sugerencias marcadas. Podrás deshacerlo desde esta pantalla.'**
  String get tidyConfirmBody;

  /// No description provided for @tidyApplied.
  ///
  /// In es, this message translates to:
  /// **'Libros actualizados: {count}'**
  String tidyApplied(int count);

  /// No description provided for @tidyUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get tidyUndo;

  /// No description provided for @tidyUndone.
  ///
  /// In es, this message translates to:
  /// **'Cambios deshechos.'**
  String get tidyUndone;

  /// No description provided for @tidyLibraryMenu.
  ///
  /// In es, this message translates to:
  /// **'Ordenar y limpiar biblioteca'**
  String get tidyLibraryMenu;

  /// No description provided for @isbnInvalid.
  ///
  /// In es, this message translates to:
  /// **'El código {isbn} no es un ISBN válido. Revisa los dígitos.'**
  String isbnInvalid(String isbn);

  /// No description provided for @readingReminders.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios de lectura'**
  String get readingReminders;

  /// No description provided for @readingRemindersDescription.
  ///
  /// In es, this message translates to:
  /// **'Recibe un aviso diario para continuar tu lectura.'**
  String get readingRemindersDescription;

  /// No description provided for @readingReminderTime.
  ///
  /// In es, this message translates to:
  /// **'Hora del recordatorio'**
  String get readingReminderTime;

  /// No description provided for @readingReminderPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Permite las notificaciones para activar los recordatorios.'**
  String get readingReminderPermissionDenied;

  /// No description provided for @readingReminderNotificationTitle.
  ///
  /// In es, this message translates to:
  /// **'Hora de leer'**
  String get readingReminderNotificationTitle;

  /// No description provided for @readingReminderNotificationBody.
  ///
  /// In es, this message translates to:
  /// **'Dedica unos minutos a tu libro de hoy.'**
  String get readingReminderNotificationBody;

  /// No description provided for @reminderBatteryTitle.
  ///
  /// In es, this message translates to:
  /// **'Optimización de batería'**
  String get reminderBatteryTitle;

  /// No description provided for @reminderBatteryMessage.
  ///
  /// In es, this message translates to:
  /// **'Para que los recordatorios lleguen puntuales, desactiva la optimización de batería de Readlog en los ajustes de Android.'**
  String get reminderBatteryMessage;

  /// No description provided for @reminderBatteryOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get reminderBatteryOpenSettings;

  /// No description provided for @reminderBatteryDismiss.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get reminderBatteryDismiss;

  /// No description provided for @desktopOAuthClientSecret.
  ///
  /// In es, this message translates to:
  /// **'Secreto de cliente (déjalo vacío si ya está guardado)'**
  String get desktopOAuthClientSecret;

  /// No description provided for @bookshelfSettings.
  ///
  /// In es, this message translates to:
  /// **'Estantería'**
  String get bookshelfSettings;

  /// No description provided for @shelfWoodLabel.
  ///
  /// In es, this message translates to:
  /// **'Madera de la estantería'**
  String get shelfWoodLabel;

  /// No description provided for @shelfLightingLabel.
  ///
  /// In es, this message translates to:
  /// **'Luz de la estantería'**
  String get shelfLightingLabel;

  /// No description provided for @shelfLightingNone.
  ///
  /// In es, this message translates to:
  /// **'Sin luz'**
  String get shelfLightingNone;

  /// No description provided for @shelfLightingWarm.
  ///
  /// In es, this message translates to:
  /// **'Luz cálida'**
  String get shelfLightingWarm;

  /// No description provided for @shelfLightingCool.
  ///
  /// In es, this message translates to:
  /// **'Luz fría'**
  String get shelfLightingCool;

  /// No description provided for @shelfLightingSpotlight.
  ///
  /// In es, this message translates to:
  /// **'Foco suave'**
  String get shelfLightingSpotlight;

  /// No description provided for @shelfWallLabel.
  ///
  /// In es, this message translates to:
  /// **'Fondo de pared'**
  String get shelfWallLabel;

  /// No description provided for @shelfWallNone.
  ///
  /// In es, this message translates to:
  /// **'Del tema'**
  String get shelfWallNone;

  /// No description provided for @shelfWallPlaster.
  ///
  /// In es, this message translates to:
  /// **'Estuco suave'**
  String get shelfWallPlaster;

  /// No description provided for @shelfWallWoodPanel.
  ///
  /// In es, this message translates to:
  /// **'Panel de madera'**
  String get shelfWallWoodPanel;

  /// No description provided for @shelfWallBrick.
  ///
  /// In es, this message translates to:
  /// **'Ladrillo sutil'**
  String get shelfWallBrick;

  /// No description provided for @shelfWallClassic.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca clásica'**
  String get shelfWallClassic;

  /// No description provided for @shelfPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get shelfPreview;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get settingsSectionAccount;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsSectionReading.
  ///
  /// In es, this message translates to:
  /// **'Lectura'**
  String get settingsSectionReading;

  /// No description provided for @importExport.
  ///
  /// In es, this message translates to:
  /// **'Importar y exportar'**
  String get importExport;

  /// No description provided for @importExportSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad, CSV, ZIP y Kobo'**
  String get importExportSubtitle;

  /// No description provided for @settingsKeywordsSync.
  ///
  /// In es, this message translates to:
  /// **'drive google nube copia respaldo cuenta sincronizar conectar desconectar'**
  String get settingsKeywordsSync;

  /// No description provided for @settingsKeywordsReminders.
  ///
  /// In es, this message translates to:
  /// **'recordatorios notificaciones avisos alarma hora dias'**
  String get settingsKeywordsReminders;

  /// No description provided for @settingsKeywordsTheme.
  ///
  /// In es, this message translates to:
  /// **'tema colores oscuro claro modo personalizado acento'**
  String get settingsKeywordsTheme;

  /// No description provided for @settingsKeywordsBackground.
  ///
  /// In es, this message translates to:
  /// **'fondo patron puntos lineas papel'**
  String get settingsKeywordsBackground;

  /// No description provided for @settingsKeywordsShelf.
  ///
  /// In es, this message translates to:
  /// **'estanteria estante repisa madera luz pared portada lomo lista altura espaciado indicadores'**
  String get settingsKeywordsShelf;

  /// No description provided for @settingsKeywordsImportExport.
  ///
  /// In es, this message translates to:
  /// **'exportar importar csv zip kobo goodreads storygraph bookmory copia respaldo'**
  String get settingsKeywordsImportExport;

  /// No description provided for @settingsKeywordsCatalogKeys.
  ///
  /// In es, this message translates to:
  /// **'api clave claves google books catalogo busqueda libros'**
  String get settingsKeywordsCatalogKeys;

  /// No description provided for @settingsKeywordsReadingSpeed.
  ///
  /// In es, this message translates to:
  /// **'velocidad ritmo paginas hora minutos lectura'**
  String get settingsKeywordsReadingSpeed;

  /// No description provided for @settingsNoResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados para «{query}»'**
  String settingsNoResults(String query);

  /// No description provided for @settingsVersion.
  ///
  /// In es, this message translates to:
  /// **'Readlog v{version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente: esta pantalla se construye en su tarea correspondiente.'**
  String get settingsComingSoon;

  /// No description provided for @koboSyncImportOnlyTitle.
  ///
  /// In es, this message translates to:
  /// **'Importación desde Kobo'**
  String get koboSyncImportOnlyTitle;

  /// No description provided for @koboSyncImportOnlyDescription.
  ///
  /// In es, this message translates to:
  /// **'La sincronización continua bidireccional con Kobo no es viable sin modificar el dispositivo. Esta pantalla permite importar datos de lectura desde KoboReader.sqlite.'**
  String get koboSyncImportOnlyDescription;

  /// No description provided for @koboSyncStepsTitle.
  ///
  /// In es, this message translates to:
  /// **'Pasos para importar desde Kobo'**
  String get koboSyncStepsTitle;

  /// No description provided for @koboSyncStep1.
  ///
  /// In es, this message translates to:
  /// **'Conecta tu lector Kobo a tu PC mediante USB.'**
  String get koboSyncStep1;

  /// No description provided for @koboSyncStep2.
  ///
  /// In es, this message translates to:
  /// **'Abre el lector en tu PC y copia el archivo KoboReader.sqlite (ubicado en .kobo/KoboReader.sqlite) a una carpeta de tu PC.'**
  String get koboSyncStep2;

  /// No description provided for @koboSyncStep3.
  ///
  /// In es, this message translates to:
  /// **'Expulsa el lector de forma segura y desconéctalo del PC.'**
  String get koboSyncStep3;

  /// No description provided for @koboSyncStep4.
  ///
  /// In es, this message translates to:
  /// **'Usa el botón de abajo para seleccionar el archivo e importar tus datos.'**
  String get koboSyncStep4;

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Readlog'**
  String get appName;

  /// No description provided for @appDescription.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca personal, seguimiento de lectura, metas y estadísticas.'**
  String get appDescription;

  /// No description provided for @licenses.
  ///
  /// In es, this message translates to:
  /// **'Licencias'**
  String get licenses;

  /// No description provided for @deleteAccountContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get deleteAccountContinue;

  /// No description provided for @deleteAccountKeepDriveCopy.
  ///
  /// In es, this message translates to:
  /// **'Conservar copia'**
  String get deleteAccountKeepDriveCopy;

  /// No description provided for @deleteAccountDriveError.
  ///
  /// In es, this message translates to:
  /// **'Tus datos locales se borraron, pero no se pudo borrar la copia de Drive.'**
  String get deleteAccountDriveError;

  /// No description provided for @themeAndColors.
  ///
  /// In es, this message translates to:
  /// **'Tema y colores'**
  String get themeAndColors;

  /// No description provided for @themesTab.
  ///
  /// In es, this message translates to:
  /// **'Temas'**
  String get themesTab;

  /// No description provided for @backgroundTab.
  ///
  /// In es, this message translates to:
  /// **'Fondo'**
  String get backgroundTab;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @customThemeName.
  ///
  /// In es, this message translates to:
  /// **'Tema propio {n}'**
  String customThemeName(int n);

  /// No description provided for @createCustomTheme.
  ///
  /// In es, this message translates to:
  /// **'Crear tema propio'**
  String get createCustomTheme;

  /// No description provided for @editCustomTheme.
  ///
  /// In es, this message translates to:
  /// **'Editar tema'**
  String get editCustomTheme;

  /// No description provided for @deleteCustomTheme.
  ///
  /// In es, this message translates to:
  /// **'Eliminar tema'**
  String get deleteCustomTheme;

  /// No description provided for @deleteCustomThemeConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este tema propio? Si está en uso, se volverá al tema Medianoche.'**
  String get deleteCustomThemeConfirm;

  /// No description provided for @customThemeLimit.
  ///
  /// In es, this message translates to:
  /// **'Máximo 3 temas propios.'**
  String get customThemeLimit;

  /// No description provided for @backgroundYourPhoto.
  ///
  /// In es, this message translates to:
  /// **'Tu foto'**
  String get backgroundYourPhoto;

  /// No description provided for @backgroundPickPhoto.
  ///
  /// In es, this message translates to:
  /// **'Elegir foto'**
  String get backgroundPickPhoto;

  /// No description provided for @backgroundChangePhoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get backgroundChangePhoto;

  /// No description provided for @backgroundPhotoError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar la foto: {error}'**
  String backgroundPhotoError(String error);

  /// No description provided for @backgroundImageArcos.
  ///
  /// In es, this message translates to:
  /// **'Arcos'**
  String get backgroundImageArcos;

  /// No description provided for @backgroundImageAurora.
  ///
  /// In es, this message translates to:
  /// **'Aurora'**
  String get backgroundImageAurora;

  /// No description provided for @backgroundImageBauhaus.
  ///
  /// In es, this message translates to:
  /// **'Bauhaus'**
  String get backgroundImageBauhaus;

  /// No description provided for @backgroundImageBibliotecaNogal.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca de nogal'**
  String get backgroundImageBibliotecaNogal;

  /// No description provided for @backgroundImageBokeh.
  ///
  /// In es, this message translates to:
  /// **'Bokeh'**
  String get backgroundImageBokeh;

  /// No description provided for @backgroundImageBotanico.
  ///
  /// In es, this message translates to:
  /// **'Botánico'**
  String get backgroundImageBotanico;

  /// No description provided for @backgroundImageConfeti.
  ///
  /// In es, this message translates to:
  /// **'Confeti'**
  String get backgroundImageConfeti;

  /// No description provided for @backgroundImageCosmos.
  ///
  /// In es, this message translates to:
  /// **'Cosmos'**
  String get backgroundImageCosmos;

  /// No description provided for @backgroundImageCuadricula.
  ///
  /// In es, this message translates to:
  /// **'Cuadrícula'**
  String get backgroundImageCuadricula;

  /// No description provided for @backgroundImageCurvasNivel.
  ///
  /// In es, this message translates to:
  /// **'Curvas de nivel'**
  String get backgroundImageCurvasNivel;

  /// No description provided for @backgroundImageDamero.
  ///
  /// In es, this message translates to:
  /// **'Damero'**
  String get backgroundImageDamero;

  /// No description provided for @backgroundImageEspectro.
  ///
  /// In es, this message translates to:
  /// **'Espectro'**
  String get backgroundImageEspectro;

  /// No description provided for @backgroundImageEspiga.
  ///
  /// In es, this message translates to:
  /// **'Espiga'**
  String get backgroundImageEspiga;

  /// No description provided for @backgroundImageEstanteriaRoble.
  ///
  /// In es, this message translates to:
  /// **'Estantería de roble'**
  String get backgroundImageEstanteriaRoble;

  /// No description provided for @backgroundImageFlujo.
  ///
  /// In es, this message translates to:
  /// **'Flujo'**
  String get backgroundImageFlujo;

  /// No description provided for @backgroundImageIsometrico.
  ///
  /// In es, this message translates to:
  /// **'Isométrico'**
  String get backgroundImageIsometrico;

  /// No description provided for @backgroundImageMarmoleado.
  ///
  /// In es, this message translates to:
  /// **'Marmoleado'**
  String get backgroundImageMarmoleado;

  /// No description provided for @backgroundImagePapel.
  ///
  /// In es, this message translates to:
  /// **'Papel (textura)'**
  String get backgroundImagePapel;

  /// No description provided for @backgroundImageParedLadrillo.
  ///
  /// In es, this message translates to:
  /// **'Pared de ladrillo'**
  String get backgroundImageParedLadrillo;

  /// No description provided for @backgroundImageParedYeso.
  ///
  /// In es, this message translates to:
  /// **'Pared de yeso'**
  String get backgroundImageParedYeso;

  /// No description provided for @backgroundImagePergamino.
  ///
  /// In es, this message translates to:
  /// **'Pergamino'**
  String get backgroundImagePergamino;

  /// No description provided for @backgroundImagePuntos.
  ///
  /// In es, this message translates to:
  /// **'Puntos (textura)'**
  String get backgroundImagePuntos;

  /// No description provided for @backgroundImageResplandor.
  ///
  /// In es, this message translates to:
  /// **'Resplandor'**
  String get backgroundImageResplandor;

  /// No description provided for @backgroundImageSemitono.
  ///
  /// In es, this message translates to:
  /// **'Semitono'**
  String get backgroundImageSemitono;

  /// No description provided for @backgroundImageSemitono2.
  ///
  /// In es, this message translates to:
  /// **'Semitono 2'**
  String get backgroundImageSemitono2;

  /// No description provided for @backgroundImageTejido.
  ///
  /// In es, this message translates to:
  /// **'Tejido'**
  String get backgroundImageTejido;

  /// No description provided for @backgroundImageTerrazo.
  ///
  /// In es, this message translates to:
  /// **'Terrazo'**
  String get backgroundImageTerrazo;

  /// No description provided for @settingsHomeWidgets.
  ///
  /// In es, this message translates to:
  /// **'Widgets de la pantalla de inicio'**
  String get settingsHomeWidgets;

  /// No description provided for @settingsHomeWidgetsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Estantería, cita, temporizador y más'**
  String get settingsHomeWidgetsSubtitle;

  /// No description provided for @widgetAddInstructions.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsado un hueco de la pantalla de inicio, toca «Widgets», busca Readlog y arrastra el que quieras. Se actualizan al usar la app.'**
  String get widgetAddInstructions;

  /// No description provided for @widgetShelfName.
  ///
  /// In es, this message translates to:
  /// **'Estantería'**
  String get widgetShelfName;

  /// No description provided for @widgetShelfHelp.
  ///
  /// In es, this message translates to:
  /// **'Portadas de tus lecturas actuales o recientes.'**
  String get widgetShelfHelp;

  /// No description provided for @widgetQuoteHelp.
  ///
  /// In es, this message translates to:
  /// **'Tu cita del perfil o, si no hay, una de tus citas guardadas cada día.'**
  String get widgetQuoteHelp;

  /// No description provided for @widgetTimerName.
  ///
  /// In es, this message translates to:
  /// **'Temporizador'**
  String get widgetTimerName;

  /// No description provided for @widgetTimerHelp.
  ///
  /// In es, this message translates to:
  /// **'Abre tu libro actual con el temporizador en marcha.'**
  String get widgetTimerHelp;

  /// No description provided for @widgetProgressName.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get widgetProgressName;

  /// No description provided for @widgetProgressHelp.
  ///
  /// In es, this message translates to:
  /// **'Avance del libro que estás leyendo.'**
  String get widgetProgressHelp;

  /// No description provided for @widgetGoalName.
  ///
  /// In es, this message translates to:
  /// **'Meta de lectura'**
  String get widgetGoalName;

  /// No description provided for @widgetGoalHelp.
  ///
  /// In es, this message translates to:
  /// **'Tu meta activa, con prioridad para la fijada en el perfil.'**
  String get widgetGoalHelp;

  /// No description provided for @widgetStreakName.
  ///
  /// In es, this message translates to:
  /// **'Racha'**
  String get widgetStreakName;

  /// No description provided for @widgetStreakHelp.
  ///
  /// In es, this message translates to:
  /// **'Días seguidos leyendo.'**
  String get widgetStreakHelp;

  /// No description provided for @widgetCalendarName.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get widgetCalendarName;

  /// No description provided for @widgetCalendarHelp.
  ///
  /// In es, this message translates to:
  /// **'Días del mes con lectura registrada.'**
  String get widgetCalendarHelp;

  /// No description provided for @widgetReading.
  ///
  /// In es, this message translates to:
  /// **'Leyendo'**
  String get widgetReading;

  /// No description provided for @widgetShelfRecent.
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get widgetShelfRecent;

  /// No description provided for @widgetNoBooks.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay libros'**
  String get widgetNoBooks;

  /// No description provided for @widgetNoQuotes.
  ///
  /// In es, this message translates to:
  /// **'Guarda una cita para verla aquí'**
  String get widgetNoQuotes;

  /// No description provided for @widgetNoCurrentBook.
  ///
  /// In es, this message translates to:
  /// **'No estás leyendo ningún libro'**
  String get widgetNoCurrentBook;

  /// No description provided for @widgetOpenLibrary.
  ///
  /// In es, this message translates to:
  /// **'Abrir biblioteca'**
  String get widgetOpenLibrary;

  /// No description provided for @widgetNoGoal.
  ///
  /// In es, this message translates to:
  /// **'No hay metas activas'**
  String get widgetNoGoal;

  /// No description provided for @widgetWeekdays.
  ///
  /// In es, this message translates to:
  /// **'L M X J V S D'**
  String get widgetWeekdays;

  /// No description provided for @widgetMonths.
  ///
  /// In es, this message translates to:
  /// **'Enero Febrero Marzo Abril Mayo Junio Julio Agosto Septiembre Octubre Noviembre Diciembre'**
  String get widgetMonths;

  /// No description provided for @widgetProgressValue.
  ///
  /// In es, this message translates to:
  /// **'{percent} % · página {current} de {total}'**
  String widgetProgressValue(int percent, int current, int total);

  /// No description provided for @widgetGoalBooks.
  ///
  /// In es, this message translates to:
  /// **'{done} de {target} libros'**
  String widgetGoalBooks(int done, int target);

  /// No description provided for @widgetGoalPages.
  ///
  /// In es, this message translates to:
  /// **'{done} de {target} páginas'**
  String widgetGoalPages(int done, int target);

  /// No description provided for @widgetGoalMinutes.
  ///
  /// In es, this message translates to:
  /// **'{done} de {target} minutos'**
  String widgetGoalMinutes(int done, int target);

  /// No description provided for @widgetStreakDays.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{1 día} other{{days} días}}'**
  String widgetStreakDays(int days);

  /// No description provided for @catalogBookCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{0 libros} =1{1 libro} other{{count} libros}}'**
  String catalogBookCount(int count);

  /// No description provided for @shelfSortTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ordenar estantes'**
  String get shelfSortTooltip;

  /// No description provided for @shelfSortManual.
  ///
  /// In es, this message translates to:
  /// **'Orden manual'**
  String get shelfSortManual;

  /// No description provided for @shelfSortAlphaAsc.
  ///
  /// In es, this message translates to:
  /// **'Alfabético (A–Z)'**
  String get shelfSortAlphaAsc;

  /// No description provided for @shelfSortAlphaDesc.
  ///
  /// In es, this message translates to:
  /// **'Alfabético (Z–A)'**
  String get shelfSortAlphaDesc;

  /// No description provided for @shelfSortBookCount.
  ///
  /// In es, this message translates to:
  /// **'Por cantidad de libros'**
  String get shelfSortBookCount;

  /// No description provided for @shelfIconLabel.
  ///
  /// In es, this message translates to:
  /// **'Icono'**
  String get shelfIconLabel;

  /// No description provided for @shelfColorLabel.
  ///
  /// In es, this message translates to:
  /// **'Color'**
  String get shelfColorLabel;

  /// No description provided for @editShelfTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar estante'**
  String get editShelfTitle;

  /// No description provided for @newShelfTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo estante'**
  String get newShelfTitle;

  /// No description provided for @editAction.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get editAction;

  /// No description provided for @catalogSelectedCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 seleccionado} other{{count} seleccionados}}'**
  String catalogSelectedCount(int count);

  /// No description provided for @catalogSelectAll.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar todo'**
  String get catalogSelectAll;

  /// No description provided for @catalogDeleteSelectedConfirm.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{¿Eliminar el elemento seleccionado? Se quitará de los libros que lo usen.} other{¿Eliminar los {count} elementos seleccionados? Se quitarán de los libros que los usen.}}'**
  String catalogDeleteSelectedConfirm(int count);

  /// No description provided for @emptyTagsTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes etiquetas'**
  String get emptyTagsTitle;

  /// No description provided for @emptyTagsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea etiquetas para organizar tus libros por tema, estado de ánimo o colección.'**
  String get emptyTagsSubtitle;

  /// No description provided for @addTagButton.
  ///
  /// In es, this message translates to:
  /// **'Añadir etiqueta'**
  String get addTagButton;

  /// No description provided for @emptyGenresTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes géneros'**
  String get emptyGenresTitle;

  /// No description provided for @addGenreButton.
  ///
  /// In es, this message translates to:
  /// **'Añadir género'**
  String get addGenreButton;

  /// No description provided for @openDedicatedCatalogs.
  ///
  /// In es, this message translates to:
  /// **'Abrir vista detallada'**
  String get openDedicatedCatalogs;

  /// No description provided for @shelfSystemBadge.
  ///
  /// In es, this message translates to:
  /// **'Del sistema'**
  String get shelfSystemBadge;

  /// No description provided for @shelfOnlyWithBooks.
  ///
  /// In es, this message translates to:
  /// **'Solo con libros'**
  String get shelfOnlyWithBooks;

  /// No description provided for @shelfReadingProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso promedio: {percent} %'**
  String shelfReadingProgress(int percent);

  /// No description provided for @catalogDuplicateTitle.
  ///
  /// In es, this message translates to:
  /// **'Posible duplicado'**
  String get catalogDuplicateTitle;

  /// No description provided for @catalogDuplicateBody.
  ///
  /// In es, this message translates to:
  /// **'Ya existe «{existing}», que es similar a «{candidate}» (diferencia de tildes o mayúsculas). ¿Quieres añadirlo de todos modos?'**
  String catalogDuplicateBody(String existing, String candidate);

  /// No description provided for @catalogAddAnyway.
  ///
  /// In es, this message translates to:
  /// **'Añadir de todos modos'**
  String get catalogAddAnyway;

  /// No description provided for @freeLibrariesTitle.
  ///
  /// In es, this message translates to:
  /// **'Bibliotecas libres'**
  String get freeLibrariesTitle;

  /// No description provided for @freeLibrariesOptionTitle.
  ///
  /// In es, this message translates to:
  /// **'Bibliotecas de libros gratis'**
  String get freeLibrariesOptionTitle;

  /// No description provided for @freeLibrariesOptionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Gutenberg, Open Library, Internet Archive y más'**
  String get freeLibrariesOptionSubtitle;

  /// No description provided for @bookSources.
  ///
  /// In es, this message translates to:
  /// **'Fuentes de libros'**
  String get bookSources;

  /// No description provided for @bookSourcesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Bibliotecas y sitios para buscar EPUB'**
  String get bookSourcesSubtitle;

  /// No description provided for @settingsKeywordsBookSources.
  ///
  /// In es, this message translates to:
  /// **'fuentes bibliotecas gutenberg openlibrary archive internet epub descargar gratis'**
  String get settingsKeywordsBookSources;

  /// No description provided for @addBookSource.
  ///
  /// In es, this message translates to:
  /// **'Añadir fuente'**
  String get addBookSource;

  /// No description provided for @sourceNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get sourceNameLabel;

  /// No description provided for @sourceDomainLabel.
  ///
  /// In es, this message translates to:
  /// **'Dominio'**
  String get sourceDomainLabel;

  /// No description provided for @sourceFieldsRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre y el dominio de la fuente.'**
  String get sourceFieldsRequired;

  /// No description provided for @sourceDomainInvalid.
  ///
  /// In es, this message translates to:
  /// **'Dominio no válido. Usa algo como manybooks.net.'**
  String get sourceDomainInvalid;

  /// No description provided for @sourceKindApi.
  ///
  /// In es, this message translates to:
  /// **'API'**
  String get sourceKindApi;

  /// No description provided for @sourceKindSite.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda web'**
  String get sourceKindSite;

  /// No description provided for @googleCseTitle.
  ///
  /// In es, this message translates to:
  /// **'Google Custom Search'**
  String get googleCseTitle;

  /// No description provided for @googleCseConfigured.
  ///
  /// In es, this message translates to:
  /// **'Configurado: los resultados se muestran en la app'**
  String get googleCseConfigured;

  /// No description provided for @googleCseNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'Sin configurar: la búsqueda web abre Google en el navegador'**
  String get googleCseNotConfigured;

  /// No description provided for @googleCseExplanation.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Permite mostrar dentro de Readlog los resultados de las fuentes sin API (site:dominio). Crea un motor en programmablesearchengine.google.com y copia la API key y el CX.'**
  String get googleCseExplanation;

  /// No description provided for @googleCseApiKey.
  ///
  /// In es, this message translates to:
  /// **'API key de Google'**
  String get googleCseApiKey;

  /// No description provided for @googleCseCx.
  ///
  /// In es, this message translates to:
  /// **'CX del motor de búsqueda'**
  String get googleCseCx;

  /// No description provided for @siteSearchNeedsGoogle.
  ///
  /// In es, this message translates to:
  /// **'Esta fuente no tiene API. Para buscar «{query}» se abrirá Google con site:{domain}.'**
  String siteSearchNeedsGoogle(String query, String domain);

  /// No description provided for @openInBrowser.
  ///
  /// In es, this message translates to:
  /// **'Abrir en el navegador'**
  String get openInBrowser;

  /// No description provided for @sourceSearchError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo buscar. Inténtalo de nuevo.'**
  String get sourceSearchError;

  /// No description provided for @sourceNoResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados en esta fuente.'**
  String get sourceNoResults;

  /// No description provided for @sourceAddedToReading.
  ///
  /// In es, this message translates to:
  /// **'\"{title}\" añadido a Por leer.'**
  String sourceAddedToReading(String title);

  /// No description provided for @sourceImportError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo añadir el libro. Inténtalo de nuevo.'**
  String get sourceImportError;

  /// No description provided for @download.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get download;

  /// No description provided for @read.
  ///
  /// In es, this message translates to:
  /// **'Leer'**
  String get read;

  /// No description provided for @importing.
  ///
  /// In es, this message translates to:
  /// **'Añadiendo…'**
  String get importing;

  /// No description provided for @freeBadge.
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get freeBadge;

  /// No description provided for @noBookSourcesEnabled.
  ///
  /// In es, this message translates to:
  /// **'No hay fuentes activas. Actívalas en Configuración → Fuentes de libros.'**
  String get noBookSourcesEnabled;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
