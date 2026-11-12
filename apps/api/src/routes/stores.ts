import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { isAdminRequest } from '../auth/guard.js';

export async function registerStoreRoutes(app: FastifyInstance) {
  app.get('/stores', async (req) => {
    // The POS address is internal; only the back-office sees it.
    const admin = isAdminRequest(req);
    const stores = await prisma.store.findMany({
      include: { region: { select: { name: true } } },
      orderBy: { createdAt: 'desc' },
    });
    return stores.map((s) => ({
      id: s.id,
      name: s.name,
      brand: s.brand,
      address: s.address,
      regionId: s.regionId,
      regionName: s.region.name,
      workingHoursStart: s.workingHoursStart,
      workingHoursEnd: s.workingHoursEnd,
      status: s.status,
      lat: s.lat,
      lng: s.lng,
      priceSource: s.priceSource,
      posIp: admin ? s.posIp : null,
    }));
  });

  app.post<{
    Body: {
      name: string;
      brand: string;
      address: string;
      regionId: string;
      workingHoursStart: string;
      workingHoursEnd: string;
      lat?: number | null;
      lng?: number | null;
    };
  }>('/stores', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const { name, brand, address, regionId, workingHoursStart, workingHoursEnd, lat, lng } = req.body;
    const store = await prisma.store.create({
      data: { name, brand, address, regionId, workingHoursStart, workingHoursEnd, lat, lng },
    });
    reply.code(201);
    return store;
  });

  app.patch<{
    Params: { id: string };
    Body: Partial<{
      name: string;
      brand: string;
      address: string;
      regionId: string;
      workingHoursStart: string;
      workingHoursEnd: string;
      status: 'ACTIVE' | 'PENDING';
      priceSource: 'MANUAL' | 'POS';
      posIp: string | null;
      lat: number | null;
      lng: number | null;
    }>;
  }>('/stores/:id', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const store = await prisma.store.update({
      where: { id: req.params.id },
      data: req.body,
    });
    return store;
  });
}
