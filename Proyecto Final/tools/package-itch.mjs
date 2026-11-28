import { readdirSync, readFileSync, mkdirSync, writeFileSync, statSync } from 'node:fs';
import { dirname, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { zipSync } from 'fflate';

const projectRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const distRoot = resolve(projectRoot, 'dist');
const releaseRoot = resolve(projectRoot, 'release');
const { version } = JSON.parse(readFileSync(resolve(projectRoot, 'package.json'), 'utf8'));
const zipPath = resolve(releaseRoot, `observatorio-global-cultivos-v${version}.zip`);

if (!statSync(distRoot, { throwIfNoEntry: false })?.isDirectory()) {
  throw new Error('No existe dist/. Ejecuta npm run build antes de empaquetar.');
}
if (!statSync(resolve(distRoot, 'index.html'), { throwIfNoEntry: false })?.isFile()) {
  throw new Error('dist/index.html no existe; el ZIP de itch.io debe tener index.html en la raíz.');
}

const files = {};
function addDirectory(directory) {
  for (const entry of readdirSync(directory, { withFileTypes: true })) {
    const absolute = resolve(directory, entry.name);
    if (entry.isDirectory()) {
      addDirectory(absolute);
      continue;
    }
    const zipName = relative(distRoot, absolute).replaceAll('\\', '/');
    files[zipName] = new Uint8Array(readFileSync(absolute));
  }
}

addDirectory(distRoot);
mkdirSync(releaseRoot, { recursive: true });
writeFileSync(zipPath, zipSync(files, { level: 9 }));
const totalBytes = Object.values(files).reduce((total, data) => total + data.byteLength, 0);
console.log(`ZIP listo: ${zipPath}`);
console.log(`index.html queda en la raíz; ${Object.keys(files).length} archivos, ${(totalBytes / 1024 / 1024).toFixed(2)} MB sin comprimir.`);
