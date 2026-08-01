import { readFileSync, writeFileSync } from 'node:fs';

// packages/shared's "main"/"types" point at TypeScript source so tsx/Vite
// can consume it directly in dev without a rebuild step (see CLAUDE.md).
// Vercel's deployed Node function can't execute .ts though, so repoint
// "main"/"types" at the compiled dist output for this Vercel build only —
// this script never runs locally and the repo's package.json is untouched.
const path = 'packages/shared/package.json';
const pkg = JSON.parse(readFileSync(path, 'utf8'));
pkg.main = './dist/index.js';
pkg.types = './dist/index.d.ts';
writeFileSync(path, JSON.stringify(pkg, null, 2) + '\n');
