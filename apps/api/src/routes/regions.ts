import type { FastifyInstance } from 'fastify';
import { buildRegionTree } from '@arzonbor/shared';
import { prisma } from '../db.js';

export async function registerRegionRoutes(app: FastifyInstance) {
  app.get('/regions', async () => {
    const flat = await prisma.region.findMany({
      select: { id: true, name: true, parentId: true },
    });
    return buildRegionTree(flat);
  });
}
