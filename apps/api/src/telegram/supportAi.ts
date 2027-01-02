import { prisma } from '../db.js';
import { env } from '../env.js';

/**
 * The support bot's AI: answers only questions about ArzonBor from the facts
 * below, and decides by itself when a message must go to the team (it can't
 * answer, a wrong price or a fault, the user is unhappy or asks again).
 * Off-topic questions get a short polite no. It never states prices: those
 * change every hour and live in the app.
 */

export const TOPICS = ['question', 'suggestion', 'complaint', 'price_error', 'off_topic', 'other'] as const;
export type Topic = (typeof TOPICS)[number];

export interface AiDecision {
  reply: string;
  escalate: boolean;
  topic: Topic;
}

/** What the AI may say about ArzonBor. Change the words here. */
export const SUPPORT_FACTS = `
ArzonBor nima:
- Telegram ichidagi mini ilova (@Arzon_bor_bot, pastdagi "ArzonBor" tugmasi yoki /start). Namangan shahridagi do'konlarning oziq-ovqat va uy-ro'zg'or narxlarini bir joyda solishtiradi.
- Bepul. Ro'yxatdan o'tish shart emas, Telegram orqali o'zi kiradi.
- ArzonBor do'kon emas: buyurtma qabul qilmaydi, yetkazib bermaydi, to'lov olmaydi. Xaridni do'konning o'zida qilasiz.

Qanday ishlatiladi:
- Qidiruv: mahsulot nomini o'zbekcha (lotin yoki kirill) yoki ruscha yozing. Har bir mahsulotda eng arzon narx ko'rinadi, ichida shu mahsulot boshqa do'konlarda necha pul turgani.
- Savat: kerakli mahsulotlarni savatga qo'shsangiz, ArzonBor hammasini qaysi do'kondan olish arzonroq ekanini hisoblab beradi. Do'konni tanlab, xaritada yo'lini ko'rish mumkin.
- "Arzonlashsa xabar berish": mahsulot kartasidagi tugma. Narxi tushsa, bot Telegramda yozadi (soat 8:00 dan 22:00 gacha).
- Joylashuv: ruxsat bersangiz, eng yaqin do'konlar va masofa ko'rinadi. Ruxsat so'ralmasa, Telegram'da @Arzon_bor_bot sozlamalaridan joylashuvga ruxsat bering. Ruxsatsiz ham ishlaydi.
- Ulashish: mahsulotni yoki xaridlar ro'yxatini do'stlarga yuborish mumkin.
- Til: o'zbek (lotin va kirill) va rus tili, Profil bo'limida almashtiriladi.

Narxlar haqida:
- Narxlar do'konlarning o'z tizimidan yoki ular bergan fayldan olinadi. Ba'zi do'konlarda har soatda, ba'zilarida kamroq yangilanadi. Har bir narx yonida "N kun oldin yangilangan" yozuvi bor; bir haftadan eski bo'lsa sariq rangda.
- Meva-sabzavot va go'sht narxi ko'rinishi va sifatiga qarab do'konda biroz farq qilishi mumkin. Rasmlar namuna uchun.
- Aniq narxni siz aytmaysiz: "ilovada mahsulotni qidirib ko'ring" deysiz.
`.trim();

async function storeFacts(): Promise<string> {
  const stores = await prisma.store.findMany({
    select: { name: true, address: true, workingHoursStart: true, workingHoursEnd: true },
    orderBy: { name: 'asc' },
  });
  return stores.map((s) => `- ${s.name}: ${s.address}, ${s.workingHoursStart}–${s.workingHoursEnd}`).join('\n');
}

function instructions(stores: string): string {
  return `Sen ArzonBor yordam botisan. Foydalanuvchiga faqat ArzonBor haqidagi quyidagi ma'lumotlar asosida javob berasan.

${SUPPORT_FACTS}

ArzonBor'dagi do'konlar (manzil va ish vaqti):
${stores}

Qoidalar:
1. Faqat ArzonBor va undagi do'konlar haqida javob ber. Boshqa mavzudagi savolga (ob-havo, dars, siyosat, kod yozish, boshqa ilovalar va h.k.) bir gap bilan muloyim rad et: "Men faqat ArzonBor bo'yicha yordam beraman." Bunda topic = off_topic, escalate = false.
2. Javob qisqa, oddiy so'zlar bilan, 1–3 gap. Foydalanuvchi qaysi tilda yozsa (o'zbek lotin, o'zbek kirill yoki rus), o'sha tilda javob ber. Emoji ishlatma.
3. Yuqoridagi ma'lumotda yo'q narsani o'ylab topma. Aniq narx, mahsulot bor-yo'qligi, chegirma, yetkazib berish haqida va'da berma.
4. escalate = true qil, agar: javob yuqoridagi ma'lumotda yo'q; foydalanuvchi narx xato, ilova ishlamayapti yoki boshqa nosozlik haqida yozsa; norozi bo'lsa yoki oldingi javobdan qoniqmay qayta so'rasa; odam bilan gaplashmoqchi bo'lsa; do'kon egasi yoki hamkorlik masalasida yozsa. Bunda reply foydalanuvchiga qisqa xabar bo'lsin: savolni jamoaga yuborganing va javob shu chatga kelishi.
5. Taklif yozsa: rahmat ayt, topic = suggestion, escalate = false (takliflar kunlik xulosada jamoaga boradi).
6. Salomlashish yoki rahmatga qisqa javob ber, topic = other.

topic qiymatlari: question (savol), suggestion (taklif), complaint (shikoyat yoki norozilik), price_error (narx xato), off_topic (mavzudan tashqari), other.`;
}

