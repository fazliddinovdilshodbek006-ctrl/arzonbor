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
// Migrations must not go through Neon's connection pooler (the "-pooler"
// address the running app uses) — they need a direct connection. Use
// DIRECT_URL when it is set; otherwise derive the direct address from the
// pooled one (Neon: same host name without "-pooler").
function migrationDatabaseUrl() {
  if (process.env.DIRECT_URL) return process.env.DIRECT_URL;
  const url = process.env.DATABASE_URL;
  if (!url) return url;
  try {
    const parsed = new URL(url);
    const [first, ...rest] = parsed.hostname.split('.');
    if (!first.endsWith('-pooler')) return url;
    parsed.hostname = [first.slice(0, -'-pooler'.length), ...rest].join('.');
    parsed.searchParams.delete('pgbouncer');
    parsed.searchParams.delete('connection_limit');
    console.log('DATABASE_URL is pooled — running migrations over the direct address.');
    return parsed.toString();
  } catch {
    return url;
  }
}

execSync('npx prisma migrate deploy --schema apps/api/prisma/schema.prisma', {
  stdio: 'inherit',
  env: { ...process.env, DATABASE_URL: migrationDatabaseUrl() },
});

mkdirSync('public', { recursive: true });
writeFileSync('public/index.html', 'ok\n');
