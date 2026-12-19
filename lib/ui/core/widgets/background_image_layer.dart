import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/constants/background_catalog.dart';

/// Capa de fondo para los PNG de `assets/fondos/` y para «Tu foto».
/// Se pinta sobre el color del tema y se atenúa con ese mismo color, de modo
/// que el fondo toma el tono del tema y el contenido sigue siendo legible.
class BackgroundImageLayer extends StatelessWidget {
  const BackgroundImageLayer({
    super.key,
    required this.pattern,
    required this.photoPath,
    required this.background,
  });

  final String pattern;
  final String photoPath;
  final Color background;

  ImageProvider? _provider() {
    final asset = BackgroundCatalog.assetFor(pattern);
    if (asset != null) return AssetImage(asset);
    if (pattern == BackgroundCatalog.photoId && photoPath.isNotEmpty) {
      final file = File(photoPath);
      if (file.existsSync()) return FileImage(file);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = _provider();
    if (provider == null) return const SizedBox.shrink();
    final isPhoto = pattern == BackgroundCatalog.photoId;
    return IgnorePointer(
      child: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: provider,
              fit: isPhoto ? BoxFit.cover : null,
              repeat: isPhoto ? ImageRepeat.noRepeat : ImageRepeat.repeat,
              scale: isPhoto ? 1 : 2,
              colorFilter: ColorFilter.mode(
                background.withValues(alpha: isPhoto ? 0.45 : 0.72),
                BlendMode.srcOver,
              ),
              onError: (error, stackTrace) {},
            ),
          ),
        ),
      ),
    );
  }
}
