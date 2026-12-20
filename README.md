# Readlog

Readlog es una app de seguimiento de lectura para **Android** y **Windows**, hecha con Flutter y Dart. Organiza tu biblioteca, registra tus lecturas, sigue tus metas y muestra estadísticas. Funciona sin servidor: tus datos viven en tu dispositivo y, si lo quieres, se sincronizan con tu Google Drive.

**Política de privacidad:** [ver aquí](https://ikcraft22.github.io/readlog/privacidad.html)

## Funciones

- **Biblioteca y estantes:** portadas, lomos 3D y vista de lista; estantes, géneros, etiquetas y series personalizables.
- **Alta de libros:** manual, búsqueda en Google Books y Open Library, y escaneo de ISBN con la cámara.
- **Seguimiento de lectura:** progreso por páginas y capítulos, sesiones con temporizador, reseñas, citas y notas, y registro de compras o préstamos.
- **Estadísticas y metas:** cinco pestañas de estadísticas, metas por periodo y resúmenes mensuales y anuales que puedes compartir como imagen.
- **Recordatorios:** avisos de lectura en días y hora que tú elijas (Android).
- **Sincronización:** con Google Drive, en una carpeta privada de la app (opcional).
- **Importar y exportar:** copias completas en ZIP; importación desde Goodreads, StoryGraph, Bookmory, Readlog y Kobo.

## Requisitos

- Flutter con Dart `^3.14.2`.
- Android Studio (para Android) o Visual Studio con C++ y ATL (para Windows).

## Instalación

```bash
git clone https://github.com/Ikcraft22/readlog.git
cd readlog
flutter pub get
flutter run
```

Para generar el APK de release necesitas firmarlo. Crea `android/key.properties` con `storeFile`, `storePassword`, `keyAlias` y `keyPassword`. Si el archivo no existe, el build release usa la firma de depuración. Nunca subas el keystore ni `key.properties` al repositorio.

## Pruebas y análisis

```bash
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
```

Para regenerar código después de cambiar tablas de Drift o archivos `.arb`:

```bash
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

## Estructura

```text
lib/
├── core/        Catálogos y constantes
├── data/        Base de datos Drift, repositorio local y servicios
├── domain/      Modelos y casos de uso (estadísticas, sincronización, calendario)
├── l10n/        Textos en español (ARB)
└── ui/          Pantallas y widgets
assets/          Portadas de ejemplo, decoraciones, fondos y tabla del estante
test/            Pruebas unitarias y de widgets
```

## Licencia

Distribuido bajo la licencia MIT. Consulta [LICENSE](LICENSE).

## Autoría

- **Autor:** [Ikcraft22](https://github.com/Ikcraft22)
- **Coautores:** Claude (Anthropic) y Antigravity (Google)
