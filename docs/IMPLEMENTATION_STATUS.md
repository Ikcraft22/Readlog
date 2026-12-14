# Estado de implementación de Readlog

**Actualización:** C11 está completada. D1 está implementada y probada; falta validarla en un emulador o dispositivo Android. El APK compila; Windows sigue bloqueado por ATL. C10, C12–C14, D2 y E1 siguen pendientes. Ver `PROGRESO.md`, `BLOQUEOS.md` y `VALIDACION_MANUAL.md`.

**Plan de referencia:** `implementation_plan.md` compartido desde Downloads. El plan original no se modificó.

## Cómo leer este informe

- **Completado:** hay implementación reconocible en el repositorio.
- **Parcial:** existe parte del flujo o del modelo, pero falta la experiencia completa descrita en el plan.
- **Pendiente:** no se encontró una implementación funcional.
- **No verificado:** el código existe, pero falta validación con datos, credenciales o dispositivo reales.

La presencia de código no implica que se haya validado manualmente cada caso de uso.

## Resumen por fase

| Fase | Estado | Resumen |
|---|---|---|
| 0. Entorno y scaffolding | **Parcial** | Flutter/Android están configurados y el APK compila. Windows requiere instalar ATL para que compilen los plugins nativos. |
| 1. MVP Core | **Implementada en gran parte** | Persistencia local, navegación, biblioteca, alta de libros, detalle de lectura, búsqueda FTS5 y estadísticas están conectados. Faltan partes de la especificación y pruebas de flujos UI completos. |
| 2. Drive, perfil, metas e importación | **Parcial** | Hay sincronización, edición de perfil, metas, calendario y herramientas de importación/exportación. OAuth real no se probó. |
| 3. Biblioteca avanzada, estadísticas y nativos | **Parcial** | Hay lomos 3D, apilado, decoraciones, cinco pestañas de estadísticas y Kobo. Recordatorios Android implementados, pendientes de validación en dispositivo; faltan widgets y otras funciones avanzadas. |

## Fase 0 — Preparación del entorno y scaffolding

### Completado

- Flutter y Dart están instalados; Android SDK y las licencias quedaron configurados.
- Visual Studio Build Tools con herramientas C++ está disponible.
- El scaffold de Flutter existe en la raíz del repositorio para Android, iOS, Windows y Web.
- Las dependencias principales de Flutter, Drift, routing, gráficos, escaneo, archivos, Google Sign-In y ZIP/CSV están declaradas.
- `flutter doctor -v` se verificó sin incidencias en el entorno preparado.
- La interfaz usa localización Flutter generada desde `l10n.yaml` y `lib/l10n/app_es.arb`; los textos fijos visibles se trasladaron al catálogo español.

### Parcial o pendiente

- La lista de pruebas no está dividida en `test/unit/` y `test/widget/` como propone el plan.
- Quedan pendientes C10, C12–C14, widgets Android (D2) y la reorganización/cobertura de pruebas (E1). D1 requiere validación manual en Android.

## Fase 1 — MVP Core

### Completado

- Arranque real en [main.dart](./lib/main.dart), base de datos Drift/SQLite y repositorio local en [app_database.dart](./lib/data/local/app_database.dart) y [readlog_repository.dart](./lib/data/repositories/readlog_repository.dart).
- Modelos y persistencia para libros, estantes, series, lecturas, sesiones, citas/notas, compras, metas, decoraciones y operaciones pendientes de sincronización.
- IDs deterministas para estantes del sistema y géneros predeterminados; actualización de bases antiguas migra IDs y referencias relacionadas.
- Shell adaptativo y rutas principales Android/desktop en [app.dart](./lib/app.dart) y [responsive_scaffold.dart](./lib/ui/core/widgets/responsive_scaffold.dart).
- Biblioteca con estantes, búsqueda, filtros/orden, selección por lote y acciones para mover/apilar libros.
- Modo lista con título, autor, calificación, estante/estado, géneros y páginas.
- Pantalla de gestión de biblioteca para crear/renombrar/borrar géneros y etiquetas, y crear/renombrar/ordenar/ocultar estantes con confirmación al borrar.
- Ficha de libro con reseña personal y capítulos totales opcionales; sesiones registran capítulos leídos y las estadísticas los agregan. Drift v4 migra los datos previos.
- Editor de lomo fotográfico multiplataforma: selección de archivo Android/Windows, cámara Android, recorte central, giro y ajuste de brillo/saturación con persistencia local.
- Arranque móvil fuerza la ruta inicial de biblioteca y carga los delegates de localización compatibles con los widgets Material usados; el flujo de biblioteca vacía abre el selector de alta existente.
- Búsqueda FTS5 por título, autor e ISBN, insensible a tildes; triggers mantienen el índice y la migración Drift v3 lo rellena para bases existentes.
- Alta manual, búsqueda de catálogo y escaneo con cámara; existe modo de escaneo en lote.
- Búsqueda online con Google Books y Open Library; Explore muestra recomendaciones sin exigir API key y comunica los límites de consulta HTTP 429.
- Ficha de libro con progreso, sesiones/temporizador, relecturas, citas/notas y compras.
- Cálculo de estadísticas y UI de cinco pestañas (`Actividad`, `Hitos`, `Libros`, `Historial`, `Perspectivas`).
- Vistas de portada/lomo 3D/mixta, tamaños y espaciado configurables; hay decoraciones de estante y apilado.

### Parcial o pendiente

- El plan pide compatibilidad de escáner USB/teclado y cámara de PC. El flujo móvil está presente; el flujo de escáner/cámara en Windows no se validó.
- La interfaz y varios estilos tienen avisos informativos/deprecaciones de Flutter; no bloquean los builds.

