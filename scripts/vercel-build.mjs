import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { execSync } from 'node:child_process';

// packages/shared's "main"/"types" point at TypeScript source so tsx/Vite
// can consume it directly in dev without a rebuild step (see CLAUDE.md).
// Vercel's deployed Node function can't execute .ts though, so repoint
// "main"/"types" at the compiled dist output for this Vercel build only —
// this script never runs locally and the repo's package.json is untouched.
const sharedPkgPath = 'packages/shared/package.json';
const sharedPkg = JSON.parse(readFileSync(sharedPkgPath, 'utf8'));
sharedPkg.main = './dist/index.js';
sharedPkg.types = './dist/index.d.ts';
writeFileSync(sharedPkgPath, JSON.stringify(sharedPkg, null, 2) + '\n');

const run = (cmd) => execSync(cmd, { stdio: 'inherit' });

run('npm run build -w packages/shared');
run('npx prisma generate --schema apps/api/prisma/schema.prisma');
run('npx prisma migrate deploy --schema apps/api/prisma/schema.prisma');

mkdirSync('public', { recursive: true });
writeFileSync('public/index.html', 'ok\n');
