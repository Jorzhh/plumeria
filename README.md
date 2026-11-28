# Plumeria

Repositorio de los proyectos del laboratorio de bioinformática.

## Proyecto Final

El Observatorio Global de Cultivos se encuentra en [`Proyecto Final/`](Proyecto%20Final/README.md). Ahí están el frontend Three.js, el backend FlightPHP, el modo demo, el ZIP de itch.io y las instrucciones para preparar el hosting.

- Página del juego: https://irlanda-alvarez.itch.io/observatorio-global-cultivos
- Build repetible: `cd "Proyecto Final"; npm ci; npm run package:itch`
- Guía de hosting y checklist: [`Proyecto Final/deploy/LEEME.md`](Proyecto%20Final/deploy/LEEME.md) y [`Proyecto Final/ENTREGA.md`](Proyecto%20Final/ENTREGA.md)

Al publicar un tag `proyecto-final-v*`, GitHub Actions construye el ZIP y lo adjunta a una Release. El backend no puede alojarse en itch.io; requiere un host PHP/MySQL con HTTPS y variables privadas configuradas.
