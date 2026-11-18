import { PrismaClient } from '@prisma/client';
import { runtimeDatabaseUrl } from './dbUrl.js';

const url = runtimeDatabaseUrl(process.env.DATABASE_URL);

export const prisma = new PrismaClient(url ? { datasources: { db: { url } } } : undefined);
