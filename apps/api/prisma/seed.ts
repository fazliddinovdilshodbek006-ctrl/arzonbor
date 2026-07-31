import { PrismaClient } from '@prisma/client';
import { buildFlatRegions } from '@arzonbor/shared';

const prisma = new PrismaClient();

async function main() {
  const flatRegions = buildFlatRegions();

  // Two passes: roots first (no parentId), then children, since parentId
  // has a foreign-key constraint onto Region.id.
  for (const r of flatRegions.filter((r) => !r.parentId)) {
    await prisma.region.upsert({
      where: { id: r.id },
      create: r,
      update: { name: r.name },
    });
  }
  for (const r of flatRegions.filter((r) => r.parentId)) {
    await prisma.region.upsert({
      where: { id: r.id },
      create: r,
      update: { name: r.name },
    });
  }

  const findRegion = (regionName: string, districtName: string) => {
    const region = flatRegions.find((r) => r.name === regionName && !r.parentId);
    if (!region) throw new Error(`Region not found: ${regionName}`);
    const district = flatRegions.find((r) => r.parentId === region.id && r.name === districtName);
    if (!district) throw new Error(`District not found: ${districtName} in ${regionName}`);
    return district.id;
  };

  const stores = [
    {
      slug: 'korzinka-118',
      name: "Korzinka №118",
      brand: 'Korzinka',
      address: 'Chilonzor, 12-kv.',
      regionId: findRegion('Toshkent shahri', 'Chilonzor'),
      workingHoursStart: '08:00',
      workingHoursEnd: '23:00',
      status: 'ACTIVE' as const,
      lat: 41.2856,
      lng: 69.2034,
    },
    {
      slug: 'havas-yunusobod',
      name: 'Havas Yunusobod',
      brand: 'Havas',
      address: 'Yunusobod',
      regionId: findRegion('Toshkent shahri', 'Yunusobod'),
      workingHoursStart: '09:00',
      workingHoursEnd: '22:00',
      status: 'ACTIVE' as const,
      lat: 41.3535,
      lng: 69.2887,
    },
    {
      slug: 'milliy-chilonzor',
      name: 'Milliy Chilonzor',
      brand: 'Milliy',
      address: "Bunyodkor shoh",
      regionId: findRegion('Toshkent shahri', 'Chilonzor'),
      workingHoursStart: '08:00',
      workingHoursEnd: '22:00',
      status: 'ACTIVE' as const,
      lat: 41.283,
      lng: 69.21,
    },
    {
      slug: 'zaytun-mulugbek',
      name: "Zaytun M.Ulug'bek",
      brand: 'Zaytun',
      address: "Mirzo Ulug'bek",
      regionId: findRegion('Toshkent shahri', "Mirzo Ulug'bek"),
      workingHoursStart: '09:00',
      workingHoursEnd: '21:00',
      status: 'PENDING' as const,
      lat: 41.33,
      lng: 69.335,
    },
  ];

  const storeIdBySlug: Record<string, string> = {};
  for (const { slug, ...rest } of stores) {
    const store = await prisma.store.upsert({
      where: { id: slug },
      create: { ...rest, id: slug },
      update: { ...rest },
    });
    storeIdBySlug[slug] = store.id;
  }

  const products = [
    { slug: 'sut-1l', name: 'Sut 1L', unit: '1L' },
    { slug: 'un-1kg', name: 'Un 1kg', unit: '1kg' },
    { slug: 'tuxum-10', name: 'Tuxum, 10 dona', unit: '10 dona' },
    { slug: 'guruch-1kg', name: 'Guruch 1kg', unit: '1kg' },
    { slug: 'makaron-1kg', name: 'Makaron 1kg', unit: '1kg' },
    { slug: 'shakar-1kg', name: 'Shakar 1kg', unit: '1kg' },
    { slug: 'osh-yogi-1l', name: "O'simlik yog'i 1L", unit: '1L' },
    { slug: 'non-1dona', name: 'Non, 1 dona', unit: '1 dona' },
    { slug: 'kartoshka-1kg', name: 'Kartoshka 1kg', unit: '1kg' },
    { slug: 'piyoz-1kg', name: 'Piyoz 1kg', unit: '1kg' },
    { slug: 'sabzi-1kg', name: 'Sabzi 1kg', unit: '1kg' },
    { slug: 'choy-100g', name: "Qora choy 100g", unit: '100g' },
    { slug: 'pishloq-200g', name: 'Pishloq 200g', unit: '200g' },
  ];
  const productIdBySlug: Record<string, string> = {};
  for (const p of products) {
    const product = await prisma.product.upsert({
      where: { id: p.slug },
      create: { id: p.slug, name: p.name, unit: p.unit },
      update: { name: p.name, unit: p.unit },
    });
    productIdBySlug[p.slug] = product.id;
  }

  const priceMatrix: Record<string, Record<string, number>> = {
    'sut-1l': { 'korzinka-118': 12500, 'havas-yunusobod': 12800, 'milliy-chilonzor': 11800, 'zaytun-mulugbek': 13500 },
    'un-1kg': { 'korzinka-118': 7200, 'havas-yunusobod': 7400, 'milliy-chilonzor': 7350, 'zaytun-mulugbek': 7900 },
    'tuxum-10': { 'korzinka-118': 19500, 'havas-yunusobod': 19800, 'milliy-chilonzor': 19200, 'zaytun-mulugbek': 20400 },
    'guruch-1kg': { 'korzinka-118': 14500, 'havas-yunusobod': 15200, 'milliy-chilonzor': 14000, 'zaytun-mulugbek': 15500 },
    'makaron-1kg': { 'korzinka-118': 9800, 'havas-yunusobod': 10200, 'milliy-chilonzor': 9500, 'zaytun-mulugbek': 10500 },
    'shakar-1kg': { 'korzinka-118': 11500, 'havas-yunusobod': 11800, 'milliy-chilonzor': 11000, 'zaytun-mulugbek': 12000 },
    'osh-yogi-1l': { 'korzinka-118': 25000, 'havas-yunusobod': 25800, 'milliy-chilonzor': 24000, 'zaytun-mulugbek': 26500 },
    'non-1dona': { 'korzinka-118': 3800, 'havas-yunusobod': 4000, 'milliy-chilonzor': 3500, 'zaytun-mulugbek': 4200 },
    'kartoshka-1kg': { 'korzinka-118': 5000, 'havas-yunusobod': 5200, 'milliy-chilonzor': 4500, 'zaytun-mulugbek': 5500 },
    'piyoz-1kg': { 'korzinka-118': 3300, 'havas-yunusobod': 3500, 'milliy-chilonzor': 3000, 'zaytun-mulugbek': 3800 },
    'sabzi-1kg': { 'korzinka-118': 4300, 'havas-yunusobod': 4500, 'milliy-chilonzor': 4000, 'zaytun-mulugbek': 4800 },
    'choy-100g': { 'korzinka-118': 8500, 'havas-yunusobod': 8800, 'milliy-chilonzor': 8000, 'zaytun-mulugbek': 9200 },
    'pishloq-200g': { 'korzinka-118': 23000, 'havas-yunusobod': 23800, 'milliy-chilonzor': 22000, 'zaytun-mulugbek': 24500 },
  };

  for (const [productSlug, byStore] of Object.entries(priceMatrix)) {
    for (const [storeSlug, amount] of Object.entries(byStore)) {
      await prisma.price.upsert({
        where: {
          productId_storeId: {
            productId: productIdBySlug[productSlug],
            storeId: storeIdBySlug[storeSlug],
          },
        },
        create: { productId: productIdBySlug[productSlug], storeId: storeIdBySlug[storeSlug], amount },
        update: { amount },
      });
    }
  }

  console.log('Seed complete.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
