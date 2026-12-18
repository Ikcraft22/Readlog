# Readlog

Aplicación multiplataforma construida con **Flutter y Dart** (`SDK ^3.14.2`) bajo enfoque **Local-First** para organizar tu biblioteca personal, registrar lecturas y sesiones, seguir metas, consultar estadísticas, gestionar estantes personalizables y sincronizar datos con Google Drive.

---

## Características principales

* **Biblioteca y estantes personalizables:**
  * Vistas de **portada**, **lomo 3D** (con opción de foto y edición de lomo real mediante `SpineImageEditor`) o **vista mixta**, apilado de libros, modo lista y tamaños/espaciado configurables.
  * Decoraciones ilustradas en estantes (*Rincones de Libro* en `assets/decorations/`) arrastrables, redimensionables con gesto de pellizco y editables en posición y tamaño.
  * Gestión completa de estantes (crear, renombrar, ordenar, ocultar, personalizar iconos/colores de balda, borrar con traslado de libros) y catálogo de géneros y etiquetas.
  * Herramienta de **Ordenar y limpiar biblioteca** para detectar y unificar autores y géneros similares con vista previa y opción de deshacer.
  * Búsqueda local rápida con **SQLite FTS5** (insensible a tildes) por título, autor e ISBN, además de vistas dedicadas de **Series**, **Citas y notas** y **Compras / Préstamos / Regalos**.
* **Alta y descubrimiento de libros:**
  * Alta manual, escaneo de códigos de barras ISBN con cámara (`mobile_scanner`), modo de escaneo masivo/en lote y soporte para lector ISBN tipo teclado/USB.
  * Búsqueda online mediante **Google Books** y **Open Library**, junto con la pantalla de **Explorar** con recomendaciones y manejo de límites de tasa (`HTTP 429`).
* **Seguimiento de lectura y ficha de libro:**
  * Registro de progreso por páginas y capítulos, sesiones con temporizador (incluyendo sesiones de escucha para audiolibros), historial de lecturas y relecturas, reseña personal, citas/notas y registro de compras, préstamos o regalos.
* **Estadísticas, resúmenes y metas:**
  * Panel de estadísticas organizado en 5 pestañas (**Actividad**, **Hitos**, **Libros**, **Historial** y **Perspectivas**) con gráficos (`fl_chart`), filtros avanzados y calendario mensual configurable (primer día de semana, días adyacentes y líneas de cronología).
  * Generación, guardado en **PNG** y compartición de tarjetas de resúmenes mensuales y anuales.
  * Metas de lectura personalizables por métrica, periodo, libros específicos, color de anillo y notas personales.
* **Perfil, apariencia y recordatorios:**
  * Perfil editable con foto local persistente, datos personales y tarjetas configurables en visibilidad y orden.
  * Temas predefinidos (*Medianoche*, *Obsidiana cálida*, *Bosque nocturno*, *Ciruela profunda*, *Pergamino claro*, *Papel nórdico*) y tema personalizado, patrones de fondo, ajuste de velocidad de animaciones y recordatorios diarios de lectura (`flutter_local_notifications` + `timezone`).
* **Configuración:** índice con buscador y subpantallas (Cuenta, Notificaciones, Sincronización, Importar y exportar, Tema, Fondo, Estantería, Velocidad de lectura, Kobo Sync y Acerca de); el resto de filas muestra "Próximamente" hasta completar la sección J del plan.
* **Sincronización, respaldo e importación:**
  * Sincronización local-first con **Google Drive** (`appDataFolder`) mediante cola de cambios, *push* con *debounce*, *pull* al iniciar o volver a primer plano, resolución LWW con *tombstones* y desempate por `deviceId` (Google Sign-In en móvil y OAuth PKCE/loopback en escritorio).
  * Exportación e importación de copias de seguridad completas en **ZIP** (CSVs de libros, citas/notas, sesiones, estantes, géneros, etiquetas, metas y recursos locales de portadas/lomos) con deduplicación.
  * Importación desde CSV (**Goodreads**, **StoryGraph**, **Bookmory** y **Readlog**) y desde bases **SQLite de Kobo** (progreso, marcadores/anotaciones y valoraciones).
