# Readlog: estado, decisiones y plan restante

Fecha de corte: 20 dic 2026. Este documento es la única fuente de estado y plan. Sustituye a `PLAN_PENDIENTE.md`, `BLOQUEOS.md`, `VALIDACION_MANUAL.md` e `IMPLEMENTATION_STATUS.md`, que se pueden eliminar. `PROGRESO.md` se conserva (mejor en `docs/archivo/`) como historial por tarea: es el único lugar con comandos, causas y resultados detallados. La comparación con Bookshelf está en `REFERENCIA_BOOKSHELF.md`.

## 0. Reglas de ejecución

1. Trabaja en la rama actual. No hagas `push`, `reset --hard`, `clean` ni reescribas el historial. El usuario sube los cambios.
2. Haz las tareas en orden. Un commit por tarea, con su ID en el mensaje.
3. Marca `[x]` solo si se cumple el criterio "Listo cuando" y lo comprobaste ejecutando algo.
4. Después de cada tarea ejecuta `flutter analyze --no-fatal-infos` y `flutter test`. No sigas con errores o pruebas rotas.
5. No borres ni debilites pruebas. No dejes `TODO`, botones sin acción ni datos simulados presentados como reales.
6. Todo cambio de esquema Drift sube `schemaVersion` e incluye migración y prueba.
7. No escribas claves, tokens ni Client Secrets en el repositorio. No añadas `*.zip`, `*.patch` ni `client_secret*.json`.
8. Si una tarea necesita algo que no tienes (dispositivo, archivo real), impleméntala con datos de ejemplo, márcala `[!]` y anota qué falta en la sección 6.
9. Registra cada tarea en `PROGRESO.md`: ID, estado, comandos y resultado.
10. Textos de interfaz en español mediante ARB. Imágenes en `assets/`, con el icono de Material como respaldo si falta la imagen.
11. Antes de editar un archivo, léelo tal como está ahora. Nunca lo reemplaces entero a partir de una copia antigua.
12. Editar solo `lib/l10n/app_es.arb` y regenerar con `flutter gen-l10n`; no editar a mano `lib/l10n/generated/`.
13. Los parches se construyen sobre un clon limpio de `origin/main` (varios fallaron por cambios locales y finales de línea CRLF).

Estados: `[ ]` pendiente, `[x]` hecho y verificado, `[!]` hecho en lo posible, falta validación humana, `[-]` descartado a propósito.

**Definición de terminado:** no queda ningún `[ ]`, cada `[!]` tiene su entrada en la sección 6 y la verificación final (sección 2) pasa completa. Hoy no puede cumplirse: faltan D2, H1, L1–L3 y las validaciones humanas.

## 1. Resumen por fase

| Fase | Estado | Resumen |
|---|---|---|
| 0. Entorno y scaffolding | **Completada** | Flutter con Android, iOS, Windows y Web. APK debug y release compilan; `flutter build windows` funciona (ATL instalado). |
| 1. MVP Core | **Parcial** | Persistencia local, navegación, biblioteca, alta de libros, ficha de lectura, FTS5 y estadísticas están conectados. Falta: la interfaz y varios estilos tienen avisos informativos y deprecaciones de Flutter (~135, migración a `material_ui`; no bloquean los builds); el flujo de escáner USB y cámara de PC en Windows no está validado; faltan pruebas de algunos flujos de UI completos. |
| 2. Drive, perfil, metas e importación | **Parcial** | Sincronización, perfil, metas, calendario, importación y exportación funcionan. Falta: Kobo no se probó con un `KoboReader.sqlite` real; el lector importa progreso y marcadores/anotaciones, pero no se verificó toda la compatibilidad de versiones ni la importación de valoraciones descrita en el plan. También: verificar la sincronización entre dos dispositivos reales. |
| 3. Biblioteca avanzada, estadísticas y apariencia | **Casi completa** | Repisa de madera, decoraciones, modo edición, ajustes de madera/luz/pared. Faltan D2 (widgets) y la revisión visual humana (F6). |
| J. Configuración completa | **En curso** | Índice con buscador y varias subpantallas con código listo y validación pendiente. Las filas sin pantalla muestran "Próximamente". |

