import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';
import 'package:readlog/l10n/generated/app_localizations.dart';
import 'package:readlog/ui/features/settings/profile_design_screen.dart';

void main() {
  testWidgets('new profile cards appear in the profile design', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    addTearDown(() async {
      repository.dispose();
      await tester.runAsync(database.close);
    });

    tester.view.physicalSize = const Size(800, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProfileDesignScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Resumen de lectura'), findsWidgets);
    expect(find.text('Información rápida'), findsWidgets);
    expect(find.text('Estantería personalizada'), findsWidgets);
    expect(find.text('Cita del día'), findsWidgets);
    expect(find.text('Libros favoritos'), findsWidgets);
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
