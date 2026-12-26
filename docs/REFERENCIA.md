# Referencia: funciones de la app de referencia frente a Readlog

Fecha de corte: 20 dic 2026.

Base: los archivos de referencia de la app (`Agregar libro.md`, `Configuracion.md`, `Estadisticas.md`, `Biblioteca.md` y `Perfil.md`) y el estado descrito en `ESTADO_Y_PLAN_READLOG.md`. Los números de tarea (C, J, D…) remiten a ese documento.

## Leyenda

- **Hecho**: implementado, probado y validado en dispositivo (celular y, cuando aplica, Windows).
- **Hecho, sin validar**: código y pruebas listos, falta comprobarlo en celular o Windows.
- **Parcial**: existe una parte; faltan controles o criterios.
- **Pendiente**: tarea del plan todavía sin hacer.
- **No consta**: no aparece en los documentos de Readlog; hay que revisar el código antes de decidir.
- **Descartado**: fuera del alcance (`[-]` en el plan).

## 1. Agregar libro (botón +)

| Función de la app de referencia | Estado en Readlog | Tarea o nota |
|---|---|---|
| Escanear código de barras con cámara | Parcial | Escaneo y modo lote existen en Android. El flujo en Windows (cámara de PC y lector USB) no se validó. Ver C14. |
| Flash y modo masivo | Parcial | Modo lote existe; flash no consta. |
| Aviso "libro no encontrado" con Reintentar | No consta | Revisar en el flujo de escaneo. La app de referencia no ofrece botón para buscar en línea; Readlog debería hacerlo. |
| Buscar en línea (título, autor, ISBN) | Hecho | Google Books y Open Library. |
| Búsquedas recientes y sugerencias al escribir | No consta | Posible tarea nueva. |
| Marca "IN LIBRARY" en resultados | No consta | Posible tarea nueva (en español). |
| Ordenar resultados (relevancia, fechas, calificación) | No consta | Posible tarea nueva. |
| Filtrar resultados (idioma, año, género) | No consta | Posible tarea nueva. |
| Alta manual: portada, título, autor, serie, descripción, estante, tipo, páginas, fechas, géneros, etiquetas | Parcial | La alta manual existe; revisar que cubra todos los campos y que no tenga valores por defecto fijos. |
| Datos editoriales (ISBN, editorial, fecha, idioma, valoración) | No consta | Revisar en el formulario. |
| Recomendaciones (tendencias por semana, mes o año; ficción y no ficción) | Hecho | Explorar con Open Library y Google Books. Sin clave obligatoria. |
| Avisos de límite de consultas | Hecho | Errores HTTP 429 tipados (A4). |
| Función Premium en el icono superior | Descartado | Todo es gratuito. |

## 2. Biblioteca

| Función de la app de referencia | Estado en Readlog | Tarea o nota |
|---|---|---|
| Estantes Leyendo, Por Leer, Lista de Deseos, Terminado, Abandonado | Hecho | Cinco estantes del sistema con IDs fijos (B2). |
| Icono, color y contador por estante | Parcial | Contador y colores existen; revisar iconos. J11. |
| Compartir un estante por enlace | No consta | Posible tarea nueva. |
| Seleccionar libros (selección múltiple) | Hecho | Mover y apilar. |
| Selección múltiple: formato, idioma, género, etiqueta, eliminar | Parcial | Confirmar qué acciones en lote existen. |
| Ordenar libros (14 criterios, incluido "Personalizado por estantería") | Parcial | Hay orden; revisar la lista completa de criterios. |
| Restablecer a orden manual | No consta | Revisar. |
| Filtrar por estante, género, autor, formato, fecha | Parcial | Hay filtros; revisar formato y fecha. |
| Mostrar solo libros sin números de página | No consta | Posible tarea nueva. |
| Buscar en tus libros (título, autor, ISBN) | Hecho | FTS5 sin tildes (C2). |
| Personalizar estante: icono, color, color de la balda | Parcial | Color de balda existe (F5); revisar icono y vista previa. |
| Vista de portada, lomo 3D o mixta | Hecho | F1–F6, validados por Iker. |
| Fotografiar el lomo real (ampliar, girar, recortar, color) | Hecho | C9, validado en celular y Windows. La cámara solo se probó en celular. |
| Vista en lista con título, autor, calificación, estado, géneros y páginas | Hecho | C6. |
| Altura S, M, L y espaciado | Hecho | Fase 3. J6 lo reubica en la pantalla de visualización. |
| Indicadores de progreso por estante | No consta | Revisar. Entra en J6. |
| Elementos visuales (conteo, insignias de objetivo y favoritos, colores) | Parcial | Opciones visuales por estante; entra en J6. |
| Decoraciones "Rincones de Libro" | Hecho | C10 (versión con pellizco) validado; F4 lo sustituye (tocar para redimensionar, mantener pulsado para arrastrar, "+" por hueco) y también está validado. Sin límite ni candados. |
| Series, con grupo "Independientes" | Hecho | Vistas de series. Revisar el grupo "Independientes". |
| Citas y notas | Hecho | Vista dedicada. Búsqueda y filtros no constan. |
| Registros de compra (compras, préstamos, regalos) | Hecho | Vista dedicada. Búsqueda no consta. |
| Gestión de estantes, géneros y etiquetas | Hecho | C7 validado (pantalla con pestañas). J11 la separará en tres pantallas. |
| Ordenar y limpiar biblioteca (unificar duplicados) | Hecho | C12, probado en celular. |

