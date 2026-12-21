# Readlog: plan de trabajo pendiente (v3, actualizado 17 dic 2026)

Los documentos viven en `docs/`. Este archivo manda sobre `implementation_plan.md`. El historial detallado está en `docs/PROGRESO.md`.

## Reglas de ejecución

1. Trabaja en la rama actual. No hagas `push`, `reset --hard`, `clean` ni reescribas el historial. El usuario sube los cambios.
2. Haz las tareas en orden. Un commit por tarea, con su ID en el mensaje.
3. Marca `[x]` solo si el criterio "Listo cuando" se cumple y lo comprobaste ejecutando algo.
4. Después de cada tarea ejecuta `flutter analyze --no-fatal-infos` y `flutter test`. No sigas con errores o pruebas rotas.
5. No borres ni debilites pruebas. No dejes `TODO`, botones sin acción ni datos simulados presentados como reales.
6. Todo cambio de esquema Drift sube `schemaVersion` e incluye migración y prueba.
7. No escribas claves, tokens ni Client Secrets en el repositorio. No añadas al repo archivos `*.zip`, `*.patch` ni `client_secret*.json`.
8. Si una tarea necesita algo que no tienes (dispositivo, archivo real), impleméntala con datos de ejemplo, márcala `[!]` y anota qué falta en `docs/BLOQUEOS.md`.
9. Registra cada tarea en `docs/PROGRESO.md`: ID, estado, comandos y resultado.
10. Textos de interfaz en español mediante ARB. Imágenes en `assets/`, con el icono de Material como respaldo si falta la imagen.
11. Antes de editar un archivo, léelo tal como está ahora. Nunca lo reemplaces entero a partir de una copia antigua.

Estados: `[ ]` pendiente, `[x]` hecho y verificado, `[!]` hecho en lo posible, falta validación humana, `[-]` descartado a propósito (decisión escrita en el plan).

## Completado (ver docs/PROGRESO.md)

- A1–A4, B1–B4, C1–C9, C11: completadas.
- C10 decoraciones arrastrables y redimensionables: `[x]` (probado en celular).
- C12 unificar duplicados ("Ordenar y limpiar biblioteca"): `[x]` (probado en celular).
- D1 recordatorios: `[x]` (probado en celular; requiere batería "Sin restricciones"). Validado de nuevo en build release (19 dic) tras `keep.xml`.
- E1 tests en `test/unit/` y `test/widget/`: `[x]`.
- F1–F5, G1–G3, E2 y E3: `[x]`. Licencia MIT (`LICENSE`) y coautores en el README (17 dic).
- Extras hechos: Google Drive en Android y Windows, ícono, splash y nombre, decoraciones ilustradas (`assets/decorations/`), almacenamiento seguro en Windows.

## Abiertas con validación humana

- [!] **C13. Kobo:** falta probar con un `KoboReader.sqlite` real.
- [!] **C14. Escáner:** validación de ISBN probada; falta probar con un lector USB físico en Windows.

## F. Estantes y estética (referencia: app Bookshelf)

Los activos ya están: `assets/decorations/*.png` (25) y `assets/shelf/plank.png`.

- [x] **F1. Repisa de madera.** Usa `assets/shelf/plank.png` como tabla del estante (cara superior clara, frente oscuro con veta), en lugar de la barra plana. Respeta el color de balda elegido en ajustes aplicándole un tinte suave.
  Listo cuando: las vistas portada, lomo 3D, mixta y lista se ven bien sobre la tabla y hay una prueba de widget.
- [x] **F2. Libros y decoraciones en la misma fila,** apoyados sobre la tabla. Las decoraciones dejan de ir en una franja aparte debajo.
  Listo cuando: arrastrar y redimensionar (C10) siguen funcionando, con las posiciones ya guardadas migradas sin perder datos.
