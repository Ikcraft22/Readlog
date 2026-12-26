# Progreso: PLAN_PENDIENTE.md

Rama de trabajo: `feature/plan-pendiente`

> **Historial por tarea.** Lo actualiza automáticamente el agente de IA que trabaja por CLI al terminar cada tarea (regla 9 de `ESTADO_Y_PLAN_READLOG.md`). Es el único lugar con comandos, causas y resultados detallados. El estado y el plan vigentes viven en `ESTADO_Y_PLAN_READLOG.md`; si algo aquí lo contradice, prevalece ese documento. `PLAN_PENDIENTE.md`, `BLOQUEOS.md`, `VALIDACION_MANUAL.md` e `IMPLEMENTATION_STATUS.md` fueron eliminados; las menciones a ellos son históricas.

## Registro de tareas

### A1 — Línea base

- **Estado:** [x] Hecho y verificado.
- **Rama:** `feature/plan-pendiente`.
- **Comandos:** `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`; `flutter build apk --debug`; `flutter build windows`; `dart format lib test`; después del formato, `flutter analyze --no-fatal-infos` y `flutter test --reporter compact`.
- **Resultado inicial:** análisis sin errores/warnings y 30 issues informativos; las 7 pruebas pasan; APK Android debug y Windows Release compilan.
- **Resultado después del formato:** análisis vuelve a pasar sin errores/warnings; las 7 pruebas siguen pasando. `dart format lib test` formateó 21 archivos.
- **Commit:** este registro se versiona en el commit `A1` de la tarea.

## Estado resumido

| ID | Estado de tarea | Auditoría inicial: ya existe / falta |
|---|---|---|
| A1 | [x] | Línea base registrada y formato aplicado. |
| A2 | [x] | Auditoría completada en esta tabla. Comandos: lectura de ambos planes y estado; búsquedas y lecturas acotadas en `lib/`. |
| A3 | [x] | Eliminada la dependencia directa antigua; `sqlite3` 3.x empaqueta SQLite. `drift_flutter` aún la requiere transitoriamente como compatibilidad no-op. |
| A4 | [x] | Servicio NYT, ajuste y textos eliminados; recomendaciones funcionan sin clave y notifican límites 429. |
| B1 | [x] | ZIP restaura snapshot completo por IDs, preferencias y archivos de portada/lomo; importación repetida no duplica. |
| B2 | [x] | IDs canónicos para estantes del sistema y géneros predeterminados; actualización migra IDs antiguos y relaciones. |
| B3 | [x] | Cada dispositivo mantiene su propio archivo de cambios en `appDataFolder`; merge LWW/tombstones, desempate por `deviceId` y cola segura ante offline/reintentos. |
| B4 | [x] | Android usa `flutter_secure_storage`/Keystore; las claves del JSON legado se migran y el archivo en claro se elimina tras completar la migración. |
| C1 | [x] | Localización Flutter ARB generada; interfaz y ajustes usan mensajes españoles, sin textos fijos visibles en `lib/ui`. |
| C2 | [x] | Búsqueda FTS5 por título, autor e ISBN, insensible a tildes; triggers y migración versionada reconstruyen el índice. |
| C3 | [x] | Perfil editable con foto local persistente, datos y tarjetas configurables (visibilidad/orden); verificado con prueba widget y reapertura de base. |
| C4 | [x] | Calendario mensual configurable: primer día de semana, días de meses adyacentes y líneas de cronología; ajustes persistentes. |
| C5 | [x] | Resúmenes mensual/anual capturables como PNG, compartibles y guardables; captura validada como PNG real. |
| C6 | [x] | Modo lista presenta título, autor, calificación, estado, todos los géneros y páginas; prueba widget y persistencia. |
| C7 | [x] | Pantalla de gestión permite CRUD de géneros/etiquetas y estantes, ocultar/reordenar; borrado confirmado y traslado de libros; prueba de persistencia. |
| C8 | [x] | Reseñas por libro y capítulos totales/por sesión persistentes; estadística y pruebas de migración, persistencia e interfaz. |
| C9 | [x] | Editor de lomo validado en celular y Windows (ATL instalado); la cámara solo se probó en celular. La entrada de detalle de C9 refleja el estado del 17 dic. |
| C10 | [x] | Decoraciones arrastrables y redimensionables con pellizco (versión original; F4 la sustituye por tocar para redimensionar y mantener pulsado para arrastrar); probado en celular y Windows. Ilustraciones PNG en `assets/decorations/`. |
| C11 | [x] | Buscador, editor de colores, fondos y velocidad; prueba de UI aprobada.
| C12 | [x] | «Ordenar y limpiar biblioteca» con vista previa, confirmación y deshacer; probado en celular.
| C13 | [X] | Importador Kobo tolerante con valoración; Probado con .sqlite
| C14 | [X] | Validación de ISBN y campo con foco para lector USB; ISBN probado, lector físico funcional.
| D1 | [x] | Recordatorios semanales probados en celular (requiere batería «Sin restricciones»); en release, el recordatorio llega a la hora programada (confirmado 22 dic). |
| D2 | [x] | Widgets Android validados en celular (7 widgets, modo claro/oscuro, opacidad, radio, modo discreto y densidad compacta). |
| E1 | [x] | Pruebas separadas en `test/unit/` y `test/widget/`; 61 pasaban al cerrar E1, 103 en J14 y 146 en el último registro (20 dic).
| E2 | [x] | Analyze y pruebas OK; APK release y Windows compilan.
| E3 | [x] | Estado actualizado y `VALIDACION_MANUAL.md` creado; varias tareas funcionales siguen pendientes. |
| I1 | [x] | Fondos con IA validados por Iker el 23 dic; comandos no registrados en esta bitácora. |
| F1–F5 | [x] | Repisa de madera, libros y decoraciones en fila, columna centrada (1200 px), modo edición y ajustes de madera, luz y pared. |
| F6 | [x] | Barrido automatizado en verde y revisión visual validada por Iker en dispositivo (20 dic). |
| G1–G3 | [x] | Aviso de batería (validado en dispositivo), limpieza técnica y `.gitignore` completo. |
| J1 | [x] | Índice de Configuración validado en celular y Windows (23 dic). |
| J2 | [x] | Cuenta; validado en dispositivo (22 dic): borrar datos con Drive desconectado, conservando la copia y borrándola deja los 5 estantes por defecto, perfil y ajustes de fábrica. |
| J3 | [x] | Notificaciones; validado en Android (22 dic): la notificación mensual llega el día 1 a las 9:00 y el botón de batería abre los ajustes. |
| J14 | [!] | Kobo Sync; código escrito, falta validación con archivo real (C13). |
| J15 (parcial) | [x] | Pantalla "Acerca de" validada (22 dic): muestra la versión real y abre las licencias; resto de J15 sin construir. |
| J4 | [x] | Tema y colores; validado en celular y Windows (22 dic): pestañas Temas/Fondo, hasta 3 temas propios (JSON), 27 fondos PNG y "Tu foto" tras reiniciar, legible sobre fondos claros. |
| J7 | [x] | Diseño del perfil; validado en celular y Windows (22 dic) tras `gen-l10n`, análisis y pruebas. |
| J8 | [x] | Tarjetas de perfil nuevas; hecho y revisado por Iker (20 dic). |
| J13 | [x] | Lectura; validado en celular (22 dic): tarjetas de velocidad y lista de resúmenes anteriores. |
| K1, K3 | [x] | Cerrados el 20 dic: sin archivo de build en el repo (K1) y pruebas de J2 (K3). |
| K2 | [x] | Defectos de J3 corregidos; validado en Android junto con J3 (22 dic). |
| G4–G5 | [x] | (20 dic) Firma de release, cliente OAuth Android y consentimiento OAuth en producción (20 dic). |

### A2 — Auditoría

