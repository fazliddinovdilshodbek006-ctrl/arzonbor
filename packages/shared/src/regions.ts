import type { RegionDto, RegionNode } from './types.js';

/**
 * Uzbekistan's 14 top-level regions with their district (tuman) / city
 * subdivisions. Sourced from Uzbekistan's official administrative division
 * list. Namangan viloyati's list matches the design mock exactly; the other
 * 13 regions are populated with their real districts so the city picker is
 * functionally complete end to end, not just for the one region the mock
 * happened to expand.
 */
interface RegionSeed {
  name: string;
  districts: string[];
}

export const UZBEKISTAN_REGIONS: RegionSeed[] = [
  { name: "Toshkent shahri", districts: [
    "Bektemir", "Chilonzor", "Mirobod", "Mirzo Ulug'bek", "Olmazor", "Sergeli",
    "Shayxontohur", "Uchtepa", "Yakkasaroy", "Yashnobod", "Yunusobod", "Yangihayot",
  ] },
  { name: "Toshkent viloyati", districts: [
    "Bekobod tumani", "Bo'ka", "Bo'stonliq", "Chinoz", "Qibray", "Ohangaron",
    "Oqqo'rg'on", "O'rtachirchiq", "Parkent", "Piskent", "Quyichirchiq",
    "Yangiyo'l", "Yuqorichirchiq", "Zangiota",
  ] },
  { name: "Andijon viloyati", districts: [
    "Andijon tumani", "Asaka", "Baliqchi", "Bo'z", "Buloqboshi", "Izboskan",
    "Jalaquduq", "Xo'jaobod", "Qo'rg'ontepa", "Marhamat", "Oltinko'l",
    "Paxtaobod", "Shahrixon", "Ulug'nor",
  ] },
  { name: "Buxoro viloyati", districts: [
    "Buxoro tumani", "G'ijduvon", "Jondor", "Kogon", "Olot", "Peshku",
    "Qorako'l", "Qorovulbozor", "Romitan", "Shofirkon", "Vobkent",
  ] },
  { name: "Farg'ona viloyati", districts: [
    "Farg'ona tumani", "Bag'dod", "Beshariq", "Buvayda", "Dang'ara", "Furqat",
    "Qo'shtepa", "Quva", "Rishton", "So'x", "Toshloq", "Uchko'prik",
    "Oltiariq", "Yozyovon",
  ] },
  { name: "Jizzax viloyati", districts: [
    "Jizzax tumani", "Arnasoy", "Baxmal", "Do'stlik", "Forish", "G'allaorol",
    "Mirzacho'l", "Paxtakor", "Zafarobod", "Zarbdor", "Zomin",
  ] },
  { name: "Namangan viloyati", districts: [
    "Namangan shahri", "Chortoq", "Chust", "Kosonsoy", "Mingbuloq",
    "Namangan tumani", "Norin", "To'raqo'rg'on", "Uchqo'rg'on", "Uychi",
    "Yangiqo'rg'on",
  ] },
  { name: "Navoiy viloyati", districts: [
    "Navoiy shahri", "Konimex", "Karmana", "Navbahor", "Nurota", "Qiziltepa",
    "Tomdi", "Uchquduq", "Xatirchi", "Zarafshon",
  ] },
  { name: "Qashqadaryo viloyati", districts: [
    "Qarshi tumani", "Chiroqchi", "Dehqonobod", "G'uzor", "Kasbi", "Kitob",
    "Koson", "Mirishkor", "Muborak", "Nishon", "Qamashi", "Shahrisabz",
    "Yakkabog'",
  ] },
  { name: "Qoraqalpog'iston Respublikasi", districts: [
    "Nukus shahri", "Amudaryo", "Beruniy", "Chimboy", "Ellikqal'a", "Kegeyli",
    "Mo'ynoq", "Qanliko'l", "Qorao'zak", "Qo'ng'irot", "Shumanay",
    "Taxtako'pir", "To'rtko'l", "Xo'jayli",
  ] },
  { name: "Samarqand viloyati", districts: [
    "Samarqand tumani", "Bulung'ur", "Ishtixon", "Jomboy", "Kattaqo'rg'on",
    "Qo'shrabot", "Narpay", "Nurobod", "Oqdaryo", "Pastdarg'om", "Paxtachi",
    "Payariq", "Toyloq", "Urgut",
  ] },
  { name: "Sirdaryo viloyati", districts: [
    "Guliston tumani", "Boyovut", "Mirzaobod", "Oqoltin", "Sardoba",
    "Sayxunobod", "Sirdaryo tumani", "Xovos",
  ] },
  { name: "Surxondaryo viloyati", districts: [
    "Termiz tumani", "Angor", "Bandixon", "Boysun", "Denov", "Jarqo'rg'on",
    "Muzrabot", "Oltinsoy", "Qiziriq", "Qumqo'rg'on", "Sariosiyo",
    "Sherobod", "Shorchi", "Uzun",
  ] },
  { name: "Xorazm viloyati", districts: [
    "Urganch tumani", "Bog'ot", "Gurlan", "Xiva", "Xonqa", "Qo'shko'pir",
    "Shovot", "Yangiariq", "Yangibozor",
  ] },
];

