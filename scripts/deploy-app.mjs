#!/usr/bin/env node
// Deploys apps/miniapp or apps/admin to Vercel. The repo-root vercel.json is
// configured for the API project's build; if it's present when deploying
// the other two projects, Vercel uses ITS buildCommand instead of the
// project's own (dashboard-configured) one, producing a broken placeholder
// build. So this script hides vercel.json for the duration of the deploy.
//
// Usage: node scripts/deploy-app.mjs <miniapp|admin> [--prod]
import { execFileSync } from 'node:child_process';
import { existsSync, renameSync } from 'node:fs';

// Windows' "vercel" npm-bin shim is a .cmd file, which Node can only launch
// via a shell (shell: true below) — safe here since every arg passed to it
// is either a hardcoded constant or matched from a strict regex against
// Vercel's own JSON output, never raw user input.

const PROJECTS = {
  miniapp: { id: 'prj_8L8pDzlyGJtcdH3WCsafyb9Fuu0A', domain: 'arzonbor-miniapp.vercel.app' },
  admin: { id: 'prj_XrjFA1Ue3IsAa6AQZPrktlxKbHvI', domain: 'arzonbor-admin.vercel.app' },
};
const ORG_ID = 'team_VVISmHFl8tPNVjd4nj8pkpyG';

const app = process.argv[2];
const prod = process.argv.includes('--prod');
if (!PROJECTS[app]) {
  console.error(`Usage: node scripts/deploy-app.mjs <${Object.keys(PROJECTS).join('|')}> [--prod]`);
  process.exit(1);
}

const vercelJson = 'vercel.json';
const disabled = 'vercel.json.disabled';
const hid = existsSync(vercelJson);
if (hid) renameSync(vercelJson, disabled);

const env = { ...process.env, VERCEL_ORG_ID: ORG_ID, VERCEL_PROJECT_ID: PROJECTS[app].id };

try {
  // In GitHub Actions there is no logged-in Vercel CLI, so pass the token.
  const tokenArgs = process.env.VERCEL_TOKEN ? ['--token', process.env.VERCEL_TOKEN] : [];
  const args = ['deploy', ...(prod ? ['--prod'] : []), '--yes', ...tokenArgs];
  const output = execFileSync('vercel', args, { encoding: 'utf8', env, shell: true });
  process.stdout.write(output);

  // `vercel deploy` doesn't reliably auto-alias the short project domain to
  // the new deployment (observed on both miniapp and admin) — the deploy
  // reports READY while the production domain keeps serving a stale,
  // CDN-cached build. Alias explicitly every time so this can't happen silently.
  if (prod) {
    // Newer CLI versions print JSON; others (e.g. in CI) print just the URL.
    const jsonMatch = output.match(/"deployment":\s*{\s*"id":\s*"[^"]+",\s*"url":\s*"([^"]+)"/);
    const urls = output.match(/https:\/\/[^\s"]+\.vercel\.app/g);
    const deploymentUrl = jsonMatch?.[1] ?? urls?.[urls.length - 1];
    if (!deploymentUrl) throw new Error('Could not find deployment URL in `vercel deploy` output to alias.');
    execFileSync('vercel', ['alias', 'set', deploymentUrl, PROJECTS[app].domain, ...tokenArgs], { stdio: 'inherit', env, shell: true });
  }
} finally {
  if (hid) renameSync(disabled, vercelJson);
}
