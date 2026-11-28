import { copyFileSync, mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { defineConfig } from 'vite';

const projectRoot = import.meta.dirname;

export default defineConfig({
  root: resolve(projectRoot, 'public'),
  publicDir: false,
  base: './',
  server: { host: '127.0.0.1', port: 5173 },
  preview: { host: '127.0.0.1', port: 4173 },
  build: {
    outDir: resolve(projectRoot, 'dist'),
    emptyOutDir: true,
    assetsDir: 'assets',
    sourcemap: false,

  },
  plugins: [{
    name: 'copy-demo-data',
    apply: 'build',
    closeBundle() {
      const outputDataDir = resolve(projectRoot, 'dist', 'data');
      mkdirSync(outputDataDir, { recursive: true });
      copyFileSync(resolve(projectRoot, 'public', 'data', 'demo.json'), resolve(outputDataDir, 'demo.json'));
    }
  }]
});