## 2. Verificación

Último registro completo:

- `flutter analyze --no-fatal-infos`: sin errores ni warnings; ~135 infos y deprecaciones.
- `flutter test`: 146 pruebas pasan (`All tests passed!`, 20 dic). Registros anteriores: 93 al cerrar E2 y 103 en J14.
- `flutter build apk --debug`, `flutter build apk --release` (106,3 MB) y `flutter build windows`: compilan.
- Comando de formato: `dart format --output=none --set-exit-if-changed lib test`.
- Los parches del 17 dic se aplicaron sin compilar; después se ejecutó análisis y pruebas en el equipo del usuario (Windows).

## 3. Implementado y validado

- A1–A4: línea base, auditoría, SQLite sin la dependencia descontinuada y eliminación de NYT.
- B1–B4: restauración completa del ZIP, IDs fijos de estantes y géneros, sincronización por archivo por dispositivo, credenciales seguras en Android.
- C1–C2: localización ARB y búsqueda FTS5 sin tildes.
- C3–C8: perfil editable, calendario, resúmenes PNG, vista de lista, gestión de catálogos, reseñas y capítulos.
- **C9 lomo fotográfico:** validado en celular (selección de imagen, cámara, giro, recorte y color) y en Windows.
- C10 decoraciones arrastrables (celular y Windows), C11 buscador, colores, fondos y velocidad, C12 "Ordenar y limpiar biblioteca" (celular).
- D1 recordatorios semanales, validados en celular y en release (19 dic). Requiere batería "Sin restricciones".
- E1–E3: pruebas separadas en `test/unit/` y `test/widget/`, verificación final, documentación.
- F1–F5: repisa de madera, decoraciones en la misma fila, columna centrada de 1200 px, modo edición y ajustes de madera, luz y pared.
- G1–G3: aviso de batería, limpieza técnica, `.gitignore`.
- G4–G5: firma de release, cliente OAuth Android y consentimiento OAuth en producción (20 dic). Permiso de notificaciones validado en release.
- K1 y K3: sin archivos de build en el repositorio; pruebas de widget de la cuenta (4 casos).
- Google Drive funciona en Android y Windows.
- Licencia MIT y coautores en el README. Incidencia de arranque móvil corregida.

## 4. Implementado, pendiente de validación

| Tarea | Qué falta |
|---|---|
| J1 Índice de Configuración | Validar en celular y Windows. Tras `flutter pub get`, comprobar que `package_info_plus` queda registrado en los plugins de Windows y que `flutter gen-l10n` no cambia `lib/l10n/generated/`. |
| J2 Cuenta | Validar en dispositivo: borrar datos con Drive desconectado, con Drive conservando la copia y con Drive borrándola. Tras borrar deben quedar los 5 estantes por defecto, perfil y ajustes de fábrica. |
| J3 y K2 Notificaciones | Validar en Android que la notificación mensual llega el día 1 a las 9:00 y que el botón de batería abre los ajustes. Comprobar en release que el recordatorio semanal llega a la hora y que aparece el diálogo de batería (G1). |
| J4 Tema y colores | Revisar en dispositivo y Windows: cuadrícula de temas, fondos PNG, "Tu foto" tras reiniciar y legibilidad sobre fondos claros (`pared_yeso`, `pergamino`). |
| J8 Tarjetas de perfil | Commit pendiente (separado de `docs/`). Pruebas de la versión 2 pasan. Validar en celular con datos reales. |
| J9 Calendario | Validar en celular los tres modos de línea y la vista previa. |
| J13 Lectura | Commit pendiente de la parte B. Validar tarjetas de velocidad y compartir resúmenes anteriores. |
| J14 Kobo Sync | Falta un `KoboReader.sqlite` real (C13). |
| J15 (parcial) Acerca de | Validar que muestra la versión real y abre las licencias. |
| F4 y F6 | Revisión visual humana en celular y Windows: vistas portada/lomo/mixta/lista, modo edición ("+", ✕, arrastre), tema claro y oscuro, textos largos, tablet y escritorio. |
| D1 en release | Confirmar que el recordatorio llega a la hora programada. |