## 3. Agregar y estadísticas

| Función de la app de referencia | Estado en Readlog | Tarea o nota |
|---|---|---|
| Metas con contador de avance | Hecho | Editor y modelo de metas. |
| Resúmenes mensuales y anuales | Hecho | C5 (PNG, compartir, guardar). |
| Resúmenes anteriores (lista) | Hecho, sin validar | J13 parte B. Lista los meses y años con lecturas; los resúmenes se generan al vuelo, no se guardan. |
| Filtro de estadísticas (estante, género, autor, etiqueta, periodo) | Hecho | Premium en la app de referencia; en Readlog es gratuito. Existe y está verificado. |
| Cinco pestañas: Actividad, Hitos, Libros, Historial, Perspectivas | Parcial | Existe la UI de cinco pestañas. El detalle de cada gráfico no está verificado. |
| Hitos y logros permanentes, próximo logro | Hecho | Los hitos y logros existen y están verificados; el detalle de "próximo logro" no está comprobado. |
| Perspectivas: comparación con el mes anterior, ritmo, abandonados | No consta | Revisar. |
| Distribuciones por formato, idioma, páginas y calificación | No consta | Revisar. Evitar "en" como nombre de idioma. |
| "Libro más largo" coherente entre pestañas | No consta | Revisar: la app de referencia muestra cifras distintas según la pestaña. |

## 4. Perfil

| Función de la app de referencia | Estado en Readlog | Tarea o nota |
|---|---|---|
| Foto, nombre, usuario, biografía | Hecho | C3 validado; el editor de cuenta en J2 está pendiente de validación. |
| Contador de seguidores, seguidos y compartir perfil | Descartado | Social, fuera de alcance. |
| Buscar lectores | Descartado | Social, fuera de alcance. |
| Estadísticas resumidas (libros, días leídos, páginas) | Hecho | J8, hecho y revisado. "Días leídos" de la app de referencia marca 0 con datos; confirmar que Readlog no repite el error. |
| Meta de lectura en el perfil (anillo, cuenta regresiva) | Parcial | Metas existen; revisar anillo y cuenta regresiva. |
| Calendario de lectura con portadas | Hecho, sin validar | C4 validado; los modos de línea de J9 faltan por validar en celular. |
| Accesos a estantes con su número de libros | Hecho | Revisar. |
| Editar meta: qué contar, periodo, cantidad, nombre, fijar en perfil, libros de la meta, color, nota | Parcial | Revisar cada opción en el editor. |
| Mostrar, ocultar y reordenar tarjetas del perfil | Hecho | C3 validado. J7 lo rediseña (escrito, sin validar). |

## 5. Configuración

