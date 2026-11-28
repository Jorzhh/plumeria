# Entrega del Proyecto Final · itch.io

## Checklist

- [x] Juego HTML5 subido a itch.io; modo demo visible cuando el backend falta.
- [x] ZIP de producción con `index.html` en la raíz.
- [x] El juego se abre en el iframe de itch.io.
- [ ] Backend PHP/MySQL desplegado en hosting HTTPS.
- [ ] `/health` y llamada desde el iframe verificados; capturas de CORS.
- [x] Carpeta `Proyecto Final` subida al repositorio existente `plumeria`.
- [x] Release de GitHub creada con el ZIP de producción: https://github.com/Jorzhh/plumeria/releases/tag/proyecto-final-v1.0.1.
- [x] Portada preparada en `itch/cover-630x500.png` (630×500).
- [x] Descripción, fuentes y créditos guardados en el borrador privado de itch.io.
- [x] Subir la portada preparada a itch.io; queda guardada en el borrador.
- [ ] Añadir capturas actuales y GIF/video corto a la página de itch.io.
- [ ] Devlog publicado después de comprobar la versión final.
- [ ] Prueba en celular y otro equipo.
- [ ] Dos personas externas lo probaron; anotar observaciones reales.
- [ ] Visibilidad final elegida: público o restringido. El juego queda en borrador hasta que los pasos técnicos estén revisados.

## Respuestas base para completar con evidencia real

1. **Qué pudo subirse:** el cliente estático HTML/CSS/JavaScript y Three.js. PHP y MySQL requieren un servidor independiente y no se ejecutan dentro del iframe.
2. **Hosting:** pendiente de elegir y configurar. Anotar aquí el proveedor usado, precio (si lo hubiera), cuotas y problemas observados.
3. **Flujo:** navegador → iframe de itch.io → backend HTTPS → FlightPHP → proxy cURL → APIs públicas → caché MySQL → respuesta JSON.
4. **CORS/mixed content:** el backend contiene configuración CORS para itch.io, preflight OPTIONS y HTTPS. Adjuntar el resultado verdadero de `/health` y la captura de la consola al desplegar; todavía no hay host que probar.
5. **Demo:** seis ubicaciones con instantáneas JSON de clima, suelo y ocurrencias. La interfaz anuncia modo demo y conserva simulaciones en el almacenamiento del navegador. Mencionar qué campos vienen nulos en SoilGrids cuando la fuente no ofrece cobertura.
6. **Optimización:** build de Vite minificado, rutas relativas, dependencias empaquetadas y textura local. El ZIP anterior a nuevas modificaciones era de ~0.73 MiB comprimido y cinco archivos; comparar tamaño y conteo del build final antes de entregar.
7. **Claves:** no hay API keys configuradas en el cliente; los datos del hosting se configuran del lado PHP. Revisar el build final y el repositorio antes de publicarlos.
8. **Página:** explicar en 10 segundos globo, clima/suelo/biodiversidad y simulación; incluir fuentes, créditos, portada y capturas.
9. **Móvil/pantalla completa:** el iframe tiene opción de fullscreen. Completar tras probar físicamente el sitio en un teléfono y ajustar si hace falta.
10. **Prueba externa:** pendiente; registrar qué intentó hacer cada persona, dónde se atascó y qué cambio sugirió. No inventar participantes ni resultados.
11. **Publicación repetible:** el workflow `../.github/workflows/proyecto-final-release.yml` construye el ZIP al subir una etiqueta `proyecto-final-v*` y lo adjunta a una Release de GitHub. Butler podría añadirse después con un secreto de itch.io para automatizar también la carga a esa plataforma.
12. **Comparación:** itch.io aporta una página de proyecto y marco HTML5; GitHub Pages/Netlify son cómodos para sitios estáticos; un servidor propio permite PHP/MySQL pero exige HTTPS, CORS y mantenimiento.

## Datos que faltan para entregar sin afirmar cosas no realizadas

- URL del backend y respuesta HTTPS real.
- Link al repositorio y a su Release.
- Portada/capturas/GIF final y enlace al devlog publicado.
- Capturas de la consola desde itch.io.
- Prueba de móvil/otro equipo y notas de dos usuarios externos.
