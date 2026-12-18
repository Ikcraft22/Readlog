# Validación manual pendiente

1. **OAuth y sincronización:** [X] OAuth y Drive funcionan en Android y Windows. Pendiente opcional: rotar el secreto OAuth de escritorio expuesto y publicar el consentimiento en producción para más cuentas (G5).
2. **Cámara Android:** abre un libro, elige «Tomar foto del lomo», concede el permiso si se solicita, captura una imagen, recórtala/gírala/ajusta color y confirma que sigue visible tras reiniciar la app.
3. **Notificaciones Android:** [X] validado en celular; requiere batería «Sin restricciones» (G1 ya avisa al activarlas).
4. **Widgets Android:** cuando D2 esté implementada, añade cada widget disponible (estantería, cita, temporizador, progreso, objetivo, racha y calendario); verifica actualización de datos y enlaces a la app.
5. **Escáner USB Windows:** cuando C14 esté implementada, conecta un lector configurado como teclado, escanea ISBN y comprueba la búsqueda; desconéctalo y verifica que la entrada manual también funciona.
6. **Importaciones reales:** importa CSV de Goodreads, StoryGraph y Bookmory, además de un `KoboReader.sqlite` real. Comprueba valoración, progreso, notas/anotaciones y columnas opcionales ausentes; exporta una copia de seguridad antes de probar.
7. **Windows:** [X] ATL instalado; `flutter build windows` compila y la app abre. Verifica selector/edición de lomo y navegación con ratón.
8. **Estantería (F1–F6):** revisa en el dispositivo las vistas portada/lomo/mixta/lista sobre la repisa de madera, los ajustes de madera/luz/pared en Configuración, las decoraciones en modo edición ("+", ✕, arrastre) y el ancho centrado en tablet/escritorio.
9. **Configuración (J1):** abre Configuración desde Perfil, busca por título y por un ajuste anidado (por ejemplo "fondos"), y comprueba que cada fila abre su pantalla o la pantalla "Próximamente". La versión al pie coincide con la de `pubspec.yaml`.
10. **Cuenta (J2):** edita foto, nombre, usuario y biografía y comprueba que persisten. Cierra sesión de Drive (los datos locales quedan). Elimina tus datos: exporta una copia antes, escribe la palabra pedida y verifica que quedan los 5 estantes por defecto, perfil y ajustes de fábrica; repite con Drive conectado conservando la copia (la sesión de Drive se cierra) y borrándola.
11. **Notificaciones (J3):** activa los recordatorios, elige días y hora, y comprueba que llegan. Prueba el botón de batería y el resumen mensual (hoy con defectos conocidos, ver K2 en `PLAN_PENDIENTE.md`).
12. **Kobo Sync (J14) y Acerca de (J15):** la guía de Kobo se lee en orden (conectar, copiar, expulsar, importar) y la importación sigue la validación de C13. "Acerca de" muestra la versión real y abre las licencias.
