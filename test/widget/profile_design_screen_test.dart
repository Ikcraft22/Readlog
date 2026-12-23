import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/domain/models/book.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/use_cases/profile_layout.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/core/widgets/book_cover_widget.dart';
import 'package:readlog/ui/features/profile/profile_screen.dart';
import 'package:readlog/ui/features/settings/profile_design_screen.dart';

Future<ReadlogRepository> _pumpDesign(
  WidgetTester tester, {
  Future<void> Function(ReadlogRepository repository)? seed,
}) async {
  tester.view.physicalSize = const Size(800, 9000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final database = AppDatabase(NativeDatabase.memory());
  final repository = ReadlogRepository(database: database);
  addTearDown(() async {
    repository.dispose();
    await tester.runAsync(database.close);
  });
  await tester.runAsync(() async {
    await repository.reloadAll();
    if (seed != null) await seed(repository);
  });

  await tester.pumpWidget(_app(ProfileDesignScreen(repository: repository)));
  await tester.pumpAndSettle();
  return repository;
}

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: const [
    ...AppLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<void> _addBook(ReadlogRepository repository) async {
  final now = DateTime.now().toUtc();
  await repository.upsertBook(
    Book(
      id: 'design-book',
      title: 'Libro de prueba',
      authors: const ['Ana Autora'],
      pageCount: 200,
      shelfId: 'shelf_reading',
      createdAt: now,
      updatedAt: now,
    ),
    cacheCover: false,
  );
}

void main() {
  testWidgets('shows the three sections, previews and the reset button', (
    tester,
  ) async {
    await _pumpDesign(tester);

    expect(find.text('Diseño del perfil'), findsOneWidget);
    expect(find.text('Elige tus tarjetas'), findsOneWidget);
    expect(find.text('Vista de estantes del perfil'), findsOneWidget);
    expect(find.text('Widgets y orden'), findsOneWidget);
    expect(find.text('Restablecer valores predeterminados'), findsOneWidget);

    for (final id in ProfileLayout.cardGroupIds) {
      expect(find.byKey(ValueKey('profile-design-card-$id')), findsOneWidget);
    }
    // Cinco tarjetas elegibles y la vista previa de los estantes.
    expect(find.byType(ProfileCardView), findsNWidgets(6));
    for (final label in [
      'Tarjetas de perfil',
      'Meta anual',
      'Calendario',
      'Cita del día',
      'Estanterías',
      'Libros favoritos',
    ]) {
      expect(find.text(label), findsWidgets, reason: 'falta el widget $label');
    }
    expect(find.text('Predeterminada'), findsOneWidget);
    expect(find.text('Miniestantería'), findsOneWidget);
    expect(find.text('Lomo'), findsOneWidget);
  });

  testWidgets('card switch hides and shows a card of the group', (
    tester,
  ) async {
    final repository = await _pumpDesign(tester);

    final tile = find.byKey(
      const ValueKey('profile-design-card-switch-quick_stats'),
    );
    await tester.tap(tile);
    await tester.pump();
    expect(repository.profile.hiddenProfileCards, ['quick_stats']);

    await tester.tap(tile);
    await tester.pump();
    expect(repository.profile.hiddenProfileCards, isEmpty);
  });

  testWidgets('shelf style chips change and keep the profile style', (
    tester,
  ) async {
    final repository = await _pumpDesign(tester);

    for (final style in [
      ProfileShelfStyle.mini,
      ProfileShelfStyle.spine,
      ProfileShelfStyle.standard,
    ]) {
      await tester.tap(
        find.byKey(ValueKey('profile-design-shelf-style-${style.name}')),
      );
      await tester.pump();
      expect(repository.profile.profileShelfStyle, style);
    }
  });

  testWidgets('widget switch hides a widget without touching its cards', (
    tester,
  ) async {
    final repository = await _pumpDesign(tester);

    await tester.tap(find.byKey(const ValueKey('profile-design-widget-goal')));
    await tester.pump();
    expect(repository.profile.hiddenProfileCards, ['goal']);

    await tester.tap(
      find.byKey(const ValueKey('profile-design-widget-profile_cards')),
    );
    await tester.pump();
    expect(repository.profile.hiddenProfileCards, ['goal', 'profile_cards']);
    expect(
      ProfileLayout.visibleCardIds(repository.profile),
      isNot(contains('quick_stats')),
    );
  });

  testWidgets('reordering a widget rewrites the profile order', (tester) async {
    final repository = await _pumpDesign(tester);

    final list = tester.widget<ReorderableListView>(
      find.byKey(const ValueKey('profile-design-widget-list')),
    );
    list.onReorder!(0, 3);
    await tester.pump();

    expect(ProfileLayout.widgetOrder(repository.profile.profileCardsOrder), [
      'goal',
      'calendar',
      'profile_cards',
      'shelves',
      'quote_of_day',
      'favorite_books',
    ]);
    expect(repository.profile.profileCardsOrder, hasLength(10));
  });

  testWidgets('each widget row has a drag handle', (tester) async {
    await _pumpDesign(tester);

    expect(find.byIcon(Icons.drag_handle), findsNWidgets(6));
    expect(find.byType(ReorderableDragStartListener), findsNWidgets(6));
  });

  testWidgets('reset returns order, visibility and shelf style to factory', (
    tester,
  ) async {
    final repository = await _pumpDesign(
      tester,
      seed: (repository) async {
        var profile = ProfileLayout.reorderWidgets(repository.profile, 0, 4);
        profile = ProfileLayout.setWidgetVisible(profile, 'calendar', false);
        profile = profile.copyWith(profileShelfStyle: ProfileShelfStyle.spine);
        await repository.updateProfile(profile);
      },
    );
    expect(repository.profile.profileCardsOrder, isNot(ProfileLayout.defaultOrder));

    await tester.tap(find.byKey(const ValueKey('profile-design-reset')));
    await tester.pump();

    expect(repository.profile.profileCardsOrder, ProfileLayout.defaultOrder);
    expect(repository.profile.hiddenProfileCards, isEmpty);
    expect(repository.profile.profileShelfStyle, ProfileShelfStyle.standard);
  });

  testWidgets('mini shelf style paints covers on each shelf', (tester) async {
    await _pumpDesign(
      tester,
      seed: (repository) async {
        await _addBook(repository);
        await repository.updateProfile(
          repository.profile.copyWith(profileShelfStyle: ProfileShelfStyle.mini),
        );
      },
    );

    expect(find.byType(ShelfLedgeBar), findsWidgets);
    expect(find.byType(BookCoverThumbnail), findsWidgets);
    expect(find.byType(BookSpineThumbnail), findsNothing);
  });

  testWidgets('spine shelf style paints spines on each shelf', (tester) async {
    await _pumpDesign(
      tester,
      seed: (repository) async {
        await _addBook(repository);
        await repository.updateProfile(
          repository.profile.copyWith(profileShelfStyle: ProfileShelfStyle.spine),
        );
      },
    );

    expect(find.byType(BookSpineThumbnail), findsWidgets);
  });

  testWidgets('hiding, showing and reordering is reflected in Profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });
    await tester.runAsync(repository.reloadAll);

    await tester.pumpWidget(_app(ProfileScreen(repository: repository)));
    await tester.pumpAndSettle();

    // Las diez claves de profileCardsOrder se pintan por defecto.
    for (final id in ProfileLayout.allCardIds) {
      expect(
        find.byKey(ValueKey('profile-card-view-$id')),
        findsOneWidget,
        reason: 'la tarjeta $id no se pinta',
      );
    }

    await tester.runAsync(
      () => repository.updateProfile(
        ProfileLayout.setWidgetVisible(
          ProfileLayout.reorderWidgets(repository.profile, 3, 0),
          'goal',
          false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('profile-card-view-goal')), findsNothing);
    // Los estantes subieron al primer lugar, por encima de las tarjetas.
    final shelves = tester.getTopLeft(
      find.byKey(const ValueKey('profile-card-view-shelves')),
    );
    final stats = tester.getTopLeft(
      find.byKey(const ValueKey('profile-card-view-quick_stats')),
    );
    expect(shelves.dy, lessThan(stats.dy));

    await tester.runAsync(
      () => repository.updateProfile(
        ProfileLayout.resetToDefaults(repository.profile),
      ),
    );
    await tester.pumpAndSettle();

    for (final id in ProfileLayout.allCardIds) {
      expect(find.byKey(ValueKey('profile-card-view-$id')), findsOneWidget);
    }
    final statsAfter = tester.getTopLeft(
      find.byKey(const ValueKey('profile-card-view-quick_stats')),
    );
    final shelvesAfter = tester.getTopLeft(
      find.byKey(const ValueKey('profile-card-view-shelves')),
    );
    expect(statsAfter.dy, lessThan(shelvesAfter.dy));
  });
}
