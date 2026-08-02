#!/usr/bin/env node
// Deploys apps/miniapp or apps/admin to Vercel. The repo-root vercel.json is
// configured for the API project's build; if it's present when deploying
// the other two projects, Vercel uses ITS buildCommand instead of the
// project's own (dashboard-configured) one, producing a broken placeholder
// build. So this script hides vercel.json for the duration of the deploy.
//
// Usage: node scripts/deploy-app.mjs <miniapp|admin> [--prod]
import { execSync } from 'node:child_process';
import { existsSync, renameSync } from 'node:fs';

const PROJECTS = {
  miniapp: 'prj_8L8pDzlyGJtcdH3WCsafyb9Fuu0A',
  admin: 'prj_XrjFA1Ue3IsAa6AQZPrktlxKbHvI',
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

try {
  execSync(`vercel deploy ${prod ? '--prod' : ''} --yes`, {
    stdio: 'inherit',
    env: { ...process.env, VERCEL_ORG_ID: ORG_ID, VERCEL_PROJECT_ID: PROJECTS[app] },
  });
} finally {
  if (hid) renameSync(disabled, vercelJson);
}
