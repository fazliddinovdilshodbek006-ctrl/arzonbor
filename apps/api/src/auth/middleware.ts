import type { FastifyReply, FastifyRequest } from 'fastify';
import { verifyToken } from './jwt.js';
import { env } from '../env.js';

function extractToken(req: FastifyRequest): string | null {
  const header = req.headers.authorization;
  if (!header?.startsWith('Bearer ')) return null;
  return header.slice('Bearer '.length);
}

export async function requireUser(req: FastifyRequest, reply: FastifyReply): Promise<string | null> {
  const token = extractToken(req);
  if (!token) {
    reply.code(401).send({ error: 'Unauthorized' });
    return null;
  }
  try {
    const payload = verifyToken(token);
    if (payload.kind !== 'user') throw new Error('wrong token kind');
    return payload.userId;
  } catch {
    reply.code(401).send({ error: 'Unauthorized' });
    return null;
  }
}

export async function requireAdmin(req: FastifyRequest, reply: FastifyReply): Promise<boolean> {
  const token = extractToken(req);
  if (!token) {
    reply.code(401).send({ error: 'Unauthorized' });
    return false;
  }
  try {
    const payload = verifyToken(token);
    if (payload.kind !== 'admin' || !env.adminSecretsAreSafe) throw new Error('wrong token kind');
    return true;
  } catch {
    reply.code(401).send({ error: 'Unauthorized' });
    return false;
  }
}

/** The bearer token's payload if it is valid, otherwise null. Never writes a response. */
export function tokenPayload(req: FastifyRequest) {
  const token = extractToken(req);
  if (!token) return null;
  try {
    return verifyToken(token);
  } catch {
    return null;
  }
}

/** True for a valid admin token (and only while the server's secrets are safe). Never writes a response. */
export function isAdminRequest(req: FastifyRequest): boolean {
  return env.adminSecretsAreSafe && tokenPayload(req)?.kind === 'admin';
}
