/** A refused Telegram call; `code` 403 means the user blocked the bot or never started it. */
export class TelegramApiError extends Error {
  constructor(
    public method: string,
    public code: number,
    public description: string,
    public retryAfter?: number,
  ) {
    super(`Telegram API ${method} failed: ${description}`);
  }
}
