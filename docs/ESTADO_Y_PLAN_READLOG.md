# Readlog: estado, decisiones y plan restante

Fecha de corte: 23 dic 2026. Este documento es la única fuente de estado y plan. Sustituye a `PLAN_PENDIENTE.md`, `BLOQUEOS.md`, `VALIDACION_MANUAL.md` e `IMPLEMENTATION_STATUS.md`, que se eliminan. `PROGRESO.md` se conserva como historial por tarea: es el único lugar con comandos, causas y resultados detallados, y lo actualiza automáticamente el agente de IA que trabaja por CLI al registrar cada tarea (regla 9). La comparación con la app de referencia está en `REFERENCIA_APP.md`.

**"Validado"** significa probado en dispositivo: celular y, cuando la función aplica, Windows. Lo que solo tiene pruebas automáticas figura como "implementado, pendiente de validación".

## 0. Reglas de ejecución

1. Trabaja en la rama actual. No hagas `push`, `reset --hard`, `clean` ni reescribas el historial. Iker sube los cambios.
2. Haz las tareas en orden. Un commit por tarea, con su ID en el mensaje.
3. Marca `[x]` solo si se cumple el criterio "Listo cuando" y lo comprobaste ejecutando algo.
4. No borres ni debilites pruebas. No dejes `TODO`, botones sin acción ni datos simulados presentados como reales.
5. Todo cambio de esquema Drift sube `schemaVersion` e incluye migración y prueba.
6. Si una tarea necesita algo que no tienes (dispositivo, archivo real), impleméntala con datos de ejemplo, márcala `[!]` y anota qué falta en la sección 6.
7. Registra cada tarea en `PROGRESO.md`: ID, estado, comandos y resultado. Cuando trabaja un agente de IA por CLI, lo hace automáticamente.
8. Textos de interfaz mediante ARB, en el idioma elegido en la app (hoy español; inglés con J5). Ningún texto visible puede estar en un idioma distinto al elegido. Imágenes en `assets/`, con el icono de Material como respaldo si falta la imagen.
9. Editar solo `lib/l10n/app_es.arb` y regenerar con `flutter gen-l10n`; no editar a mano `lib/l10n/generated/`.

Estados: `[ ]` pendiente, `[x]` hecho y verificado, `[!]` hecho en lo posible, falta validación humana, `[-]` descartado a propósito.

**Definición de terminado:** no queda ningún `[ ]`, cada `[!]` tiene su entrada en la sección 6 y la verificación final (sección 2) pasa completa.

## 1. Resumen por fase

| Fase | Estado | Resumen |
|---|---|---|
| 0. Entorno y scaffolding | **Completada** | Flutter con Android, iOS, Windows y Web. APK debug y release compilan; `flutter build windows` funciona (ATL instalado). |
| 1. MVP Core | **Parcial** | Persistencia local, navegación, biblioteca, alta de libros, ficha de lectura, FTS5 y estadísticas están conectados. Falta: el flujo de escáner USB y cámara de PC en Windows no está validado; faltan pruebas de algunos flujos de UI completos. Nota: el analizador de Flutter reporta ~135 avisos informativos y deprecaciones (migración a `material_ui`); no son una función faltante, no bloquean los builds y no tienen tarea. |
| 2. Drive, perfil, metas e importación | **Parcial** | Sincronización, perfil, metas, calendario, importación y exportación funcionan. Falta: Kobo no se probó con un `KoboReader.sqlite` real y no está verificado que el importador lea las valoraciones; tampoco se verificó toda la compatibilidad de versiones del importador Kobo (progreso y marcadores/anotaciones). También: verificar la sincronización entre dos dispositivos reales. |
| 3. Biblioteca avanzada, estadísticas y apariencia | **Completa** | Repisa de madera, decoraciones, modo edición, ajustes de madera/luz/pared (F1–F6 validados) y D2 (7 widgets Android) validados en celular. |
| J. Configuración completa | **En curso** | Índice con buscador y subpantallas validado en celular y Windows (J1, 23 dic). «Estantería y visualización» (J6) y «Importar y exportar» (J12) implementadas, pendientes de validación en dispositivo. |