## 5. Pendiente

| Orden | Tarea | Qué incluye | Listo cuando | Requiere |
|---|---|---|---|---|
| 1 | **J7 Diseño del perfil** | Pantalla con "Elige tus tarjetas" (vista previa real), "Vista de estantes del perfil" (predeterminada, miniestantería o lomo; nuevo `profileShelfStyle`) y "Widgets y orden" (interruptor y arrastre para Tarjetas de perfil, Meta anual, Calendario, Cita del día, Estanterías y Libros favoritos), con "Restablecer valores predeterminados". Sustituye el editor de tarjetas de Perfil. Comprobar que las 7 claves de `profileCardsOrder` se pintan. | Ocultar, mostrar y reordenar se refleja en Perfil, restablecer vuelve al orden de fábrica y hay pruebas. | Tu confirmación y los archivos actuales |
| 2 | **J11 Estantes, géneros y etiquetas** | Tres pantallas propias (hoy `LibraryCatalogManager` las agrupa en pestañas). Estantes: icono y color, "N libros", reordenar arrastrando, ordenar por criterio, mostrar/ocultar, crear con "+". Géneros y etiquetas: editar, borrar, arrastrar, selección múltiple, contador y "+". Etiquetas vacías: estado vacío con botón "Añadir etiqueta". | Las acciones conservan los datos de los libros (renombrar actualiza los libros), "1 libro" en singular y prueba de widget por pantalla. | Devin o yo |
| 3 | **J12 Series, ordenar, importar y exportar** | Filas a Series y "Ordenar biblioteca". Importar: pantalla con Goodreads, StoryGraph, Bookmory, Readlog (ZIP) y Kobo, con instrucciones por plataforma y la lógica actual de `_importCsv` e `_importKobo`. Exportar: lista de qué incluye (libros, citas, notas, sesiones, etiquetas, géneros, estantes, metas) y qué no. | Importar y exportar siguen pasando sus pruebas desde las nuevas pantallas y no queda código duplicado en `app.dart`. | Devin o yo |
| 4 | **J6 Estanterías y visualización** | Pantalla con vista previa viva (libros reales o de muestra): modo (portada o lomo; estante o lista), apariencia (altura S/M/L, espaciado ajustado/pequeño/mediano/grande), indicadores de progreso (Leyendo, Por leer, Terminado, Abandonado), elementos visuales (conteo, insignias de objetivo y favoritos, colores de estantería) y madera/luz/pared (F5). La hoja de Biblioteca reutiliza los mismos widgets. | Cada control cambia la vista previa y la Biblioteca, persiste y hay prueba de widget. | Decisión de diseño |
| 5 | **J10 Colores de portada** | Interruptor `extractCoverColors`, estado "Todos tus libros ya tienen colores" o botón "Generar colores (N libros)", y anillo "Tu biblioteca en color" (una porción por libro, tamaño según páginas, color `spineColorHex`; centro con el total). Hoy `extractApproximateColor` promedia bytes comprimidos: decodificar píxeles con el paquete `image` para un color dominante real. | Pruebas del color dominante con imágenes de colores conocidos, de la generación por lote y de la geometría del anillo. | Pruebas con imágenes conocidas |
| 6 | **D2 Widgets Android** | Siete widgets con `home_widget`: estantería, cita del día, temporizador, progreso, objetivo, racha y calendario. Fila "Widgets de la pantalla de inicio" en Configuración (solo Android) con explicación de cómo añadir cada uno. | El APK compila, hay pruebas de la lógica y se probó en emulador o celular; si no, `[!]`. | Celular |
| 7 | **J5 Idioma** | Español e inglés: `app_en.arb` completo con las mismas claves, cambio en caliente con `settings.localeCode`, textos fijos de `catalogs.dart` (géneros, velocidades, maderas) a ARB sin renombrar géneros ya guardados. Si es excesivo, dividir en J5a (ARB y selector) y J5b (catálogos). | Prueba de que ambos ARB tienen las mismas claves, cambio de idioma sin reiniciar y sin texto en español con el idioma en inglés. Otros idiomas quedan fuera salvo que se pidan. | Decidir si solo inglés o más idiomas |
| 8 | **J15 Ayuda e información** | Consejos (guías cortas con botón "Ir a"), Actualizaciones anteriores (`assets/changelog.md` por versión), Sugerencias (abre las incidencias del repositorio con `url_launcher`), Términos y Política de privacidad (`assets/legal/terms.md` y `privacy.md`). La política debe describir los datos locales, la copia en `appDataFolder` de Drive y las consultas a Google Books y Open Library. "Repetir introducción" la activa H1. | Cada fila abre su contenido y hay prueba de widget. Queda `[!]` hasta que revises los textos legales. | Textos legales revisados por ti |
| 9 | **J16 Cierre de Configuración** | Buscador con todas las filas y subpantallas, prueba de ruta por fila, barrido de desbordes a 360, 768 y 1280 px con tema claro y oscuro (ampliar `visual_review_f6_test.dart`), sin claves ARB huérfanas ni textos en inglés. Actualizar este documento. | `flutter analyze --no-fatal-infos` y `flutter test` pasan; si falta revisión humana, `[!]` con entrada en sección 6. | Después de J5–J15 |
| 10 | **I1 Fondos con IA** | 10 patrones nuevos: Madera, Ladrillo, Pergamino, Biblioteca, Galaxia, Seda, Hojas, Nubes, Tela tejida y Piedra. Estilo procedural, tileable, sin objetos definidos; cada uno en versión clara y oscura. Integrar claves en `catalogs.dart`, texturas en `assets/patterns/`, opciones en `backgroundPattern` y texturas de pared en `ShelfWallBackdrop`. **Los prompts solo existen en la conversación: guardarlos en `docs/PROMPTS_GEMINI.md`.** | Prompts documentados, imágenes generadas e integradas. | Generar en Gemini |
| 11 | **L1 Lector de ebooks: alcance** | Decidir formatos (EPUB, PDF u otros), plataformas (Android, Windows o ambas), si el archivo se guarda en la app o se enlaza, y cómo se mide el progreso. | Decisiones escritas en este documento. | Tus decisiones |
| 12 | **L2 Lector básico** | Abrir el libro en la app, guardar la posición, registrar sesiones y avance. Si cambia la base, regla 6. Revisar el tamaño del APK al terminar. | Pruebas de posición y sesiones. | L1 |
| 13 | **L3 Marcadores y citas desde el lector** | Seleccionar texto para guardarlo como cita o nota, y marcadores. | Pruebas de widget y persistencia. | L2 |
| 14 | **H1 Onboarding** | Solo la primera vez, se puede omitir y repetir desde Configuración. Siete pasos: bienvenida; nombre; ritmo y duración de sesión; hora del recordatorio con permiso; meta anual de libros; "qué estás leyendo ahora"; estilo de estantería. Guarda en perfil, metas y recordatorios existentes. | Aparece solo la primera vez, los datos persisten y hay pruebas de widget. | Al final de todo |
| — | C13 Kobo real | Probar valoración, progreso y anotaciones con `KoboReader.sqlite`. | Importación verificada. | Archivo real |
| — | C14 Lector USB | Probar en Windows con un lector tipo teclado; desconectarlo y verificar entrada manual. | ISBN escaneado busca el libro. | Lector físico |

