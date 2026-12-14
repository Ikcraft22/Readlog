# Validación manual pendiente

1. **OAuth y sincronización:** [X] configura los clientes OAuth de Android y Windows en Google Cloud y publica el consentimiento en producción (no en modo «Testing»). Inicia sesión con la misma cuenta en ambos sistemas; comprueba sincronización en ambas direcciones, cambios sin conexión y reintentos. No guardes secretos en el repositorio.
2. **Cámara Android:** abre un libro, elige «Tomar foto del lomo», concede el permiso si se solicita, captura una imagen, recórtala/gírala/ajusta color y confirma que sigue visible tras reiniciar la app.
3. **Notificaciones Android:** [X] cuando D1 esté implementada, programa días y hora, concede permisos, reinicia el teléfono y confirma que el recordatorio se mantiene y puede cancelarse.
4. **Widgets Android:** cuando D2 esté implementada, añade cada widget disponible (estantería, cita, temporizador, progreso, objetivo, racha y calendario); verifica actualización de datos y enlaces a la app.
5. **Escáner USB Windows:** cuando C14 esté implementada, conecta un lector configurado como teclado, escanea ISBN y comprueba la búsqueda; desconéctalo y verifica que la entrada manual también funciona.
6. **Importaciones reales:** importa CSV de Goodreads, StoryGraph y Bookmory, además de un `KoboReader.sqlite` real. Comprueba valoración, progreso, notas/anotaciones y columnas opcionales ausentes; exporta una copia de seguridad antes de probar.
7. **Windows:** [X] tras instalar el componente ATL de Visual Studio indicado en `BLOQUEOS.md`, compila y abre la aplicación; verifica selector/edición de lomo y navegación con ratón.
