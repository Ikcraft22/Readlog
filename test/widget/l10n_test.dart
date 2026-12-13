import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/l10n/generated/app_localizations.dart';

void main() {
  test('Spanish localizations load fixed and parameterized messages', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));

    expect(l10n.library, 'Biblioteca');
    expect(l10n.emptyShelf('Favoritos'), 'Aún no hay libros en "Favoritos".');
    expect(l10n.booksAdded(2), '2 libros añadidos.');
  });
}
