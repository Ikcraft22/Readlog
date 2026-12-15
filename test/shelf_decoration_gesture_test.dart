import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/widgets/book_cover_widget.dart';

void main() {
  testWidgets('dragging a decoration reports a new position', (tester) async {
    ShelfDecoration? changed;
    final deco = ShelfDecoration(
      id: 'd1',
      shelfId: 's1',
      category: 'x',
      itemKey: 'unknown-item',
      positionFraction: 0.3,
      scale: 1.0,
      updatedAt: DateTime.utc(2026),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 400,
              child: ShelfLedgeBar(
                boardColorHex: 0xFF3E2C22,
                decorations: [deco],
                onDecorationChanged: (d) => changed = d,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.drag(
      find.byIcon(Icons.auto_awesome_rounded),
      const Offset(100, 0),
    );
    await tester.pumpAndSettle();

    expect(changed, isNotNull);
    expect(changed!.positionFraction, greaterThan(0.4));
    expect(changed!.positionFraction, lessThanOrEqualTo(0.89));
  });

  testWidgets('a decoration cannot be dropped over the books', (tester) async {
    ShelfDecoration? changed;
    final deco = ShelfDecoration(
      id: 'd1',
      shelfId: 's1',
      category: 'x',
      itemKey: 'unknown-item',
      positionFraction: 0.7,
      scale: 1.0,
      updatedAt: DateTime.utc(2026),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 400,
              child: ShelfLedgeBar(
                boardColorHex: 0xFF3E2C22,
                decorations: [deco],
                reservedLeft: 200,
                onDecorationChanged: (d) => changed = d,
              ),
            ),
          ),
        ),
      ),
    );

    // Arrastra hasta el extremo izquierdo, sobre los libros.
    await tester.drag(
      find.byIcon(Icons.auto_awesome_rounded),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();

    expect(changed, isNotNull);
    // Debe quedar a la derecha de los libros más el margen (reservado + margen).
    expect(changed!.positionFraction * 400, greaterThanOrEqualTo(202));
  });
}