- **Estado:** [x] Hecho.
- **Alcance:** se compararon las tareas A1–E3 con el plan, el estado anterior y el código existente para distinguir reutilización de trabajo nuevo.
- **Resultado:** las filas anteriores registran por ID lo ya presente y las brechas detectadas; no se duplicarán los componentes existentes.
- **Verificación:** lectura del plan/estado; búsqueda de símbolos y lectura directa de arranque, base de datos, sincronización, perfil, estadísticas, biblioteca y servicios.
- **Comandos posteriores:** `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado posterior:** análisis sin errores/warnings (30 issues informativos); 7 pruebas pasan.

### A3 — Dependencias SQLite descontinuadas

- **Estado:** [x] Hecho y verificado.
- **Cambio:** se quitó `sqlite3_flutter_libs` de dependencias directas con `flutter pub remove`; `sqlite3: ^3.9.3` ya provee SQLite mediante native assets/hooks. `drift_flutter 0.3.1` lo conserva como dependencia transitiva no-op para evitar versiones antiguas de Flutter scripts.
- **Paleta:** no existe dependencia `palette_generator`; no correspondía reemplazarla. La extracción de color existente no usaba ese paquete.
- **Prueba:** `test/database_compatibility_test.dart` crea una base Drift en disco, la cierra y vuelve a abrirla, comprobando que conserva los estantes sembrados.
- **Comandos:** `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`; `flutter build apk --debug`; `flutter build windows`.
- **Resultado:** análisis sin errores/warnings (30 issues informativos); 8 pruebas pasan; APK Android y Windows Release compilan; persistencia tras reabrir verificada.
- **Esquema:** sin cambio de esquema; `schemaVersion` no requería incremento ni migración.
- **Commit:** este registro se versiona en el commit `A3` de la tarea.

### A4 — Eliminar NY Times

- **Estado:** [x] Hecho y verificado.
- **Cambio:** eliminados el servicio NY Times, su API key del modelo de ajustes y sus textos. Explorar combina tendencias de Open Library con búsquedas de ficción/no ficción en Google Books y Open Library; la clave de Google Books es opcional.
- **Límites:** las respuestas HTTP 429 se conservan como error tipado; Explorar muestra el aviso aun si usa el catálogo de respaldo, y la búsqueda online/escáner informa el error si ambos catálogos están limitados.
- **Compatibilidad:** los ajustes guardados previamente con una clave NY Times se siguen leyendo porque el campo desconocido se ignora al deserializar.
- **Pruebas:** dos pruebas con HTTP simulado comprueban recomendaciones sin API key y la comunicación del 429, sin solicitudes de red reales.
- **Verificación:** búsqueda sin coincidencias `NYT|NY Times|nytApiKey|nytimes|nytimes\.com|nyt_` en `lib/`; formato Dart; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** ninguna referencia NYT en `lib/`; 10 pruebas pasan; análisis sin errores ni warnings (30 diagnósticos informativos preexistentes).
- **Commit:** este registro se versiona en el commit `A4` de la tarea.

### B1 — Restauración completa del ZIP

- **Estado:** [x] Hecho y verificado.
- **Cambio:** el ZIP conserva sus CSV legibles y añade un snapshot JSON completo con libros, relecturas, sesiones, citas/notas, compras, estantes, catálogos de géneros/etiquetas, series, metas, decoraciones, perfil y ajustes. Las portadas/lomos locales se empaquetan como archivos y se restauran al almacenamiento privado local con rutas nuevas.
- **Importación:** los backups completos se fusionan por ID (la copia importada prevalece para entidades con el mismo ID); los registros ajenos a la copia se mantienen. CSV y ZIP antiguos que solo contienen `books.csv` conservan la importación anterior.
- **Prueba:** exportar snapshot de Drift con todas las entidades y dos imágenes, restaurar en una base vacía, comparar cada colección y preferencias, volver a importar y comprobar que las cantidades siguen iguales y los bytes de ambas imágenes se conservan.
- **Verificación:** `dart format` sobre archivos modificados; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** análisis sin errores ni warnings (30 diagnósticos informativos); 11 pruebas pasan. La prueba de integración verifica restauración completa y repetida sin duplicados.
- **Esquema:** sin cambio de tablas/columnas; se amplía el JSON del snapshot con catálogos opcionales compatibles con snapshots previos.
- **Commit:** este registro se versiona en el commit `B1` de la tarea.

### B2 — IDs fijos de estantes y géneros

- **Estado:** [x] Hecho y verificado.
- **Cambio:** centralizado el generador de ID de los géneros por posición canónica y declarado el mapa fijo de IDs para los cinco estantes del sistema.
- **Migración:** Drift `schemaVersion` 2 migra filas del sistema con IDs antiguos por slug/nombre normalizado, conserva la versión más reciente, actualiza referencias de libros, decoraciones y cola de sync, y elimina duplicados. Los géneros predeterminados quedan con `genre_1...genre_N`.
- **Pruebas:** una base con `user_version=1` y IDs heredados migra estante, género y relaciones; dos instalaciones nuevas fusionadas por `SyncMerger` conservan exactamente un estante «Leyendo» y un género «Ficción».
- **Verificación:** `dart format` sobre cambios; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** análisis sin errores ni warnings (30 diagnósticos informativos); 13 pruebas pasan, incluidas las dos nuevas de migración/merge.
- **Commit:** este registro se versiona en el commit `B2` de la tarea.

### B3 — Sincronización sin sobrescrituras

- **Estado:** [x] Hecho y verificado.
- **Cambio:** Google Drive lista y descarga todos los archivos `readlog_changes_<deviceId>` paginando resultados; también lee el snapshot compartido legado. Cada cliente crea/actualiza exclusivamente el archivo con su propio ID de dispositivo dentro de `appDataFolder`.
- **Merge:** las entidades se fusionan por `updatedAt` UTC; los empates se resuelven de forma determinista con `deviceId`. Los borrados viajan como tombstones y se conservan. Perfil y ajustes incluyen sus marcas de tiempo.
- **Cola y reintentos:** cada sync captura las operaciones pendientes y solo las elimina después de subir correctamente el archivo propio; fallos de lectura/subida no descartan la cola. Las operaciones nuevas durante un sync se conservan para el siguiente intento. Las ediciones realizadas durante el pull también se protegen al aplicar el merge.
- **Cobertura Drive simulado:** cinco pruebas cubren cambios simultáneos con empate de fecha, propagación de borrados, trabajo offline, reintento tras fallo de subida y edición local concurrente durante el pull.
- **Integridad:** se añadió encolado para relecturas, géneros personalizados e importaciones de backup, que antes no generaban operaciones de sync.
- **Esquema:** sin cambio requerido; todas las entidades relacionales sincronizables ya tienen `updatedAt` y `deletedAt` desde el esquema Drift existente.
- **Verificación:** `dart format lib/data/repositories/readlog_repository.dart lib/data/services/google_drive_sync_service.dart lib/domain/use_cases/sync_merger.dart test/sync_repository_test.dart`; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** análisis sin errores/warnings; 18 pruebas pasan. Quedan diagnósticos informativos de Flutter ya existentes.
- **Commit:** este registro se versiona en el commit `B3` de la tarea.

### B4 — Credenciales seguras en Android

- **Estado:** [x] Hecho y verificado.
- **Cambio:** se añadió `flutter_secure_storage` 11.2.0. Android guarda y lee credenciales mediante Keystore; Windows conserva su implementación DPAPI y las demás plataformas mantienen el comportamiento previo.
- **Migración:** en el primer acceso Android se copian al almacenamiento seguro todas las claves del JSON anterior que aún no existan allí. El archivo se elimina solo cuando las escrituras finalizan; ante error se conserva para poder reintentar. Las claves seguras existentes prevalecen frente al JSON antiguo.
- **Protección Android:** se deshabilitó el backup automático de la aplicación para evitar restaurar datos cifrados sin sus claves de Keystore.
- **Prueba:** un almacenamiento seguro simulado comprueba migración, precedencia de claves existentes, eliminación del archivo en claro y persistencia de nuevas claves solo en el backend seguro.
- **Verificación:** `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`; `flutter build apk --debug`.
- **Resultado:** análisis sin errores/warnings (30 diagnósticos informativos); 19 pruebas pasan; APK Android debug compila.
- **Esquema:** sin cambio de Drift; no se requieren migración de base ni incremento de `schemaVersion`.
- **Commit:** este registro se versiona en el commit `B4` de la tarea.

### C1 — Localización

- **Estado:** [x] Hecho y verificado.
- **Cambio:** se añadieron `l10n.yaml`, el catálogo español `lib/l10n/app_es.arb`, el acceso `context.l10n` y la configuración de delegates/locales de Flutter. Se trasladaron al catálogo los textos visibles de biblioteca, alta/búsqueda de libros, ficha, perfil, metas, estadísticas, colecciones y configuración; los nombres de presets de tema también se obtienen del catálogo.
- **Cobertura:** se comprobó que no quedan textos fijos de interfaz en `lib/ui`; permanecen solo la marca Readlog y valores/datos dinámicos. Se añadió una prueba que carga el catálogo español y verifica mensajes fijos y con parámetros.
- **Verificación:** `flutter gen-l10n`; `dart format` sobre los archivos modificados; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** generación correcta; análisis sin errores ni warnings (32 diagnósticos informativos de Flutter); 20 pruebas pasan, incluida la prueba nueva de localización.
- **Commit:** este registro se versiona en el commit `C1` de la tarea.

### C2 — Búsqueda FTS5

- **Estado:** [x] Hecho y verificado.
- **Cambio:** se añadió `books_fts` con tokenizador `unicode61 remove_diacritics 2`, que indexa título, JSON de autores e ISBN-10/ISBN-13. Triggers sincronizan el índice al insertar, editar o borrar físicamente; las marcas de borrado también quitan el libro del índice.
- **Integración:** la biblioteca y el detalle del estante consultan IDs FTS de forma asíncrona; las búsquedas obsoletas se descartan y los errores SQLite se muestran en la interfaz.
- **Migración:** Drift `schemaVersion` 3 crea/reconstruye el índice y lo rellena a partir de libros existentes. El proceso es idempotente y se ejecuta después de las migraciones previas.
- **Pruebas:** título, autor e ISBN; búsqueda sin tildes y con varias palabras; puntuación sin resultados; edición, borrado lógico, integración del `LibraryViewModel` y actualización desde una base existente.
- **Verificación:** `dart format` sobre los archivos modificados; `flutter test test/catalog_migration_test.dart test/fts_search_test.dart --reporter expanded`; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** migraciones y pruebas FTS dirigidas pasan; análisis sin errores ni warnings (32 diagnósticos informativos); 24 pruebas pasan en la suite completa.
- **Esquema:** versión 3, con migración de índices FTS; no se alteraron las tablas relacionales.
- **Commit:** este registro se versiona en el commit `C2` de la tarea.

### C3 — Perfil editable

- **Estado:** [x] Hecho y verificado.
- **Cambio:** el perfil tiene una acción para editar foto, nombre, usuario y biografía. La foto elegida se copia al almacenamiento local persistente y su ruta se guarda junto al perfil.
- **Tarjetas:** el editor permite activar/ocultar y reordenar con controles de subir/bajar las tarjetas visibles del perfil.
- **Persistencia:** el repositorio guarda datos y preferencias de tarjetas; una prueba cierra y vuelve a abrir la base Drift y comprueba que nombre, usuario, biografía, ruta de foto, orden y ocultación se conservan.
- **Pruebas:** `test/profile_test.dart` verifica el editor desde la interfaz, controles de tarjetas, persistencia al reiniciar y escritura local de bytes de foto.
- **Verificación:** `dart format lib/data/services/cover_storage_service.dart lib/ui/features/profile/profile_screen.dart test/profile_test.dart`; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** análisis sin errores ni warnings (35 diagnósticos informativos); 27 pruebas pasan.
- **Esquema:** sin cambio de tablas; datos de perfil siguen guardándose en preferencias JSON.
- **Commit:** este registro se versiona en el commit `C3` de la tarea.

### C4 — Calendario

- **Estado:** [x] Hecho y verificado.
- **Cambio:** el calendario ordena los encabezados y calcula las celdas según el primer día de semana configurado; permite incluir días de meses contiguos y dibuja/oculta las líneas de cronología.
- **Interfaz:** el botón de opciones ofrece lunes-domingo, días adyacentes y líneas de cronología; la configuración se persiste mediante `updateSettings`.
- **Pruebas:** `test/calendar_test.dart` verifica semana iniciada en domingo, meses adyacentes anterior/siguiente, encabezados, control de interfaz, líneas visibles y persistencia de ajustes tras reabrir Drift.
- **Verificación:** `flutter gen-l10n`; `dart format lib/domain/use_cases/calendar_layout.dart lib/ui/features/profile/profile_screen.dart test/calendar_test.dart`; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** análisis sin errores ni warnings (38 diagnósticos informativos); 30 pruebas pasan.
- **Esquema:** sin cambio de tablas; se reutilizan preferencias JSON existentes.
- **Commit:** este registro se versiona en el commit `C4` de la tarea.

### C5 — Resúmenes como imagen

- **Estado:** [x] Hecho y verificado.
- **Cambio:** las tarjetas mensual y anual se renderizan dentro de `RepaintBoundary`; se pueden compartir como PNG o guardar con el selector de archivos. Se mantiene la opción anterior de compartir el resumen como texto.
- **Errores:** fallos de captura, guardado o compartición se comunican mediante SnackBar localizado.
- **Prueba:** `test/summary_image_test.dart` captura un widget renderizado y verifica la firma PNG; ejecución del test enfocada y suite completa.
- **Verificación:** `dart format lib/ui/features/stats/stats_screen.dart lib/ui/features/stats/summary_image.dart test/summary_image_test.dart`; `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado:** análisis sin errores ni warnings (39 diagnósticos informativos); 31 pruebas pasan.
- **Esquema:** sin cambio de datos.
- **Commit:** este registro se versiona en el commit `C5` de la tarea.

