import { readFileSync, writeFileSync, mkdirSync, rmSync, cpSync } from 'node:fs';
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

// The Mini App and admin Vercel projects should build from their own folders
// (Root Directory apps/miniapp / apps/admin, with their own vercel.json). If
// one of them is ever built from the repo root instead, it lands here — build
// that app instead of the API, and never run database migrations from it.
// Without this the site served a bare "ok" page (Nov 2026 outage).
const host = `${process.env.VERCEL_PROJECT_PRODUCTION_URL ?? ''} ${process.env.VERCEL_URL ?? ''}`;
const frontend = /\barzonbor-miniapp\b/.test(host) ? 'miniapp' : /\barzonbor-admin\b/.test(host) ? 'admin' : null;
if (frontend) {
  console.log(`Building apps/${frontend} (this is the ${frontend} project, not the API).`);
  run('npm run build -w packages/shared');
  run(`npm run build -w apps/${frontend}`);
  rmSync('public', { recursive: true, force: true });
  cpSync(`apps/${frontend}/dist`, 'public', { recursive: true });
  if (!readFileSync('public/index.html', 'utf8').includes('id="root"')) {
    console.error('Built page has no app in it — stopping so the live site stays as it is.');
    process.exit(1);
  }
  // The root vercel.json sends every address that isn't a file to the API
  // function, which doesn't exist in this project: /hamkor, /catalog … failed
  // with FUNCTION_INVOCATION_FAILED. A ready-made Vercel output takes the place
  // of vercel.json, so here every page address opens the app instead.
  rmSync('.vercel/output', { recursive: true, force: true });
  mkdirSync('.vercel/output', { recursive: true });
  cpSync(`apps/${frontend}/dist`, '.vercel/output/static', { recursive: true });
  writeFileSync(
    '.vercel/output/config.json',
    JSON.stringify({ version: 3, routes: [{ handle: 'filesystem' }, { src: '/(.*)', dest: '/index.html' }] }, null, 2),
  );
  process.exit(0);
}

// Fail closed: on Vercel, only the arzonbor-api project may build the API.
// Any other project that reaches this point is misconfigured — stop the build
// so Vercel keeps the last working version live instead of publishing "ok".
// If Vercel gives no project address at all, fall back on VITE_API_URL: only the
// two frontends have it, the API project does not.
const knownHost = host.trim() !== '';
const notApi = knownHost ? !/\barzonbor-api\b/.test(host) : Boolean(process.env.VITE_API_URL);
if (process.env.VERCEL && notApi) {
  console.error(`This build is not for arzonbor-api (${host.trim() || 'unknown project'}). Stopping so the live site stays as it is.`);
  process.exit(1);
}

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

const migrateEnv = { ...process.env, DATABASE_URL: migrationDatabaseUrl() };
const prisma = (args) => execSync(`npx prisma ${args} --schema apps/api/prisma/schema.prisma`, { encoding: 'utf8', env: migrateEnv, stdio: 'pipe' });

// Preview builds (one per pull request) share the production database, so
// running migrations there wrote unmerged changes into production. Only the
// production build changes the database.
if (process.env.VERCEL_ENV === 'preview') {
  console.log('Preview build — database migrations skipped.');
} else {
  // Migrations that a preview build half-applied before the rule above existed.
  // Each is written to be safe to run again, so a failed record is rolled back
  // and the migration retried. (Never add a migration here that isn't.)
  const SAFE_TO_RETRY = [
    '20261122050000_store_import_columns',
    '20261122050050_bisyor_stock_unreliable',
    '20261122050100_product_merge',
    '20261122050200_merge_store_duplicates',
  ];
  for (let attempt = 0; ; attempt++) {
    try {
      process.stdout.write(prisma('migrate deploy'));
      break;
    } catch (err) {
      const out = `${err.stdout ?? ''}${err.stderr ?? ''}`;
      process.stdout.write(out);
      const failed = out.match(/The `([^`]+)` migration started at .* failed/)?.[1];
      if (attempt < SAFE_TO_RETRY.length && failed && SAFE_TO_RETRY.includes(failed)) {
        console.log(`Rolling back the failed record of ${failed} and retrying.`);
        process.stdout.write(prisma(`migrate resolve --rolled-back ${failed}`));
        continue;
      }
      throw err;
    }
  }
}

mkdirSync('public', { recursive: true });
writeFileSync('public/index.html', 'ok\n');
