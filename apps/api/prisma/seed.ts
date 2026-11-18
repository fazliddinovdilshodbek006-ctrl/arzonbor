import { PrismaClient } from '@prisma/client';
import { buildFlatRegions, guessProductCategory } from '@arzonbor/shared';

const prisma = new PrismaClient();

// Placeholder product art: a soft-tinted rounded tile with an emoji, generated
// as an inline SVG data URI. No external image hosting/licensing needed, and
// it never breaks. Swap for real product photography later if desired.
function tileImage(emoji: string, bg: string) {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="300" height="300"><rect width="300" height="300" rx="36" fill="${bg}"/><text x="150" y="172" font-size="140" text-anchor="middle">${emoji}</text></svg>`;
  return `data:image/svg+xml,${encodeURIComponent(svg)}`;
}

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
    // Namangan — the real pilot city (Tashkent above is placeholder/demo
    // data); test stores so distance/nearest-store sorting has something to
    // sort once a user's location is in or near Namangan.
    {
      slug: 'best-namangan',
      name: 'Best Namangan',
      brand: 'Best',
      address: 'Namangan shahri, Uychi ko\'chasi',
      regionId: findRegion('Namangan viloyati', 'Namangan shahri'),
      workingHoursStart: '08:00',
      workingHoursEnd: '22:00',
      status: 'ACTIVE' as const,
      lat: 41.0,
      lng: 71.67,
    },
    {
      slug: 'shodlik-namangan',
      name: 'Shodlik Namangan',
      brand: 'Shodlik',
      address: "Namangan shahri, Do'stlik ko'chasi",
      regionId: findRegion('Namangan viloyati', 'Namangan shahri'),
      workingHoursStart: '09:00',
      workingHoursEnd: '21:00',
      status: 'ACTIVE' as const,
      lat: 40.995,
      lng: 71.66,
    },
    {
      slug: 'milliy-namangan',
      name: 'Milliy Namangan',
      brand: 'Milliy',
      address: "Namangan shahri, Islom Karimov ko'chasi",
      regionId: findRegion('Namangan viloyati', 'Namangan shahri'),
      workingHoursStart: '08:00',
      workingHoursEnd: '23:00',
      status: 'ACTIVE' as const,
      lat: 41.01,
      lng: 71.685,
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
    // Sut mahsulotlari
    { slug: 'sut-1l', name: 'Sut 1L', unit: '1L', image: tileImage('🥛', '#DCEEFB') },
    { slug: 'qatiq-500ml', name: 'Qatiq 500ml', unit: '500ml', image: tileImage('🫙', '#EAF7EF') },
    { slug: 'tvorog-200g', name: 'Tvorog 200g', unit: '200g', image: tileImage('🥣', '#EAF4FB') },
    { slug: 'smetana-400g', name: 'Smetana 400g', unit: '400g', image: tileImage('🥣', '#F2F7FB') },
    { slug: 'sariyog-200g', name: "Sariyog' 200g", unit: '200g', image: tileImage('🧈', '#FFF6D9') },
    { slug: 'pishloq-200g', name: 'Pishloq 200g', unit: '200g', image: tileImage('🧀', '#FDF1CE') },
    // Go'sht va kolbasa mahsulotlari
    { slug: 'kolbasa-400g', name: 'Qazi-kolbasa 400g', unit: '400g', image: tileImage('🌭', '#FBE3DE') },
    { slug: 'sosiska-500g', name: 'Sosiska 500g', unit: '500g', image: tileImage('🌭', '#FBEAE6') },
    { slug: 'qiyma-1kg', name: "Qiyma go'sht 1kg", unit: '1kg', image: tileImage('🥩', '#F8DEDD') },
    { slug: 'tovuq-1kg', name: "Tovuq go'shti 1kg", unit: '1kg', image: tileImage('🍗', '#FCE9D8') },
    // Non, un, don mahsulotlari
    { slug: 'un-1kg', name: 'Un 1kg', unit: '1kg', image: tileImage('🌾', '#F7EFD9') },
    { slug: 'non-1dona', name: 'Non, 1 dona', unit: '1 dona', image: tileImage('🍞', '#F6E4C8') },
    { slug: 'guruch-1kg', name: 'Guruch 1kg', unit: '1kg', image: tileImage('🍚', '#F3F3F3') },
    { slug: 'makaron-1kg', name: 'Makaron 1kg', unit: '1kg', image: tileImage('🍝', '#FBEAD9') },
    { slug: 'tuxum-10', name: 'Tuxum, 10 dona', unit: '10 dona', image: tileImage('🥚', '#FFF3D6') },
    // Ichimliklar
    { slug: 'mineral-suv-1.5l', name: 'Mineral suv 1.5L', unit: '1.5L', image: tileImage('💧', '#E4F3FB') },
    { slug: 'gazli-ichimlik-1.5l', name: 'Gazli ichimlik 1.5L', unit: '1.5L', image: tileImage('🥤', '#FBE7E0') },
    { slug: 'choy-100g', name: 'Qora choy 100g', unit: '100g', image: tileImage('🍵', '#E3F0E6') },
    // Boshqa
    { slug: 'shakar-1kg', name: 'Shakar 1kg', unit: '1kg', image: tileImage('🧂', '#F5F5F5') },
    { slug: 'osh-yogi-1l', name: "O'simlik yog'i 1L", unit: '1L', image: tileImage('🫒', '#FBF3D9') },
    { slug: 'shokolad-100g', name: 'Shokolad 100g', unit: '100g', image: tileImage('🍫', '#EFDFD3') },
    // Meva va sabzavotlar — narx/sifat partiyaga qarab farq qilishi mumkin
    { slug: 'kartoshka-1kg', name: 'Kartoshka 1kg', unit: '1kg', image: tileImage('🥔', '#F0E4D0'), isApproximate: true },
    { slug: 'piyoz-1kg', name: 'Piyoz 1kg', unit: '1kg', image: tileImage('🧅', '#F5E9E4'), isApproximate: true },
    { slug: 'sabzi-1kg', name: 'Sabzi 1kg', unit: '1kg', image: tileImage('🥕', '#FCE8D8'), isApproximate: true },
    { slug: 'pomidor-1kg', name: 'Pomidor 1kg', unit: '1kg', image: tileImage('🍅', '#FBE1DD'), isApproximate: true },
    { slug: 'bodring-1kg', name: 'Bodring 1kg', unit: '1kg', image: tileImage('🥒', '#E7F5E4'), isApproximate: true },
    { slug: 'olma-1kg', name: 'Olma 1kg', unit: '1kg', image: tileImage('🍎', '#FBE2E2'), isApproximate: true },
    { slug: 'banan-1kg', name: 'Banan 1kg', unit: '1kg', image: tileImage('🍌', '#FBF3D3'), isApproximate: true },
    { slug: 'uzum-1kg', name: 'Uzum 1kg', unit: '1kg', image: tileImage('🍇', '#EFE3F5'), isApproximate: true },
    { slug: 'limon-1kg', name: 'Limon 1kg', unit: '1kg', image: tileImage('🍋', '#FBF6D8'), isApproximate: true },
  ];
  const productIdBySlug: Record<string, string> = {};
  for (const p of products) {
    const data = {
      name: p.name,
      unit: p.unit,
      imageUrl: p.image,
      isApproximate: p.isApproximate ?? false,
      category: guessProductCategory(p.name),
    };
    const product = await prisma.product.upsert({
      where: { id: p.slug },
      create: { id: p.slug, ...data },
      update: data,
    });
    productIdBySlug[p.slug] = product.id;
  }

  const priceMatrix: Record<string, Record<string, number>> = {
    'sut-1l': { 'korzinka-118': 12500, 'havas-yunusobod': 12800, 'milliy-chilonzor': 11800, 'zaytun-mulugbek': 13500, 'best-namangan': 11500, 'shodlik-namangan': 11200, 'milliy-namangan': 11900 },
    'un-1kg': { 'korzinka-118': 7200, 'havas-yunusobod': 7400, 'milliy-chilonzor': 7350, 'zaytun-mulugbek': 7900 },
    'tuxum-10': { 'korzinka-118': 19500, 'havas-yunusobod': 19800, 'milliy-chilonzor': 19200, 'zaytun-mulugbek': 20400, 'best-namangan': 18500, 'shodlik-namangan': 18000, 'milliy-namangan': 19000 },
    'guruch-1kg': { 'korzinka-118': 14500, 'havas-yunusobod': 15200, 'milliy-chilonzor': 14000, 'zaytun-mulugbek': 15500 },
    'makaron-1kg': { 'korzinka-118': 9800, 'havas-yunusobod': 10200, 'milliy-chilonzor': 9500, 'zaytun-mulugbek': 10500 },
    'shakar-1kg': { 'korzinka-118': 11500, 'havas-yunusobod': 11800, 'milliy-chilonzor': 11000, 'zaytun-mulugbek': 12000 },
    'osh-yogi-1l': { 'korzinka-118': 25000, 'havas-yunusobod': 25800, 'milliy-chilonzor': 24000, 'zaytun-mulugbek': 26500 },
    'non-1dona': { 'korzinka-118': 3800, 'havas-yunusobod': 4000, 'milliy-chilonzor': 3500, 'zaytun-mulugbek': 4200, 'best-namangan': 3200, 'shodlik-namangan': 3000, 'milliy-namangan': 3400 },
    'kartoshka-1kg': { 'korzinka-118': 5000, 'havas-yunusobod': 5200, 'milliy-chilonzor': 4500, 'zaytun-mulugbek': 5500, 'best-namangan': 4200, 'shodlik-namangan': 4000, 'milliy-namangan': 4400 },
    'piyoz-1kg': { 'korzinka-118': 3300, 'havas-yunusobod': 3500, 'milliy-chilonzor': 3000, 'zaytun-mulugbek': 3800 },
    'sabzi-1kg': { 'korzinka-118': 4300, 'havas-yunusobod': 4500, 'milliy-chilonzor': 4000, 'zaytun-mulugbek': 4800 },
    'choy-100g': { 'korzinka-118': 8500, 'havas-yunusobod': 8800, 'milliy-chilonzor': 8000, 'zaytun-mulugbek': 9200 },
    'pishloq-200g': { 'korzinka-118': 23000, 'havas-yunusobod': 23800, 'milliy-chilonzor': 22000, 'zaytun-mulugbek': 24500 },
    'qatiq-500ml': { 'korzinka-118': 9500, 'havas-yunusobod': 9800, 'milliy-chilonzor': 9000, 'zaytun-mulugbek': 10200 },
    'tvorog-200g': { 'korzinka-118': 12000, 'havas-yunusobod': 12500, 'milliy-chilonzor': 11500, 'zaytun-mulugbek': 13000 },
    'smetana-400g': { 'korzinka-118': 14500, 'havas-yunusobod': 15000, 'milliy-chilonzor': 14000, 'zaytun-mulugbek': 15800 },
    'sariyog-200g': { 'korzinka-118': 21000, 'havas-yunusobod': 21800, 'milliy-chilonzor': 20200, 'zaytun-mulugbek': 22500 },
    'kolbasa-400g': { 'korzinka-118': 38000, 'havas-yunusobod': 39500, 'milliy-chilonzor': 36500, 'zaytun-mulugbek': 41000 },
    'sosiska-500g': { 'korzinka-118': 32000, 'havas-yunusobod': 33200, 'milliy-chilonzor': 30500, 'zaytun-mulugbek': 34800 },
    'qiyma-1kg': { 'korzinka-118': 85000, 'havas-yunusobod': 88000, 'milliy-chilonzor': 82000, 'zaytun-mulugbek': 91000 },
    'tovuq-1kg': { 'korzinka-118': 42000, 'havas-yunusobod': 43500, 'milliy-chilonzor': 40000, 'zaytun-mulugbek': 45000 },
    'mineral-suv-1.5l': { 'korzinka-118': 6000, 'havas-yunusobod': 6300, 'milliy-chilonzor': 5700, 'zaytun-mulugbek': 6800 },
    'gazli-ichimlik-1.5l': { 'korzinka-118': 15000, 'havas-yunusobod': 15600, 'milliy-chilonzor': 14200, 'zaytun-mulugbek': 16500 },
    'shokolad-100g': { 'korzinka-118': 18000, 'havas-yunusobod': 18800, 'milliy-chilonzor': 17200, 'zaytun-mulugbek': 19500 },
    'pomidor-1kg': { 'korzinka-118': 9000, 'havas-yunusobod': 9500, 'milliy-chilonzor': 8200, 'zaytun-mulugbek': 10000 },
    'bodring-1kg': { 'korzinka-118': 7500, 'havas-yunusobod': 8000, 'milliy-chilonzor': 6800, 'zaytun-mulugbek': 8500 },
    'olma-1kg': { 'korzinka-118': 11000, 'havas-yunusobod': 11500, 'milliy-chilonzor': 10000, 'zaytun-mulugbek': 12500 },
    'banan-1kg': { 'korzinka-118': 17000, 'havas-yunusobod': 17800, 'milliy-chilonzor': 16200, 'zaytun-mulugbek': 19000 },
    'uzum-1kg': { 'korzinka-118': 16000, 'havas-yunusobod': 16800, 'milliy-chilonzor': 15000, 'zaytun-mulugbek': 18000 },
    'limon-1kg': { 'korzinka-118': 22000, 'havas-yunusobod': 23000, 'milliy-chilonzor': 20500, 'zaytun-mulugbek': 24500 },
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