- [x] **F3. Proporciones.** Decoraciones más grandes, en proporción a las portadas. Limita el ancho del estante en escritorio y rellena el espacio vacío (rejilla o columna centrada).
- [x] **F4. Modo de edición de rincones.** Aviso superior con botón "¡Listo!", "+" sobre la tabla para añadir y ✕ roja en cada decoración para quitarla.
- [x] **F5. Ajustes de estantería:** elegir madera, luz y fondo de pared. Más decoraciones: cada una con su PNG y su clave en el catálogo.
- [!] **F6. Revisión visual:** cubierto en automatizado (barrido de tamaños y temas sin desbordes en `visual_review_f6_test.dart`); falta la revisión visual humana en dispositivo.

## G. Lanzamiento y calidad

- [x] **G1.** Al activar recordatorios, avisa en la app: "Para que lleguen, desactiva la optimización de batería" y ofrece abrir los ajustes.
- [x] **G2.** Limpieza técnica: `dispose()` → `close()` en `kobo_import_service.dart` y su test, import sin usar en `test/widget/settings_test.dart`, `RadioListTile` → `RadioGroup`, `BuildContext` tras `await` en `app.dart`.
- [x] **G3.** Actualiza `.gitignore`: `*.jks`, `*.keystore`, `key.properties`, `google-services.json`, `.env*`, `*.pem`, `*.patch`, `*.zip`, `client_secret*.json`, `.claude/`.
- [!] **G4.** Firma release configurada y keystore creado (19 dic); falta cliente OAuth Android con la huella del keystore de subida.
- [!] **G5.** Publicar la pantalla de consentimiento de Google en producción cuando se quiera usar con más cuentas.

## J. Configuración completa (referencia: capturas de Bookshelf v2.11.3, 15 dic 2026)

Hoy `SettingsScreen` (`lib/app.dart`, ~1350 líneas) es una sola lista: búsqueda, Drive, importar/exportar, claves, tema, fondo, estantería, velocidad y recordatorios. Varios ajustes viven fuera (editar perfil, calendario y tarjetas en Perfil; apariencia de estantes, géneros y etiquetas en Biblioteca). Meta: un índice con secciones (CUENTA, APARIENCIA, BIBLIOTECA, LECTURA, DISPOSITIVOS, AYUDA E INFORMACIÓN) y una subpantalla por ajuste, como en la referencia.

Reglas de esta sección:

- Una pantalla por archivo en `lib/ui/features/settings/`. `app.dart` solo declara las rutas `/settings/...`. Mueve el código existente, no lo reescribas.
- Sin candados ni Premium: todo desbloqueado.
- Ajustes nuevos en `AppSettings` o `UserProfile` (se guardan como JSON): campo con valor por defecto en `fromJson`, sin migración Drift. Si una tarea añade tabla o columna, aplica la regla 6.
- Textos solo en ARB, con plurales ICU ("1 libro", "2 libros"). Ningún texto en inglés visible.
- Cada pantalla lleva prueba de widget (abre, cambia un valor y persiste) y pasa sin desbordes a 360, 768 y 1280 px (patrón de `visual_review_f6_test.dart`).
- Mientras J no termine, el índice solo muestra filas cuyo destino ya existe. Nunca una fila muerta.

Descartado `[-]` (Readlog es local-first: sin servidor propio ni pagos):

- [-] Privacidad social: "permitir que me encuentren", aprobar seguidores, usuarios bloqueados, visibilidad pública.
- [-] Notificaciones sociales: seguidos, me gusta y comentarios, resumen semanal de otros.
- [-] Suscripción Premium y "Recomienda a un amigo".
- [-] "Más de Bookshelf" y "Nuestros otros proyectos".

Si algún día hay servidor, se reabren como tareas nuevas.