| Función de la app de referencia | Estado en Readlog | Tarea o nota |
|---|---|---|
| Buscador dentro de la configuración | Hecho, sin validar | J1. |
| Cerrar sesión | Hecho, sin validar | J2. |
| Eliminar cuenta o datos | Hecho, sin validar | J2 y K3 (pruebas de widget listas). Validar en dispositivo. |
| Privacidad: encontrarme, aprobar seguidores, bloqueados, visibilidad pública | Descartado | Social. |
| Recordatorios con días y hora | Hecho | D1 validado en celular; en release solo el permiso. Falta confirmar que llega a la hora. |
| Aviso del resumen mensual el día 1 | Hecho, sin validar | J3 y K2. Falta validar en Android. |
| Notificaciones sociales (seguidos, me gusta, comentarios, resumen semanal) | Descartado | Social. |
| Suscripción Premium, restaurar compras, canjear código | Descartado | Todo es gratuito. |
| Recomienda a un amigo | Descartado | Requiere servidor. |
| Tema claro, oscuro y temas propios (hasta 3) | Hecho, sin validar | J4. Revisar legibilidad en fondos claros. |
| Fondos con patrones y foto propia | Hecho, sin validar | J4: 27 PNG y "Tu foto". I1 añadirá 10 patrones más. |
| Idioma (diez idiomas) | Pendiente | J5. Hoy la app es solo español; el plan cubre español e inglés. |
| Estantes y visualización | Pendiente | J6. |
| Diseño del perfil (tarjetas, vista de estantes, orden) | Hecho, sin validar | J7: escrito sin compilar; falta `gen-l10n`, pruebas y revisión en dispositivo. J8 ya añadió las tarjetas nuevas. |
| Calendario: líneas, días fuera del mes, primer día | Hecho, sin validar | J9. |
| Colores de portada (extracción por portada y gráfico) | Hecho | J10 validado. Color dominante desde los píxeles, generación por lote y anillo explorable. |
| Biblioteca: estantes, géneros y etiquetas | Parcial | C7 y J11. |
| Series | Hecho | Ver sección 2. |
| Ordenar biblioteca | Hecho | C12. |
| Importar: Goodreads, StoryGraph, Bookmory, Readlog, Kobo | Parcial | B1 y C13. Los CSV reales y Kobo sin validar (de Kobo no se verificó la valoración). J12 separa las pantallas. |
| Exportar: ZIP con CSV | Hecho | B1. Incluye libros, estanterías, sesiones, citas, metas, perfil, ajustes e imágenes (portadas y lomos); lo social no aplica. A diferencia de la app de referencia, incluye imágenes y ajustes. |
| Metas | Hecho | Ver sección 4. |
| Velocidad de lectura (cinco niveles y ajuste fino) | Hecho, sin validar | J13 parte A. |
| Kobo Sync | Parcial | J14. Es importación, no sincronización continua. Falta archivo real. |
| Widgets de pantalla de inicio (siete tipos) | Pendiente | D2. Requiere celular. |
| Consejos y tours | Pendiente | J15. |
| Historial de actualizaciones | Pendiente | J15. Requiere `assets/changelog.md`. |
| Sugerir una característica | Pendiente | J15. Abriría las incidencias del repositorio. |
| Ofertas y promociones | Descartado | Comercial. |
| Más de la app de referencia / Nuestros otros proyectos | Descartado | Promoción de otros productos; no aplica a Readlog. |
| Acerca de: versión y licencias | Hecho, sin validar | J15 parcial. |
| Términos y política de privacidad | Pendiente | J15. Los textos legales ya están publicados; falta incluirlos en la app. |
| Repetir introducción | Pendiente | H1, al final. |

## 6. Funciones de la app de referencia sin revisar

Aparecen en los archivos de referencia, pero no están revisadas en la app de referencia:

- Página de cada libro.
- Temporizador y entradas de lectura.
- Lecturas y relecturas.
- Escanear citas.
- Libros privados.

En Readlog, el temporizador, las sesiones y las relecturas existen. Escanear citas y libros privados no constan.

## 7. Funciones propias de Readlog (no vienen de la app de referencia)

- Exportación e importación de backup completo (ZIP con snapshot, imágenes y ajustes).
- Sincronización con Google Drive en `appDataFolder`, por archivo de dispositivo; las portadas y lomos propios viajan como archivos `readlog_cover_<bookId>`/`readlog_spine_<bookId>` y la portada prevalece sobre la de `coverUrl`.
- Búsqueda FTS5 sin tildes.
- Editor de lomo fotográfico (C9) y decoraciones ilustradas.
- Miniaturas sincronizadas con el anillo de colores, tono predominante y filtro por color en Biblioteca (J10, validado).
- Ajustes de madera, luz y pared de la estantería (F5).
- Lector de ebooks (L1–L3, pendiente de definir el alcance).

## 8. Detalles de la app de referencia que conviene no copiar

Son errores o carencias observados en la app de referencia:

- Textos en un idioma distinto al elegido en varias pantallas (selección múltiple, indicadores, configuración, "IN LIBRARY", "Popular", filtros de orden).
- Géneros duplicados ("Clásico", "Clasico", "Classics"; "Ficción" y "Fiction") y géneros predeterminados en inglés.
- Formulario manual con valores por defecto fijos (Leyendo, Tapa dura, Action, Inglés).
- "Libro no encontrado" sin botón para buscar en línea.
- Mensajes de error técnicos (menciona la API de Google Books).
- Portadas lentas en recomendaciones.
- Idioma inglés mostrado como "en".
- "Libro más largo" con cifras distintas según la pestaña.
- "1 libros" en singular incorrecto en Gestionar estantes.
- "3 por leer" que no coincide con el estante Por Leer, y "Valorar 33.3%" en lugar de "Tasa".
- "Días leídos" en 0 aunque haya páginas leídas.

Readlog debe revisar si ya tiene alguno de estos problemas (J16 incluye el barrido de textos).
