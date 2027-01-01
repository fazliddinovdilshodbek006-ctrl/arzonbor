import { snowAllowed } from './designPrefs.js';
/**
 * Holiday look (snow and a garland on the Home header).
 *
 * One switch: set NEW_YEAR_LOOK to false to turn it off at once. It also
 * turns itself off after NEW_YEAR_LOOK_UNTIL (Tashkent time), so nobody has
 * to remember to take it down after the holidays.
 */
export const NEW_YEAR_LOOK = true;
export const NEW_YEAR_LOOK_UNTIL = '2027-01-15T00:00:00+05:00';

export function isNewYearLook(now: Date = new Date()): boolean {
  return NEW_YEAR_LOOK && snowAllowed() && now.getTime() < Date.parse(NEW_YEAR_LOOK_UNTIL);
}