- [!] **J1. Índice de Configuración.** Pantalla raíz con buscador, tarjeta de perfil (foto, nombre, @usuario, toca para editar), las seis secciones con filas (icono, título, subtítulo, flecha) y la versión al pie (`package_info_plus`). El buscador filtra por título, subtítulo y sinónimos, incluidos los ajustes que viven dentro de subpantallas (un único índice de búsqueda). El contenido actual pasa tal cual a subpantallas: Sincronización, Importar y exportar, Claves de búsqueda, Tema, Fondo, Estantería, Velocidad y Recordatorios. Las tareas siguientes las sustituyen por las definitivas.
  Listo cuando: no se pierde ninguna función actual, cada fila abre su pantalla, la búsqueda encuentra ajustes anidados y la ruta `/settings` sigue funcionando desde Perfil.
- [!] **J2. Cuenta.** Pantalla "Editar cuenta": foto (cámara o galería), nombre, usuario, biografía opcional y correo de Google en solo lectura si Drive está conectado. Reutiliza la lógica de `_ProfileEditorDialog`, que se retira de Perfil. Filas: Sincronización con Drive (estado, sincronizar, conectar/desconectar), "Cerrar sesión" (desconecta Drive con confirmación; los datos locales quedan) y "Eliminar mis datos" (borra la base local tras avisar que exporte antes y confirmar escribiendo la palabra pedida; si Drive está conectado, pregunta si borrar también la copia de `appDataFolder`, porque si no la siguiente sincronización la restauraría).
  Listo cuando: prueba de repositorio de borrado total (queda vacío y no se vuelve a sincronizar) y pruebas de widget de guardado y confirmaciones.
  Estado (17 dic): pantalla hecha. Tras la revisión, el borrado total se corrigió en el parche `J2` (restaura estantes, géneros y ajustes, borra imágenes, maneja Drive y tiene prueba de repositorio). Faltan las pruebas de widget (K3) y la validación en dispositivo.
- [!] **J3. Notificaciones.** Pantalla dedicada: interruptor de recordatorios, días (círculos con inicial, empezando por el primer día de semana configurado), hora, aviso de batería (G1) y "Resumen mensual el día 1". Hoy `monthlySummaryNotification` existe en el modelo pero nada lo programa: añade la notificación mensual a `ReadingReminderService` y `ReminderSchedulePlanner`, programada al abrir la app solo si el mes en curso tiene lecturas. En Windows se muestra la pantalla con el aviso "disponible en Android".
  Listo cuando: pruebas del planificador (día 1, con y sin actividad), la notificación mensual llega en celular (si no, `[!]`) y los recordatorios actuales no cambian.
  Estado (20 dic): pantalla hecha. El canal de batería ya usa `readlog/app_settings` desde commit 390d315 y el resumen mensual se programa en main.dart. Falta añadir la prueba del planificador (test/unit/reminder_monthly_test.dart, ya en origin) y validar en Android que la notificación llega el día 1 a las 9:00. Ver K2.
- [!] **J4. Tema y colores.** Pantalla con pestañas Temas y Fondo. Temas: cuadrícula con vista previa (fondo y cuatro puntos de color), etiqueta Claro/Oscuro y hasta 3 temas propios (editor de cuatro colores actual, con editar y borrar). El tema `custom` de hoy migra al primer tema propio. Fondo: cuadrícula con miniatura y nombre en español para Ninguno, Puntos, Líneas, Papel y los 26 PNG de `assets/fondos/` (hoy no están en `pubspec.yaml` ni se usan: regístralos), más "Tu foto" (galería, copia local). Los fondos toman el color del tema. Amplía `_ReadlogBackgroundPainter`.
  Listo cuando: cada fondo se aplica y persiste tras reiniciar, "Tu foto" sobrevive al reinicio y hay prueba de migración del tema `custom`. I1 añadirá luego sus patrones a este catálogo.
  Estado (18 dic): implementada sin compilar. Decisión: los temas propios se guardan como JSON en `AppSettings.customThemes` (sin cambio de esquema Drift). Hay 27 PNG en `assets/fondos/`, no 26; todos están en el catálogo. Falta ejecutar `flutter analyze` y `flutter test` y validar en dispositivo y en Windows.