## 6. Bloqueos y validaciones humanas abiertas

- **C13 Kobo:** no hay dispositivo Kobo ni `KoboReader.sqlite` real.
- **C14 lector USB:** falta un lector físico en Windows. También sin validar la cámara de PC en Windows para el escaneo.
- **Importaciones reales:** importar CSV de Goodreads, StoryGraph y Bookmory comprobando valoración, progreso, notas y columnas opcionales ausentes. Exportar una copia de seguridad antes.
- **Dispositivo:** J1, J2, J3/K2, J4, J8, J9, J13, J14, J15, F4 y F6 (ver sección 4).

## 7. Posibles tareas nuevas (de Bookshelf, sin plan)

Decide cuáles entran:

- Búsqueda en línea: búsquedas recientes, sugerencias al escribir, marca "IN LIBRARY", orden y filtros de resultados (idioma, año, género).
- "Libro no encontrado" con botón para buscar en línea y flash en el escáner.
- Estantes: compartir un estante, indicadores de progreso por estante.
- Selección múltiple: cambiar formato, idioma, añadir género o etiqueta, eliminar en lote.
- Biblioteca: ocultar libros sin número de páginas; filtros por formato y fecha; restablecer a orden manual.
- Estadísticas: filtros por estante, género o etiqueta; hitos y logros; perspectivas; distribuciones por formato, idioma, páginas y calificación.
- Perfil: anillo y cuenta regresiva de la meta; "días leídos" correcto.
- Escanear citas y libros privados (no constan en Readlog).

