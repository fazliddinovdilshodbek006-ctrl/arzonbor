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