type Turn = { role: 'user' | 'model'; text: string };

const SCHEMA = {
  type: 'OBJECT',
  properties: {
    reply: { type: 'STRING' },
    escalate: { type: 'BOOLEAN' },
    topic: { type: 'STRING', enum: [...TOPICS] },
  },
  required: ['reply', 'escalate', 'topic'],
};

export const supportAiEnabled = () => Boolean(env.geminiApiKey);

/**
 * Models to try, in order. Google retires model names (gemini-2.5-flash stopped
 * working for this key on Jan 2 2027), so GEMINI_MODEL can name one, then the
 * model Google's own error pointed to, then Google's "latest" names, which
 * follow new releases. The first one that answers is kept for this instance.
 */
const MODELS = [process.env.GEMINI_MODEL, 'gemini-3.5-flash-lite', 'gemini-flash-lite-latest', 'gemini-flash-latest'].filter(
  (m, i, a): m is string => Boolean(m) && a.indexOf(m) === i,
);
let workingModel: string | null = null;

/** True when the error says the model itself can't be used, so the next one is worth trying. */
const modelGone = (status: number, message: string) =>
  status === 404 || /no longer available|not found|is not supported|deprecated|unknown name "thinking/i.test(message);

async function gemini(system: string, turns: Turn[], schema: object | null, temperature = 0.2): Promise<string> {
  const order = workingModel ? [workingModel, ...MODELS.filter((m) => m !== workingModel)] : MODELS;
  let last: Error = new Error('Gemini: no model');
  for (const model of order) {
    try {
      const text = await geminiOnce(model, system, turns, schema, temperature);
      workingModel = model;
      return text;
    } catch (err) {
      last = err as Error;
      if (!(err instanceof ModelError) || !err.gone) throw err;
    }
  }
  throw last;
}

class ModelError extends Error {
  constructor(message: string, readonly gone: boolean) {
    super(message);
  }
}

export const supportAiModel = () => workingModel;

async function geminiOnce(model: string, system: string, turns: Turn[], schema: object | null, temperature: number): Promise<string> {
  // Only the 2.5 models take a thinking budget; newer ones answer without it.
  const thinking = model.startsWith('gemini-2.5') ? { thinkingConfig: { thinkingBudget: 0 } } : {};
  const res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'x-goog-api-key': env.geminiApiKey },
    body: JSON.stringify({
      systemInstruction: { parts: [{ text: system }] },
      contents: turns.map((t) => ({ role: t.role, parts: [{ text: t.text }] })),
      generationConfig: {
        temperature,
        maxOutputTokens: 800,
        ...thinking,
        ...(schema ? { responseMimeType: 'application/json', responseSchema: schema } : {}),
      },
    }),
    signal: AbortSignal.timeout(20_000),
  });
  const body = (await res.json()) as { candidates?: { content?: { parts?: { text?: string }[] } }[]; error?: { message?: string } };
  if (!res.ok) {
    const message = `${model}: ${body.error?.message ?? `Gemini ${res.status}`}`;
    throw new ModelError(message, modelGone(res.status, message));
  }
  const text = body.candidates?.[0]?.content?.parts?.map((p) => p.text ?? '').join('') ?? '';
  if (!text) throw new Error('Gemini: empty answer');
  return text;
}

/**
 * Asks the AI what to do with the newest message. `history` is the chat so
 * far, oldest first, ending with the user's new message. Returns null when the
 * AI is off or fails, and the caller then sends the message to the team.
 */