### C6 — Vista de biblioteca en lista

- **Estado:** [x] Hecho y verificado.
- **Cambio:** las tarjetas de lista muestran título, autor, calificación, estante/estado, cada género y páginas.
- **Robustez visual:** la portada de reserva adapta su contenido al espacio real disponible y evita overflow en los leading pequeños de `ListTile`.
- **Pruebas:** `test/library_list_test.dart` verifica los campos en la interfaz y la persistencia del modo lista tras reabrir la base.
- **Verificación:** `dart format lib/ui/core/widgets/book_cover_widget.dart lib/ui/features/library/library_screen.dart test/library_list_test.dart`; `flutter test test/library_list_test.dart --reporter expanded`; `flutter analyze --no-fatal-infos`; `flutter test --reporter expanded`.
- **Resultado:** prueba enfocada y suite completa pasan (33 pruebas); análisis sin errores ni warnings (42 diagnósticos informativos de Flutter).
- **Esquema:** sin cambio de tablas.
- **Commit:** este registro se versiona en el commit `C6` de la tarea.

### C7 — Gestión de estantes, géneros y etiquetas

- **Estado:** [x] Hecho y verificado.
- **Interfaz:** se añadió una pantalla accesible desde el menú de biblioteca con pestañas para estantes, géneros y etiquetas. Permite crear y renombrar entradas, ordenar y ocultar estantes, y eliminar entradas tras confirmación.
- **Integridad:** borrar un estante personalizado mueve sus libros a «Por Leer», elimina lógicamente sus decoraciones y sincroniza el tombstone; los estantes del sistema no se pueden borrar. Renombrar/eliminar géneros y etiquetas actualiza los libros afectados y conserva la sincronización de catálogos.
- **Pruebas:** `test/library_catalog_manager_test.dart` recorre creación, renombrado, ocultación, reordenamiento, confirmación/borrado y cambios asociados en libros; otra prueba cierra y vuelve a abrir Drift para verificar orden, visibilidad y catálogos persistentes.
- **Verificación:** `flutter gen-l10n`; `dart format` sobre archivos modificados; `flutter test test/library_catalog_manager_test.dart --reporter expanded`; `flutter analyze --no-fatal-infos`; `flutter test --reporter expanded`.
- **Resultado:** 35 pruebas pasan en la suite completa; análisis sin errores ni warnings (46 diagnósticos informativos/deprecaciones).
- **Esquema:** sin cambio de tablas; se reutilizan tablas existentes de estantes, géneros y etiquetas.
- **Commit:** este registro se versiona en el commit `C7` de la tarea.

### C8 — Reseña y capítulos

- **Estado:** [x] Hecho y verificado.
- **Cambio:** la ficha permite guardar reseñas y capítulos totales opcionales por libro, registrar capítulos leídos en cada sesión y consultar el total en estadísticas. La entrada de capítulos inválida se rechaza con un mensaje localizado.
- **Persistencia y migración:** Drift sube a schema v4; la migración añade los campos sin perder datos de versiones anteriores. Reseñas y contadores se conservan al cerrar y reabrir la base.
- **Pruebas:** `test/book_review_chapters_test.dart` comprueba migración v3→v4, persistencia tras reapertura y flujos de edición/sesión/estadística. Se ajustaron los fixtures de migración existentes para representar correctamente esquemas anteriores sin las columnas nuevas.
- **Verificación:** `flutter gen-l10n`; `dart format` sobre archivos modificados; `flutter test test/book_review_chapters_test.dart test/domain_services_test.dart --reporter expanded`; `flutter analyze --no-fatal-infos`; `flutter test --reporter expanded`.
- **Resultado:** 38 pruebas pasan; análisis sin errores ni warnings (49 diagnósticos informativos/deprecaciones).
- **Commit:** este registro se versiona en el commit `C8` de la tarea.

### C9 — Lomo fotográfico

- **Estado:** [x] (actualizado 20 dic: validado en celular y Windows; ATL instalado; la cámara solo se probó en celular). El texto de abajo es el registro del 17 dic.
- **Cambio:** se puede elegir una imagen en Android/Windows y tomar una foto desde Android. El editor permite girar 90°, recortar desde el centro y ajustar brillo/saturación; el resultado JPEG y el color medio se guardan en la ficha del libro.
- **Persistencia y pruebas:** `test/spine_image_editor_test.dart` comprueba el procesamiento de píxeles, errores de formato, controles de giro del editor y persistencia del archivo/ruta al reabrir Drift.
- **Verificación:** `flutter gen-l10n`; `dart format` sobre archivos modificados; `flutter test test/spine_image_editor_test.dart --reporter expanded`; `flutter analyze --no-fatal-infos`; `flutter test --reporter expanded`; `flutter build apk --debug`; `flutter build windows`.
- **Resultado:** 42 pruebas pasan; análisis sin errores ni warnings (53 diagnósticos informativos/deprecaciones); APK debug Android compila. Windows falla en `flutter_secure_storage_windows` porque falta `atlstr.h`. Se intentó modificar Visual Studio desde el shell, pero requiere elevación no disponible en esta sesión.
- **Acción pendiente:** instalar como administrador el componente **C++ ATL for v143 build tools** de Visual Studio Build Tools 2022 y repetir `flutter build windows`. Ver `BLOQUEOS.md`.
- **Commit:** este registro se versiona en el commit `C9` de la tarea.

### E2 — Verificación final (parcial; reemplazada por la entrada E2 posterior)

- **Estado:** [!] Histórico: build Windows bloqueado entonces por ATL, ya resuelto.
- **Comandos:** `dart format lib test`; `flutter analyze --no-fatal-infos`; `flutter test --reporter expanded`; `flutter build apk --debug`; `flutter build windows` (intentado previamente).
- **Resultado:** formato sin cambios; análisis exit 0, sin errores ni warnings y con 53 diagnósticos informativos/deprecaciones; 42 pruebas pasan; APK Android debug compila. Windows no compila por falta de `atlstr.h`; requiere el componente ATL para VS Build Tools 2022 con permisos de administrador.
- **Bloqueo:** registrado en `BLOQUEOS.md`; no se repitió el build Windows sin haber instalado el componente.

### E3 — Informe y validación manual (reemplazada por la entrada E3 posterior)

- **Estado:** [x] Hecho.
- **Cambio:** `IMPLEMENTATION_STATUS.md` refleja el estado actual y sus brechas; `VALIDACION_MANUAL.md` contiene pasos breves para OAuth/sync, cámara, notificaciones, widgets, lector USB e importaciones con archivos reales.
- **Pendiente del plan:** C10–C14, D1–D2 y E1 siguen sin completar. C9 y E2 quedan `[!]` hasta resolver ATL y verificar en Windows.
- **Verificación:** lectura de `PLAN_PENDIENTE.md`, `IMPLEMENTATION_STATUS.md`, `PROGRESO.md` y `BLOQUEOS.md`; `git diff --check`.
- **Commit:** este registro se versiona junto con E3.

### Incidencia móvil — Arranque y alta desde biblioteca vacía

- **Estado:** Corregida y verificada.
- **Causa:** Android entregaba `/` como ruta inicial, que prevalecía sobre `/library`; además, la app mezclaba los delegates de `material_ui` con widgets legacy de `flutter/material.dart`. El botón de biblioteca vacía navegaba a `/add-book`, ruta inexistente.
- **Cambio:** se fuerza `initialLocation` de GoRouter, se registran los delegates de `flutter_localizations`, el botón abre el selector existente y el selector se puede desplazar en pantallas bajas.
- **Prueba:** `test/widget_test.dart` abre la app desde la ruta de plataforma `/`, verifica Biblioteca y el selector «Buscar en línea».
- **Verificación:** `dart format` sobre los archivos modificados; `flutter analyze --no-fatal-infos`; `flutter test --reporter expanded`; `flutter build apk --debug`.
- **Resultado:** análisis exit 0, sin errores ni warnings (55 infos/deprecaciones); 43 pruebas pasan; APK debug Android compila. El build Windows permanece bloqueado por ATL (BLOQUEOS.md).

