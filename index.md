---
title: Política de privacidad de Readlog
---

# Política de privacidad de Readlog

**Última actualización:** 19 de diciembre de 2026

Readlog es una aplicación de seguimiento de lectura para Android y Windows. Esta política explica qué datos maneja la app, dónde se guardan y qué opciones tienes.

## 1. Resumen

- Readlog **no tiene servidor propio**, no pide crear una cuenta de Readlog y no usa servicios de analítica ni publicidad.
- Tus datos se guardan **en tu dispositivo**.
- Si conectas Google Drive, tus datos se copian a una carpeta privada de la app dentro de tu propio Google Drive.
- La app consulta **Google Books** y **Open Library** solo cuando buscas libros o pides recomendaciones.

## 2. Datos que guarda la app

En tu dispositivo, Readlog guarda:

- Datos de la biblioteca: libros, estantes, géneros, etiquetas, series, reseñas, citas y notas, compras o préstamos, sesiones de lectura, metas y decoraciones.
- Tu perfil: nombre, nombre de usuario, biografía y la foto que elijas.
- Imágenes que añades: portadas, fotos de lomos y la foto de fondo.
- Preferencias: tema, ajustes de visualización, recordatorios y configuración de sincronización.

Los datos de la biblioteca están en una base de datos SQLite local. Las credenciales de Google se guardan en el almacenamiento seguro del sistema (Android Keystore en Android, DPAPI en Windows).

## 3. Google Drive (opcional)

Si conectas tu cuenta de Google, Readlog sincroniza tus datos con Google Drive usando la carpeta **appDataFolder**. Esa carpeta solo puede leerla la propia app: no aparece en tu Drive y otras apps no pueden acceder a ella.

- La sincronización solo ocurre si conectas Drive. Puedes desconectarla en cualquier momento desde **Configuración > Cuenta**.
- Readlog solo usa los datos de Google para sincronizar tu biblioteca entre tus dispositivos. No los vende, no los usa para publicidad y no los transfiere a terceros.
- Al cerrar sesión de Drive, tus datos locales se quedan en el dispositivo. Si eliges borrar tus datos, también puedes borrar la copia de Drive.

## 4. Servicios de terceros

Readlog hace consultas a estos servicios, y cada uno tiene su propia política de privacidad:

- **Google Books** (búsqueda y recomendaciones): se envían los términos que escribes o el ISBN que escaneas.
- **Open Library** (búsqueda, recomendaciones y portadas): se envían los términos de búsqueda y se descargan las imágenes de portada.
- **Google** (inicio de sesión y Drive): para conectar tu cuenta y sincronizar.

Readlog no envía tu biblioteca completa a estos servicios.

## 5. Permisos que pide la app

- **Cámara:** para escanear códigos ISBN y fotografiar el lomo de un libro. Solo se usa cuando la abres.
- **Fotos y archivos:** para elegir portadas, la foto de perfil, la foto de fondo, y para importar o exportar copias de seguridad (ZIP, CSV y bases de Kobo).
- **Notificaciones:** para los recordatorios de lectura que tú configures.
- **Optimización de batería (Android):** la app puede pedirte que la excluyas para que los recordatorios lleguen a tiempo. Es opcional.
- **Inicio automático (Android):** para volver a programar los recordatorios después de reiniciar el teléfono.

## 6. Copias de seguridad

Puedes exportar una copia completa de tus datos en un archivo ZIP desde **Configuración > Importar y exportar**. Ese archivo queda en tu dispositivo o donde tú lo guardes. Readlog no sube el ZIP a ningún servidor.

## 7. Tus derechos y cómo borrar tus datos

Puedes:

- Ver, editar y exportar tus datos desde la app.
- Borrar todos tus datos desde **Configuración > Cuenta > Eliminar mis datos**. La app te pedirá confirmación y te preguntará si también quieres borrar la copia de Google Drive.
- Desconectar Google Drive en cualquier momento.
- Desinstalar la app, lo que elimina los datos locales de tu dispositivo.

Para borrar la copia de Drive sin usar la app, también puedes quitar el acceso de Readlog en la configuración de tu cuenta de Google (https://myaccount.google.com/permissions).

## 8. Menores

Readlog no está dirigida a menores de 13 años y no recopila datos de forma intencionada de niños.

## 9. Cambios en esta política

Si cambia esta política, actualizaremos la fecha de arriba y publicaremos la nueva versión en este mismo enlace.

## 10. Contacto

Para preguntas sobre esta política, abre una incidencia en el repositorio: https://github.com/Ikcraft22/readlog/issues