## 8. Descartado `[-]`

Readlog es local-first: sin servidor propio ni pagos. Si algún día hay servidor, se reabren como tareas nuevas.

- Privacidad social: permitir que me encuentren, aprobar seguidores, usuarios bloqueados, visibilidad pública.
- Notificaciones sociales: seguidos, me gusta y comentarios, resumen semanal de otros.
- Seguidores, seguidos, compartir perfil y buscar lectores.
- Suscripción Premium, restaurar compras, canjear código y "Recomienda a un amigo". Todo está desbloqueado.
- Ofertas y promociones, "Más de Bookshelf" y "Nuestros otros proyectos".

## 9. Decisiones técnicas vigentes

- **Base de datos:** Drift/SQLite, `schemaVersion` 4 (v2 IDs fijos, v3 FTS5, v4 reseñas y capítulos). Todo cambio de tablas sube la versión con migración y prueba.
- **Búsqueda:** `books_fts` con tokenizador `unicode61 remove_diacritics 2` sobre título, autores e ISBN; triggers mantienen el índice.
- **Sincronización:** cada dispositivo escribe solo `readlog_changes_<deviceId>` en `appDataFolder` de Drive y lee los de los demás; merge por `updatedAt` UTC con desempate por `deviceId`; borrados como tombstones; la cola solo se vacía tras subir con éxito.
- **Backup ZIP:** CSV legibles más snapshot JSON completo e imágenes locales; la importación fusiona por ID y la copia importada prevalece.
- **Ajustes en JSON (sin migración Drift):** `AppSettings` y `UserProfile` con valores por defecto en `fromJson`. Temas propios en `AppSettings.customThemes` (máximo 3, ids `custom_1`..`custom_3`); `backgroundPhotoPath` para "Tu foto"; `calendarTimelineMode` (always, withoutEntries, never) migrado del booleano `calendarShowTimelineLines`.
- **Decoraciones:** `positionFraction >= 500` es una posición ordinal (`1000 + coordenada`); los valores antiguos 0 a 1 significan "después del último libro". Limitación: se anclan a la posición entre libros, no a un libro, y pueden desplazarse un hueco si se reordena.
- **Credenciales:** Android usa `flutter_secure_storage` (Keystore) con migración del JSON anterior; Windows usa DPAPI. Backup automático de Android deshabilitado.
- **Release Android:** firma con `android/key.properties` y el keystore `readlog-upload-keystore.jks` (alias `upload`), ambos fuera del repositorio. `android/app/src/main/res/raw/keep.xml` con `tools:keep="@drawable/ic_readlog_notification"` evita que R8 elimine el icono de notificación (sin él, `PlatformException(invalid_icon)` impedía pedir el permiso).
- **Notificaciones:** canal nativo `readlog/app_settings`, método `openBatteryOptimization`; el resumen mensual se programa en `main.dart` con `synchronizeMonthly`.
- **Recomendaciones:** Open Library y Google Books sin clave obligatoria; errores 429 tipados.
- **Rutas:** GoRouter con `initialLocation` forzada (Android entregaba `/`); Configuración en `/settings/...` (`settings_routes.dart`) y búsqueda en `settings_search_index.dart`.
- **Scaffolds:** Android, iOS, Windows y Web existen; solo Android y Windows se validan.

## 10. Problemas y riesgos

