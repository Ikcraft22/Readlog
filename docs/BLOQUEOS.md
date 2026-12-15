# Bloqueos de validación

## Resueltos
- **ATL en Windows (C9/E2):** instalado; `flutter build windows` compila y la app abre.
- **D1 recordatorios:** validado en celular. Requiere desactivar la optimización de batería del fabricante (ver G1 del plan).
- **OAuth y Drive:** funciona en Android y Windows.

## Abiertos
- **C13 Kobo:** falta un `KoboReader.sqlite` real (no hay dispositivo Kobo). Probar valoración, progreso y anotaciones.
- **C14 lector USB:** falta un lector físico tipo teclado en Windows.
- **D2 widgets:** sin implementar; validar en celular o emulador.
- **Secreto OAuth de escritorio:** fue expuesto fuera del repositorio; rotarlo en Google Cloud (agregar secreto nuevo, deshabilitar el viejo).
- **F6 revisión visual:** el barrido automatizado pasa, pero falta la revisión visual humana en dispositivo (tema claro/oscuro, textos largos, tablet y escritorio).
