# Bloqueos de validación

## C9 — Compilación Windows del lomo fotográfico

- **Implementación:** selector de imágenes para Windows, procesamiento del lomo y persistencia están implementados. El APK Android se compila.
- **Fallo:** `flutter build windows` termina al compilar `flutter_secure_storage_windows` porque no encuentra `atlstr.h`.
- **Causa:** Visual Studio Build Tools 2022 tiene el workload C++, pero no el componente **C++ ATL for v143 build tools**. El intento de añadirlo desde esta sesión no modificó la instalación porque requiere privilegios de administrador.
- **Acción necesaria:** abrir Visual Studio Installer como administrador, modificar Build Tools 2022 e instalar el componente ATL para v143. Después ejecutar `flutter build windows` en la raíz del repositorio.

## E2 — Verificación Windows pendiente

- `flutter analyze --no-fatal-infos`, las 42 pruebas, el formato y `flutter build apk --debug` pasan.
- La única comprobación E2 no satisfecha es `flutter build windows`, que falla por el mismo componente ATL ausente descrito en C9.
- La sesión no tiene elevación administrativa y no puede abrir el instalador con control de escritorio. Tras instalar ATL, repetir el build para retirar este bloqueo.

## D1 — Validación manual de recordatorios Android

- **Implementación y pruebas:** recordatorios semanales con días/hora local, permiso de notificaciones, persistencia y receptor de reinicio; las pruebas enfocadas pasan y `flutter build apk --debug` compila.
- **Pendiente:** `flutter devices` no detectó emulador ni Android físico, así que no se pudo comprobar el aviso real, el permiso del sistema ni la restauración al reiniciar.
- **Acción necesaria:** iniciar un emulador Android o conectar un teléfono, instalar `build/app/outputs/flutter-apk/app-debug.apk`, activar un día/hora, comprobar la notificación y reiniciar el dispositivo. Entonces cambiar D1 de `[!]` a `[x]`.

## Tareas del plan que siguen pendientes

- C10, C12–C14: interacciones de decoraciones, unificación de duplicados, importación Kobo con valoración y escáner USB Windows.
- D1 `[!]`: validar recordatorios en Android; D2: widgets Android.
- E1: reorganización de pruebas en `test/unit/` y `test/widget/`, y flujos de navegación móvil/escritorio.
- Las pruebas manuales que requieren cuenta real, dispositivo o archivos de usuario están enumeradas en `VALIDACION_MANUAL.md`.
