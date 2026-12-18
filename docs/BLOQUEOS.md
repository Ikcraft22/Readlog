# Bloqueos de validación

Actualizado: 17 dic 2026.

## Resueltos
- **ATL en Windows (C9/E2):** instalado; `flutter build windows` compila y la app abre.
- **D1 recordatorios:** validado en celular. Requiere desactivar la optimización de batería del fabricante (ver G1 del plan).
- **OAuth y Drive:** funciona en Android y Windows.
- **Revisión de los commits de Devin (17 dic):** corregidos en parches los menores (claves ARB duplicadas, código muerto `settings_index_screen.dart`, versión fija en "Acerca de", paso 3 de Kobo) y el borrado total de J2. Lo que sigue abierto está en K1–K3 del plan.

## Abiertos
- **K1 Archivo de build subido:** `android/build/reports/problems/problems-report.html` está versionado (commit de J2) y `android/build/` no está en `.gitignore`. Quitarlo del índice y añadir la regla.
- **K2 J3 Notificaciones:** el botón de batería usa el canal `com.readlog.readlog/battery`, que no existe (el real es `readlog/app_settings`); `synchronizeMonthly` no se llama desde ningún sitio, así que el resumen mensual no se programa aunque el interruptor esté activo; la pantalla no muestra el aviso de G1 al activar.
- **K3 J2 Cuenta:** faltan pruebas de widget (guardado, cerrar sesión, eliminar datos). Validar en dispositivo la eliminación de datos con Drive desconectado, con Drive conectado conservando la copia y borrándola.
- **J1, J2, J3, J14, J15 en dispositivo:** código escrito, sin validar en celular ni en Windows. Al correr `flutter pub get` comprobar que `package_info_plus` queda registrado en los archivos de plugins de Windows y que `lib/l10n/generated/` no cambia tras `flutter gen-l10n`.
- **C13 Kobo:** falta un `KoboReader.sqlite` real (no hay dispositivo Kobo). Probar valoración, progreso y anotaciones.
- **C14 lector USB:** falta un lector físico tipo teclado en Windows.
- **D2 widgets:** sin implementar; validar en celular o emulador.
- **Secreto OAuth de escritorio:** fue expuesto fuera del repositorio; rotarlo en Google Cloud (agregar secreto nuevo, deshabilitar el viejo).
- **F6 revisión visual:** el barrido automatizado pasa, pero falta la revisión visual humana en dispositivo (tema claro/oscuro, textos largos, tablet y escritorio).
- **G4 firma de release:** `build.gradle.kts` ya firma con `android/key.properties` cuando existe (guía en PROGRESO); falta que el usuario genere el keystore, apunte la huella SHA-1 en el cliente OAuth de Android y verifique el build release.
- **G5 consentimiento OAuth:** publicar la pantalla de consentimiento de Google en producción es un trámite en Google Cloud Console; no se puede hacer desde el código.
- **J4 Tema y colores:** tarea grande que requiere cambios de esquema Drift (añadir campos para temas propios múltiples y foto personalizada de fondo), migración, ampliación de `_ReadlogBackgroundPainter` para usar los 26 PNG de `assets/fondos/`, y creación de `app_en.arb` para J5. Requiere decisión de diseño sobre cómo almacenar temas propios (JSON vs campos adicionales en AppSettings).
- **J5 Idioma:** tarea grande que requiere traducir 1416 líneas de `app_es.arb` a `app_en.arb`, cambio en caliente con `settings.localeCode`, y mover textos fijos de `catalogs.dart` a claves ARB. Requiere decisión sobre si mantener textos en español cuando el idioma sea inglés (actualmente la app es solo español).
- **J6 Estanterías y visualización:** tarea grande que requiere vista previa viva de la biblioteca con controles de modo, apariencia, indicadores, elementos visuales, madera/luz/pared.
- **J7 Diseño del perfil:** tarea grande que requiere vista previa real de tarjetas, vista de estantes del perfil, widgets y orden de tarjetas, nuevos campos en UserProfile (`profileShelfStyle`, `customShelfBookIds`).
- **J8 Tarjetas de perfil que faltan:** tarea grande que requiere añadir 5 tarjetas nuevas a Perfil con cálculos de datos reales.
- **J9 Visualización del calendario:** requiere cambios de esquema (migrar booleano `calendarShowTimelineLines` a nuevo campo), migración, y vista previa viva del calendario.
- **J10 Colores de portada:** tarea grande que requiere cambio de algoritmo de extracción de color (decodificar píxeles con `image` en lugar de bytes comprimidos), generación por lote, y gráfico de anillo interactivo.
- **J11 Biblioteca: Estanterías, Géneros y Etiquetas:** tarea grande que requiere tres pantallas propias separando `LibraryCatalogManager`, con arrastre, selección múltiple, reordenamiento, etc.
- **J12 Biblioteca: Series, Ordenar, Importar y Exportar:** tarea grande que requiere separar `ImportExportSettingsScreen` en pantallas por plataforma con instrucciones, y mover lógica de importación/exportar fuera de `app.dart`.
- **J13 Lectura:** tarea grande que requiere reescribir la pantalla de velocidad de lectura con tarjetas nombradas, añadir subtítulo "N páginas/h · X min/página" en la fila del índice, y crear pantalla de lista de resúmenes mensuales y anuales pasados con navegación a cada resumen.
- **J15 Ayuda e información:** parcial completado (pantalla "Acerca de" creada). Resto bloqueado por crear assets/changelog.md, assets/legal/terms.md, assets/legal/privacy.md con textos legales, y varias pantallas (Consejos, Actualizaciones anteriores, Sugerencias, Términos, Política de privacidad). Requiere revisión de textos legales por el usuario.
