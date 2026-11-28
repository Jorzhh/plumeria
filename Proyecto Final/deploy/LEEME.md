# Desplegar el backend PHP/MySQL

La página de itch.io ya ejecuta el cliente en modo demo. Para activar la API hace falta un servidor accesible por HTTPS con PHP 8.x, PDO MySQL y cURL. **InfinityFree gratuito no sirve para esta API:** su sistema de seguridad puede bloquear las llamadas REST programáticas que el iframe necesita. Para una prueba académica sin fines comerciales, esta guía usa Alwaysdata Free, sujeto a sus límites y políticas actuales.

## 1. Crear el hosting y la base

1. Abre [Alwaysdata](https://www.alwaysdata.com/en/) y crea una cuenta con tu correo. La cuenta y su contraseña son privadas; no las compartas en el chat ni las pongas en GitHub.
2. En el panel, crea un sitio con dirección `NOMBRE-DE-CUENTA.alwaysdata.net`, tipo **PHP**, raíz del sitio apuntando a la carpeta `api` que subirás. Activa la redirección HTTPS.
3. En **Databases / MySQL**, crea una base y un usuario. Anota los datos temporalmente en un lugar privado. El host MySQL tiene formato `mysql-NOMBRE-DE-CUENTA.alwaysdata.net` y el puerto es `3306`.
4. Importa `database/schema.sql` y luego `database/seed.sql` en esa base, usando phpMyAdmin.

## 2. Subir API y guardar credenciales fuera del sitio público

En el almacenamiento de la cuenta crea una carpeta `api` y configúrala como raíz web del sitio. Sube **el contenido** de la carpeta local `api/` ahí, incluyendo `vendor/`, `.htaccess` e `index.php`. Guarda `config.local.php` en la carpeta padre de `api` (no dentro de la raíz web):

```php
<?php
return [
    'DB_HOST' => 'mysql-NOMBRE-DE-CUENTA.alwaysdata.net',
    'DB_PORT' => '3306',
    'DB_NAME' => 'NOMBRE_REAL_DE_LA_BASE',
    'DB_USER' => 'NOMBRE_REAL_DEL_USUARIO',
    'DB_PASSWORD' => 'CONTRASENA_REAL',
    'CORS_ALLOWED_ORIGINS' => '',
];
```

El código busca `config.local.php` un nivel encima de la raíz pública. Confirma que la ruta del sitio sea solo la carpeta `api`, de modo que el archivo quede fuera del directorio servido. Nunca uses contraseñas de ejemplo ni subas ese archivo al repositorio.

## 3. Verificar el servicio

1. Abre `https://NOMBRE-DE-CUENTA.alwaysdata.net/health`. Debe responder HTTP 200 con `status: ok` y `database: connected`.
2. Comprueba también `https://NOMBRE-DE-CUENTA.alwaysdata.net/api/especies`; debe devolver JSON con las especies.
3. En el juego dentro de itch.io abre la consola y ejecuta:

```js
fetch('https://NOMBRE-DE-CUENTA.alwaysdata.net/health').then(r => r.json()).then(console.log)
```

Debe mostrar JSON sin error de CORS. El backend ya permite orígenes HTTPS de itch.io (`itch.zone`, `hwcdn.net`, `itch.io`) y responde OPTIONS.

## 4. Conectar el cliente

Solo cuando los dos endpoints anteriores funcionen:

1. Copia `.env.production.example` como `.env.production` en la raíz del proyecto.
2. Reemplaza su valor por `VITE_API_BASE=https://NOMBRE-DE-CUENTA.alwaysdata.net/api`.
3. Ejecuta `npm run package:itch` y sube el ZIP generado a itch.io. No pongas credenciales de base de datos en `.env.production`; ese valor se incorpora al cliente público.
4. Guarda una captura del endpoint `/health`, otra de la prueba desde itch.io y la consola sin errores CORS/mixed content.

La cuenta de hosting todavía debe crearse y configurarse con los datos reales de la estudiante. Hasta verificar las respuestas, la API no se debe marcar como desplegada.
