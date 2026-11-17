import { localizedProductName as sharedLocalizedProductName, toUzbekLatin, toUzbekCyrillic, type ProductDto, type UzbekScript } from '@arzonbor/shared';

/**
 * Product names on screen. Uzbek is shown in the script the person chose
 * (Latin by default); the API sends both forms (nameLatin / nameCyrillic).
 * If a product hasn't been processed yet, the form is made here with the
 * same rules. The stored name, search and the admin panel are untouched.
 */
let displayScript: UzbekScript = 'latin';

/** Set by LanguageProvider on every render, so names follow the chosen script. */
export function setDisplayScript(script: UzbekScript): void {
  displayScript = script;
}

export function localizedProductName(
  product: Pick<ProductDto, 'name' | 'nameRu' | 'nameEn' | 'nameLatin' | 'nameCyrillic'>,
  language: 'uz' | 'ru' | 'en',
): string {
  if (language !== 'uz') return sharedLocalizedProductName(product, language);
  if (displayScript === 'cyrillic') return product.nameCyrillic ?? toUzbekCyrillic(product.name);
  return product.nameLatin ?? toUzbekLatin(product.name);
}