### F3 (parcial) — Decoraciones apoyadas en la tabla y margen uniforme (reemplazada por la entrada F3 posterior)

- **Estado:** [x] Histórico: el ancho máximo en escritorio se resolvió en la entrada F3 siguiente.
- **Causa:** los 25 PNG de `assets/decorations` tenían entre 12 % y 31 % de borde transparente por lado. El estante medía y colocaba la caja cuadrada, no el dibujo: los objetos flotaban (croissant 25 %, tetera 22 % de borde inferior) y el margen entre ellos variaba.
- **Cambio:** PNG recortados al dibujo (2 px de margen arriba y a los lados, 0 abajo). `DecorationCatalogItem.aspect` guarda la proporción de cada uno; el hueco, el fantasma de arrastre y el tamaño usan esa proporción. Margen fijo de 10 px entre objetos y tamaño base 56 (antes 46 sobre una caja con borde vacío).
- **Pruebas:** `test/decoration_assets_test.dart` comprueba que `aspect` coincide con cada PNG.
- **Verificación:** pendiente en el equipo de Iker: `flutter test`, `flutter analyze` y ver el estante en Android y Windows. Las posiciones guardadas se conservan; con objetos más grandes alguno podría solaparse con su vecino hasta moverlo.

### F4 — Tablas con salto de línea, "+" por hueco y modo edición

- **Estado:** [x] Hecho y verificado en suite automatizada y validado por Iker en dispositivo (20 dic). Sustituye al pellizco libre de C10. Se apoya en el parche F3 (parcial).
- **Cambio:** `ShelfRows` (`lib/ui/core/widgets/shelf_rows.dart`) reparte libros y decoraciones en una o varias tablas: si un objeto pasa del final de la tabla empieza otra. Solo se dibujan tablas con objetos; un estante sin libros no deja tabla ni botones. La lógica pura está en `shelf_layout.dart`.
- **"+" por hueco:** en modo edición hay uno entre objetos contiguos (dos libros juntos comparten uno), otro al principio de cada fila y otro al final. Al tocarlo se abre el selector y la decoración queda en ese hueco.
- **Modo edición:** se activa desde el menú del estante ("Editar rincones"). Aviso superior con "¡Listo!". Cada decoración tiene una ✕ roja para quitarla, se mantiene pulsada para arrastrarla a otro "+", y se toca para cambiar su tamaño. Se quitó el deslizador de posición horizontal de la hoja de edición y el pellizco libre del estante.
- **Datos:** sin cambio de esquema. `positionFraction >= 500` es ahora una posición ordinal (`1000 + coordenada`, el libro `i` vale `i + 1`) que sitúa la decoración entre libros; los valores antiguos (0 a 1) se tratan como "después del último libro", en su orden.
- **Limitación conocida:** como la decoración se ancla a la posición entre libros y no a un libro concreto, al reordenar o añadir libros delante puede desplazarse un hueco.
- **Pruebas:** `test/shelf_layout_test.dart` (orden, filas, "+" únicos, mover) y `test/shelf_rows_test.dart` (modo edición, filas, tabla vacía, toque y arrastre). Sustituyen a `test/shelf_decoration_gesture_test.dart`, que probaba el arrastre libre eliminado.

### F1 — Repisa de madera (`plank.png`) y vistas sobre tabla

- **Estado:** [x] Hecho y verificado.
- **Cambio:** `ShelfLedgeBar` (`lib/ui/core/widgets/book_cover_widget.dart`) usa `assets/shelf/plank.png` con `BlendMode.modulate` suavizado (`Color.lerp(Colors.white, base, 0.45)`) sobre `boardColorHex` y `_FlatPlank` como respaldo. Se corrigió además un desborde de `1.8 px` en la insignia de calificación/progreso sobre lomos 3D estrechos usando `FittedBox`.
- **Prueba:** `test/widget/shelf_plank_test.dart` comprueba `plank.png` + tinte y las vistas portada, lomo 3D, mixta y lista en `LibraryScreen` sin excepciones ni desbordes.
- **Verificación:** `flutter analyze --no-fatal-infos` y `flutter test --no-pub --reporter compact` completos antes del commit `F1` (`7107301`).

### F2 — Libros y decoraciones en la misma fila sobre la tabla

- **Estado:** [x] Hecho y verificado.
- **Cambio:** Verificado en `LibraryScreen` con `ShelfRows` que libros y decoraciones comparten exactamente la misma fila y línea base sobre `plank.png` (sin franja aparte debajo), migrando posiciones previas `0..1` sin pérdida y conservando tanto el redimensionado (al tocar la decoración) como el arrastre entre huecos en modo edición.
- **Prueba:** `test/widget/shelf_decorations_f2_test.dart` verifica misma fila/línea base, migración ordenada de posiciones heredadas `0.2`/`0.8`, redimensionado con `Slider`, arrastre a otro hueco `+` y persistencia al reabrir SQLite.
- **Verificación:** `flutter analyze --no-fatal-infos` y `flutter test --no-pub --reporter compact` completos para el commit `F2`.

### F5 — Ajustes de estantería: madera, luz, fondo de pared y más decoraciones

- **Estado:** [x] Hecho y verificado.
- **Cambio:** `AppSettings` gana `shelfWoodStyle`, `shelfLighting` y `shelfWallStyle` (persistidos en el JSON de ajustes, sin cambio de esquema Drift). `ShelfStyleControls` ofrece 7 maderas (incluido "Por estante", que conserva el color de cada balda), 4 luces y 5 fondos de pared, y está en Ajustes y en la hoja "Estanterías y visualización". `resolveBoardColorHex` aplica la madera global al tinte de `plank.png` en `ShelfRows` y en la vista previa de personalizar estante; `ShelfLedgeBar` dibuja el brillo de luz (`_ShelfLightingGlow`) y `ShelfWallBackdrop` pinta la pared (`_ShelfWallPainter`: estuco, paneles, ladrillo, biblioteca) tras la lista de estanterías. Se añadió el icono de reserva `Icons.lightbulb_outline_rounded` para el farolillo (el icono `lantern_rounded` no existe) y se retiró el parámetro `hint` sin uso de `_TextEntryDialog`.
- **Decoraciones:** 6 PNG nuevos en `assets/decorations/` (suculenta, galletas, farolillo, sujetalibros, polaroid, vinilo) con su clave, etiqueta, icono, color y `aspect` en `ReadlogCatalogs.decorationCategories`.
- **Pruebas:** `test/widget/shelf_style_f5_test.dart` cubre `resolveBoardColorHex`, los controles, `ShelfWallBackdrop` y la aplicación integrada en `LibraryScreen`. `test/decoration_assets_test.dart` ya verifica la proporción de los PNG nuevos.
- **Verificación:** `dart format lib test`; `flutter analyze --no-fatal-infos` sin errores ni warnings (82 infos/deprecaciones); `flutter test` completo: 90 pruebas pasan.

### F3 — Proporciones: columna centrada con ancho máximo en escritorio (versión final)

- **Estado:** [x] Hecho y verificado.
- **Cambio:** la lista de estantes se envuelve en `Center` + `ConstrainedBox(maxWidth: kShelfColumnMaxWidth = 1200)` dentro de `ShelfWallBackdrop`, así en pantallas anchas el estante queda como columna centrada y en móvil sigue a todo lo ancho. Se aprovechó para corregir un desborde real de la cabecera de `_ShelfSection`: el nombre del estante ahora es `Flexible` con elipsis dentro de un `Expanded`, por lo que nombres largos ya no rompen la fila en pantallas estrechas.
- **Pruebas:** `test/widget/shelf_desktop_width_test.dart` verifica que a 1600 px la tabla no supera la columna centrada y queda centrada, y que a 400 px ocupa todo el ancho sin desbordes (el caso móvil destapó el desborde de la cabecera, ya corregido).
- **Verificación:** `dart format`; `flutter analyze --no-fatal-infos` sin errores ni warnings; `flutter test` completo: 92 pruebas pasan.

### F6 — Revisión visual

- **Estado:** [x] Hecho en automatizado y validado visualmente por Iker en dispositivo (20 dic).
- **Cambio:** `test/widget/visual_review_f6_test.dart` monta `LibraryScreen` con textos extremos (estante de nombre largo, título/autor largos, decoración) en 360x640, 768x1024 y 1280x800, con tema oscuro (`midnight`) y claro (`parchment`), y exige `takeException() == null` en cada combinación. La pasada destapó y verificó la corrección del desborde de cabecera de estante.
- **Validación:** revisión visual en Android/Windows reales validada por Iker (20 dic).
- **Verificación:** `flutter test test/widget/visual_review_f6_test.dart` y suite completa.

### G2 — Limpieza técnica

- **Estado:** [x] Hecho y verificado.
- **Cambio:** `db.dispose()` → `db.close()` en `kobo_import_service.dart` y su test; import sin usar retirado de `settings_test.dart`; `RadioListTile` con `groupValue`/`onChanged` migrados a `RadioGroup` (hoja de orden de estante y selector de tema en Ajustes); `BuildContext` tras `await` en `_exportLibrary` capturado como `l10n` antes del bucle.
- **Verificación:** `flutter analyze --no-fatal-infos` sin warnings en los archivos tocados (los infos de deprecación de `material.dart`/`localizations` persisten por la migración a `material_ui`); `flutter test` completo: 93 pruebas pasan.

### G3 — .gitignore

- **Estado:** [x] Hecho.
- **Cambio:** el archivo ya cubría `*.jks`, `*.keystore`, `key.properties`, `google-services.json`, `.env*`, `*.pem`, `*.patch`, `*.zip` y `.claude/`; se añadió `client_secret*.json`.
- **Verificación:** `git check-ignore` confirma que los patrones aplican.

### G1 — Aviso de optimización de batería al activar recordatorios

