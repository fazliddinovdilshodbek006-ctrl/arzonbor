import type { Language } from '../i18n/translations.js';

export interface LegalSection {
  heading: string;
  body: string;
}

export interface LegalDoc {
  title: string;
  effectiveDate: string;
  intro: string;
  sections: LegalSection[];
  contact: string;
}

export const PRIVACY_POLICY: Record<Language, LegalDoc> = {
  uz: {
    title: 'Maxfiylik siyosati',
    effectiveDate: '2026-yil 1-yanvardan kuchda',
    intro:
      "Ushbu Maxfiylik siyosati ArzonBor Telegram Mini App va botidan (@Arzon_bor_bot) foydalanganingizda shaxsiy ma'lumotlaringiz qanday yig'ilishi, ishlatilishi, saqlanishi va himoya qilinishini belgilaydi. U O'zbekiston Respublikasining \"Shaxsga doir ma'lumotlar to'g'risida\"gi qonuniga muvofiq tuzilgan.",
    sections: [
      {
        heading: '1. Umumiy qoidalar',
        body: "Ilovadan foydalanish orqali siz ushbu siyosat shartlariga rozilik bildirasiz. Siyosat e'lon qilingan kundan boshlab amal qiladi va yangi tahrir chop etilgunga qadar kuchda qoladi.",
      },
      {
        heading: "2. Qanday ma'lumotlar yig'iladi",
        body: "Telegram profilingizdan ism, foydalanuvchi nomi va Telegram ID; telefon raqami orqali kirganingizda — telefon raqamingiz; joylashuvingizni ulashganingizda — shahar/tuman va geolokatsiya; shuningdek qidiruvlaringiz, savatingiz va buyurtmalar tarixi.",
      },
      {
        heading: "3. Ma'lumotlardan foydalanish maqsadi",
        body: "Ma'lumotlar sizni tizimda taniqlash, eng yaqin va arzon do'konlarni ko'rsatish, savat va buyurtmalarni saqlash, xizmat sifatini yaxshilash hamda siz bilan bog'lanish uchun ishlatiladi.",
      },
      {
        heading: "4. Qurilmada saqlanadigan ma'lumotlar",
        body: "Ilova tanlagan tilingiz, kirish holatingiz va savatingiz kabi sozlamalarni qurilmangizning lokal xotirasida saqlaydi. Ularni istalgan vaqtda ilova sozlamalaridan yoki Telegramda botni qayta ishga tushirib tozalashingiz mumkin.",
      },
      {
        heading: "5. Ma'lumotlarni saqlash va himoya qilish",
        body: "Ma'lumotlaringiz zarur muddat davomida, zamonaviy xavfsizlik choralari bilan himoyalangan serverlarda saqlanadi. Ularga faqat vakolatli xodimlar kirish huquqiga ega.",
      },
      {
        heading: "6. Uchinchi shaxslarga uzatish",
        body: "Buyurtma berganingizda, uni bajarish uchun zarur bo'lgan ma'lumotlar (mahsulot, miqdor, olib ketish do'koni) tegishli hamkor do'konga uzatiladi. Ma'lumotlaringiz qonun talab qilgan holatlardan tashqari uchinchi shaxslarga sotilmaydi yoki reklama maqsadida berilmaydi.",
      },
      {
        heading: "7. Sizning huquqlaringiz",
        body: "Siz o'z ma'lumotlaringiz bilan tanishish, ularni to'g'irlash yoki o'chirishni so'rash huquqiga egasiz — buning uchun quyidagi aloqa orqali murojaat qiling.",
      },
      {
        heading: "8. Siyosatdagi o'zgarishlar",
        body: "Ushbu siyosat vaqti-vaqti bilan yangilanishi mumkin. O'zgarishlar botda e'lon qilinadi; ilovadan foydalanishni davom ettirish yangi shartlarga rozilik hisoblanadi.",
      },
    ],
    contact: "Savol va so'rovlar uchun: support@arzonbor.uz, @Arzon_bor_bot yoki @fazliddinovdilshodbek ga murojaat qiling.",
  },
  ru: {
    title: 'Политика конфиденциальности',
    effectiveDate: 'Действует с 1 января 2026 г.',
    intro:
      'Настоящая Политика конфиденциальности определяет, как собираются, используются, хранятся и защищаются ваши персональные данные при использовании Telegram Mini App и бота ArzonBor (@Arzon_bor_bot). Она составлена в соответствии с Законом Республики Узбекистан «О персональных данных».',
    sections: [
      {
        heading: '1. Общие положения',
        body: 'Используя приложение, вы соглашаетесь с условиями настоящей политики. Политика действует с момента публикации и сохраняет силу до выхода новой редакции.',
      },
      {
        heading: '2. Какие данные собираются',
        body: 'Из вашего профиля Telegram — имя, username и Telegram ID; при входе по номеру телефона — номер телефона; при передаче местоположения — город/район и геолокация; а также история поиска, корзина и заказы.',
      },
      {
        heading: '3. Цели использования данных',
        body: 'Данные используются для идентификации в системе, показа ближайших и самых дешёвых магазинов, сохранения корзины и заказов, улучшения качества сервиса и связи с вами.',
      },
      {
        heading: '4. Данные, хранимые на устройстве',
        body: 'Приложение хранит на локальном устройстве такие настройки, как выбранный язык, статус входа и содержимое корзины. Их можно очистить в любой момент через настройки приложения или перезапуском бота в Telegram.',
      },
      {
        heading: '5. Хранение и защита данных',
        body: 'Ваши данные хранятся необходимый срок на серверах с современными мерами защиты. Доступ к ним имеют только уполномоченные сотрудники.',
      },
      {
        heading: '6. Передача третьим лицам',
        body: 'При оформлении заказа партнёрскому магазину передаются данные, необходимые для его выполнения (товар, количество, магазин выдачи). Данные не продаются третьим лицам и не передаются в рекламных целях, кроме случаев, предусмотренных законом.',
      },
      {
        heading: '7. Ваши права',
        body: 'Вы имеете право ознакомиться со своими данными, потребовать их исправления или удаления — для этого обратитесь по контактам ниже.',
      },
      {
        heading: '8. Изменения политики',
        body: 'Политика может периодически обновляться. Изменения публикуются в боте; дальнейшее использование приложения означает согласие с новыми условиями.',
      },
    ],
    contact: 'По вопросам обращайтесь: support@arzonbor.uz, бота @Arzon_bor_bot или @fazliddinovdilshodbek.',
  },
  en: {
    title: 'Privacy Policy',
    effectiveDate: 'Effective from January 1, 2026',
    intro:
      'This Privacy Policy explains how your personal data is collected, used, stored, and protected when you use the ArzonBor Telegram Mini App and bot (@Arzon_bor_bot). It is drafted in accordance with the Law of the Republic of Uzbekistan "On Personal Data".',
    sections: [
      {
        heading: '1. General provisions',
        body: 'By using the app, you agree to the terms of this policy. The policy takes effect upon publication and remains in force until a new version is issued.',
      },
      {
        heading: '2. What data we collect',
        body: 'From your Telegram profile — name, username, and Telegram ID; when you sign in by phone — your phone number; when you share your location — city/district and geolocation; and your search history, cart, and orders.',
      },
      {
        heading: '3. How we use your data',
        body: 'We use your data to identify you in the system, show the nearest and cheapest stores, save your cart and orders, improve the quality of the service, and contact you.',
      },
      {
        heading: '4. Data stored on your device',
        body: 'The app stores settings such as your chosen language, sign-in status, and cart contents in local storage on your device. You can clear them at any time from the app settings or by restarting the bot in Telegram.',
      },
      {
        heading: '5. Data storage and protection',
        body: 'Your data is kept for as long as necessary on servers protected with modern security measures. Only authorized staff have access to it.',
      },
      {
        heading: '6. Sharing with third parties',
        body: "When you place an order, the data needed to fulfill it (product, quantity, pickup store) is shared with the relevant partner store. Your data is not sold to third parties or used for advertising, except where required by law.",
      },
      {
        heading: '7. Your rights',
        body: 'You have the right to review your data and request its correction or deletion — contact us using the details below.',
      },
      {
        heading: '8. Changes to this policy',
        body: 'This policy may be updated from time to time. Changes are announced in the bot; continued use of the app means you accept the new terms.',
      },
    ],
    contact: 'For questions, contact: support@arzonbor.uz, @Arzon_bor_bot, or @fazliddinovdilshodbek.',
  },
};

