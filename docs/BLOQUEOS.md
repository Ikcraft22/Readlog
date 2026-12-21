# Bloqueos de validación

Actualizado: 20 dic 2026.

## Resueltos
- **ATL en Windows (C9/E2):** instalado; `flutter build windows` compila y la app abre.
- **D1 recordatorios:** validado en celular. Requiere desactivar la optimización de batería del fabricante (ver G1 del plan).
- **OAuth y Drive:** funciona en Android y Windows.
- **Revisión de los commits de Devin (17 dic):** corregidos en parches los menores (claves ARB duplicadas, código muerto `settings_index_screen.dart`, versión fija en "Acerca de", paso 3 de Kobo) y el borrado total de J2. Lo que sigue abierto está en K1–K3 del plan.
- **Recordatorios en release (19 dic):** el icono se eliminaba por el reductor de recursos en el build release; resuelto con `android/app/src/main/res/raw/keep.xml` (`tools:keep="@drawable/ic_readlog_notification"`).

- **K1 archivo de build:** no hay ningún archivo de build versionado (`git ls-files android/build` vacío).
- **K3 J2 pruebas de widget:** cerradas (cuenta, 4 casos en `account_screen_test`).
- **G4 cliente OAuth Android:** creado con la huella SHA-1 del keystore de subida; inicio de sesión con Drive confirmado en release (19–20 dic).
- **G5 consentimiento OAuth:** pantalla de consentimiento publicada en producción (20 dic).

## Abiertos
- **J2 Cuenta en dispositivo:** validar la eliminación de datos con Drive desconectado, y con Drive conectado conservando la copia y borrándola.
- **J1, J2, J3, J9, J13, J14, J15 en dispositivo:** código escrito, sin validar en celular ni en Windows. Al correr `flutter pub get` comprobar que `package_info_plus` queda registrado en los archivos de plugins de Windows y que `lib/l10n/generated/` no cambia tras `flutter gen-l10n`.
- **K2 (J3) Notificaciones en dispositivo:** el canal de batería ya usa `readlog/app_settings` y el resumen mensual se programa desde main.dart. Falta validar en Android que la notificación llega el día 1 a las 9:00.
- **C13 Kobo:** falta un `KoboReader.sqlite` real (no hay dispositivo Kobo). Probar valoración, progreso y anotaciones.
- **C14 lector USB:** falta un lector físico tipo teclado en Windows.
- **D2 widgets:** sin implementar; validar en celular o emulador.
- **Secreto OAuth de escritorio:** fue expuesto fuera del repositorio; rotarlo en Google Cloud (agregar secreto nuevo, deshabilitar el viejo).
- **F6 revisión visual:** el barrido automatizado pasa, pero falta la revisión visual humana en dispositivo (tema claro/oscuro, textos largos, tablet y escritorio).
- **J4 Tema y colores:** implementado (18 dic) con los temas propios en JSON dentro de `AppSettings`; falta `flutter analyze`, `flutter test` y revisar en dispositivo y Windows (cuadrícula de temas, fondos con PNG, "Tu foto" tras reiniciar, legibilidad del texto sobre cada fondo claro como `pared_yeso` y `pergamino`).
- **J5 Idioma:** tarea grande que requiere traducir 1416 líneas de `app_es.arb` a `app_en.arb`, cambio en caliente con `settings.localeCode`, y mover textos fijos de `catalogs.dart` a claves ARB. Requiere decisión sobre si mantener textos en español cuando el idioma sea inglés (actualmente la app es solo español).
- **J6 Estanterías y visualización:** tarea grande que requiere vista previa viva de la biblioteca con controles de modo, apariencia, indicadores, elementos visuales, madera/luz/pared.
- **J7 Diseño del perfil:** tarea grande que requiere vista previa real de tarjetas, vista de estantes del perfil, widgets y orden de tarjetas, nuevos campos en UserProfile (`profileShelfStyle`, `customShelfBookIds`).
- **J8 Tarjetas de perfil que faltan:** tarea grande que requiere añadir 5 tarjetas nuevas a Perfil con cálculos de datos reales.
- **J9 Visualización del calendario:** implementado (20 dic) con modos de línea de cronología (siempre, solo libros sin entradas, nunca) en AppSettings con migración desde el booleano `calendarShowTimelineLines` en el JSON de ajustes. No hay cambio de esquema Drift. Falta validar en dispositivo.
- **J10 Colores de portada:** tarea grande que requiere cambio de algoritmo de extracción de color (decodificar píxeles con `image` en lugar de bytes comprimidos), generación por lote, y gráfico de anillo interactivo.
- **J11 Biblioteca: Estanterías, Géneros y Etiquetas:** tarea grande que requiere tres pantallas propias separando `LibraryCatalogManager`, con arrastre, selección múltiple, reordenamiento, etc.
- **J12 Biblioteca: Series, Ordenar, Importar y Exportar:** tarea grande que requiere separar `ImportExportSettingsScreen` en pantallas por plataforma con instrucciones, y mover lógica de importación/exportar fuera de `app.dart`.
- **J13 Lectura:** implementado (20 dic) con velocidad con tarjetas y subtítulo "N páginas/h · X min/página", y lista de resúmenes mensuales y anuales anteriores. Falta validar en dispositivo.
- **J15 Ayuda e información:** parcial completado (pantalla "Acerca de" creada). Resto bloqueado por crear assets/changelog.md, assets/legal/terms.md, assets/legal/privacy.md con textos legales, y varias pantallas (Consejos, Actualizaciones anteriores, Sugerencias, Términos, Política de privacidad). Requiere revisión de textos legales por el usuario.