- [ ] **J5. Idioma.** Fila con el idioma actual y hoja inferior con ✓. Idiomas: español e inglés (`app_en.arb` completo, mismas claves que `app_es.arb`). Cambio en caliente con `settings.localeCode`. Los textos fijos de `catalogs.dart` (géneros, velocidades, maderas) pasan a claves ARB; los géneros ya guardados no se renombran. Si el volumen es excesivo, divide en J5a (ARB y selector) y J5b (catálogos).
  Listo cuando: una prueba verifica que ambos ARB tienen las mismas claves, la app cambia de idioma sin reiniciar y no queda texto en español con el idioma en inglés (barrido de pantallas). Portugués, italiano, alemán, francés, letón, ruso, polaco y neerlandés quedan fuera salvo que se pidan.
- [ ] **J6. Estanterías y visualización.** Una pantalla con tarjetas y vista previa viva (libros reales del usuario, o de muestra si no hay): Modo de visualización (portada o lomo; estante o lista), Apariencia (altura S/M/L, espaciado ajustado/pequeño/mediano/grande), Indicadores de progreso (subpantalla con los cuatro estados Leyendo, Por leer, Terminado y Abandonado), Elementos visuales (número de libros, insignias de objetivo, insignias de favoritos, colores de estantería) y Madera, luz y pared (F5). La hoja de apariencia de Biblioteca reutiliza los mismos widgets, sin duplicar código.
  Listo cuando: cada control cambia la vista previa y la Biblioteca, persiste y hay prueba de widget.
- [ ] **J7. Diseño del perfil.** Pantalla con: "Elige tus tarjetas" (vista previa real de cada una), "Vista de estantes del perfil" (predeterminada, miniestantería o lomo, nuevo `profileShelfStyle` aplicado en Perfil) y "Widgets y orden" (interruptor y arrastre para Tarjetas de perfil, Meta anual, Calendario de lectura, Cita del día, Estanterías y Libros favoritos), con "Restablecer valores predeterminados". Sustituye el editor de tarjetas que hoy está dentro de Perfil. Comprueba que las 7 claves de `profileCardsOrder` se pintan todas.
  Listo cuando: ocultar, mostrar y reordenar se refleja en Perfil, restablecer vuelve al orden de fábrica y hay pruebas.
- [ ] **J8. Tarjetas de perfil que faltan.** Añade a Perfil: Resumen de lectura (cuadrícula con total de libros, terminados, páginas, días leídos, racha actual y más larga), Información rápida (mejor día de lectura y sesión promedio, con "Datos insuficientes" si no hay), Estantería personalizada (libros elegidos, nuevo `customShelfBookIds` en `UserProfile`), Cita del día (usa `quoteOfTheDay`, que ya existe) y Libros favoritos. Todas entran en J7.
  Listo cuando: cada tarjeta calcula con datos reales (pruebas con y sin datos) y no inventa cifras.
- [!] **J9. Visualización del calendario.** Pantalla con "Líneas de cronología de libros" (Siempre, Solo para libros sin entradas, Nunca; sustituye al booleano `calendarShowTimelineLines`, migrando true a Siempre y false a Nunca), "Mostrar días fuera del mes", "La semana comienza el" y una vista previa viva del calendario. El diálogo `_CalendarSettingsDialog` de Perfil se reemplaza por un enlace a esta pantalla.
  Listo cuando: los tres ajustes cambian el calendario de Perfil, la migración está probada y la opción "solo libros sin entradas" dibuja línea solo en libros con fechas y sin sesiones.
  Estado (20 dic): implementado. Commits: 75d0265 (parte A, modos de línea de cronología con migración) y 4d2ada2 (parte B, pantalla con vista previa). No hay cambio de esquema Drift, la migración es del JSON de ajustes. Falta validar en dispositivo.
- [ ] **J10. Colores de portada.** Pantalla con explicación, interruptor `extractCoverColors`, estado "Todos tus libros ya tienen colores de portada" o botón "Generar colores (N libros)", y el gráfico de anillo "Tu biblioteca en color" (una porción por libro, tamaño según páginas, color `spineColorHex`; tocar o deslizar muestra el libro; centro con el total). Hoy `extractApproximateColor` promedia bytes del archivo comprimido, no píxeles: decodifica con el paquete `image` (ya declarado) y calcula un color dominante real.
  Listo cuando: pruebas del color dominante con imágenes de colores conocidos, de la generación por lote y de la geometría del anillo.