- **Estado:** [x] Implementado y validado en dispositivo por Iker (20 dic); el diálogo y el canal también están cubiertos por tests de widget.
- **Cambio:** al activar los recordatorios con permiso concedido, `SettingsScreen` muestra un diálogo "Optimización de batería" con el mensaje de desactivar la optimización y dos acciones: "Ahora no" y "Abrir ajustes". El botón invoca el MethodChannel nativo `readlog/app_settings` → `openBatteryOptimization`, que en `MainActivity.kt` abre `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` (con `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` en el manifiesto) y, si falla, la pantalla `ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS`.
- **Pruebas:** `reminder_settings_test.dart` verifica el diálogo y su cierre; los textos nuevos están en ARB (`reminderBattery*`).
- **Verificación:** `flutter analyze` sin warnings nuevos; tests de recordatorios y ajustes en verde; `flutter build apk --debug` para validar Kotlin/manifiesto.

### G4 — Firma de release (parcial; reemplazada por la entrada G4 del 19 dic)

- **Estado:** [x] Histórico: keystore y OAuth resueltos el 19–20 dic.
- **Cambio:** `android/app/build.gradle.kts` lee `android/key.properties` (ignorado por git) y crea `signingConfigs.release` cuando existe; sin él se mantiene la firma debug para que `flutter run --release` siga funcionando. Para generar el keystore: `keytool -genkey -v -keystore %USERPROFILE%\readlog-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias readlog` y crear `android/key.properties` con `storePassword`, `keyPassword`, `keyAlias`, `storeFile`.
- **Pendiente:** generar el keystore, registrar su huella SHA-1 en el cliente OAuth Android de Google Cloud y construir `flutter build apk --release`.
- **Verificación:** `flutter build apk --release` compila con la firma debug de respaldo.

### G5 — Consentimiento OAuth en producción

- **Estado:** [x] Hecho el 20 dic: pantalla de consentimiento publicada en producción desde Google Cloud Console. Condiciones de servicio omitidas en ese momento; los textos legales (términos y política de privacidad) ya están publicados.

### E2 — Verificación final (versión final)

- **Estado:** [x] Todo en verde.
- **Comandos:** `dart format --output=none --set-exit-if-changed lib test` (79 archivos, 0 cambios); `flutter analyze --no-fatal-infos` (sin errores ni warnings, ~78 infos/deprecaciones de `material_ui`); `flutter test` (93 pruebas); `flutter build apk --release` (91,1 MB); `flutter build windows` (`readlog.exe`, ATL ya instalado).

### E3 — Informe actualizado (versión final)

- **Estado:** [x] Hecho.
- **Cambio:** `IMPLEMENTATION_STATUS.md` refleja F1–F6, G1–G5, OAuth/Drive funcionando y Windows compilando; `VALIDACION_MANUAL.md` marca OAuth, notificaciones y Windows como verificados y añade el punto 8 para la revisión visual de la estantería.

### I1 — Prompts para Gemini (fondos y patrones)

- **Estado:** [x] Validado por Iker el 23 dic (implementación e integración). Comandos no registrados.
- **Cambio:** generados prompts para 10 nuevos patrones de fondo (Madera, Ladrillo, Pergamino, Biblioteca, Galaxia, Seda, Hojas, Nubes, Tela tejida, Piedra) que encajen con el estilo de Readlog (procedurales, tileables, sin objetos definidos). Cada patrón debe tener versión clara y oscura. Los prompts solo existían en la conversación: guardarlos en `docs/PROMPTS_GEMINI.md`.
- **Verificación:** validación de Iker del 23 dic, sin comandos registrados; el plan vigente está en `ESTADO_Y_PLAN_READLOG.md`.

### J14 — Dispositivos: Kobo Sync

- **Estado:** [!] Hecho en código; pendiente validación con `KoboReader.sqlite` real (C13).
- **Cambio:** nueva pantalla `kobo_sync_screen.dart` con guía de 4 pasos para importar desde Kobo, explicación de que es importación (no sincronización continua), y botón para seleccionar `KoboReader.sqlite`. Reutiliza la lógica existente de `KoboImportService.importFromFile`.
- **Rutas:** añadida ruta `/settings/kobo-sync` en `settings_routes.dart` y ruta constante en `settings_search_index.dart`.
- **ARB:** añadidas claves `koboSyncImportOnlyTitle`, `koboSyncImportOnlyDescription`, `koboSyncStepsTitle`, `koboSyncStep1-4` en `app_es.arb`.
- **Pruebas:** `test/widget/settings_test.dart` actualizado para tratar `kobo-sync` como pantalla existente (no placeholder).
- **Verificación:** `flutter gen-l10n`; `flutter analyze --no-fatal-infos` (134 infos/deprecaciones, sin errores); `flutter test` (103 pruebas pasan).
- **Commit:** este registro se versiona en el commit `J14` de la tarea.

### J15 (parcial) — Ayuda e información: Acerca de

- **Validación (22 dic):** Iker confirmó que muestra la versión real y abre las licencias; el resto de J15 sigue sin construir.

- **Estado:** [!] Pantalla "Acerca de" creada; resto de J15 bloqueado por textos legales y assets.
- **Cambio:** nueva pantalla `about_screen.dart` con versión, nombre de la app, descripción y botón para mostrar licencias (usando `showLicensePage`).
- **Rutas:** añadida ruta `/settings/about` en `settings_routes.dart` y ruta constante en `settings_search_index.dart`.
- **ARB:** añadidas claves `appName`, `appDescription`, `appVersion`, `licenses` en `app_es.arb`.
- **Pruebas:** `test/widget/settings_test.dart` actualizado para tratar `about` como pantalla existente (no placeholder).
- **Verificación:** `flutter gen-l10n`; `flutter analyze --no-fatal-infos` (135 infos/deprecaciones, sin errores); tests de settings pasan.
- **Commit:** este registro se versiona en el commit `J15_parcial` de la tarea.

### J1 — Índice de Configuración

- **Estado:** [x] Validado el 23 dic en celular y Windows. Antes: pruebas en verde (146 el 20 dic); se entregó el 17 dic como parche sin compilar y luego se aplicó y probó.
- **Cambio:** `SettingsScreen` sale de `lib/app.dart` y pasa a `lib/ui/features/settings/`: índice con buscador, tarjeta de perfil (abre el editor actual, ahora público como `ProfileEditorDialog`), secciones CUENTA, APARIENCIA, BIBLIOTECA y LECTURA (solo con filas cuyo destino existe) y versión al pie con `package_info_plus`. Subpantallas con el código movido tal cual: Sincronización, Importar y exportar, Claves de búsqueda, Tema, Fondo, Estantería, Velocidad y Recordatorios (solo Android). Rutas `/settings/...` en `settings_routes.dart`; `app.dart` solo las registra.
- **Búsqueda:** un único índice (`settings_search_index.dart`) con filas, ajustes anidados y sinónimos desde ARB; ignora tildes y exige todas las palabras.
- **Pruebas:** `settings_test.dart` (índice, cada fila abre su pantalla, búsqueda anidada, Fondo, Tema, Velocidad), `reminder_settings_test.dart` (ahora sobre `RemindersSettingsScreen`) y `test/unit/settings_search_index_test.dart`.
- **Validación (23 dic):** `flutter pub get`; `package_info_plus` registrado en el plugin de Windows (`.dart_tool\flutter_build\dart_plugin_registrant.dart`, línea 336; el paquete es solo Dart); `flutter gen-l10n` sin cambios en `lib/l10n/generated/`; `flutter run -d windows` abre Configuración con «Readlog v1.0.0»; en celular también aparece la versión.

### J (botones del índice) — filas de J2 a J15

- **Estado:** [!] Solo botones, sin lógica; las filas sin pantalla siguen en "Próximamente". Pruebas en verde; el índice (J1) está validado el 23 dic, pero las filas sin pantalla no se han revisado a mano.
- **Cambio:** el índice de Configuración tiene ahora las seis secciones con una fila por tarea J. La tarjeta de perfil abre Cuenta (J2, `/settings/account`) y "Notificaciones" sustituye a la fila Recordatorios (J3, `/settings/notifications`). Series, Ordenar biblioteca (nueva ruta `/library/tidy`), Metas, Citas y notas y Registros de compra abren sus pantallas existentes. Idioma, Diseño del perfil, Visualización del calendario, Colores de portada, Estanterías, Géneros, Etiquetas, Resúmenes, Kobo Sync y las seis filas de Ayuda e información abren `SettingsPlaceholderScreen` ("Próximamente") hasta que se haga su tarea.
- **Pendiente:** cada tarea sustituye su destino provisional (`SettingsRoutes.soon(id)`) por su pantalla real. `settings_index_screen.dart` (restos de un intento anterior) se eliminó el 17 dic.

### Revisión de los commits de Devin (17 dic)

- **Estado:** [x] Revisión hecha; las correcciones se aplicaron después y las pruebas pasan.
- **Alcance:** 13 commits (F3, F5, F6, G1–G5, E2/E3, J1, J2, J3, J14, J15 parcial). Sin claves ni secretos en ningún commit. F3, F5, F6, G1–G5, J14 y J15 coinciden con el plan.
- **Hallazgos:** archivo de build versionado (K1); J2 con "Exportar y eliminar" que no exportaba, borrado que no reiniciaba ajustes ni estantes y borrado de Drive que no usaba `appDataFolder`; J3 con canal de batería equivocado y resumen mensual sin programar (K2); claves ARB duplicadas, código muerto, versión fija y paso de Kobo contradictorio.
- **Verificación:** lectura de diffs y del código actual; los parches se comprobaron con `git apply --check` en un clon limpio. No se compiló ni se ejecutó `flutter analyze` ni `flutter test`.

### Correcciones menores (17 dic)