export async function decide(history: { direction: string; text: string }[]): Promise<AiDecision | null> {
  if (!supportAiEnabled()) return null;
  try {
    const turns: Turn[] = history.slice(-10).map((m) => ({ role: m.direction === 'in' ? 'user' : 'model', text: m.text }));
    while (turns.length && turns[0].role !== 'user') turns.shift();
    const raw = await gemini(instructions(await storeFacts()), turns, SCHEMA);
    const parsed = JSON.parse(raw) as Partial<AiDecision>;
    const reply = typeof parsed.reply === 'string' ? parsed.reply.trim().slice(0, 1500) : '';
    const topic = TOPICS.includes(parsed.topic as Topic) ? (parsed.topic as Topic) : 'other';
    if (!reply) return null;
    return { reply, escalate: Boolean(parsed.escalate), topic };
  } catch (err) {
    console.error('[supportAi] failed:', (err as Error).message);
    return null;
  }
}

const TOPIC_LABEL: Record<string, string> = {
  question: 'savol',
  suggestion: 'taklif',
  complaint: 'shikoyat',
  price_error: 'narx xato',
  off_topic: 'mavzudan tashqari',
  other: 'boshqa',
};

/**
 * The day's summary for the team: counts, then the AI's short read of what
 * people asked and suggested. Plain text for Telegram.
 */
export async function dailySummary(since: Date): Promise<string> {
  const rows = await prisma.supportMessage.findMany({
    where: { direction: 'in', createdAt: { gte: since } },
    select: { text: true, topic: true, escalated: true, telegramId: true },
    orderBy: { createdAt: 'asc' },
    take: 400,
  });
  if (rows.length === 0) return "Bugun support botga hech kim yozmadi.";
  const people = new Set(rows.map((r) => r.telegramId)).size;
  const byTopic = new Map<string, number>();
  for (const r of rows) byTopic.set(r.topic ?? 'other', (byTopic.get(r.topic ?? 'other') ?? 0) + 1);
  const escalated = rows.filter((r) => r.escalated).length;
  const openIds = await prisma.supportMessage.groupBy({
    by: ['telegramId'],
    where: { direction: 'in', escalated: true, readAt: null, createdAt: { gte: since } },
  });
  const head = [
    `Support bot, kunlik xulosa`,
    `${rows.length} ta xabar, ${people} kishidan. AI javob berdi: ${rows.length - escalated}, sizga yuborildi: ${escalated}${openIds.length ? ` (${openIds.length} kishi hali javob kutyapti)` : ''}.`,
    [...byTopic.entries()].sort((a, b) => b[1] - a[1]).map(([t, n]) => `${TOPIC_LABEL[t] ?? t}: ${n}`).join(', '),
  ].join('\n');
  if (!supportAiEnabled()) return head;
  try {
    const list = rows.filter((r) => r.topic !== 'off_topic').map((r) => `- [${TOPIC_LABEL[r.topic ?? 'other']}] ${r.text.slice(0, 300)}`).join('\n');
    const body = await gemini(
      "Sen ArzonBor jamoasi uchun support botga kelgan xabarlardan qisqa xulosa yozasan. O'zbek tilida (lotin), oddiy so'zlar bilan, emojisiz. Tuzilishi: 'Ko'p so'ralgan:' ostida 3 tagacha band, 'Takliflar:' ostida har bir taklif bitta qatorda, 'Shikoyat va narx xatolari:' ostida har biri bitta qatorda. Bo'sh bo'lim yozilmaydi. Har band '- ' bilan boshlanadi. Faqat xabarlarda bor narsani yoz, o'ylab topma. Ism yoki telefon raqam yozma.",
      [{ role: 'user', text: list || '(mavzuga doir xabar yo\'q)' }],
      null,
      0.2,
    );
    return `${head}\n\n${body.trim()}`;
  } catch {
    return head;
  }
}


let lastCheck: { at: number; result: { ok: boolean; model: string | null; error?: string } } | null = null;
/**
 * One short test question to see that the AI answers (for GET /telegram/support-ai-check).
 * The result is kept for 10 minutes so the check can't be used to spend the free quota.
 */
export async function checkSupportAi(): Promise<{ ok: boolean; model: string | null; error?: string; cached?: boolean }> {
  if (!supportAiEnabled()) return { ok: false, model: null, error: 'GEMINI_API_KEY is not set' };
  if (lastCheck && Date.now() - lastCheck.at < 10 * 60_000) return { ...lastCheck.result, cached: true };
  let result: { ok: boolean; model: string | null; error?: string };
  try {
    const text = await gemini('Answer with the single word: ok', [{ role: 'user', text: 'ping' }], null, 0);
    result = { ok: text.trim().length > 0, model: workingModel };
  } catch (err) {
    result = { ok: false, model: workingModel, error: (err as Error).message.slice(0, 300) };
  }
  lastCheck = { at: Date.now(), result };
  return result;
}