/**
 * Approximate [lng, lat] map center for each of the 14 top-level regions
 * (their administrative center city) — used to point the map at the region
 * the user picked instead of always defaulting to Tashkent, even when no
 * stores exist there yet.
 */
export const REGION_CENTERS: Record<string, [number, number]> = {
  'toshkent-shahri': [69.2401, 41.2995],
  'toshkent-viloyati': [69.3417, 41.0294],
  'andijon-viloyati': [72.3442, 40.7821],
  'buxoro-viloyati': [64.4207, 39.7747],
  'fargona-viloyati': [71.7864, 40.3894],
  'jizzax-viloyati': [67.8422, 40.1158],
  'namangan-viloyati': [71.6726, 40.9983],
  'navoiy-viloyati': [65.3792, 40.0844],
  'qashqadaryo-viloyati': [65.7891, 38.8606],
  'qoraqalpogiston-respublikasi': [59.6103, 42.4531],
  'samarqand-viloyati': [66.9597, 39.627],
  'sirdaryo-viloyati': [68.7844, 40.4897],
  'surxondaryo-viloyati': [67.2783, 37.2242],
  'xorazm-viloyati': [60.6333, 41.55],
};

/** Resolves a region OR district id to its region's map center. */
export function getRegionCenter(regionOrDistrictId: string): [number, number] {
  const regionId = regionOrDistrictId.split('--')[0];
  return REGION_CENTERS[regionId] ?? REGION_CENTERS['toshkent-shahri'];
}

function slugify(name: string): string {
  return name
    .toLowerCase()
    .replace(/'/g, '')
    .replace(/[^a-z0-9Ѐ-ӿ]+/gi, '-')
    .replace(/(^-|-$)/g, '');
}

export function buildFlatRegions(): RegionDto[] {
  const flat: RegionDto[] = [];
  for (const region of UZBEKISTAN_REGIONS) {
    const regionId = slugify(region.name);
    flat.push({ id: regionId, name: region.name, parentId: null });
    for (const district of region.districts) {
      flat.push({
        id: `${regionId}--${slugify(district)}`,
        name: district,
        parentId: regionId,
      });
    }
  }
  return flat;
}

export function buildRegionTree(flat: RegionDto[]): RegionNode[] {
  const nodes = new Map<string, RegionNode>();
  for (const r of flat) nodes.set(r.id, { ...r, children: [] });
  const roots: RegionNode[] = [];
  for (const r of flat) {
    const node = nodes.get(r.id)!;
    if (r.parentId) nodes.get(r.parentId)?.children.push(node);
    else roots.push(node);
  }
  return roots;
}
