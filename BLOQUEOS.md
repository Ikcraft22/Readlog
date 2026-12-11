# Bloqueos de validación

## C9 — Compilación Windows del lomo fotográfico

- **Implementación:** selector de imágenes para Windows, procesamiento del lomo y persistencia están implementados. El APK Android se compila.
- **Fallo:** `flutter build windows` termina al compilar `flutter_secure_storage_windows` porque no encuentra `atlstr.h`.
- **Causa:** Visual Studio Build Tools 2022 tiene el workload C++, pero no el componente **C++ ATL for v143 build tools**. El intento de añadirlo desde esta sesión no modificó la instalación porque requiere privilegios de administrador.
- **Acción necesaria:** abrir Visual Studio Installer como administrador, modificar Build Tools 2022 e instalar el componente ATL para v143. Después ejecutar `flutter build windows` en la raíz del repositorio.
