import type { FastifyInstance } from 'fastify';
import { generateObject } from 'ai';
import { z } from 'zod';
import { BUILTIN_BRANDS, BUILTIN_GLOSSARY, normalizeSearchText, suggestBrands } from '@arzonbor/shared';
import { prisma } from '../db.js';
import { requireAdmin } from '../auth/middleware.js';
import { loadNameContext, rebuildAllNames } from '../names/pipeline.js';
import { forgetVocabulary } from './products.js';

/**
 * Admin: the Russian ↔ Uzbek dictionary and the brand list. Every change
 * rebuilds all product names right away (a person's own corrections stay).
 */

const clean = (s: unknown) => (typeof s === 'string' ? s.trim() : '');
const fold = (s: string) => normalizeSearchText(s).replace(/\s+/g, ' ');

async function rebuild() {
  const updated = await rebuildAllNames();
  forgetVocabulary();
  return updated;
}

export async function registerDictionaryRoutes(app: FastifyInstance) {
  // ── Dictionary ──
  app.get('/dictionary/terms', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const owner = await prisma.glossaryTerm.findMany({ orderBy: { ru: 'asc' } });
    return { builtin: BUILTIN_GLOSSARY, owner };
  });

  app.post<{
    Body: { ru: string; uz: string; gender?: string | null; isAdj?: boolean; gen?: string | null; ins?: string | null; uzAlt?: string; status?: string };
  }>('/dictionary/terms', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const ru = clean(req.body.ru).toLowerCase();
    const uz = clean(req.body.uz).replace(/[‘’ʻʼ`´]/g, "'");
    const status = ['approved', 'disabled'].includes(req.body.status ?? '') ? req.body.status! : 'approved';
    if (!/[Ѐ-ӿ]/.test(ru) || (status === 'approved' && !uz)) {
      return reply.code(400).send({ error: "Ruscha so'z (kirillda) va o'zbekcha tarjimasi kerak" });
    }
    const gender = ['m', 'f', 'n', 'p'].includes(req.body.gender ?? '') ? req.body.gender! : null;
    const data = {
      uz: uz || '-',
      gender,
      isAdj: !!req.body.isAdj,
      gen: clean(req.body.gen) || null,
      ins: clean(req.body.ins) || null,
      uzAlt: clean(req.body.uzAlt),
      status,
      source: 'owner',
    };
    const term = await prisma.glossaryTerm.upsert({ where: { ru }, create: { ru, ...data }, update: data });
    return { term, updated: await rebuild() };
  });

  app.delete<{ Params: { id: string } }>('/dictionary/terms/:id', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    await prisma.glossaryTerm.delete({ where: { id: req.params.id } });
    return { updated: await rebuild() };
  });

  // Words the dictionary doesn't know yet, most frequent first.
  app.get('/dictionary/missing', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const rows = await prisma.product.findMany({
      where: { translationIssues: { not: '' } },
      select: { name: true, translationIssues: true },
    });
    const words = new Map<string, { word: string; reason: string; count: number; examples: string[] }>();
    for (const r of rows) {
      for (const issue of r.translationIssues.split('|')) {
        const at = issue.indexOf(':');
        const reason = issue.slice(0, at);
        const word = issue.slice(at + 1).toLowerCase();
        const key = `${reason}:${fold(word)}`;
        const e = words.get(key) ?? { word, reason, count: 0, examples: [] };
        e.count++;
        if (e.examples.length < 3 && !e.examples.includes(r.name)) e.examples.push(r.name);
        words.set(key, e);
      }
    }
    return [...words.values()].sort((a, b) => b.count - a.count).slice(0, 500);
  });

  // AI suggestions for missing words. Nothing is saved: the owner reviews and adds them.
  app.post<{ Body: { words: Array<{ word: string; reason: string; example?: string }> } }>('/dictionary/ai-suggest', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const words = (req.body.words ?? []).slice(0, 40);
    if (words.length === 0) return [];
    try {
      const { object } = await generateObject({
        model: 'openai/gpt-5-mini',
        maxRetries: 1,
        schema: z.object({
          items: z.array(
            z.object({
              word: z.string(),
              ru: z.string().describe('Russian base form (adjectives masculine), Cyrillic, lowercase'),
              uz: z.string().describe("Uzbek in Latin script with o' g' apostrophes, lowercase, as a grocery shopper in Uzbekistan says it"),
              isAdjective: z.boolean(),
              gender: z.enum(['m', 'f', 'n', 'p']).nullable().describe('gender of the Russian noun, p = plural; null for adjectives'),
              isBrandOrName: z.boolean().describe('true if the word is a brand, place or product line name, not a common word'),
            }),
          ),
        }),
        prompt:
          'These words come from grocery product names in Uzbekistan. For each word give the Russian base form and the Uzbek (Latin) translation. ' +
          'If it is a brand or proper name, set isBrandOrName. Do not invent: if unsure, still answer but the owner will check.\n\n' +
          words.map((w) => `- "${w.word}" (${w.reason === 'missing_ru' ? 'Russian word' : 'Uzbek word'}${w.example ? `, e.g. in "${w.example}"` : ''})`).join('\n'),
      });
      return object.items;
    } catch (err) {
      req.log.error({ err }, 'ai-suggest failed');
      return reply.code(503).send({ error: "AI hozir ishlamayapti (ulanish yoki to'lov sozlanmagan). So'zlarni qo'lda kiriting." });
    }
  });

  // ── Brands ──
  app.get('/dictionary/brands', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const owner = await prisma.brand.findMany({ orderBy: { latin: 'asc' } });
    return { builtin: BUILTIN_BRANDS, owner };
  });

  // Words that look like brands (start of name, before a comma) seen in 2+ products.
  app.get('/dictionary/brand-candidates', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const [ctx, products, rejected] = await Promise.all([
      loadNameContext(),
      prisma.product.findMany({ select: { name: true } }),
      prisma.brand.findMany({ where: { status: 'rejected' }, select: { latin: true } }),
    ]);
    const no = new Set(rejected.map((r) => fold(r.latin)));
    return suggestBrands(products.map((p) => p.name), ctx.dict)
      .filter((c) => !no.has(fold(c.name)))
      .slice(0, 300);
  });

  app.post<{ Body: { latin: string; cyrillic: string; aliases?: string; status?: string } }>('/dictionary/brands', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    const latin = clean(req.body.latin).replace(/[‘’ʻʼ`´]/g, "'");
    const cyrillic = clean(req.body.cyrillic);
    const status = req.body.status === 'rejected' ? 'rejected' : 'approved';
    if (!latin || (status === 'approved' && !/[Ѐ-ӿ]/.test(cyrillic))) {
      return reply.code(400).send({ error: 'Brendning lotin va kirill shakli kerak' });
    }
    const data = { cyrillic: cyrillic || latin, aliases: clean(req.body.aliases), status };
    const brand = await prisma.brand.upsert({ where: { latin }, create: { latin, ...data }, update: data });
    return { brand, updated: await rebuild() };
  });

  app.delete<{ Params: { id: string } }>('/dictionary/brands/:id', async (req, reply) => {
    if (!(await requireAdmin(req, reply))) return;
    await prisma.brand.delete({ where: { id: req.params.id } });
    return { updated: await rebuild() };
  });
}
