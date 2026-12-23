// Vercel "Ignored Build Step" for the arzonbor-miniapp project
// (apps/miniapp/vercel.json → ignoreCommand). Exit 0 = skip this build,
// exit 1 = build.
//
// Why: every Mini App deployment carries all product photos
// (apps/miniapp/public/products, ~145 MB). On Dec 23 2026 the free plan's
// 10 GB of Deployment Storage filled up, mostly from Mini App builds that
// changed nothing in the Mini App (API/admin/CI-only merges) and from preview
// builds of photo pull requests that nobody opens.
//
// Rules:
// - Build only when the Mini App can change: apps/miniapp/, packages/shared/,
//   or the root package.json / package-lock.json.
// - Preview builds (pull requests) also skip changes that are only product
//   photos. Production (main) still builds them, so new photos go live.
// - When anything is unclear (no git history, git error), build.

import { execSync } from 'node:child_process';

const git = (args) => execSync(`git ${args}`, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim();
const hasCommit = (sha) => {
  try {
    git(`cat-file -e ${sha}^{commit}`);
    return true;
  } catch {
    return false;
  }
};
const build = (why) => {
  console.log(`Building: ${why}`);
  process.exit(1);
};
const skip = (why) => {
  console.log(`Skipping this build: ${why}`);
  process.exit(0);
};

const env = process.env.VERCEL_ENV ?? 'unknown';

let base = process.env.VERCEL_GIT_PREVIOUS_SHA || '';
if (base && !hasCommit(base)) {
  try {
    git('fetch --quiet --deepen=200 origin');
  } catch {
    // no network / no remote: fall through
  }
  if (!hasCommit(base)) build(`last deployed commit ${base.slice(0, 7)} is not in the clone`);
}
if (!base) {
  if (!hasCommit('HEAD^')) build('no earlier commit to compare with');
  base = 'HEAD^';
}

let changed;
try {
  changed = git(`diff --name-only ${base} HEAD`).split('\n').filter(Boolean);
} catch {
  build(`could not compare with ${base}`);
}

const touchesMiniapp = (f) =>
  f.startsWith('apps/miniapp/') ||
  f.startsWith('packages/shared/') ||
  f === 'package.json' ||
  f === 'package-lock.json';
const isPhoto = (f) => f.startsWith('apps/miniapp/public/products/');

const relevant = changed.filter(touchesMiniapp);
if (relevant.length === 0) skip(`no Mini App files changed since ${base.slice(0, 7)} (${changed.length} other files)`);

if (env === 'preview' && relevant.every(isPhoto)) {
  skip(`preview with only product photos changed (${relevant.length} files); production builds them on merge`);
}

build(`${relevant.length} Mini App files changed since ${base.slice(0, 7)} (${env})`);
