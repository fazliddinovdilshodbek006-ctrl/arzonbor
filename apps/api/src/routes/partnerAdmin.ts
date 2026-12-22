import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { hashPassword } from '../auth/partnerPassword.js';

/**
 * Admin → Hamkorlar: one login per store owner (own password, own stores).
 * The password is typed into the admin form by the owner of ArzonBor and is
 * stored only as a scrypt hash; no route ever returns it.
 */

const LOGIN = /^[a-z0-9._-]{3,30}$/;
const select = { id: true, login: true, name: true, storeIds: true, createdAt: true } as const;

async function cleanStoreIds(raw: unknown): Promise<string[] | null> {
  if (!Array.isArray(raw) || raw.length === 0) return null;
  const ids = [...new Set(raw.filter((x): x is string => typeof x === 'string'))];
  const found = await prisma.store.count({ where: { id: { in: ids } } });
  return found === ids.length ? ids : null;
}

export async function registerPartnerAdminRoutes(app: FastifyInstance) {
  app.get('/admin/partners', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    return prisma.partner.findMany({ select, orderBy: { createdAt: 'asc' } });
  });

  app.post<{ Body: { login?: string; name?: string; password?: string; storeIds?: string[] } }>('/admin/partners', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const login = String(req.body?.login ?? '').trim().toLowerCase();
    const name = String(req.body?.name ?? '').trim();
    const password = String(req.body?.password ?? '');
    if (!LOGIN.test(login)) return reply.code(400).send({ error: "Login 3–30 belgi: lotin harf, raqam, nuqta, chiziq" });
    if (name.length < 2 || name.length > 60) return reply.code(400).send({ error: 'Ismni kiriting' });
    if (password.length < 8 || password.length > 100) return reply.code(400).send({ error: "Parol kamida 8 belgi bo'lsin" });
    const storeIds = await cleanStoreIds(req.body?.storeIds);
    if (!storeIds) return reply.code(400).send({ error: "Kamida bitta do'kon tanlang" });
    if (await prisma.partner.findUnique({ where: { login }, select: { id: true } })) {
      return reply.code(409).send({ error: 'Bu login band' });
    }
    return prisma.partner.create({ data: { login, name, passwordHash: hashPassword(password), storeIds }, select });
  });

  app.put<{ Params: { id: string }; Body: { name?: string; password?: string; storeIds?: string[] } }>('/admin/partners/:id', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const data: { name?: string; passwordHash?: string; storeIds?: string[] } = {};
    if (req.body?.name !== undefined) {
      const name = String(req.body.name).trim();
      if (name.length < 2 || name.length > 60) return reply.code(400).send({ error: 'Ismni kiriting' });
      data.name = name;
    }
    if (req.body?.password) {
      const password = String(req.body.password);
      if (password.length < 8 || password.length > 100) return reply.code(400).send({ error: "Parol kamida 8 belgi bo'lsin" });
      data.passwordHash = hashPassword(password);
    }
    if (req.body?.storeIds !== undefined) {
      const storeIds = await cleanStoreIds(req.body.storeIds);
      if (!storeIds) return reply.code(400).send({ error: "Kamida bitta do'kon tanlang" });
      data.storeIds = storeIds;
    }
    const exists = await prisma.partner.findUnique({ where: { id: req.params.id }, select: { id: true } });
    if (!exists) return reply.code(404).send({ error: 'Topilmadi' });
    return prisma.partner.update({ where: { id: req.params.id }, data, select });
  });
}
