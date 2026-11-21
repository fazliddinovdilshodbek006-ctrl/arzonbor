import type { FastifyInstance } from 'fastify';
import { prisma } from '../db.js';
import { isAdminRequest, requireAdmin } from '../auth/middleware.js';

export async function registerStoreRoutes(app: FastifyInstance) {
  app.get('/stores', async (req) => {
    // The POS address is internal; only the back-office needs it.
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
      phone: s.phone,
      status: s.status,
      lat: s.lat,
      lng: s.lng,
      ...(admin ? { priceSource: s.priceSource, posIp: s.posIp, importColumns: s.importColumns } : {}),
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
      phone?: string | null;
      lat?: number | null;
      lng?: number | null;
    };
  }>('/stores', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const { name, brand, address, regionId, workingHoursStart, workingHoursEnd, phone, lat, lng } = req.body;
    const store = await prisma.store.create({
      data: { name, brand, address, regionId, workingHoursStart, workingHoursEnd, phone: phone?.trim() || null, lat, lng },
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
      phone: string | null;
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
