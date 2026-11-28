# Preparar el backend PHP/MySQL para hosting

El cliente HTML5 ya está en itch.io y funciona en modo demo. Para activar datos en vivo hace falta una cuenta de hosting con HTTPS, PHP 8.x, MySQL/MariaDB y cURL saliente. La práctica menciona InfinityFree como opción inicial; la cuenta y sus datos de acceso deben ser de la estudiante.

## Archivos que se subirán

- `api/index.php`, `api/geo-routes.php`, `api/.htaccess` y `api/vendor/` al directorio web del subdominio del backend.
- `database/schema.sql` y luego `database/seed.sql` se importan en la base creada desde el panel del hosting.
- No subas `.env`, `config.local.php`, contraseñas ni archivos de tu computadora a GitHub.

## Configuración después de crear la cuenta

1. Crea un sitio/subdominio con certificado HTTPS activo y una base MySQL.
2. Importa `database/schema.sql` y después `database/seed.sql` en esa base.
3. Configura en el panel del host las variables `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` y `CORS_ALLOWED_ORIGINS` si el proveedor lo permite. Si el panel no permite variables PHP, no pongas contraseñas en archivos versionados: habrá que adaptar la configuración al método privado que ofrezca ese host.
4. Sube el contenido de `api/` al directorio del subdominio, incluyendo `vendor/` y `.htaccess`. Protege archivos ocultos y desactiva el listado de directorios.
5. Abre `https://TU-SUBDOMINIO/health`. El resultado esperado es HTTP 200 con `status: ok` y `database: connected`.
6. En la app de itch.io, abre las herramientas de desarrollador y ejecuta `fetch('https://TU-SUBDOMINIO/health').then(r => r.json()).then(console.log)`. Guarda una captura de la respuesta y otra de la consola sin errores CORS.
7. Solo después de validar la API, crea `.env.production` desde `.env.production.example`, cambia `VITE_API_BASE` a `https://TU-SUBDOMINIO/api`, corre `npm run package:itch` y sube el nuevo ZIP.

## CORS

El backend contesta OPTIONS y limita los orígenes a localhost de desarrollo y dominios HTTPS de itch.io (`itch.zone`, `hwcdn.net`, `itch.io`). Si tu hosting usa una URL propia para abrir el juego, añade su origen exacto a `CORS_ALLOWED_ORIGINS`, separado por comas. No uses `*` con credenciales.

## Evidencia que debes guardar

- URL del hosting y endpoint `/health` funcionando en HTTPS.
- Resultado de la llamada fetch iniciada desde el juego dentro de itch.io.
- Captura de consola sin errores CORS o mixed content.
- Nombre del proveedor y limitaciones que observes (cuotas, suspensión, anti-bots, DB).

La cuenta aún no se ha creado y no hay una URL real de servidor; por eso la prueba HTTPS/CORS y la URL pública no se pueden afirmar como completadas.