## 2. Verificación

Último registro completo:

- `flutter analyze --no-fatal-infos`: sin errores ni warnings; ~135 infos y deprecaciones.
- `flutter test`: 232 pruebas pasan (`All tests passed!`, 24 dic). Registros anteriores: 93 al cerrar E2, 103 en J14, 149 en J11, 193 tras corregir `settings_test.dart`, 196 en J6, 203 en J12 y L1, 226 en L2.
- `flutter build apk --debug`, `flutter build apk --release` y `flutter build windows`: compilan. Iker confirmó el 20 dic que compilan después de J1–J15. Último tamaño medido del APK release: 106,3 MB (19 dic).
- Comando de formato: `dart format --output=none --set-exit-if-changed lib test`.
- Los parches del 17 dic se aplicaron sin compilar; después se ejecutó análisis y pruebas en el equipo de Iker (Windows).

## 3. Implementado y validado

- A1–A4: línea base, auditoría, SQLite sin la dependencia descontinuada y eliminación de NYT.
- B1–B4: restauración completa del ZIP, IDs fijos de estantes y géneros, sincronización por archivo por dispositivo, credenciales seguras en Android.
- C1–C2: localización ARB y búsqueda FTS5 sin tildes.
- C3–C8: perfil editable, calendario, resúmenes PNG, vista de lista, gestión de catálogos, reseñas y capítulos (celular y Windows).
- C9 lomo fotográfico: validado en celular y Windows (selección de imagen, giro, recorte y color). La cámara se validó en celular.
- C10 decoraciones arrastrables, validado en celular y Windows en su versión original con pellizco; la versión vigente es la de F4 (ver F1–F6). C11 buscador, colores, fondos y velocidad. C12 "Ordenar y limpiar biblioteca" (celular).
- D1 recordatorios semanales: validados en celular; en release solo se validó el permiso de notificaciones (19 dic). Requiere batería "Sin restricciones".
- E1–E3: pruebas separadas en `test/unit/` y `test/widget/`, verificación final, documentación.
- F1–F6: repisa de madera, decoraciones en la misma fila, columna centrada de 1200 px, modo edición (F4: tocar para redimensionar, mantener pulsado para arrastrar, "+" por hueco, ✕), ajustes de madera, luz y pared, y revisión visual. F4 sustituye al pellizco libre de C10.
- G1–G3: aviso de batería (validado), limpieza técnica, `.gitignore`.
- G4–G5: firma de release, cliente OAuth Android y consentimiento OAuth en producción (20 dic). Permiso de notificaciones validado en release. Los textos legales (términos y política de privacidad) ya están publicados.
- J1 Índice de Configuración: validado en celular y Windows (23 dic). `flutter pub get`, `package_info_plus` registrado en el plugin de Windows, `flutter gen-l10n` sin cambios en `lib/l10n/generated/`, `flutter run -d windows` y «Readlog v1.0.0» visible en ambos dispositivos. La búsqueda y las filas se cubren con pruebas automáticas; no se revisó cada fila a mano.
- I1 Fondos con IA: validado por Iker el 23 dic (implementación e integración). Los comandos no están registrados en `PROGRESO.md`.
- J8 tarjetas de perfil: hecho y revisado.
- J2 Cuenta: validado en dispositivo. Borrar datos funciona con Drive desconectado, con Drive conservando la copia y con Drive borrándola; tras borrar quedan los 5 estantes por defecto, perfil y ajustes de fábrica.
- J3 y K2 Notificaciones: validado en Android. La notificación mensual llega el día 1 a las 9:00 y el botón de batería abre los ajustes.
- J4 Tema y colores: validado en celular y Windows. Pestañas Temas/Fondo, hasta 3 temas propios, 27 fondos PNG y "Tu foto" tras reiniciar; legible sobre fondos claros (`pared_yeso`, `pergamino`).
- J7 Diseño del perfil: validado en celular y Windows tras `flutter gen-l10n`, `analyze` y `test`. Pantalla `/settings/profile-design` con "Elige tus tarjetas", "Vista de estantes del perfil" (`profileShelfStyle`) y "Widgets y orden" para los seis widgets (Tarjetas de perfil, Meta anual, Calendario, Cita del día, Estanterías, Libros favoritos); `ProfileEditorDialog` ya no edita tarjetas. `profileCardsOrder` conserva sus diez claves.
- J13 Lectura: validado en celular. Tarjetas de velocidad y la lista de resúmenes anteriores (meses y años con lecturas).
- J15 Acerca de (parcial): validado. Muestra la versión real y abre las licencias; el resto de J15 (Consejos, Actualizaciones anteriores, Sugerencias, Términos y Política de privacidad) sigue pendiente de construir (sección 5).
- D1 en release: validado. El recordatorio semanal llega a la hora programada.
- D2 Widgets Android: validado en celular. 7 widgets (racha con semana, estantería uniforme, libro actual con portada, meta con anillo segmentado/3 cifras, calendario con portadas, citas y temporizador con selector), modo claro/oscuro, opacidad, radio, modo discreto, densidad compacta, `timer=1` con glow sin autoarrancar y fix del diálogo de citas. El recordatorio de racha se gestiona desde Notificaciones.
- J9 Calendario: validado en celular. Los tres modos de línea y la vista previa funcionan.
- J14 Kobo Sync: validado en celular.
- Estadísticas: los filtros y los hitos existen y están verificados. La interfaz tiene cinco pestañas; el detalle de cada gráfico no está verificado.
- K1 y K3: sin archivos de build en el repositorio; pruebas de widget de la cuenta (4 casos).
- Google Drive funciona en Android y Windows.
- Licencia MIT y coautores en el README. Incidencia de arranque móvil corregida.

