import { env } from '../env.js';
import { TelegramApiError } from './errors.js';

/**
 * The words Telegram shows in a bot's empty chat before /start (description)
 * and on the bot's profile (short description), for both bots. Change them
 * here, deploy, then open GET /telegram/bot-profile once to apply.
 * The picture above the description can only be set in BotFather.
 * Limits: description 512 characters, short description 120.
 */
type Texts = { description: string; short: string };
type ByLang = Record<'' | 'ru', Texts>;

export const MAIN_PROFILE: ByLang = {
  '': {
    description:
      "ArzonBor Namangandagi do'konlar narxini solishtiradi: kerakli mahsulot qaysi do'konda arzonroq ekanini bir joyda ko'rasiz.\n\n" +
      'Boshlash uchun pastdagi tugmani bosing.',
    short: "Namangandagi do'konlar narxini bir joyda solishtiring.",
  },
  ru: {
    description:
      'ArzonBor сравнивает цены в магазинах Намангана: в одном месте видно, где нужный товар дешевле.\n\n' +
      'Чтобы начать, нажмите кнопку ниже.',
    short: 'Сравнивайте цены магазинов Намангана в одном месте.',
  },
};

export const SUPPORT_PROFILE: ByLang = {
  '': {
    description:
      "ArzonBor yordam boti. ArzonBor haqida savol, taklif yoki muammo bo'lsa, shu yerga yozing. Javob shu chatga keladi.\n\n" +
      'Boshlash uchun pastdagi tugmani bosing.',
    short: "ArzonBor bo'yicha savol va takliflar uchun.",
  },
  ru: {
    description:
      'Бот поддержки ArzonBor. Если у вас есть вопрос, предложение или проблема с ArzonBor, напишите сюда. Ответ придёт в этот чат.\n\n' +
      'Чтобы начать, нажмите кнопку ниже.',
    short: 'Вопросы и предложения по ArzonBor.',
  },
};

async function call<T>(token: string, method: string, params: Record<string, unknown>): Promise<T> {
  const res = await fetch(`https://api.telegram.org/bot${token}/${method}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(params),
  });
  const body = (await res.json()) as { ok: boolean; description?: string; error_code?: number; result: T };
  if (!body.ok) throw new TelegramApiError(method, body.error_code ?? res.status, body.description ?? res.statusText);
  return body.result;
}

type Outcome = 'set' | 'same' | 'off' | 'error';

/** Sets the texts only where Telegram has something different. */
async function apply(token: string, profile: ByLang): Promise<Outcome> {
  if (!token) return 'off';
  let changed = false;
  try {
    for (const [lang, t] of Object.entries(profile) as [string, Texts][]) {
      const language_code = lang || undefined;
      const d = await call<{ description: string }>(token, 'getMyDescription', { language_code });
      if (d.description !== t.description) {
        await call(token, 'setMyDescription', { description: t.description, language_code });
        changed = true;
      }
      const s = await call<{ short_description: string }>(token, 'getMyShortDescription', { language_code });
      if (s.short_description !== t.short) {
        await call(token, 'setMyShortDescription', { short_description: t.short, language_code });
        changed = true;
      }
    }
    return changed ? 'set' : 'same';
  } catch {
    return 'error';
  }
}

export async function ensureBotProfiles(): Promise<{ main: Outcome; support: Outcome }> {
  const [main, support] = await Promise.all([
    apply(env.telegramBotToken, MAIN_PROFILE),
    apply(env.supportBotToken, SUPPORT_PROFILE),
  ]);
  return { main, support };
}
