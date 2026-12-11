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

## Tareas del plan que siguen pendientes

- C10–C14: interacciones de decoraciones, configuración, unificación de duplicados, importación Kobo con valoración y escáner USB Windows.
- D1–D2: recordatorios y widgets Android.
- E1: reorganización de pruebas en `test/unit/` y `test/widget/`, y flujos de navegación móvil/escritorio.
- Las pruebas manuales que requieren cuenta real, dispositivo o archivos de usuario están enumeradas en `VALIDACION_MANUAL.md`.
