import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/domain/models/shelf.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/widgets/book_cover_widget.dart';
import 'package:readlog/ui/core/widgets/shelf_rows.dart';

ShelfDecoration deco(String id, double position) => ShelfDecoration(
  id: id,
  shelfId: 's',
  category: 'x',
  itemKey: 'unknown',
  positionFraction: position,
  updatedAt: DateTime.utc(2026),
);

List<ShelfBookEntry> books(int n) => [
  for (var i = 0; i < n; i++)
    ShelfBookEntry(
      id: 'b$i',
      width: 80,
      child: const SizedBox(width: 80, height: 120),
    ),
];

Widget host(Widget child) => MaterialApp(
  localizationsDelegates: const [
    ...AppLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: SingleChildScrollView(
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, child: child),
      ),
    ),
  ),
);

ShelfRows rows({
  int bookCount = 3,
  List<ShelfDecoration> decorations = const [],
  bool editMode = false,
  ValueChanged<double>? onAdd,
  void Function(ShelfDecoration, double)? onMove,
}) => ShelfRows(
  boardColorHex: 0xFF3E2C22,
  rowHeight: 136,
  bookGap: 6,
  books: books(bookCount),
  decorations: decorations,
  editMode: editMode,
  onAddDecorationAt: onAdd,
  onMoveDecoration: onMove,
);

void main() {
  testWidgets('fuera del modo edición no hay botones + ni ✕', (tester) async {
    await tester.pumpWidget(
      host(rows(decorations: [deco('d', 1001.5)])),
    );
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
  });

  testWidgets('en modo edición hay un + por hueco y una ✕ por decoración', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(rows(editMode: true, decorations: [deco('d', 1001.5)])),
    );
    // 3 libros + 1 decoración = 4 objetos -> 5 huecos.
    expect(find.byIcon(Icons.add_rounded), findsNWidgets(5));
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
  });

  testWidgets('dos libros juntos tienen un único + entre ellos', (tester) async {
    await tester.pumpWidget(host(rows(bookCount: 2, editMode: true)));
    expect(find.byIcon(Icons.add_rounded), findsNWidgets(3));
  });

  testWidgets('los objetos que no caben pasan a otra tabla', (tester) async {
    await tester.pumpWidget(host(rows(bookCount: 6, editMode: true)));
    expect(find.byType(ShelfLedgeBar), findsNWidgets(2));
    expect(find.byIcon(Icons.add_rounded), findsNWidgets(7));
  });

  testWidgets('sin libros no se dibuja ninguna tabla', (tester) async {
    await tester.pumpWidget(
      host(rows(bookCount: 0, editMode: true, decorations: [deco('d', 1000.5)])),
    );
    expect(find.byType(ShelfLedgeBar), findsNothing);
    expect(find.byIcon(Icons.add_rounded), findsNothing);
  });

  testWidgets('tocar un + informa de la posición del hueco', (tester) async {
    double? position;
    await tester.pumpWidget(
      host(
        rows(bookCount: 2, editMode: true, onAdd: (p) => position = p),
      ),
    );
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump();
    expect(position, 1000.5);
  });

  testWidgets('arrastrar una decoración a otro + la mueve de sitio', (
    tester,
  ) async {
    ShelfDecoration? moved;
    double? position;
    await tester.pumpWidget(
      host(
        rows(
          editMode: true,
          decorations: [deco('d', 1001.5)], // b0 d b1 b2
          onMove: (d, p) {
            moved = d;
            position = p;
          },
        ),
      ),
    );
    final start = tester.getCenter(find.byIcon(Icons.auto_awesome_rounded));
    final end = tester.getCenter(find.byIcon(Icons.add_rounded).last);
    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.moveTo(end);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(moved?.id, 'd');
    expect(position, 1003.5); // después del último libro
  });
}