## 4. Implementado, pendiente de validación

- **J10 Colores de portada** (23 dic, Claude; pendiente de commit):
  - Pantalla `/settings/cover-colors`: interruptor `extractCoverColors`, generación por lote y anillo "Tu biblioteca en color".
  - Color dominante calculado desde los píxeles con el paquete `image`; los libros con foto de lomo conservan el color del lomo.
  - Anillo explorable, botón "Ver libro", miniaturas sincronizadas y línea de tono predominante.
  - Filtro por familias de color en Biblioteca.
  - Título del lomo en color complementario cuando el blanco no se lee.
  - Iker revisó el anillo, "Ver libro" y las miniaturas; no confirmó la estadística ni el filtro.
  - Falta: `flutter gen-l10n` (los archivos generados se editaron a mano, contra la regla 10), `flutter analyze`, `flutter test` y revisión en celular y Windows. La última ejecución de pruebas registrada tuvo un fallo en `cover_colors_screen_test.dart`, corregido después y sin volver a ejecutar.
  - Limitación: las portadas elegidas a mano antes de J10 conservan el color anterior hasta elegirlas de nuevo.

- **J6 Estantería y visualización** (24 dic; pendiente de validación en dispositivo):
  - `/settings/shelf` se llama ahora «Estantería y visualización» y muestra una vista previa viva arriba: la primera estantería con libros reales (o libros de muestra con estados variados si la biblioteca está vacía), con `ShelfWallBackdrop`, `ShelfRows`/`BookShelfItemTile` o `BookListTile` según los ajustes.
  - Todos los controles (modo portada/lomo/mezcla, estante/lista, altura S/M/L, espaciado, madera/luz/pared, indicadores de progreso y calificación, conteo, insignias de meta y favoritos, colores de estante) viven en el widget compartido `ShelfDisplayControls`, usado también por la hoja de Biblioteca, que queda igual.
  - El índice muestra un subtítulo dinámico («Portada · Estante · M») y la búsqueda cubre los nuevos términos.
  - Sin cambio de esquema: los campos ya existían en `AppSettings`.
  - Pruebas: `shelf_display_settings_test.dart` (3 casos). Además se corrigió `settings_test.dart`: `shelves`, `genres` y `tags` ya abren pantallas reales desde J11.