- **Estado:** [x] Parche aplicado; las pruebas pasan (146 el 20 dic).
- **Cambio:** `app_es.arb` sin claves duplicadas (con prueba `test/unit/arb_keys_test.dart`); borrado `settings_index_screen.dart`; "Acerca de" lee la versión real con `appVersionLoader` y se quitó la clave `appVersion`; pasos 2 y 3 de Kobo reordenados. Archivos generados de l10n editados a mano.
- **Comandos pendientes:** `flutter gen-l10n` (no debe cambiar `lib/l10n/generated/`), `flutter analyze --no-fatal-infos`, `flutter test`.

### J2 — Cuenta: corrección del borrado de datos (17 dic)

- **Validación (22 dic):** Iker confirmó en dispositivo los tres escenarios de borrado (Drive desconectado, conservando la copia, borrándola); quedan los 5 estantes por defecto, perfil y ajustes de fábrica.

- **Estado:** [!] Parche del 17 dic aplicado y probado (K3 cerrada el 20 dic); falta validación en dispositivo.
- **Cambio:** `AppDatabase.wipeAllData()` borra todas las tablas (incluida `app_preferences`) en una transacción y vuelve a sembrar estantes y géneros; `deleteAllData` borra antes la copia de Drive si se pidió, restablece perfil y ajustes, borra las imágenes guardadas y cierra la sesión de Drive si su copia se conserva o falla; devuelve el error de Drive para avisar al usuario. `deleteAllUserFiles` usa `appDataFolder`, el token válido y paginación, y avisa si algún archivo no se borró. El botón "Exportar y eliminar" pasa a "Continuar" (el aviso de exportar antes se mantiene).
- **Pruebas:** `test/unit/delete_all_data_test.dart` (4 casos). Faltan las de widget (K3).
- **Comandos pendientes:** `flutter gen-l10n`, `flutter analyze --no-fatal-infos`, `flutter test`.

### J3 — Notificaciones (estado al 17 dic)

- **Validación (22 dic):** Iker confirmó en Android que la notificación mensual llega el día 1 a las 9:00 y que el botón de batería abre los ajustes.

- **Estado:** [!] Registro del 17 dic. Los defectos se corrigieron en K2 (20 dic); falta validar en dispositivo.
- **Cambio:** `notifications_screen.dart` con interruptor, días, hora, aviso de batería y resumen mensual; `ReadingReminderService.synchronizeMonthly` y `ReminderSchedulePlanner.planMonthly` añadidos.
- **Pendiente:** el botón de batería usa el canal `com.readlog.readlog/battery` (no existe; el real es `readlog/app_settings`); nada llama a `synchronizeMonthly`; falta la prueba del planificador mensual.

### Licencia y coautores (17 dic)

- **Estado:** [x] Hecho.
- **Cambio:** `LICENSE` (MIT) y sección "Licencia" en `README.md`; coautores (Claude y Antigravity) en "Autoría". Los commits nuevos llevan `Co-Authored-By`; el historial anterior no se reescribe.

### J4 — Tema y colores

- **Validación (22 dic):** Iker confirmó en celular y Windows.

- **Estado:** [!] Parche aplicado y probado (146 pruebas el 20 dic); falta revisión en dispositivo y Windows.
- **Decisión:** los temas propios se guardan como JSON en `AppSettings.customThemes` (máximo 3, ids `custom_1`..`custom_3`); no hay cambio de esquema Drift. `backgroundPhotoPath` guarda la ruta de «Tu foto».
- **Migración:** si el JSON de ajustes no tiene `customThemes`, el tema `custom` pasa a `custom_1`; si había colores editados con otro tema elegido, se conservan como `custom_1` sin seleccionarlo. Con `customThemes` presente no se migra.
- **Cambio:** `ThemeSettingsScreen` pasa a ser «Tema y colores» con pestañas Temas y Fondo (`BackgroundSettingsScreen` abre la pestaña Fondo). Temas: tarjetas con vista previa, Claro/Oscuro, crear, editar y eliminar. Fondo: cuadrícula con Ninguno, Puntos, Líneas, Papel, los 27 PNG de `assets/fondos/` y «Tu foto» (galería, copia local que reemplaza a la anterior). Los PNG se pintan con `BackgroundImageLayer`, atenuados con el color del tema.
- **Pruebas:** `test/unit/custom_theme_migration_test.dart` (migración, ida y vuelta JSON, ids, catálogo contra `assets/fondos/`, foto) y dos pruebas de widget nuevas en `settings_test.dart` (fondos y temas propios).
- **Comandos pendientes:** `flutter gen-l10n`, `flutter analyze --no-fatal-infos`, `flutter test`.


### G4 — Build release, firma e icono de notificación (19 dic; versión final)

