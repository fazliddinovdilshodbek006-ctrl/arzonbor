/**
 * Neon gives two addresses for the same database:
 *  - pooled ("-pooler" in the host name): goes through a connection pooler
 *    (PgBouncer) that lets thousands of app connections share a few real
 *    ones. This is what the running app must use on Vercel, where every
 *    serverless instance opens its own connections.
 *  - direct: a plain database connection. Schema migrations need this one.
 */

/** True when the address goes through Neon's pooler. */
export function isPooledUrl(url: string): boolean {
  try {
    return new URL(url).hostname.split('.')[0].endsWith('-pooler');
  } catch {
    return false;
  }
}

/**
 * The address the running app should use. For a pooled address, makes sure
 * Prisma knows it is talking to PgBouncer (pgbouncer=true); anything else is
 * returned unchanged.
 */
export function runtimeDatabaseUrl(url: string | undefined): string | undefined {
  if (!url || !isPooledUrl(url)) return url;
  const parsed = new URL(url);
  if (!parsed.searchParams.has('pgbouncer')) parsed.searchParams.set('pgbouncer', 'true');
  return parsed.toString();
}