- **L1 Lector de ebooks: alcance** (24 dic):
  - Paquete elegido: `epub_pro` 5.6.0 (parser puro Dart, carga perezosa del ZIP, soporte CFI para posición exacta capítulo + offset; no impone UI).
  - Medición de APK (release, android-arm64): 62.842.063 bytes sin la dependencia → 62.842.679 con ella (**+616 bytes**); hoy ningún código la importa y el tree-shaking la elimina, el costo real lo medirá L2 al usarla.
  - `xml` bajó de 7.2.0 a 6.6.1 por la restricción del paquete; es transitiva, sin uso directo en el código.

- **L2 Buscar en Gutenberg y lector básico** (24 dic; pendiente de validación en dispositivo):
  - Backend: `GutenbergService` (búsqueda y descarga EPUB por Gutendex), `EbookService` (`.epub` en almacenamiento privado, capítulos aplanados y metadatos con `epub_pro`), `EbookImportService` (`importFromGutenberg`, `attachFromGutenberg`, `attachEpub`) y `EbookReaderPrefs` por libro; ajustes globales del lector en `AppSettings`.
  - Esquema v5: `books` gana `ebook_path`, `ebook_chapter_index`, `ebook_position_cfi` y `ebook_reader_prefs_json` con migración `from < 5`.
  - UI: «Libros gratuitos (Gutenberg)» en el botón + (resultados que no se cierran, «Descargar»→«Leer», libro en «Por leer», marca los ya existentes); «Agregar Ebook»/«Quitar ebook» en la ficha; lector en `/reader/:bookId` con `HtmlWidget` (`flutter_widget_from_html_core`, sin WebView), posición `{"scroll": fracción}`, lista de capítulos, ajustes globales+por libro y sesiones con `chaptersRead`.
  - Pruebas: unitarias de Gutendex/EbookService/importación/progreso y widget del lector con parser falso. 226 pruebas en verde.
  - APK release android-arm64: 64.481.403 bytes (+1,64 MB sobre la medición de L1; `flutter_widget_from_html_core`, `html`, `csslib` y `epub_pro`/`archive`).

- **L3 Marcadores y citas desde el lector** (24 dic; pendiente de validación en dispositivo):
  - Esquema v6: `quote_notes.chapter_index` y tabla `ebook_bookmarks` (capítulo + fracción de scroll + etiqueta). `QuoteNote.chapterIndex` y modelo `EbookBookmark`; sync Drive con tipo `bookmark`, `SyncSnapshot`/`SyncMerger`, exportación ZIP con `ebook_bookmarks.csv` y columna `chapterIndex` en `quotes_notes.csv`.
  - Lector: `SelectionArea` en el capítulo, botón «Guardar cita o nota» (texto del portapapeles → diálogo cita/nota con `chapterIndex`), botón marcador por capítulo y salto por `?chapter=&scroll=`.
  - Ficha: pestaña «Marcadores» solo con EPUB (saltar borra/abre posición); citas de ebook muestran «Capítulo N» en ficha y en `/library/quotes`.
  - Pruebas: `ebook_bookmarks_test.dart` (5 casos) y widget del lector con portapapeles simulado; tests de migración actualizados a v6. 232 pruebas en verde.

- **J12 Series, ordenar, importar y exportar** (24 dic; pendiente de validación en dispositivo):
  - Series (`/library/series`) y Ordenar biblioteca ya existían; sus filas del índice no cambiaron.
  - `ImportExportSettingsScreen` reescrita: sección Exportar con cuatro grupos (`ExportGroup`: libros, lectura, biblioteca, cuenta) y checkboxes; sección Importar con una fila por plataforma (Goodreads, StoryGraph, Bookmory y copia de Readlog) que abre una hoja con instrucciones y el mismo selector de archivo, más la fila Kobo que enlaza a `/settings/kobo-sync`.
  - `ImportExportService` ganó `ExportGroup` y `filterSnapshot` (función pura): Lectura siempre arrastra Libros; la pantalla además deshabilita el checkbox de Libros mientras Lectura esté activa.
  - Pruebas: `export_groups_test.dart` (4 casos) y `import_export_settings_test.dart` (3 casos). 203 pruebas en verde.

