import '../../domain/models/book.dart';
import '../../domain/models/reading_activity.dart';
import '../../domain/models/shelf.dart';

class KoboImportSummary {
  const KoboImportSummary({
    required this.booksMatchedOrAdded,
    required this.highlightsImported,
    required this.progressUpdated,
  });

  final int booksMatchedOrAdded;
  final int highlightsImported;
  final int progressUpdated;
}

class KoboImportService {
  const KoboImportService._();

  static ({
    List<Book> booksToUpsert,
    List<QuoteNote> quotesToInsert,
    KoboImportSummary summary,
  })
  importFromFile({
    required String sqlitePath,
    required List<Book> existingBooks,
    required List<Shelf> shelves,
  }) {
    throw UnsupportedError('La importación de Kobo no está disponible en Web.');
  }
}