* **Localización y diseño adaptativo:**
  * Interfaz localizada en español mediante archivos ARB (`l10n.yaml` y `lib/l10n/`).
  * Navegación adaptativa con barra inferior en móvil y `NavigationRail` extendible en escritorio (`ResponsiveShellScaffold`).

---

## Arquitectura y estructura del proyecto

```text
├── android/                  # Configuración nativa y recursos de Android
├── assets/decorations/       # Ilustraciones decorativas para estantes
├── assets/shelf/             # Tabla de madera del estante
├── docs/                     # Documentación adicional del repositorio
├── ios/                      # Configuración nativa y proyecto Xcode de iOS
├── lib/
│   ├── core/constants/       # Catálogos y constantes (catalogs.dart)
│   ├── data/
│   │   ├── local/            # Base de datos Drift/SQLite y migraciones (app_database.dart)
│   │   ├── repositories/     # Repositorio Local-First y coordinación de sync (readlog_repository.dart)
│   │   └── services/         # Búsqueda online, portadas, Drive sync, import/export, Kobo, recordatorios, editor de lomo y protección de secretos
│   ├── domain/
│   │   ├── models/           # Modelos de dominio (libros, estantes, actividad, metas, perfil)
│   │   └── use_cases/        # Cálculo de estadísticas, fusión de sync, deduplicación, ISBN y calendario
│   ├── l10n/                 # Archivos ARB y localizaciones generadas
│   ├── ui/
│   │   ├── core/             # Tema y scaffold adaptativo (readlog_theme.dart, responsive_scaffold.dart)
│   │   └── features/         # Pantallas de biblioteca, alta, detalle, estadísticas, perfil y ajustes
│   ├── app.dart              # Configuración de GoRouter, tema, fondo y ciclo de vida
│   └── main.dart             # Punto de entrada de la aplicación
├── test/                     # Pruebas unitarias, de widgets y de gestos
├── web/                      # Recursos web
├── windows/                  # Configuración nativa de Windows
├── l10n.yaml                 # Configuración de localización Flutter
└── pubspec.yaml              # Dependencias y assets
```

---

## Desarrollo, compilación y pruebas

1. **Instala las dependencias:**

   ```bash
   flutter pub get
   ```

2. **Regenera código (si modificas tablas de Drift o archivos `.arb`):**

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   flutter gen-l10n
   ```

3. **Ejecuta análisis estático, formato y pruebas:**

   ```bash
   flutter analyze
   dart format --output=none --set-exit-if-changed lib test
   flutter test
   ```

4. **Ejecuta o compila para tu plataforma objetivo:**

   ```bash
   flutter run
   flutter build apk --debug
   flutter build windows
   ```

---

## Estado del proyecto y notas internas

El repositorio mantiene el seguimiento técnico y las guías de verificación en los siguientes documentos:

* `docs/PLAN_PENDIENTE.md` — Plan rector: tareas y estados.
* `docs/IMPLEMENTATION_STATUS.md` — Estado detallado por fases y funcionalidades.
* `docs/PROGRESO.md` — Bitácora de tareas y verificaciones en dispositivo.
* `docs/BLOQUEOS.md` — Incidencias o bloqueos de entorno/compilación (por ejemplo, requisitos de herramientas nativas de Visual Studio/ATL en Windows).
* `docs/VALIDACION_MANUAL.md` — Guía de pruebas manuales (OAuth/Google Drive, cámara, recordatorios, lector USB, importaciones Kobo/CSV y decoraciones).

---

## Autoría

* **Autor / Mantenedor:** [Ikcraft22](https://github.com/Ikcraft22)
* **Coautores:** Claude (Anthropic) y Antigravity (Google), junto con [Ikcraft22](https://github.com/Ikcraft22)
* **Contribuciones adicionales:** [GitHub Copilot](https://github.com/apps/github-copilot-cli)

## Licencia

Distribuido bajo la licencia MIT. Consulta el archivo [`LICENSE`](LICENSE).