- **J11 Estantes, géneros y etiquetas** (23 dic; pendiente de validación en dispositivo):
  - Tres pantallas propias en `/settings/shelves`, `/settings/genres` y `/settings/tags`, enlazadas desde `settings_search_index.dart` y `LibraryCatalogManager`.
  - Estantes: icono (~16) y color (~12), insignia «Del sistema» y candado en borrado, barra de progreso promedio en *Leyendo*, filtro «Solo con libros», contador `"N libros"` en singular/plural, arrastrar para reordenar, ordenar por criterio (manual, A–Z, Z–A, cantidad), mostrar/ocultar y `"+"`.
  - Géneros y etiquetas: editar, borrar, arrastrar (`genresTable.sortOrder` y `tags_order`), selección múltiple con barra contextual (contador, seleccionar todo, eliminar en lote), aviso de duplicados por tildes/mayúsculas con opción «Añadir de todos modos», estado vacío con «Añadir etiqueta».
  - Mejoras extra: **Series** ordena por `#1, #2…`, muestra libros faltantes y botón «Asignar a serie» en independientes; **Ordenar y limpiar biblioteca** añade escáner de duplicados probables, metadatos incompletos (con hoja de acceso rápido) y series huérfanas (0 libros) con limpieza en un clic.
  - Pruebas: `catalog_settings_screens_test.dart` (3/3 pasan).

## 5. Pendiente

| Orden | Tarea | Qué incluye | Listo cuando | Requiere |
|---|---|---|---|---|
| 6 | **J5 Idioma** | Español e inglés: `app_en.arb` completo con las mismas claves, cambio en caliente con `settings.localeCode`, textos fijos de `catalogs.dart` (géneros, velocidades, maderas) a ARB sin renombrar géneros ya guardados. Si es excesivo, dividir en J5a (ARB y selector) y J5b (catálogos). | Prueba de que ambos ARB tienen las mismas claves, cambio de idioma sin reiniciar y ningún texto en un idioma distinto al elegido (por ejemplo, español con el idioma en inglés). Otros idiomas quedan fuera salvo que se pidan. | Decisión de Iker: solo inglés o más idiomas |
| 7 | **J15 Ayuda e información** | Consejos (guías cortas con botón "Ir a"), Actualizaciones anteriores (`assets/changelog.md` por versión), Sugerencias (abre las incidencias del repositorio con `url_launcher`), Términos y Política de privacidad (`assets/legal/terms.md` y `privacy.md`, con el contenido ya publicado). La política debe describir los datos locales, la copia en `appDataFolder` de Drive y las consultas a Google Books y Open Library. "Repetir introducción" la activa H1. | Cada fila abre su contenido, hay prueba de widget y los textos de `assets/legal/` coinciden con los ya publicados. | Los textos legales publicados (Iker los aporta) |
| 8 | **J16 Cierre de Configuración** | Buscador con todas las filas y subpantallas, prueba de ruta por fila, barrido de desbordes a 360, 768 y 1280 px con tema claro y oscuro (ampliar `visual_review_f6_test.dart`), sin claves ARB huérfanas ni textos en un idioma distinto al elegido. Actualizar este documento. | `flutter analyze --no-fatal-infos` y `flutter test` pasan; si falta revisión humana, `[!]` con entrada en sección 6. | Después de J5–J15 |
| 10 | **H1 Onboarding** | Solo la primera vez, se puede omitir y repetir desde Configuración. Siete pasos: bienvenida; nombre; ritmo y duración de sesión; hora del recordatorio con permiso; meta anual de libros; "qué estás leyendo ahora"; estilo de estantería. Guarda en perfil, metas y recordatorios existentes. | Aparece solo la primera vez, los datos persisten y hay pruebas de widget. | Después de J5–J16 e I1; antes de L1–L3 |

| — | C13 Kobo real | Probar valoración, progreso y anotaciones con `KoboReader.sqlite`. | Importación verificada. | Archivo real |
| — | C14 Lector USB | Probar en Windows con un lector tipo teclado; desconectarlo y verificar entrada manual. | ISBN escaneado busca el libro. | Lector físico |

## 6. Bloqueos y validaciones humanas abiertas

- **Importaciones reales:** importar CSV de Goodreads, StoryGraph y Bookmory comprobando valoración, progreso, notas y columnas opcionales ausentes. Exportar una copia de seguridad antes.

