# Observatorio Global de Cultivos · Proyecto Final

Proyecto académico basado en la Práctica 06. Publica un cliente web estático en itch.io y mantiene FlightPHP + MySQL en un servidor PHP externo con HTTPS. Si el servidor no responde en cuatro segundos, el cliente cambia automáticamente al modo demo con seis ubicaciones precargadas.

**Créditos:** Humberto Josué Orozco Espinosa e Irlanda Goreti Álvarez Lomelí. Proyecto realizado para la clase del profesor José Luis David Bonilla.

## Estructura

- `public/`: código fuente del cliente HTML, CSS y Three.js.
- `api/`: FlightPHP, proxy cURL, rutas REST, CORS y health check.
- `database/`: esquema MySQL y datos de ejemplo.
- `public/data/demo.json`: instantánea local de Open-Meteo, SoilGrids y GBIF.
- `dist/`: build de producción para itch.io (generado).
- `release/observatorio-global-cultivos-v1.0.1.zip`: ZIP de itch.io (generado; el nombre sigue la versión de `package.json`).

## Ejecutar en desarrollo

Requisitos: Node.js 20.19+ o 22.12+, PHP 8.x con cURL/PDO MySQL y MySQL/MariaDB. Para usar la interfaz sin backend, Node.js basta: la app inicia en modo demo.

```powershell
npm install
npm run dev
```

Abre `http://localhost:5173`. Para habilitar consultas en vivo en desarrollo:

1. Inicia MySQL desde XAMPP.
2. En phpMyAdmin importa `database/schema.sql` y después `database/seed.sql`.
3. Ejecuta `composer install` dentro de `api` si falta `api/vendor`.
4. Desde la raíz del proyecto inicia la API:

   ```powershell
   C:\xampp\php\php.exe -S 127.0.0.1:8086 -t api api/index.php
   ```

La app detecta `http://localhost:8086/health`. Si no responde, conserva el globo, la simulación y la comparación con el modo demo. En modo demo las simulaciones y el ranking quedan en `localStorage` de ese navegador; no se sincronizan con MySQL.

## Actualizar la instantánea demo

`npm run demo:refresh` consulta seis ubicaciones (Jutiapa, Córdoba, Oaxaca, Nairobi, Ames y São Paulo) a Open-Meteo Forecast, Open-Meteo Historical Weather, SoilGrids y GBIF. Los valores de SoilGrids pueden venir nulos si el servicio no tiene cobertura en el punto; se muestran como faltantes, no se inventan. La fecha de actualización queda dentro de `demo.json`.

## Build y ZIP para itch.io

El frontend usa Vite con `base: './'`, Three.js y Chart.js instalados localmente. No depende de CDN para iniciar el build. Los archivos se compilan y minifican; el ZIP coloca `index.html` en la raíz.

```powershell
npm run package:itch
```

El archivo generado es `release/observatorio-global-cultivos-v1.0.1.zip` para la versión actual. Para cargar datos en vivo dentro de itch.io, configura primero el backend público y copia `.env.production.example` a `.env.production`. Sustituye la variable por la URL **HTTPS** de tu servidor:

```dotenv
VITE_API_BASE=https://TU-SERVIDOR/api
```

Después vuelve a ejecutar `npm run package:itch`. Sin esa URL, el build usa modo demo automáticamente. Vite soporta `base: './'` para servir los recursos con rutas relativas; itch.io pide subir un ZIP con un `index.html` en su raíz.

En itch.io: crea una página de tipo **HTML**, carga el ZIP, deja el proyecto como borrador/restringido mientras lo revisas, activa la opción de pantalla completa y después publica. Texto sugerido para la página: `itch/page-copy.md`.

## Desplegar la API PHP

La carpeta `api/` debe quedar en un hosting con PHP 8.x, MySQL/MariaDB, cURL saliente y HTTPS. El document root del backend debe apuntar a `api/` para que `/health` y `/api/*` lleguen a FlightPHP. `api/.htaccess` fuerza HTTPS y envía las rutas al front controller. En el hosting configura estas variables de entorno (no las publiques en GitHub):

- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`
- `CORS_ALLOWED_ORIGINS`: lista exacta de orígenes adicionales separados por coma, si tu proveedor usa un dominio propio

Importa `database/schema.sql` y `database/seed.sql` en la base del hosting. El código permite desarrollo local y los dominios HTTPS de itch.io (`itch.zone`, `hwcdn.net`, `itch.io`).

Comprueba el backend directamente:

```text
https://TU-SERVIDOR/health
```

Debe responder HTTP 200 y JSON con `"status":"ok"` y `"database":"connected"`. Publica primero el build como borrador y, desde la página abierta en itch.io, usa la consola del navegador para ejecutar `fetch('https://TU-SERVIDOR/health').then(r => r.json())`. Guarda una captura del resultado y otra de la consola sin errores de CORS. La verificación desde itch.io queda pendiente hasta que exista una URL HTTPS real.

## Datos y límites

- Open-Meteo: tiempo actual e histórico.
- ISRIC SoilGrids v2.0: arcilla, arena, carbono orgánico y pH cuando hay dato para la ubicación.
- GBIF: coincidencia taxonómica y ocurrencias georreferenciadas de *Plumeria rubra*.
- OpenStreetMap/Nominatim: geocodificación en modo backend.

La puntuación de idoneidad es heurística y sirve para comparar escenarios académicos; no equivale a un análisis de parcela. La instantánea demo está fechada y puede quedar desactualizada. No hay claves API en el cliente.

## Estado real de entrega

- [x] Cliente HTML5 empaquetado y cargado en itch.io; se comprobó que abre en el iframe y trabaja con el modo demo.
- [x] Build Vite con rutas relativas; el ZIP tiene `index.html` en la raíz.
- [x] Modo demo con seis ubicaciones; al faltar `VITE_API_BASE`, muestra el aviso y conserva la exploración local.
- [x] Código del backend FlightPHP, CORS, proxy de APIs y health check preparado.
- [x] Página y créditos redactados en `itch/page-copy.md`; la descripción está guardada en el borrador privado de itch.io y el devlog v1.0.1 está preparado localmente.
- [ ] Crear la cuenta/espacio del hosting, importar MySQL y desplegar el backend en HTTPS.
- [ ] Ejecutar desde itch.io la prueba `fetch('https://TU-SERVIDOR/health')` y guardar evidencia de CORS.
- [ ] Configurar la URL real del backend y volver a generar/subir el ZIP.
- [x] Subir la carpeta `Proyecto Final` al repositorio existente `plumeria`.
- [x] Release de GitHub creada por el workflow `../.github/workflows/proyecto-final-release.yml`: https://github.com/Jorzhh/plumeria/releases/tag/proyecto-final-v1.0.1.
- [x] Guardar la descripción, fuentes y créditos en el borrador de itch.io.
- [x] Portada preparada subida y guardada en el borrador privado de itch.io.
- [ ] Añadir capturas actuales y GIF/video; publicar el devlog tras las pruebas finales.
- [ ] Probar desde celular/otro equipo y documentar las sesiones de dos personas.
- [ ] Elegir visibilidad final (pública o restringida); el proyecto permanece en borrador hasta la revisión.

Consulta [deploy/LEEME.md](deploy/LEEME.md) para preparar el hosting y [ENTREGA.md](ENTREGA.md) para el checklist y las respuestas honestas al cuestionario. No se incluyen credenciales ni se inventan resultados de pruebas.

## Respuestas de reporte (borrador honesto)

1. **¿Qué se subió a itch.io?** Solo el cliente estático HTML/CSS/JS empaquetado; PHP y MySQL requieren servidor, por eso viven fuera del iframe.
2. **¿Qué hosting se eligió?** Pendiente de elegir/configurar. La consigna recomienda evaluar InfinityFree; documenta limitaciones reales después de probarlo.
3. **Flujo:** navegador → iframe de itch.io → backend HTTPS → proxy cURL en FlightPHP → APIs públicas → caché MySQL → respuesta JSON.
4. **CORS/mixed content:** el backend permite localhost para desarrollo y dominios de itch.io para producción, maneja OPTIONS y exige HTTPS en hosting. Adjunta captura de la prueba real al publicar.
5. **Modo demo:** seis sitios y datos estáticos consultados de Open-Meteo, SoilGrids y GBIF; se activa si `/health` o una consulta falla. Las variables faltantes permanecen nulas.
6. **Optimización:** Vite agrupa y minifica JavaScript/CSS; rutas relativas y source maps apagados. El ZIP generado contiene 5 archivos y ocupa aproximadamente 0.73 MiB comprimido (1.42 MiB sin comprimir). Incluye HTML, CSS, JavaScript, datos demo y textura terrestre local.
7. **Claves:** no se configuran API keys en el navegador; las credenciales de MySQL se leen del entorno PHP. Revisa el ZIP final antes de publicarlo.
8. **Página:** título claro, resumen de clima/suelo/biodiversidad, instrucciones de uso, fuentes y créditos. Falta añadir portada/capturas finales.
9. **Móvil/pantalla completa:** los estilos incluyen reglas responsive y el iframe debe activar pantalla completa. Completa la respuesta después de probarlo en un teléfono.
10. **Dos usuarios externos:** pendiente de realizar; anota qué entendieron, problemas y cambios propuestos.
11. **Nuevas versiones:** ya quedó automatizada la construcción del ZIP y su publicación en GitHub Releases al subir etiquetas `proyecto-final-v*`. Butler podría añadirse con un secreto `BUTLER_API_KEY` para cargar automáticamente ese build a itch.io.
12. **itch.io vs. otras opciones:** itch.io simplifica la página y el iframe HTML5; GitHub Pages/Netlify ofrecen hosting estático con flujo de despliegue; un servidor propio permite PHP/MySQL pero requiere HTTPS, CORS y mantenimiento.
