import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import 'theme_settings_screen.dart';

/// Abre «Tema y colores» en la pestaña Fondo.
class BackgroundSettingsScreen extends StatelessWidget {
  const BackgroundSettingsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  Widget build(BuildContext context) =>
      ThemeSettingsScreen(repository: repository, initialTab: 1);
}
