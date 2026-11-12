import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';

/** Back-office tools for accounts blocked by the scraping protection (auth/guard.ts). */
export async function registerAdminRoutes(app: FastifyInstance) {
  app.get('/admin/blocked-users', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    return prisma.user.findMany({
      where: { blockedAt: { not: null } },
      select: { id: true, telegramId: true, firstName: true, lastName: true, phone: true, blockedAt: true, blockedReason: true },
      orderBy: { blockedAt: 'desc' },
    });
  });

  app.post<{ Params: { id: string } }>('/admin/users/:id/unblock', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    await prisma.user.update({ where: { id: req.params.id }, data: { blockedAt: null, blockedReason: null } });
    // Reset today's counters so the user isn't blocked again on the next request.
    await prisma.apiUsage.deleteMany({ where: { key: req.params.id } });
    return { ok: true };
  });

  app.post<{ Params: { id: string }; Body: { reason?: string } }>('/admin/users/:id/block', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    await prisma.user.update({
      where: { id: req.params.id },
      data: { blockedAt: new Date(), blockedReason: req.body?.reason ?? 'blocked by admin' },
    });
    return { ok: true };
  });
}