- [ ] **J11. Biblioteca: Estanterías, Géneros y Etiquetas.** Tres pantallas propias (hoy `LibraryCatalogManager` las agrupa en pestañas). Estanterías: icono y color, "N libros", reordenar arrastrando, ordenar por criterio, mostrar u ocultar, crear con "+". Géneros y Etiquetas: lista con editar, borrar y arrastrar, selección múltiple, contador y "+". Etiquetas vacías muestra estado vacío con botón "Añadir etiqueta". Los géneros predeterminados están en español.
  Listo cuando: las acciones conservan los datos de los libros (renombrar actualiza los libros), "1 libro" en singular y pruebas de widget por pantalla.
- [ ] **J12. Biblioteca: Series, Ordenar, Importar y Exportar.** Filas a Series y a "Ordenar biblioteca" (ya existen). Importar: pantalla con Goodreads, StoryGraph, Bookmory, Readlog (ZIP) y Kobo, con instrucciones cortas por plataforma y la lógica actual de `_importCsv` e `_importKobo`. Exportar: pantalla que lista qué incluye (libros, citas, notas, sesiones, etiquetas, géneros, estantes, metas) y qué no (ajustes), con el botón de exportar actual.
  Listo cuando: importar y exportar siguen pasando sus pruebas desde las nuevas pantallas y no queda código duplicado en `app.dart`.
- [!] **J13. Lectura.** Filas a Metas (`/profile/goals`), Citas y notas y Registros de compra (rutas existentes). Velocidad de lectura con pantalla propia: los cinco niveles con nombre (Tranquilo 20, Relajado 30, Constante 40, Ágil 50, Veloz 65 páginas/h) como tarjetas, ajuste fino, y subtítulo de la fila "N páginas/h · X min/página". Resúmenes: lista de resúmenes mensuales y anuales pasados que abre el resumen existente (hoy solo se llega al del mes).
  Listo cuando: cambiar la velocidad actualiza las estimaciones de la ficha del libro y cada resumen pasado abre y se puede compartir.
  Estado (20 dic): implementado. Parte A (velocidad con tarjetas): commit eab68bb. Parte B (resúmenes anteriores): parche j13b2_resumenes_anteriores_sin_generados.patch (aplicar después de A). Las pruebas pasaron en Windows; falta el commit y la validación en celular.
- [!] **J14. Dispositivos: Kobo Sync.** Pantalla con la importación de `KoboReader.sqlite` y una guía de pasos. La sincronización continua con el Kobo no es viable sin su modificación en el dispositivo, así que la pantalla dice claramente que es importación. Termina como `[!]` por C13 (falta archivo real). La fila "Widgets de la pantalla de inicio" la añade D2, solo en Android.
  Listo cuando: la pantalla importa con la lógica actual y la limitación está escrita en la propia pantalla.
- [!] **J15. Ayuda e información.** Consejos (lista corta de guías con botón "Ir a", sin superposiciones), Actualizaciones anteriores (`assets/changelog.md` mostrado por versión), Sugerencias (abre las incidencias del repositorio con `url_launcher`), Acerca de (versión, autor y `showLicensePage`), Términos de uso y Política de privacidad (pantallas con texto de `assets/legal/`; la política debe describir los datos locales, la copia en `appDataFolder` de Drive y las consultas a Google Books y Open Library). "Repetir introducción" la activa H1.
  Listo cuando: cada fila abre su contenido y hay prueba de widget. Queda `[!]` hasta que el usuario revise los textos legales, anotado en `BLOQUEOS.md`. Parcial: pantalla "Acerca de" implementada.
