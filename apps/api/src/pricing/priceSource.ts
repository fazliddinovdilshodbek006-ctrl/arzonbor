import { prisma } from '../db.js';

export interface StorePrice {
  storeId: string;
  amount: number;
}

/**
 * Abstraction over "where does a product's price at a given store come
 * from." Today every store is MANUAL and reads from the Price table via
 * DatabasePriceSource. When in-store POS-by-IP integration is ready
 * (Store.priceSource === 'POS', Store.posIp set), implement PosPriceSource
 * against this same interface and dispatch on Store.priceSource — no
 * caller (routes, admin, mini app) needs to change.
 */
export interface PriceSource {
  getPrices(productId: string): Promise<StorePrice[]>;
}

export class DatabasePriceSource implements PriceSource {
  async getPrices(productId: string): Promise<StorePrice[]> {
    const rows = await prisma.price.findMany({
      where: { productId },
      select: { storeId: true, amount: true },
    });
    return rows;
  }
}

export class PosPriceSource implements PriceSource {
  async getPrices(_productId: string): Promise<StorePrice[]> {
    throw new Error(
      'PosPriceSource not implemented yet — POS-by-IP protocol is not defined. ' +
        'Implement this once the store POS API/format is known; Store.posIp is already in the schema.',
    );
  }
}

export const databasePriceSource = new DatabasePriceSource();
