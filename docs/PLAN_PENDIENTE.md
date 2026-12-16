# Readlog: plan de trabajo pendiente (v2, 14 dic 2026)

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

Estados: `[ ]` pendiente, `[x]` hecho y verificado, `[!]` hecho en lo posible, falta validación humana.

## Completado (ver docs/PROGRESO.md)

- A1–A4, B1–B4, C1–C9, C11: completadas.
- C10 decoraciones arrastrables y redimensionables: `[x]` (probado en celular).
- C12 unificar duplicados ("Ordenar y limpiar biblioteca"): `[x]` (probado en celular).
- D1 recordatorios: `[x]` (probado en celular; requiere batería "Sin restricciones").
- E1 tests en `test/unit/` y `test/widget/`: `[x]`.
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
- [!] **G4.** Firma de release propia (hoy usa la clave de debug) y verificar el cliente OAuth de Android con su huella.
- [!] **G5.** Publicar la pantalla de consentimiento de Google en producción cuando se quiera usar con más cuentas.

## D. Android nativo

- [ ] **D2. Widgets** con `home_widget`: estantería, cita del día, temporizador, progreso, objetivo, racha y calendario.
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

## Definición de terminado

No queda ningún `[ ]`. Cada `[!]` tiene su entrada en `docs/BLOQUEOS.md`. E2 pasa completo.