export const TERMS_OF_USE: Record<Language, LegalDoc> = {
  uz: {
    title: 'Xizmatdan foydalanish qoidalari',
    effectiveDate: '2026-yil 1-yanvardan kuchda',
    intro:
      "Ushbu qoidalar ArzonBor Telegram Mini App va botidan (@Arzon_bor_bot) foydalanish shartlarini belgilaydi. Ilovadan foydalanish orqali siz quyidagi shartlarga to'liq rozilik bildirasiz.",
    sections: [
      {
        heading: '1. Xizmat haqida',
        body: "ArzonBor — O'zbekistondagi hamkor do'konlardagi mahsulot narxlarini solishtirish va eng yaqin/eng arzon variantni topish xizmati. ArzonBor mahsulotlarni o'zi sotmaydi — buyurtmalarni hamkor do'konlar bajaradi.",
      },
      {
        heading: "2. Ro'yxatdan o'tish va hisob",
        body: "Ba'zi imkoniyatlar (buyurtmalar tarixi, mahsulotlarni bron qilish) uchun telefon raqamingiz orqali ro'yxatdan o'tish talab etilishi mumkin. Siz aniq va haqiqiy ma'lumot berishga javobgarsiz.",
      },
      {
        heading: "3. Shaxsiy ma'lumotlar",
        body: "Shaxsiy ma'lumotlaringizni qanday yig'ish va ishlatishimiz haqida to'liq ma'lumot Maxfiylik siyosatida keltirilgan.",
      },
      {
        heading: '4. Narxlar va mavjudlik',
        body: "Do'kondagi narxlar va mahsulot mavjudligi hamkor do'konlar tomonidan taqdim etiladi va tez-tez yangilanadi, biroq real vaqtda 100% aniqlikni kafolatlab bo'lmaydi. Yakuniy narx va mavjudlikni do'konda tasdiqlang.",
      },
      {
        heading: "5. Foydalanuvchi majburiyatlari",
        body: "Xizmatdan faqat shaxsiy, notijorat maqsadlarda foydalaning; ma'lumotlarni avtomatik yig'ish (parsing/scraping), xizmatga zarar yetkazish yoki boshqa foydalanuvchilar huquqini buzishga urinmang. ArzonBor'dagi narxlar bazasini to'liq yoki qisman nusxalash, tarqatish yoki sotish faqat ArzonBor'ning yozma roziligi bilan mumkin. Ortiqcha so'rovlar avtomatik cheklanadi.",
      },
      {
        heading: "6. ArzonBor'ning huquq va majburiyatlari",
        body: "ArzonBor texnik ishlar uchun xizmatni vaqtincha to'xtatishi, qoidalarni buzgan foydalanuvchi hisobini cheklashi mumkin. Xizmat \"qanday bo'lsa shundayligicha\" taqdim etiladi, uzluksiz ishlashi kafolatlanmaydi.",
      },
      {
        heading: "7. Javobgarlikning cheklanishi",
        body: "ArzonBor hamkor do'konlar tomonidan taqdim etilgan narx, mahsulot sifati yoki buyurtmani bajarish bo'yicha javobgar emas — bu masalalar bevosita tegishli do'kon bilan hal qilinadi.",
      },
      {
        heading: "8. Nizolarni hal qilish",
        body: "Har qanday savol yoki shikoyat bo'yicha avval qo'llab-quvvatlash xizmatiga murojaat qiling. Hal qilinmagan nizolar O'zbekiston Respublikasi qonunchiligiga muvofiq ko'rib chiqiladi.",
      },
      {
        heading: "9. Qoidalardagi o'zgarishlar",
        body: "ArzonBor ushbu qoidalarni bir tomonlama o'zgartirish huquqiga ega. O'zgarishlar botda e'lon qilinadi va e'lon qilingan kundan kuchga kiradi.",
      },
    ],
    contact: "Savol va so'rovlar uchun: support@arzonbor.uz, @Arzon_bor_bot yoki @fazliddinovdilshodbek ga murojaat qiling.",
  },
  ru: {
    title: 'Условия использования сервиса',
    effectiveDate: 'Действуют с 1 января 2026 г.',
    intro:
      'Настоящие условия определяют порядок использования Telegram Mini App и бота ArzonBor (@Arzon_bor_bot). Используя приложение, вы полностью соглашаетесь со следующими условиями.',
    sections: [
      {
        heading: '1. О сервисе',
        body: 'ArzonBor — сервис сравнения цен на товары в партнёрских магазинах Узбекистана и поиска ближайшего/самого дешёвого варианта. ArzonBor сам товары не продаёт — заказы выполняют партнёрские магазины.',
      },
      {
        heading: '2. Регистрация и аккаунт',
        body: 'Для некоторых функций (история заказов, бронирование товаров) может потребоваться регистрация по номеру телефона. Вы несёте ответственность за предоставление точных и достоверных данных.',
      },
      {
        heading: '3. Персональные данные',
        body: 'Порядок сбора и использования ваших персональных данных подробно описан в Политике конфиденциальности.',
      },
      {
        heading: '4. Цены и наличие товара',
        body: 'Цены и наличие товара предоставляются партнёрскими магазинами и регулярно обновляются, но 100% точность в реальном времени не гарантируется. Уточняйте окончательную цену и наличие непосредственно в магазине.',
      },
      {
        heading: '5. Обязанности пользователя',
        body: 'Используйте сервис только в личных, некоммерческих целях; не пытайтесь автоматически собирать данные (парсинг/скрапинг), причинять вред сервису или нарушать права других пользователей. Копирование, распространение или продажа базы цен ArzonBor полностью или частично допускается только с письменного согласия ArzonBor. Чрезмерное число запросов автоматически ограничивается.',
      },
      {
        heading: '6. Права и обязанности ArzonBor',
        body: 'ArzonBor может временно приостанавливать сервис для технических работ и ограничивать доступ пользователям, нарушающим условия. Сервис предоставляется «как есть», без гарантии бесперебойной работы.',
      },
      {
        heading: '7. Ограничение ответственности',
        body: 'ArzonBor не несёт ответственности за цены, качество товара или выполнение заказа партнёрскими магазинами — эти вопросы решаются напрямую с соответствующим магазином.',
      },
      {
        heading: '8. Разрешение споров',
        body: 'По любым вопросам и жалобам сначала обращайтесь в службу поддержки. Неурегулированные споры рассматриваются в соответствии с законодательством Республики Узбекистан.',
      },
      {
        heading: '9. Изменение условий',
        body: 'ArzonBor вправе в одностороннем порядке изменять настоящие условия. Изменения публикуются в боте и вступают в силу с момента публикации.',
      },
    ],
    contact: 'По вопросам обращайтесь: support@arzonbor.uz, бота @Arzon_bor_bot или @fazliddinovdilshodbek.',
  },
  en: {
    title: 'Terms of Use',
    effectiveDate: 'Effective from January 1, 2026',
    intro:
      'These terms govern the use of the ArzonBor Telegram Mini App and bot (@Arzon_bor_bot). By using the app, you fully agree to the following terms.',
    sections: [
      {
        heading: '1. About the service',
        body: 'ArzonBor is a service for comparing product prices across partner stores in Uzbekistan and finding the nearest or cheapest option. ArzonBor does not sell products itself — orders are fulfilled by partner stores.',
      },
      {
        heading: '2. Registration and account',
        body: 'Some features (order history, reserving products) may require registering with your phone number. You are responsible for providing accurate and truthful information.',
      },
      {
        heading: '3. Personal data',
        body: 'How we collect and use your personal data is described in full in the Privacy Policy.',
      },
      {
        heading: '4. Prices and availability',
        body: 'Prices and product availability are supplied by partner stores and updated regularly, but 100% real-time accuracy cannot be guaranteed. Confirm the final price and availability at the store.',
      },
      {
        heading: '5. User obligations',
        body: 'Use the service only for personal, non-commercial purposes; do not attempt to automatically collect data (parsing/scraping), harm the service, or violate the rights of other users. Copying, distributing or selling the ArzonBor price database in whole or in part requires written consent from ArzonBor. Excessive requests are limited automatically.',
      },
      {
        heading: "6. ArzonBor's rights and obligations",
        body: 'ArzonBor may temporarily suspend the service for maintenance and restrict accounts that violate these terms. The service is provided "as is", with no guarantee of uninterrupted operation.',
      },
      {
        heading: '7. Limitation of liability',
        body: 'ArzonBor is not responsible for pricing, product quality, or order fulfillment by partner stores — these matters are resolved directly with the relevant store.',
      },
      {
        heading: '8. Dispute resolution',
        body: 'For any questions or complaints, contact support first. Unresolved disputes are handled in accordance with the laws of the Republic of Uzbekistan.',
      },
      {
        heading: '9. Changes to these terms',
        body: 'ArzonBor may amend these terms unilaterally. Changes are announced in the bot and take effect upon publication.',
      },
    ],
    contact: 'For questions, contact: support@arzonbor.uz, @Arzon_bor_bot, or @fazliddinovdilshodbek.',
  },
};
