import { cp, mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
const root = process.cwd();
const out = resolve(root, 'dist');
await rm(out, { recursive: true, force: true });
await mkdir(out, { recursive: true });
const config = {
  url: (process.env.ARIANET_BAAS_URL || '').trim(),
  anonKey: (process.env.ARIANET_BAAS_ANON_KEY || '').trim()
};
let html = await readFile(resolve(root, 'index.html'), 'utf8');
html = html.replace('<!-- ARIANET_BAAS_CONFIG -->', '<script>window.__ARIANET_CONFIG__=' + JSON.stringify(config) + ';</script>');
await writeFile(resolve(out, 'index.html'), html, 'utf8');
await cp(resolve(root, 'chat.js'), resolve(out, 'chat.js'));
console.log('Built static site into dist/');