## Fase 2 — Sincronización, perfil, metas, calendario e import/export

### Completado en código

- Sincronización local-first con cola de cambios, push con debounce, pull al iniciar y acción manual. Cada dispositivo escribe un archivo propio en `appDataFolder`, lee los archivos de los demás y fusiona por `updatedAt` UTC, con desempate por `deviceId` y tombstones para borrados.
- Los fallos de red/subida conservan la cola hasta completar el push. Las pruebas con Drive simulado cubren conflictos simultáneos, borrados, trabajo offline, reintentos y cambios locales concurrentes durante el pull.
- En Android, los secretos se guardan mediante `flutter_secure_storage` sobre Keystore; el JSON legado se migra y elimina tras confirmar la copia. Windows mantiene protección DPAPI.
- Pull al volver a primer plano mediante el ciclo de vida de Flutter.
- Google Sign-In móvil y OAuth de escritorio con loopback/PKCE; Ajustes permite configurar el Client ID de escritorio.
- Estado de sincronización y errores visibles en Configuración.
- Perfil editable con foto persistente, nombre, usuario, biografía y controles para mostrar/ocultar y reordenar tarjetas; conserva además estadísticas, accesos a estantes y resumen compartible. Calendario configurable por primer día de semana, días adyacentes y líneas de cronología. Resúmenes mensual/anual se pueden compartir y guardar como PNG.
- Modelos/editor de metas con métricas, periodos, cantidad objetivo, selección de libros, color y nota.
- Exportación ZIP con CSVs legibles y snapshot restaurable completo: todas las entidades, perfil/configuración y archivos locales de portadas/lomos.
- Importación CSV de Goodreads, StoryGraph, Bookmory y Readlog, deduplicación y confirmación previa a aplicar.
- Importación de Kobo desde archivo SQLite seleccionado, con lectura de libros/progreso y marcadores/anotaciones.

### Parcial, pendiente o no verificado

- La sincronización real con Google Drive requiere Client ID/OAuth correctamente registrado en Google Cloud. No se conectó una cuenta real ni se verificó sincronización bidireccional entre dispositivos.
- Kobo no se probó con un `KoboReader.sqlite` real; el lector importa progreso y marcadores/anotaciones, pero no se verificó toda la compatibilidad de versiones ni la importación de valoraciones descrita en el plan.

## Fase 3 — Biblioteca avanzada, estadísticas, apariencia, Kobo y widgets

### Completado en código

- Visualización de portadas, lomos 3D y modo mixto, con tamaños/espaciado y opciones visuales por estante.
- Persistencia de grupos de apilado y decoraciones; la pantalla permite añadirlas y editar posición/tamaño mediante controles.
- Vistas dedicadas de series, citas/notas y compras.
- Cinco pestañas de estadísticas, filtros, hitos y resúmenes mensuales/anuales.
- Hay presets de tema y soporte de colores personalizados en el modelo/tema.
- Existe un servicio de análisis de duplicados de biblioteca.

### Parcial o pendiente

- No se encontró la edición completa de lomo fotográfico con recorte, rotación y ajuste de color prevista en el plan.
- Las decoraciones se posicionan con sliders; no se encontró el flujo completo de drag-and-drop/redimensionado directo con ratón o táctil.
- Configuración C11 completada: buscador, editor de cuatro colores, fondos seleccionables y velocidades predefinidas con ajuste fino; prueba de UI/persistencia aprobada.
- El servicio de deduplicación existe, pero no se encontró un flujo UI completo para unificar datos con acción de deshacer.
- Recordatorios D1 implementados: programación semanal por días y hora local, permiso de notificaciones, persistencia y reprogramación al iniciar/reiniciar. Falta validar en emulador o dispositivo Android.
- No se encontró implementación de widgets Android con `home_widget`.

## Verificación ejecutada

- `dart format lib test`: **correcto**, 59 archivos comprobados y ninguno requirió cambios.
- `flutter analyze --no-fatal-infos`: **correcto**, sin errores ni warnings; quedan 55 diagnósticos informativos/deprecaciones.
- `flutter test --reporter expanded`: **43 pruebas pasan**. Incluyen migración Drift v3→v4, reseñas/capítulos, editor y persistencia del lomo, arranque móvil, alta desde biblioteca vacía, catálogos, sincronización simulada y restauración ZIP.
- `flutter test test/settings_test.dart --reporter expanded`: **2 pruebas pasan** para C11. `flutter test test/reminder_schedule_test.dart test/reminder_settings_test.dart --reporter expanded`: **4 pruebas pasan** para D1.
- `flutter build apk --debug`: **correcto** tras el arreglo móvil; artefacto en `build/app/outputs/flutter-apk/app-debug.apk`.
- `flutter build windows`: **bloqueado**; falta `atlstr.h` de ATL, requerido por `flutter_secure_storage_windows`. Hace falta instalar como administrador el componente **C++ ATL for v143 build tools**; ver `BLOQUEOS.md`.

## Pendientes funcionales y validación manual

- C10, C12–C14, D2 y E1 siguen pendientes. D1 está implementada, pero requiere validación manual de permiso, aviso y reinicio en Android.
- La validación interactiva de OAuth/sync real, cámara, recordatorios Android, widgets, escáner USB y archivos de importación reales queda pendiente. Los pasos están en `VALIDACION_MANUAL.md` y `BLOQUEOS.md`.
- La compilación Windows depende de resolver primero el bloqueo ATL indicado en `BLOQUEOS.md`.
