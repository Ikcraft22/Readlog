# Progreso: PLAN_PENDIENTE.md

Rama de trabajo: `feature/plan-pendiente`

Plan rector: `C:\Users\IKER GARCIA\Downloads\PLAN_PENDIENTE.md`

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
| A3 | [ ] | `sqlite3` 3.x está declarado, pero también sigue `sqlite3_flutter_libs`; no hay migración probada de una base existente. |
| A4 | [ ] | Sigue el servicio NYT, su API key y textos/UI de recomendaciones. |
| B1 | [ ] | ZIP exporta varias entidades; importador solo restaura libros desde `books.csv`. |
| B2 | [ ] | Hay estantes y géneros predeterminados; no está demostrada la estabilidad de IDs entre instalaciones ni migración. |
| B3 | [ ] | Hay cola y merge LWW, pero el sync actual usa un snapshot; falta el modelo de archivos de cambio por dispositivo y pruebas de Drive simulado completas. |
| B4 | [ ] | DPAPI en Windows; en Android los secretos aún usan JSON en almacenamiento privado sin cifrar ni migración segura probada. |
| C1 | [ ] | No hay `l10n.yaml` ni ARB; textos de UI permanecen en Dart. |
| C2 | [ ] | Hay búsqueda en memoria; no hay FTS5 ni pruebas/migración para índice. |
| C3 | [ ] | Modelo de perfil tiene campos y tarjetas; faltan edición y UI para mostrar/ocultar/reordenar, además de prueba de persistencia. |
| C4 | [ ] | Hay calendario mensual y campos de configuración; falta validar/completar selector de semana, días adyacentes y cronología. |
| C5 | [ ] | Resúmenes mensual/anual existen, pero compartir es texto, no imagen guardable. |
| C6 | [ ] | Existe modo lista, pendiente confirmar que presenta todos los campos pedidos y cubrirlo con prueba. |
| C7 | [ ] | Hay operaciones de estantes/tags; falta verificar el ciclo completo de géneros/etiquetas, ocultar/ordenar y confirmaciones de borrado. |
| C8 | [ ] | No se encontró soporte completo de reseña y capítulos por sesión/estadística. |
| C9 | [ ] | Hay campos/selector de lomo local; falta recorte, giro y ajuste de color en Android y Windows. |
| C10 | [ ] | Decoraciones añadibles/editables por sliders; falta interacción drag-and-drop y resize táctil/ratón. |
| C11 | [ ] | Presets y campos de ajustes existen; falta buscador, editor completo, fondos y velocidad con presets/ajuste fino. |
| C12 | [ ] | Existe analizador de duplicados; falta flujo UI con vista previa, confirmación y deshacer. |
| C13 | [ ] | Parser Kobo importa libros/progreso/bookmarks; falta rating, tolerancia validada a columnas ausentes y prueba SQLite de ejemplo. |
| C14 | [ ] | El escáner/campo ISBN existe; USB tipo teclado en Windows no está validado con dispositivo. |
| D1 | [ ] | Modelo contiene hora/activación de recordatorio, pero no servicio, permisos, días ni reprogramación tras reinicio. |
| D2 | [ ] | No hay implementación de widgets Android con `home_widget`. |
| E1 | [ ] | Hay 7 tests en dos archivos raíz; falta estructura y cobertura de flujos UI indicada. |
| E2 | [ ] | Tests y builds pasaron en A1; análisis tiene issues informativos y debe quedar limpio al cierre. |
| E3 | [ ] | Existe `IMPLEMENTATION_STATUS.md`; falta actualizarlo al cierre y crear `VALIDACION_MANUAL.md`. |

### A2 — Auditoría

- **Estado:** [x] Hecho.
- **Alcance:** se compararon las tareas A1–E3 con el plan, el estado anterior y el código existente para distinguir reutilización de trabajo nuevo.
- **Resultado:** las filas anteriores registran por ID lo ya presente y las brechas detectadas; no se duplicarán los componentes existentes.
- **Verificación:** lectura del plan/estado; búsqueda de símbolos y lectura directa de arranque, base de datos, sincronización, perfil, estadísticas, biblioteca y servicios.
- **Comandos posteriores:** `flutter analyze --no-fatal-infos`; `flutter test --reporter compact`.
- **Resultado posterior:** análisis sin errores/warnings (30 issues informativos); 7 pruebas pasan.