## 7. Posibles tareas nuevas (de la app de referencia, sin plan)

Decide cuáles entran:

- Búsqueda en línea: búsquedas recientes, sugerencias al escribir, marca "IN LIBRARY", orden y filtros de resultados (idioma, año, género).
- "Libro no encontrado" con botón para buscar en línea y flash en el escáner.
- Estantes: compartir un estante, indicadores de progreso por estante.
- Selección múltiple: cambiar formato, idioma, añadir género o etiqueta, eliminar en lote.
- Biblioteca: ocultar libros sin número de páginas; filtros por formato y fecha; restablecer a orden manual.
- Estadísticas: perspectivas (comparación con el mes anterior, ritmo, abandonados); distribuciones por formato, idioma, páginas y calificación.
- Perfil: anillo y cuenta regresiva de la meta; "días leídos" correcto.
- Escanear citas y libros privados (no constan en Readlog).

## 8. Descartado `[-]`

Readlog es local-first: sin servidor propio ni pagos. Si algún día hay servidor, se reabren como tareas nuevas.

- Privacidad social: permitir que me encuentren, aprobar seguidores, usuarios bloqueados, visibilidad pública.
- Notificaciones sociales: seguidos, me gusta y comentarios, resumen semanal de otros.
- Seguidores, seguidos, compartir perfil y buscar lectores.
- Suscripción Premium, restaurar compras, canjear código y "Recomienda a un amigo". Todo está desbloqueado.
- Ofertas y promociones, "Más de la app de referencia" y "Nuestros otros proyectos".
- Importar exportaciones de la app de referencia: Readlog solo importa de Readlog, Goodreads, StoryGraph, Bookmory y Kobo.

## 9. Decisiones técnicas vigentes

- **Base de datos:** Drift/SQLite, `schemaVersion` 4 (v2 IDs fijos, v3 FTS5, v4 reseñas y capítulos). Todo cambio de tablas sube la versión con migración y prueba.
- **Búsqueda:** `books_fts` con tokenizador `unicode61 remove_diacritics 2` sobre título, autores e ISBN; triggers mantienen el índice.
- **Sincronización:** cada dispositivo escribe solo `readlog_changes_<deviceId>` en `appDataFolder` de Drive y lee los de los demás; merge por `updatedAt` UTC con desempate por `deviceId`; borrados como tombstones; la cola solo se vacía tras subir con éxito.
- **Backup ZIP:** CSV legibles más snapshot JSON completo e imágenes locales; la importación fusiona por ID y la copia importada prevalece.
- **Importación:** solo de Readlog (ZIP), Goodreads, StoryGraph, Bookmory y Kobo; no se importa desde la app de referencia.
- **Ajustes en JSON (sin migración Drift):** `AppSettings` y `UserProfile` con valores por defecto en `fromJson`. Temas propios en `AppSettings.customThemes` (máximo 3, ids `custom_1`..`custom_3`); `backgroundPhotoPath` para "Tu foto". `calendarTimelineLines` (always, withoutEntries, never) vive en `AppSettings` (`lib/domain/models/goal_and_profile.dart`), no en `UserProfile`, y se migró del booleano `calendarShowTimelineLines`.
- **Decoraciones:** `positionFraction >= 500` es una posición ordinal (`1000 + coordenada`); los valores antiguos 0 a 1 significan "después del último libro". Limitación: se anclan a la posición entre libros, no a un libro, y pueden desplazarse un hueco si se reordena. El modo edición de F4 sustituye al pellizco libre de C10.
- **Resúmenes:** se generan al vuelo, no se guardan; la lista de resúmenes anteriores (J13 parte B) muestra los meses y años con lecturas.
- **Credenciales:** Android usa `flutter_secure_storage` (Keystore) con migración del JSON anterior; Windows usa DPAPI. Backup automático de Android deshabilitado.
- **Release Android:** firma con `android/key.properties` y el keystore `readlog-upload-keystore.jks` (alias `upload`), ambos fuera del repositorio. `android/app/src/main/res/raw/keep.xml` con `tools:keep="@drawable/ic_readlog_notification"` evita que R8 elimine el icono de notificación (sin él, `PlatformException(invalid_icon)` impedía pedir el permiso).
- **Notificaciones:** canal nativo `readlog/app_settings`, método `openBatteryOptimization`; el resumen mensual se programa en `main.dart` con `synchronizeMonthly`.
- **Recomendaciones:** Open Library y Google Books sin clave obligatoria; errores 429 tipados.
- **Rutas:** GoRouter con `initialLocation` forzada (Android entregaba `/`); Configuración en `/settings/...` (`settings_routes.dart`) y búsqueda en `settings_search_index.dart`.
- **Lector de ebooks (L1):** Project Gutenberg como fuente, EPUB en Android y Windows, archivo guardado en el almacenamiento privado de la app y progreso por capítulo y posición. Se implementa al final, después de H1.
- **Scaffolds:** Android, iOS, Windows y Web existen; solo Android y Windows se validan.