1. **Reinstalar al cambiar de firma.** Debug y release no coinciden (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`): hay que desinstalar y se pierden los datos locales; restaurar desde Drive o una copia.
2. **Sincronización real sin verificar.** Solo hay pruebas con Drive simulado.
4. **Regla de la sección J.** Pide "ningún texto en inglés visible", pero el catálogo de Configuración y la referencia de Bookshelf aún tienen textos en inglés. Revisar en J16.
5. **Definición de terminado.** No puede cumplirse hasta terminar D2, H1, L1–L3 y las validaciones humanas.
6. **Archivos generados de localización.** Se editaron a mano en parches; regla 12.
7. **Parches sobre archivos locales.** Regla 13.
8. **Tamaño del APK.** Pasó de 91,1 MB a 106,3 MB, probablemente por los 27 fondos PNG. Comprimir o cargar bajo demanda.
9. **Datos de Bookshelf que Readlog podría repetir.** Géneros duplicados (cubierto por C12), textos en inglés y cifras distintas en "libro más largo" según la pestaña.
10. **Cambio de idioma en caliente.** J5 necesita `localeCode` y todos los textos en ARB; los géneros guardados no se renombran.
11. **Lector de ebooks sin alcance definido.** Ver L1; las dependencias pueden aumentar el APK.
12. **Textos legales.** Requieren tu revisión.
13. **Historial contradictorio en `PROGRESO.md`.** Algunas filas del resumen se contradicen (G4–G5 aparece como `[!]` y como `[x]`). Las entradas de detalle y este documento prevalecen.
14. **Errores corregidos de la revisión de commits de Devin (17 dic):** archivo de build versionado (K1), borrado total de J2, canal de batería equivocado y resumen mensual sin programar (K2), claves ARB duplicadas, código muerto y versión fija en "Acerca de". Servir de lista de comprobación para futuros commits externos.

## 11. Validación manual (guía breve)

1. **OAuth y Drive:** funcionan en Android y Windows.
2. **Lomo fotográfico (C9):** validado. Falta solo comprobar en Windows el selector y la edición con ratón si no se hizo.
3. **Notificaciones:** activar recordatorios, elegir días y hora y comprobar que llegan; probar botón de batería y resumen mensual.
4. **Widgets (D2):** cuando exista, añadir cada widget y verificar datos y enlaces.
5. **Lector USB (C14):** conectar, escanear ISBN, desconectar y probar entrada manual.
6. **Importaciones reales:** CSV de Goodreads, StoryGraph y Bookmory y `KoboReader.sqlite`, con copia de seguridad previa.
7. **Windows:** compila y abre; verificar navegación con ratón.
8. **Estantería (F1–F6):** vistas, madera/luz/pared, modo edición y ancho centrado.
9. **Configuración (J1):** abrir desde Perfil, buscar por título y por un ajuste anidado (por ejemplo "fondos"), verificar que cada fila abre su pantalla o "Próximamente" y que la versión al pie coincide con `pubspec.yaml`.
10. **Cuenta (J2):** editar foto, nombre, usuario y biografía; cerrar sesión de Drive; eliminar datos en los tres escenarios de la sección 4.
11. **Kobo (J14) y Acerca de (J15):** guía en orden (conectar, copiar, expulsar, importar); versión real y licencias.

## 12. Archivos clave

`lib/main.dart` (arranque y programación de recordatorios), `lib/app.dart` (rutas), `lib/data/local/app_database.dart` y `lib/data/repositories/readlog_repository.dart` (datos), `lib/data/services/google_drive_sync_service.dart` y `lib/domain/use_cases/sync_merger.dart` (sincronización), `lib/ui/core/widgets/shelf_rows.dart` y `shelf_layout.dart` (estantería), `lib/ui/features/settings/` (Configuración), `lib/l10n/app_es.arb` (textos), `assets/decorations/`, `assets/fondos/`, `assets/shelf/plank.png`.

## 13. Siguientes pasos

1. Validar en celular J8, J9, J13 y K2.
2. Hacer el commit de J8 y el de J13 parte B, separados de los `docs/`.
3. Guardar los prompts de Gemini en `docs/PROMPTS_GEMINI.md`.
4. Decidir qué tareas de la sección 7 entran y el alcance de L1 y J5.
5. Continuar con J7, J11 y J12 en ese orden.