- **Estado:** [x] Release compilado e instalado; permiso de notificaciones validado en release; cliente OAuth Android creado y login con Drive confirmado en release (20 dic).
- **Build release:** `flutter build apk --release` falló una vez porque el paquete `sqlite3` no pudo descargar su binario desde `github.com` (tiempo de espera de red). Al reintentar compiló (106,3 MB; antes 91,1 MB en E2, el aumento se debe a los 27 fondos PNG de J4, confirmado por Iker).
- **Firma:** `android/key.properties` y el keystore `readlog-upload-keystore.jks` (alias `upload`) creados y guardados fuera del repositorio. El build release ya firma con ellos.
- **Instalación:** la firma debug y la release no coinciden (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`); hubo que desinstalar la app para instalar la release (se pierden los datos locales; se restauran desde Google Drive o desde una copia de seguridad).
- **Causa del icono:** en el build release, el reductor de recursos de Android (R8/resource shrinking, activo por defecto en Flutter release) eliminaba `ic_readlog_notification` porque solo se referencia por nombre desde Dart (`AndroidInitializationSettings('ic_readlog_notification')`). El build debug no lo elimina. Síntoma: `PlatformException(invalid_icon)` en `ReadingReminderService.initialize`, llamado desde `requestPermission()`, que impedía que se pidiera el permiso de notificaciones (el interruptor se quedaba apagado sin diálogo).
- **Solución:** `android/app/src/main/res/raw/keep.xml` con `tools:keep="@drawable/ic_readlog_notification"`.
- **Verificación:** confirmado con `aapt2 dump resources` que el icono faltaba en el APK release antes del cambio; en debug el permiso ya aparecía y el interruptor se quedaba activado; en release, tras el cambio, el permiso aparece correctamente (confirmado por Iker).
- **Pendiente:** comprobar en release que la notificación llega a la hora programada. El diálogo de optimización de batería (G1) ya está validado. El tamaño del APK (106,3 MB) se debe a los 27 fondos PNG, confirmado por Iker.

### Cierre K1, K3 y OAuth (20 dic)

- **Estado:** [x] Hecho.
- **K1:** `git ls-files android/build` vacío; no hay archivo de build versionado.
- **K3:** pruebas de widget de la cuenta (J2) en verde (4 casos en `account_screen_test`).
- **G4–G5:** cliente OAuth Android con la huella SHA-1 del keystore de subida; inicio de sesión con Drive confirmado en release; consentimiento OAuth publicado en producción.
- **Pendiente:** validación en dispositivo de J1–J3, J9, J13, J14 y J15.

### K2 — Corrección de J3: canal de batería y programación mensual

- **Validación (22 dic):** confirmada junto con J3, ver arriba.

- **Estado:** [!] Hecho en código; pendiente validar en dispositivo que la notificación llega el día 1 a las 9:00.
- **Cambio:** el botón de batería ahora usa el canal `readlog/app_settings` correcto (desde commit 390d315). El resumen mensual se programa en `main.dart` al abrir la app, llamando a `ReadingReminderService.synchronizeMonthly` con los ajustes cargados. Se añadió la prueba del planificador en `test/unit/reminder_monthly_test.dart`.
- **Pruebas:** `test/unit/reminder_monthly_test.dart` verifica la planificación del día 1 con y sin actividad en el mes.
- **Verificación:** `flutter analyze --no-fatal-infos` sin errores ni warnings; `flutter test` (todas las pruebas pasan).
- **Commit:** este registro se versiona en el commit `K2` de la tarea (parte del commit 5fe5b5f).

### J8 — Tarjetas de perfil

- **Estado:** [x] Hecho y revisado por Iker (20 dic).
- **Nota:** no se registró el detalle (comandos y cambios) cuando se hizo.

### J7 — Diseño del perfil

- **Estado:** [x] Validado en celular y Windows por Iker (22 dic), tras `flutter gen-l10n`, `flutter analyze --no-fatal-infos` y `flutter test`.
- **Cambio:** `ProfileShelfStyle` (predeterminada, miniestantería, lomo) y `profileShelfStyle` en `UserProfile` (JSON y `copyWith`; sin cambio de esquema Drift). `ProfileLayout` (`lib/domain/use_cases/profile_layout.dart`) traduce `profileCardsOrder` y `hiddenProfileCards` a los seis widgets (Tarjetas de perfil, Meta anual, Calendario, Cita del día, Estanterías, Libros favoritos); el grupo se oculta con la clave `profile_cards` en `hiddenProfileCards`, que los clientes antiguos ignoran. Nueva pantalla `profile_design_screen.dart` en `/settings/profile-design` con "Elige tus tarjetas" (vista previa real), "Vista de estantes del perfil", "Widgets y orden" (interruptor y arrastre) y "Restablecer valores predeterminados". Las tarjetas salieron de `_buildProfileCard` a `ProfileCardView`, compartido por Perfil y la vista previa. `ProfileEditorDialog` ya no edita tarjetas; enlaza a Diseño del perfil. `BookSpineThumbnail` es nuevo en `book_cover_widget.dart`.
- **Claves:** `profileCardsOrder` tiene diez claves (no siete); la prueba comprueba que las diez se pintan.
- **Cambio visible:** Perfil pinta juntas las cinco tarjetas del grupo, en el sitio de la primera. Antes `goal`, `calendar` y `shelves` quedaban entre ellas.
- **ARB:** nuevas claves `profileDesign*` y `profileShelfStyle*`; se quitaron `profileCardsTitle`, `profileCardsDescription`, `moveCardUp` y `moveCardDown`, que quedaron sin uso.
- **Pruebas:** `test/unit/profile_layout_test.dart`, `test/unit/profile_cards_test.dart` (estilo y JSON), `test/widget/profile_design_screen_test.dart`; ajustadas `profile_test.dart`, `profile_cards_widget_test.dart` y `settings_test.dart`.

### J9 — Visualización del calendario

- **Estado:** [!] Hecho en código; pendiente validar en dispositivo.
- **Cambio (parte A, commit 75d0265):** `calendarTimelineLines` en `AppSettings` (`lib/domain/models/goal_and_profile.dart`) con tres valores: always, withoutEntries, never. Migración desde el booleano `calendarShowTimelineLines` del JSON de ajustes (true → always, false → never). `CalendarLayout` respeta el modo al dibujar líneas.
- **Cambio (parte B, commit 4d2ada2):** nueva pantalla `calendar_settings_screen.dart` con selector de modo de líneas, "Mostrar días fuera del mes", "La semana comienza el" y vista previa viva del calendario. Ruta `/settings/calendar`. El diálogo `_CalendarSettingsDialog` de Perfil se reemplaza por un enlace a esta pantalla.
- **Esquema:** sin cambio de esquema Drift; la migración es del JSON de ajustes, no de la base.
- **Pruebas:** `test/unit/calendar_timeline_mode_test.dart` (migración y cálculo de líneas); `test/widget/calendar_settings_screen_test.dart` (cambio de ajustes y persistencia).
- **Verificación:** `flutter gen-l10n`; `flutter analyze --no-fatal-infos` sin errores ni warnings; `flutter test` (todas las pruebas pasan).
- **Resultados:** análisis OK; pruebas OK.

### J13 — Lectura: velocidad con tarjetas y resúmenes anteriores

- **Estado:** [x] Validado en celular por Iker (22 dic): tarjetas de velocidad y lista de resúmenes anteriores.
- **Cambio (parte A, commit eab68bb):** `ReadingSpeedSettingsScreen` muestra los cinco niveles como tarjetas con nombre (Tranquilo 20, Relajado 30, Constante 40, Ágil 50, Veloz 65 páginas/h), ajuste fino y subtítulo "N páginas/h · X min/página". La fila del índice muestra el subtítulo calculado.
- **Cambio (parte B, parche j13b2_resumenes_anteriores_sin_generados.patch):** nueva pantalla `past_summaries_screen.dart` con lista de resúmenes mensuales y anuales anteriores. `PastSummariesUseCase` obtiene los meses/años con lecturas. Al tocar un resumen, navega a la pantalla existente de resumen. Se listan los meses y años con lecturas; los resúmenes no se guardan, se generan al vuelo al abrirlos.
- **Pruebas:** `test/widget/reading_speed_screen_test.dart` (tarjetas, cambio de velocidad, subtítulo); `test/unit/past_summaries_test.dart` (obtención de meses/años con lecturas).
- **Verificación:** `flutter gen-l10n`; `flutter analyze --no-fatal-infos` sin errores ni warnings; `flutter test` (todas las pruebas pasan).
- **Resultados:** análisis OK; pruebas OK en Windows.

### J6 — Estantería y visualización

- **Estado:** [x] Hecho — validado en dispositivo (25 dic).
- **Entrevista de diseño (24 dic):** la pantalla `/settings/shelf` se amplía con todos los controles y una vista previa viva arriba; la fila del índice pasa a «Estantería y visualización» con subtítulo dinámico («Portada · Estante · M»); la vista previa muestra la primera estantería con libros reales y, si la biblioteca está vacía, libros de muestra con estados variados; los ajustes afectan a toda la Biblioteca (ya eran globales en `AppSettings`, sin cambio de esquema); la hoja de Biblioteca se refactoriza para usar el mismo widget sin cambiar su comportamiento.
- **Cambio:** nuevo `ShelfDisplayControls` (`lib/ui/core/widgets/shelf_display_controls.dart`) con modo de vista, disposición, altura, espaciado, `ShelfStyleControls` (madera/luz/pared), indicadores de progreso y calificación, y elementos visuales; lo usan `ShelfSettingsScreen` y la hoja `_openShelfAppearanceSheet` de la Biblioteca (que queda igual por dentro). Nuevo `ShelfDisplayPreview` (`lib/ui/features/settings/shelf_display_preview.dart`): encabezado de estante real (icono, nombre, contador según `showShelfColors`/`showShelfBookCount`), `ShelfWallBackdrop`, y cuerpo con `ShelfRows` + `BookShelfItemTile` o `BookListTile` según `layoutMode`. `_BookListTile` pasó a ser público en `lib/ui/core/widgets/book_list_tile.dart`. Con biblioteca vacía, seis libros de muestra cubren progreso, valoración, favorito y meta. El índice usa `shelfDisplaySummary` como subtítulo y las claves ARB nuevas/renombradas (`shelvesAndDisplay` = «Estantería y visualización», `shelfPreview` = «Vista previa»; se quitó `settingsShelfSubtitle` sin uso y se amplió `settingsKeywordsShelf`).
- **Pruebas:** `test/widget/shelf_display_settings_test.dart` (3 casos: controles actualizan la vista previa y persisten, muestra con biblioteca vacía, subtítulo del índice). Se corrigió `settings_test.dart`: las filas `shelves`, `genres` y `tags` ya abren pantallas reales desde J11, no la pantalla «Próximamente».
- **Verificación:** `flutter gen-l10n`; `flutter analyze` sin errores en los archivos tocados (quedan avisos preexistentes ajenos a J6); `flutter test` 196 pruebas en verde; `dart format` aplicado.

### J12 — Series, ordenar, importar y exportar

- **Estado:** [x] Hecho — validado en dispositivo (25 dic).
- **Entrevista de diseño (24 dic):** las filas de Series y «Ordenar biblioteca» ya existían y no se tocan. Importar pasa a tener una fila por plataforma (Goodreads, StoryGraph, Bookmory, copia de Readlog y Kobo), cada una con hoja de instrucciones y el mismo selector de archivo genérico; Kobo enlaza a su pantalla de sincronización. Exportar lista el contenido con cuatro grupos amplios y checkboxes (Libros, Lectura, Biblioteca, Cuenta); las dependencias se incluyen solas (Lectura arrastra Libros; citas, sesiones, compras y metas necesitan sus libros).
- **Cambio:** `ImportExportService` gana `ExportGroup` y `filterSnapshot` (pura, exporta un `SyncSnapshot` parcial; la importación ya tolera entidades ausentes y el merge por id hace ganar a lo importado). `ImportExportSettingsScreen` reescrita como `StatefulWidget`: sección Exportar con los cuatro checkboxes y botón, sección Importar con las cinco filas; el checkbox de Libros queda deshabilitado mientras Lectura esté activa. La lógica de `_importKobo` se eliminó (Kobo ya tiene pantalla propia) y `_importCsv` se reutiliza para CSV/ZIP. Índice del buscador: entradas anidadas por plataforma (`nested-import-<plataforma>`); ~26 claves ARB nuevas.
- **Pruebas:** `test/unit/export_groups_test.dart` (4 casos de `filterSnapshot`); `test/widget/import_export_settings_test.dart` (3 casos: contenido de la pantalla, re-inclusión de libros al marcar Lectura, hoja de instrucciones por plataforma).
- **Verificación:** `flutter gen-l10n`; `flutter analyze` sin errores en los archivos tocados; `flutter test` 203 pruebas en verde; `dart format` aplicado.

### L1 — Lector de ebooks: alcance

- **Estado:** [x] Hecho (decisión de paquete y medición de APK).
- **Cambio:** se añade `epub_pro` 5.6.0 a `pubspec.yaml` (parser puro Dart, carga perezosa del ZIP, soporte CFI para posición exacta; no impone UI de lectura). Elegido frente a `epub_rtl` (0.1.0 inmaduro), `advanced_epub_reader` (beta con UI propia) y `epub_view` (widget completo con menos control de progreso).
- **Medición:** APK release android-arm64: 62.842.063 bytes sin la dependencia y 62.842.679 con ella (+616 bytes); hoy ningún código la usa y el tree-shaking la elimina casi por completo. El costo real se medirá en L2.
- **Nota:** `xml` resuelve a 6.6.1 (antes 7.2.0) por la restricción de `epub_pro`; es transitiva y el código no la usa directamente.
- **Verificación:** `flutter pub get`; `flutter analyze` sin errores; `flutter test` 203 pruebas en verde; dos builds release comparadas.

### L2 — Buscar en Gutenberg y lector básico

- **Estado:** [!] Hecho — pendiente de validación en dispositivo.
- **Esquema v5 (24 dic):** `books` gana `ebook_path`, `ebook_chapter_index`, `ebook_position_cfi` y `ebook_reader_prefs_json` (todas nullable); `Book` las expone en constructor, `copyWith`, `toJson`/`fromJson`; migración `from < 5` con `addColumn` ×4. Los tests de migración que simulan bases antiguas ahora borran también estas columnas.
- **Backend:** `GutenbergService` (búsqueda y descarga EPUB vía Gutendex, `http.Client` inyectable), `EbookService` (guarda el `.epub` en almacenamiento privado, aplanado de capítulos y metadatos con `epub_pro`, parser inyectable), `EbookImportService` (`importFromGutenberg`, `attachFromGutenberg`, `attachEpub`) y modelo `EbookReaderPrefs` (tamaño, interlineado, tema; JSON por libro en `ebook_reader_prefs_json`). `AppSettings` gana los ajustes globales del lector.
- **UI:** opción «Libros gratuitos (Gutenberg)» en la hoja del botón + (`/add-book/gutenberg`, con modo `attachBookId` para adjuntar a un libro existente); pantalla de resultados que no se cierra y cambia «Descargar» por «Leer»; «Agregar Ebook» en la ficha del libro (archivo local o Gutenberg) y «Quitar ebook». Lector en `/reader/:bookId`: capítulos con `HtmlWidget` (`flutter_widget_from_html_core`, sin WebView), posición guardada como `{"scroll": fracción}` en `ebook_position_cfi`, lista de capítulos, ajustes globales+por libro, sesiones con `chaptersRead` y progreso por capítulos.
- **Verificación:** `flutter test` 226 pruebas en verde (unitarias de Gutendex/EbookService/importación, progreso por capítulos, widget del lector con parser falso); `flutter analyze` sin errores en los archivos tocados.
- **Medición APK:** release android-arm64 con `--analyze-size`: 64.481.403 bytes frente a los 62.842.679 de la medición de L1 (**+1,64 MB**); el desglose muestra `flutter_widget_from_html_core` 352 KB, `html` 210 KB y `csslib` 107 KB de símbolos Dart, más `epub_pro`/`archive`.

### L3 — Marcadores y citas desde el lector

- **Estado:** [!] Hecho — pendiente de validación en dispositivo.
- **Entrevista:** el texto de la cita se toma del portapapeles tras seleccionar con `SelectionArea` (botón «Guardar cita o nota»); la posición de la cita de ebook se guarda en `quote_notes.chapter_index` (esquema v6); los marcadores son posiciones guardadas solo para ebooks.
- **Esquema v6:** `quote_notes` gana `chapter_index` (nullable) y nueva tabla `ebook_bookmarks` (`chapter_index`, `scroll_fraction`, `label`); migración `from < 6`. `QuoteNote` expone `chapterIndex` en constructor/copyWith/toJson/fromJson; nuevo modelo `EbookBookmark`.
- **Sync e importación:** `SyncSnapshot`/`SyncMerger` incluyen `bookmarks`; el repositorio hace CRUD con borrado lógico y los encola como tipo `bookmark`; `filterSnapshot` los agrupa en Lectura; el ZIP exporta `ebook_bookmarks.csv` y `quotes_notes.csv` gana la columna `chapterIndex`.
- **Lector:** `SelectionArea` alrededor del capítulo; botón de cita (portapapeles → diálogo cita/nota → `QuoteNote` con `chapterIndex`); botón marcador por capítulo (capítulo + fracción de scroll) y parámetros `?chapter=&scroll=` para saltar a una posición.
- **Ficha:** pestaña «Marcadores» solo en libros con EPUB (tocar un marcador abre el lector en esa posición); las citas de ebook muestran «Capítulo N» en vez de página, también en `/library/quotes`.
- **Verificación:** `flutter test` 232 pruebas en verde (unitarias de marcadores/snapshot/merger, widget del lector con portapapeles simulado, tests de migración actualizados a v6); `flutter analyze` sin errores en los archivos tocados.
- **Decisiones de la entrevista:**
  - Nueva opción «Libros gratuitos (Gutenberg)» en la hoja del botón +. La pantalla de resultados no se cierra al añadir: el libro se descarga, queda en «Por leer» y el botón «Descargar» del resultado pasa a «Leer».
  - El lector solo existe para ebooks. Los libros normales tienen la opción «Agregar Ebook», que permite **ambas** vías: elegir un archivo `.epub` del dispositivo o buscar el título en Gutenberg.
  - Controles del lector (L2b): capítulo anterior/siguiente, barra de progreso, lista de capítulos, tamaño de letra, interlineado y tema claro/sepia/oscuro.
  - Los ajustes del lector se guardan **globales y por libro** (el libro puede sobreescribir los globales).
  - El tiempo en el lector genera `ReadingSession` igual que la lectura física; el avance por capítulos actualiza el progreso del libro.
  - El progreso del ebook se muestra como **porcentaje por capítulos** (`cap. N de M` ≈ N/M usando `chaptersTotal`).
  - Alcance técnico: fuente Gutendex (API pública de Gutenberg), EPUB con `epub_pro`, archivo guardado en almacenamiento privado como las portadas, progreso = capítulo + posición (CFI). Cambia la base a `schemaVersion` 5 con migración (regla 6).

### Imágenes propias en la sincronización de Drive (25 dic)

- **Estado:** [!] Hecho en código con Drive simulado; pendiente validar entre dos dispositivos reales.
- **Problema:** la sincronización solo subía el snapshot JSON; en el otro dispositivo `localCoverPath`/`localSpinePath` apuntaban a rutas inexistentes y `restoreMissingCovers` redescargaba `coverUrl`, así que la portada elegida a mano se perdía y mandaba la de la búsqueda automática (los lomos fotográficos directamente no viajaban).
- **Cambio:** `GoogleDriveSyncService` gana archivos de imagen en `appDataFolder` con nombre `readlog_cover_<bookId>.<ext>` y `readlog_spine_<bookId>.<ext>` (genéricos por `kind`): `listRemoteMediaFiles` (con `md5Checksum`), `pushMediaFile` (crea o actualiza por `uploadType=media`/multipart y borra variantes con otra extensión), `downloadRemoteFile` y `deleteRemoteFile`. `CoverStorageService` expone `networkCoverFileName` e `isNetworkCachedCover` para distinguir la portada cacheada de `coverUrl` (`<bookId>_<hash>.jpg`) de una imagen propia. En `syncWithDrive`, tras aplicar el merge, `_syncDriveMediaFiles` sube las imágenes propias que falten o difieran por md5, descarga las publicadas por otro dispositivo (la portada tiene prioridad sobre `coverUrl`; ambas se persisten como imágenes propias sin tocar `updatedAt`) y borra las de libros eliminados; los fallos de imagen no rompen la sincronización.
- **Pruebas:** `test/unit/sync_repository_test.dart` — el `SimulatedDriveService` simula archivos de imagen y 5 casos nuevos: subida única de portada personalizada (sin re-subir si el md5 coincide), prioridad de la portada de Drive sobre `coverUrl`, no subida de la portada cacheada de red, subida del lomo fotográfico y descarga del lomo de Drive si falta en local.
- **Verificación:** `flutter analyze` sin issues en los archivos tocados; `flutter test test/unit/sync_repository_test.dart` 10/10 en verde; `delete_all_data_test`, `backup_restore_test`, `cover_colors_test` y `domain_services_test` en verde.

### L4 — EPUB/PDF: archivos locales y lector PDF

- **Estado:** [!] Hecho — pendiente de validación en dispositivo.
- **Cambio:** soporte de PDF además de EPUB. `books` gana `pdf_path` (esquema v7, migración `from < 7`); `Book` lo lleva en constructor/copyWith/toJson/fromJson, así que sync Drive y exportación ZIP lo incluyen sin tocar nada más. El progreso del PDF reutiliza `currentPage`/`pageCount` (misma semántica que la lectura física: páginas leídas / total).
- **Backend:** `pdfrx` 3.9.0 (pdfium) para render y conteo de páginas. Nuevo `PdfService` (`documents/` en almacenamiento privado, `pageCount` con `PdfDocument.openData`, contador inyectable). `EbookImportService` gana `importPdf` (libro nuevo en «Por leer», título del nombre de archivo, `pageCount` del PDF), `attachPdf`/`detachPdf` (físico → mixto; mixto vuelve a ebook si queda EPUB o a tapa blanda si no) e `importEpub` (EPUB local como libro nuevo con metadatos de `epub_pro`). `detachEpub` ahora conserva `ebook` si queda PDF.
- **Lector:** `PdfReaderScreen` en `/book/:id/read-pdf` con `PdfViewer.file` (pdfrx), posición = página actual (`currentPage`), `pageCount` del documento, sesiones con minutos + páginas visitadas y `newCurrentPage`.
- **UI:** hoja del botón + gana «Importar archivo EPUB/PDF» (libro nuevo); «Agregar Ebook» de la ficha pasa a «Añadir EPUB/PDF» con un picker `.epub`/`.pdf` que valida y adjunta según extensión; menú con «Leer PDF»/«Quitar PDF» por archivo y «Agregar» mientras falte alguno. Gutenberg sigue siendo solo EPUB (no publica PDF).
- **Pruebas:** `ebook_import_service_test.dart` +4 casos PDF; `gutenberg_service_test.dart` reescrito a OPDS (+2 casos); tests de migración actualizan el esquema simulado a v7. `flutter test test/unit` 238 en verde; `flutter analyze` sin errores en los archivos tocados.

### L5 — Fuentes de libros configurables

- **Estado:** [!] Hecho — pendiente de validación en dispositivo.
- **Cambio:** el buscador de libros gratuitos deja de ser solo Gutenberg. Nueva entidad `BookSource` (id, nombre, dominio, tipo `api`/`site`, activada, personalizada) persistida en `AppSettings.bookSources` (JSON de ajustes; sin migración de esquema). Predefinidas: Gutenberg (OPDS), Open Library e Internet Archive; el usuario puede añadir fuentes personales por dominio.
- **Backend:** `OpenLibraryService` (`search.json`, solo `ebook_access=public` con `ia`), `InternetArchiveService` (`advancedsearch.php`, `mediatype:texts`), `ArchiveOrgService` (elige el `.epub` en `metadata/{id}`; ambos servicios descargan de ahí) y `GoogleSiteSearchService` (Custom Search `site:<dominio> <título>` con API key + CX; sin credenciales devuelve la URL de Google para el navegador). `BookSourceSearchService` despacha por fuente y normaliza a `SourceBookResult` (con `downloadEpub` en fuentes API, solo `detailUrl` en `site:`). `EbookImportService` gana `importDownloadedEpub`/`attachDownloaded` genéricos.
- **UI:** `/add-book/gutenberg` ahora muestra `SourceSearchScreen` con chips de fuente, resultados unificados (portada, fuente, badge «Gratis») y, para fuentes `site:`, resultados de Google o botón «Abrir en el navegador». Nueva pantalla `/settings/book-sources` («Fuentes de libros») con interruptores, alta/borrado de fuentes y credenciales de Google Custom Search.
- **Pruebas:** `book_sources_test.dart` (12 casos). `flutter analyze` sin errores en los archivos tocados.
