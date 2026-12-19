import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/core/constants/background_catalog.dart';
import 'package:readlog/data/services/cover_storage_service.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/ui/core/theme/readlog_theme.dart';

void main() {
  const edited = [0xFFF8F4EC, 0xFFFFFFFF, 0xFF123456, 0xFF2B241E];

  test('el tema custom de ajustes antiguos pasa a ser el primer tema propio', () {
    final settings = AppSettings.fromJson({
      'themePreset': 'custom',
      'isDarkMode': false,
      'customColors': edited,
    });

    expect(settings.themePreset, 'custom_1');
    expect(settings.customThemes, hasLength(1));
    expect(settings.customThemes.single.id, 'custom_1');
    expect(settings.customThemes.single.colors, edited);
    expect(settings.customThemes.single.isDark, isFalse);
    expect(
      ReadlogTheme.backgroundColorFor(settings),
      const Color(0xFFF8F4EC),
    );
  });

  test('colores editados con otro tema elegido no se pierden', () {
    final settings = AppSettings.fromJson({
      'themePreset': 'forest',
      'customColors': edited,
    });

    expect(settings.themePreset, 'forest');
    expect(settings.customThemes.single.colors, edited);
  });

  test('sin colores editados ni tema custom no se crea ningún tema propio', () {
    final settings = AppSettings.fromJson({'themePreset': 'plum'});

    expect(settings.themePreset, 'plum');
    expect(settings.customThemes, isEmpty);
    expect(settings.backgroundPhotoPath, isEmpty);
  });

  test('con customThemes ya guardado no se vuelve a migrar', () {
    final settings = AppSettings.fromJson({
      'themePreset': 'custom',
      'customColors': edited,
      'customThemes': <Object>[],
    });

    expect(settings.themePreset, 'custom');
    expect(settings.customThemes, isEmpty);
    expect(ReadlogTheme.backgroundColorFor(settings), const Color(0xFFF8F4EC));
  });

  test('temas propios y foto sobreviven a toJson y fromJson', () {
    final original = const AppSettings().copyWith(
      themePreset: 'custom_2',
      backgroundPattern: 'photo',
      backgroundPhotoPath: '/tmp/foto.png',
      customThemes: const [
        CustomTheme(id: 'custom_1', colors: edited, isDark: false),
        CustomTheme(
          id: 'custom_2',
          colors: [0xFF000000, 0xFF111111, 0xFFFF0000, 0xFFFFFFFF],
          isDark: true,
        ),
      ],
    );

    final restored = AppSettings.fromJson(original.toJson());

    expect(restored.themePreset, 'custom_2');
    expect(restored.backgroundPhotoPath, '/tmp/foto.png');
    expect(restored.customThemes.map((t) => t.id), ['custom_1', 'custom_2']);
    expect(restored.customThemes.last.colors[2], 0xFFFF0000);
    expect(ReadlogTheme.backgroundColorFor(restored), const Color(0xFF000000));
  });

  test('nextCustomThemeId reutiliza huecos y respeta el máximo de 3', () {
    const colors = edited;
    var settings = const AppSettings();
    expect(settings.nextCustomThemeId(), 'custom_1');
    settings = settings.copyWith(
      customThemes: const [
        CustomTheme(id: 'custom_1', colors: colors, isDark: true),
        CustomTheme(id: 'custom_3', colors: colors, isDark: true),
      ],
    );
    expect(settings.nextCustomThemeId(), 'custom_2');
    settings = settings.copyWith(
      customThemes: [
        ...settings.customThemes,
        const CustomTheme(id: 'custom_2', colors: colors, isDark: true),
      ],
    );
    expect(settings.nextCustomThemeId(), isEmpty);
  });

  test('cada fondo de imagen del catálogo existe en assets/fondos', () {
    final files = Directory('assets/fondos')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((name) => name.endsWith('.png'))
        .toSet();

    expect(BackgroundCatalog.imageStems, hasLength(files.length));
    for (final id in BackgroundCatalog.imageIds) {
      final asset = BackgroundCatalog.assetFor(id)!;
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
    expect(BackgroundCatalog.assetFor('dots'), isNull);
    expect(BackgroundCatalog.assetFor('img_no_existe'), isNull);
    expect(BackgroundCatalog.usesImageLayer('photo'), isTrue);
    expect(BackgroundCatalog.usesImageLayer('paper'), isFalse);
  });

  test('persistBackgroundPhoto guarda la foto y borra la anterior', () async {
    final dir = await Directory.systemTemp.createTemp('readlog-bgphoto-');
    try {
      final service = CoverStorageService(coversDirectory: dir);
      final first = await service.persistBackgroundPhoto(
        Uint8List.fromList([1, 2, 3]),
        extension: '.png',
      );
      final second = await service.persistBackgroundPhoto(
        Uint8List.fromList([4, 5, 6]),
        extension: '.jpg',
      );

      expect(File(first).existsSync(), isFalse);
      expect(File(second).readAsBytesSync(), [4, 5, 6]);
      expect(dir.listSync().length, 1);
      await expectLater(
        service.persistBackgroundPhoto(Uint8List(0), extension: '.png'),
        throwsA(isA<FormatException>()),
      );
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
