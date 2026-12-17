import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/ui/features/settings/settings_search_index.dart';

SettingsEntry _entry({
  String title = 'Estantería',
  String? subtitle = 'Madera, luz y fondo de pared',
  String keywords = 'repisa balda',
  String? parentTitle,
}) => SettingsEntry(
  id: 'x',
  title: title,
  subtitle: subtitle,
  keywords: keywords,
  parentTitle: parentTitle,
  route: SettingsRoutes.shelf,
  icon: Icons.settings,
);

void main() {
  test('normalizeSearchText lowercases and strips Spanish accents', () {
    expect(normalizeSearchText('Estantería'), 'estanteria');
    expect(normalizeSearchText('Configuración Ñandú'), 'configuracion nandu');
  });

  test('top-level entries match title, subtitle and keywords', () {
    final entry = _entry();
    expect(entry.matches('estanteria'), isTrue);
    expect(entry.matches('PARED'), isTrue);
    expect(entry.matches('balda'), isTrue);
    expect(entry.matches('madera luz'), isTrue);
    expect(entry.matches('madera drive'), isFalse);
    expect(entry.matches('xyz'), isFalse);
  });

  test('nested entries match only their own title', () {
    final nested = _entry(
      title: 'Madera de la estantería',
      subtitle: null,
      keywords: '',
      parentTitle: 'Estantería',
    );
    expect(nested.isNested, isTrue);
    expect(nested.matches('madera'), isTrue);
    expect(nested.matches('repisa'), isFalse);
  });

  test('settings routes are unique and live under /settings', () {
    const routes = [
      SettingsRoutes.root,
      SettingsRoutes.sync,
      SettingsRoutes.importExport,
      SettingsRoutes.catalogKeys,
      SettingsRoutes.theme,
      SettingsRoutes.background,
      SettingsRoutes.shelf,
      SettingsRoutes.readingSpeed,
      SettingsRoutes.reminders,
    ];
    expect(routes.toSet().length, routes.length);
    expect(routes.every((route) => route.startsWith('/settings')), isTrue);
  });
}
