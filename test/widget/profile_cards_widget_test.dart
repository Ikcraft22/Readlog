import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/profile/profile_screen.dart';

void main() {
  testWidgets('new profile cards appear in card editor', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProfileScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Resumen de lectura'), findsOneWidget);
    expect(find.text('Información rápida'), findsOneWidget);
    expect(find.text('Estantería personalizada'), findsOneWidget);
    expect(find.text('Cita del día'), findsOneWidget);
    expect(find.text('Libros favoritos'), findsOneWidget);
  });

  testWidgets('custom shelf ids persist in profile', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });

    await tester.runAsync(
      () => repository.updateProfile(
        repository.profile.copyWith(
          customShelfBookIds: ['book1', 'book2', 'book3'],
        ),
      ),
    );

    expect(repository.profile.customShelfBookIds, ['book1', 'book2', 'book3']);
  });

  testWidgets('quote of the day persists in profile', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });

    await tester.runAsync(
      () => repository.updateProfile(
        repository.profile.copyWith(quoteOfTheDay: 'Una cita de prueba'),
      ),
    );

    expect(repository.profile.quoteOfTheDay, 'Una cita de prueba');
  });
}