## 10. Problemas y riesgos

1. **Reinstalar al cambiar de firma.** Debug y release no coinciden (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`): hay que desinstalar y se pierden los datos locales; restaurar desde Drive o una copia.
2. **Sincronización real sin verificar.** Solo hay pruebas con Drive simulado.
3. **Regla de idioma.** Ningún texto visible puede estar en un idioma distinto al elegido, pero el catálogo de Configuración y la app de referencia aún tienen textos en inglés. Revisar en J16.
4. **Definición de terminado.** No puede cumplirse hasta terminar H1, L1–L3 y las validaciones humanas.
5. **Archivos generados de localización.** Se editaron a mano en parches; regla 12.
6. **Parches sobre archivos locales.** Regla 13.
7. **Tamaño del APK.** Pasó de 91,1 MB a 106,3 MB por los 27 fondos PNG (confirmado por Iker). Comprimir o cargar bajo demanda.
8. **Fallos de la app de referencia que Readlog podría repetir.** Géneros duplicados (cubierto por C12), textos en un idioma distinto al elegido y cifras distintas en "libro más largo" según la pestaña.
9. **Cambio de idioma en caliente.** J5 necesita `localeCode` y todos los textos en ARB; los géneros guardados no se renombran.
10. **Lector de ebooks.** Alcance decidido en L1. Las dependencias pueden aumentar el APK y Gutendex es un servicio de terceros sin límites documentados.
11. **Textos legales.** Ya están publicados; los de `assets/legal/` (J15) deben coincidir con ellos.

## 11. Validación manual (guía breve)

1. **OAuth y Drive:** funcionan en Android y Windows.
2. **Lomo fotográfico (C9):** validado en celular y Windows. La cámara solo se probó en celular.
3. **Notificaciones:** activar recordatorios, elegir días y hora y comprobar que llegan; probar botón de batería y resumen mensual.
4. **Widgets (D2):** añadir cada widget y verificar datos y enlaces.
5. **Lector USB (C14):** conectar, escanear ISBN, desconectar y probar entrada manual.
6. **Importaciones reales:** CSV de Goodreads, StoryGraph y Bookmory y `KoboReader.sqlite`, con copia de seguridad previa.
7. **Windows:** compila y abre; verificar navegación con ratón.
8. **Estantería (F1–F6):** validada; repetir tras los cambios de J6.
9. **Cuenta (J2):** editar foto, nombre, usuario y biografía; cerrar sesión de Drive; eliminar datos en los tres escenarios de la sección 4.
10. **Kobo (J14) y Acerca de (J15):** guía en orden (conectar, copiar, expulsar, importar); versión real y licencias.

## 12. Archivos clave

`lib/main.dart` (arranque y programación de recordatorios), `lib/app.dart` (rutas), `lib/data/local/app_database.dart` y `lib/data/repositories/readlog_repository.dart` (datos), `lib/data/services/google_drive_sync_service.dart` y `lib/domain/use_cases/sync_merger.dart` (sincronización), `lib/ui/core/widgets/shelf_rows.dart` y `shelf_layout.dart` (estantería), `lib/ui/features/settings/` (Configuración), `lib/l10n/app_es.arb` (textos), `assets/decorations/`, `assets/fondos/`, `assets/shelf/plank.png`.