- [ ] **J16. Cierre de Configuración.** Revisa que el buscador indexe todas las filas y subpantallas, que cada ruta se abra (prueba por fila), el barrido de desbordes a 360, 768 y 1280 px con tema claro y oscuro (amplía `visual_review_f6_test.dart`), y que no queden claves ARB huérfanas ni textos en inglés. Actualiza `docs/Configuracion.md` (hecho, descartado o pendiente por función), `IMPLEMENTATION_STATUS.md`, `VALIDACION_MANUAL.md` (punto 9: recorrer Configuración en celular y Windows) y `PROGRESO.md`.
  Listo cuando: `flutter analyze --no-fatal-infos` y `flutter test` pasan; si falta la revisión visual humana, queda `[!]` con entrada en `BLOQUEOS.md`.

## D. Android nativo

- [ ] **D2. Widgets** con `home_widget`: estantería, cita del día, temporizador, progreso, objetivo, racha y calendario. Añade también la fila "Widgets de la pantalla de inicio" en Configuración › Dispositivos (solo Android), con una pantalla que explica cómo añadir cada widget.
  Listo cuando: el APK compila, hay pruebas de la lógica y se probó en emulador o celular. Si no, `[!]`.

## E. Cierre

- [x] **E2. Verificación final:** `flutter analyze` sin errores ni warnings, formato limpio, todas las pruebas, `flutter build apk --release` y `flutter build windows`.
- [x] **E3. Informe.** Actualiza `docs/IMPLEMENTATION_STATUS.md` y `docs/VALIDACION_MANUAL.md`: OAuth (hecho), cámara, notificaciones (hecho), widgets, escáner USB, Kobo y CSV reales.

## I. Fondos y patrones generados con IA

- [!] **I1. Prompts para Gemini.** Generar prompts para crear nuevos patrones de fondo (Madera, Ladrillo, Pergamino, Biblioteca, Galaxia, Seda, Hojas, Nubes, Tela tejida, Piedra) que encajen con el estilo de Readlog (procedurales, tileables, sin objetos definidos). Cada patrón debe tener versión clara y oscura.
  Listo cuando: los prompts están documentados en `docs/` y se pueden generar las imágenes.

## H. Onboarding (al final, cuando todo lo demás esté listo)

- [ ] **H1. Introducción en el primer inicio** (se puede omitir y repetir desde Configuración), en 7 pasos: bienvenida; nombre; ritmo y duración de sesión; hora del recordatorio con permiso; meta anual de libros; "qué estás leyendo ahora"; estilo de estantería. Guarda en perfil, metas y recordatorios existentes.
  Listo cuando: solo aparece la primera vez, sus datos persisten y hay pruebas de widget.

## K. Correcciones de la revisión del 17 dic 2026

- [ ] **K1. Archivo de build en el repositorio.** Quita `android/build/reports/problems/problems-report.html` del índice (`git rm --cached`) y añade `android/build/` al `.gitignore`.
  Listo cuando: `git ls-files android/build` no devuelve nada.
- [!] **K2. Corregir J3.** El botón de batería debe usar el canal `readlog/app_settings` (método `openBatteryOptimization`) o reutilizar el aviso de `RemindersSettingsScreen`; llama a `synchronizeMonthly` al cambiar los ajustes (desde `main.dart`, como los recordatorios semanales); muestra el aviso de G1 al activar los recordatorios.
  Listo cuando: el botón abre los ajustes de batería en celular, hay prueba del planificador mensual y la notificación mensual se programa (si no se puede ver en celular, `[!]`). Permiso de notificaciones validado en release (19 dic). Pendiente: botón de batería y resumen mensual en dispositivo.
- [ ] **K3. Pruebas de widget de J2.** Guardado de perfil y confirmaciones de cerrar sesión y eliminar datos (palabra de confirmación, pregunta por la copia de Drive).
  Listo cuando: las pruebas pasan con `flutter test`.

## Definición de terminado

No queda ningún `[ ]`. Cada `[!]` tiene su entrada en `docs/BLOQUEOS.md`. E2 pasa completo.
