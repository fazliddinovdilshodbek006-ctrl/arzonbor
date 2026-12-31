/**
 * Rules for reading a store's product list: which section a product goes to,
 * which goods are not groceries (toys, electronics, stationery, dishes), and
 * extra brand spellings and common misspellings seen in store files.
 *
 * Generated from the rules used to sort the Zelen and Bisyor files by hand;
 * everything here works on importKey(), a loose spelling of the name that
 * ignores script (Cyrillic/Latin), apostrophes, doubled letters and the
 * usual Uzbek/Russian spelling swaps (q/k, x/h, ch/c, sh/s, ye/e, yo/o).
 */
import type { ProductCategoryId } from './categories.js';

export type ImportGroup = 'food' | 'household' | 'excluded';

export interface ImportRule {
  /** Detailed category shown in the import preview. */
  label: string;
  group: ImportGroup;
  /** App section; null for goods that are not imported (group "excluded"). */
  section: ProductCategoryId | null;
  pattern: string;
}

export const IMPORT_RULES: ImportRule[] = [
 {
  "label": "Sut mahsulotlari",
  "group": "food",
  "section": "SUT_TUXUM",
  "pattern": "(?<![a-z])(sgusen|sgusonk|sgusenk|kuyultirilgan sut|moloko sgus)"
 },
 {
  "label": "Non mahsulotlari",
  "group": "food",
  "section": "NON",
  "pattern": "(?<![a-z])(bread|hleb|non\\b|baton\\b|lavas|lepesk|greka|greka|testa dlya|teste|jelatin|piza|piza\\b|samsa|sumsa|buloka|bulika|bulika|hot dog)"
 },
 {
  "label": "Tez tayyor ovqatlar",
  "group": "food",
  "section": "YORMA_DON",
  "pattern": "(?<![a-z])(tez taorlan|tez tayorlan|bistrogo prig)"
 },
 {
  "label": "Gigiyena",
  "group": "household",
  "section": "GIGIYENA",
  "pattern": "(?<![a-z])(hvoya|dla van|sol dla|dlya van)"
 },
 {
  "label": "Quruq meva, yong'oq va gazaklar",
  "group": "food",
  "section": "SHIRINLIK_GAZAK",
  "pattern": "(?<![a-z])(suharik|kiriesk|cips|pringl|lays\\b|leys\\b|cirs\\b|popkorn|kukuruz palok)"
 },
 {
  "label": "Gigiyena",
  "group": "household",
  "section": "MAISHIY_KIMYO",
  "pattern": "(?<![a-z])(vatn|palok|proklad|tualetn|tualet kogoz|podguzn)"
 },
 {
  "label": "Shirinliklar",
  "group": "food",
  "section": "SHIRINLIK_GAZAK",
  "pattern": "(?<![a-z])(novot|navot)"
 },
 {
  "label": "Sous va mayonez",
  "group": "food",
  "section": "YORMA_DON",
  "pattern": "(?<![a-z])(maonez|maonez|majonez|provansal|ketcup|ketcap|adjika|gorcic|sous\\b|souse|tkemali|barbek|zaytunli|zeytin|tursu|zaytun\\b)"
 },
 {
  "label": "Bolalar ovqati",
  "group": "food",
  "section": "YORMA_DON",
  "pattern": "(?<![a-z])(smes|nutrilak|nutrilon|nestogen|malyutka|nan optipro|nan\\b.*\\d|bebivita|frutonana|agusa|hip|adaptirovan|dekoe pitanie|kasa dek|pure dek)"
 },
 {
  "label": "Bolalar gigiyenasi",
  "group": "household",
  "section": "MAISHIY_KIMYO",
  "pattern": "(?<![a-z])(taglik|podguzn|pampers|hugies|libero|molfih|prima\\b|pelenk|soska|butiloka|prisipka|dekoe maslo|maslo dekoe|johnson|jonson|smart formula|lalaku|evy baby|evi baby|malyuk\\b)"
 },
 {
  "label": "Hayvonlar ozuqasi",
  "group": "household",
  "section": "MAISHIY_KIMYO",
  "pattern": "(?<![a-z])(korm|kosek|sobak|viskas|kitekat|pro hvost|felih|pedigri)"
 },
 {
  "label": "Muzqaymoq",
  "group": "food",
  "section": "SHIRINLIK_GAZAK",
  "pattern": "(?<![a-z])(plombir|morojen|morojn|marojn|muzkaymok|muz kaymok|eskimo|ice cream|icecream|rojok|svitlogor|korovka iz korenovki|saber\\b|sorbet|muzkaym|cones|asmo|ice\\b|anjan|cornet|cone\\b|rajok|coco cone)"
 },
 {
  "label": "O'yinchoqlar",
  "group": "excluded",
  "section": null,
  "pattern": "(?<![a-z])(oyincok|uencok|igruska|kukla|barbi|lego|sahmat|sahmatlar|pistalet|pistolet|traktor|masinka|robot|dinazavr|dinozavr|poezd|velosiped|samolot|samolet|konstruktor|puzir|gitara|toys|mega jip|bebi bon|pazl|puzl|kubik rubik|aparat|plastilin|super clay|slaym|slime|sovun puf|pufak|tank\\b|vertolet|kater|yula|mac\\b|myac|kalaska|koleska|katalka|domik|tedi|tedy|ayikca|kapalak|sildirok|skeyt|tenis|fifa|gandbol|yuk masin|yuk msin|fura\\b|kamaz|bukvask|raskrask|raskirask|mosina|masina|kango|armiya|art sani|rakam\\b|esak\\b|masa\\b|toy boh|sar\\b|sar\\b|kukla|motosikl|mobilka|aftomat|avtomat|raketka|puska|zu |lol\\b|frozen|olaf|tapika|tapoka|ayuba)"
 },
 {
  "label": "Elektronika",
  "group": "excluded",
  "section": null,
  "pattern": "(?<![a-z])(usb|kabel|adapter|zaryad|nausn|navusn|airpod|kalonka|kolonka|batarey|lampa|svetodiod|udlinitel|pult|fen\\b|dazmol|dasmol|utug|utyug|samsung|hoco|borofone|ifone|ifone|telefon|cehol|fanar|fonar|pover bank|poverbank|led\\b|lazir|lazer|\\d+v\\b|\\d+ v\\b|vent |ventil|soc dazmol|mikrofon|sim karta|fleska|flesk|karta pamat|magnet holder|holder|bt-|bluetut|blutut|klaviatur|miska|smart soat|soat|casi|elektr|rozetka|vilka elek|tok\\b|otg\\b|udilnitel|udlnitel|energizer|antina|antena|magnetic|drift)"
 },
 {
  "label": "Kanstovarlar",
  "group": "excluded",
  "section": null,
  "pattern": "(?<![a-z])(daftar|blaknot|bloknot|kalam|ruka|ruk|marker|stepler|skrepk|knopk|fayl|fail\\b|format a4|kley|kelay|kraska(?! dlya vol)|albom|lineyk|stiran|ocirgic|ucirgic|karandas|tetrad|papka|skoc|rangli kogoz|kogoz det|kaycin|kayci|kancel|ehact|staples|globus|ranglar|akvarel|flomaster|stiker|stiker|nakleyk|notebuk|notebuk|bilaknot|varak\\b|kogozi\\b|kogoz kel)"
 },
 {
  "label": "Maishiy kimyo",
  "group": "household",
  "section": "MAISHIY_KIMYO",
  "pattern": "(?<![a-z])(porosok|kir yuvis|kir uvis|stiral|stirki|persil|ariel|tide\\b|ozmo|mif\\b|vim\\b|sanfor|gras\\b|bref|domestos|krot\\b|cistin|pemolu|fairy|feri\\b|antijir|okartiruv|ohartiruv|beliz|oskvitel|osvejitel|dihlofos|raptor|sredstvo dlya|sredstvo cistyas|cistyas|cistasi|tozalov|pyatnovivod|pitno|patno|pyatn|udalit|kondicioner|kondicioner dlya|lenor|comfort|sunlight|sanlayt|mey fu|gubk|gupk|tryapk|mikrofibr|unitaz|santal|biolan|aos\\b|fery|gel dlya stirki|kapsul|otbelivat|cistaya posuda|dlya posudi|dlya stekol|stekol|trub\\b|trubi|musor|paket dlya musora|folga|plenka pisc|vanis|bimaks|bimah|kareski|sanita|barf\\b|efe\\b|cilit|bang\\b|cistol|moyus|stredstv|sredstv|asvejitel|osvijitel|anti jir|anti jir|jir\\b|kirsovun|kir sovun|vimstar|parasok|parosok|frizilin|plamaster|ocistitel|ocisti|tozalas|svabra|supurg|pakir|kopum|kirgic|kislota|moskuital|raptir|jidkost|tarakan|dori\\b|airvik|aerozol)"
 },
 {
  "label": "Gigiyena",
  "group": "household",
  "section": "MAISHIY_KIMYO",
  "pattern": "(?<![a-z])(sampun|sampu\\b|balzam|gel dlya dusa|dus\\b|dusa\\b|milo\\b|sovun|soap|zubn|tis past|tis cotk|colgate|blendamed|blend a med|splat|dezodor|antipersp|kerasys|head soulders|head|clear\\b|pantene|garnier|nivea|dove\\b|krem dlya|krem ruk|uhod|britv|britya|stanok|gilet|bic\\b|proklad|panty|koteh|alvays|bela\\b|aolar ucun|aolar ucun|vatn|palok|paloki|tualetn|tualet kogoz|bumaga|salfet|vlajn|nam salfet|hna\\b|hena|kraska dlya volos|pomada|loreal|elseve|rayan|cistaya lini|ustara|parfum|atir|duhi|lak dlya|zerkal|rascoska|tarok|grebes|lezvi|dezinf|antisept|spirt|vata|bint|plastir|gigien|intim|kondom|prezerv|mocalka|gel dlya|deonica|doctor fres|doktor fres|zubocist|depilac|kasmetik|kosmetik|hayat\\b|coton|svap|svap|nam salfek|salfek|hina\\b|tasbeh|zerkalo)"
 },
 {
  "label": "Ro'zg'or buyumlari",
  "group": "excluded",
  "section": null,
  "pattern": "(?<![a-z])(idis|posud|pasud|bakal|tarelk|likop|pik|pikok|noj\\b|termos|grafin|coynak|caynik|caynak|kastrul|skovorod|ceynik|ceydan|lagan|kosa\\b|cumic|cumc|kovs|kepca|sevalka|tazik|lagon|polotens|derjatel|vesalk|plecik|zontik|zont|soyabon|sveca|zajigalk|gaz zap|zaprafk|zapravk|avto|car aroma|aroma car|maska|percatk|paypok|noski|sumka|kepka|kozoynak|cotka obuv|obuvnaya|tufli|sapog|sim dazmol|tosoyna|oyna\\b|fotoramk|ramka|vaza|gul\\b|dekor|kilic|bolta|otvertk|molotok|instrument|setka|savat|korzina|vilka|kurusk|kurisk|kruzk|patnus|termoz|termis|slang|tuzdon|konteyner|elak|ilmok|ajina|kazon|fonus|atkirivalk|otkrivalk|toster|kuhini|kuhniy|pela\\b|cvetok|cvetli)"
 },
 {
  "label": "Tez tayyor ovqatlar",
  "group": "food",
  "section": "YORMA_DON",
  "pattern": "(?<![a-z])(lapsa|rolton|dosirak|big bon|ramen|ramyun|samyang|bistrogo prig|kasa bistr|pure bistr|kuksi|vermisel bistr)"
 },
 {
  "label": "Choy va kofe",
  "group": "food",
  "section": "ICHIMLIK",
  "pattern": "(?<![a-z])(coy\\b|coyi|cay\\b|caya|tea\\b|teas\\b|kofe|kofi|cofe|cofi|nescafe|jacobs|yakobs|macofi|makofe|makofe|kapucin|capucin|late\\b|3v1|3 v 1|kakao poros|kakao nap|neskvik|ahmad|ahmad|akbar\\b|ricard|grinfield|ulong|ulong|olong|ceylon|monarc|cikori|kompot coy|impra|piala\\b|ctc\\b|kenya|americano|arabika|lebo\\b|kakao\\b)"
 },
 {
  "label": "O'simlik yog'i",
  "group": "food",
  "section": "YORMA_DON",
  "pattern": "(?<![a-z])(og\\b|ogi\\b|ogi,|maslo(?!.{0,20}(sliv|82|72|sliv))|maslo rastit|rastitel|podsolnecn|kungabokar og|olivkov|zaytun ogi|zinura|tozalangan|rafinir|dezodorir|pahta ogi|kunjut ogi)"
 },
 {
  "label": "Shirinliklar",
  "group": "food",
  "section": "SHIRINLIK_GAZAK",
  "pattern": "(?<![a-z])(sokola|cokola|cocola|konfet|batonc|snikers|snker|mars\\b|tviks|baunti|bounty|kitkat|kinder|milka|alpen|rafael|ferero|nutel|cokotel|marmelad|monpans|monpas|govak|milenium|jele|draje|m&m|ms\\b|skitl|mentos|sakic|jvak|orbit|dirol|ledenec|lolipop|cupa|karamel|caramel|iriska|zefir|pastila|halva|lukum|vafl|vafel|pecen|kreker|cukie|cokie|biscuit|biskvit|oreo|ulker|albeni|krember|yaskino|bebeto|haribo|lacte\\b|kurabe|kurabiy|varen|djem|jem\\b|murab|asal|med\\b|sokoladnaya pasta|pasta biskvit|biscof|kraker|praline|trufel|grilaj|kozinak|cak cak|cakcak|bisk|keks|kruasan|rulet|tort\\b|pirojn|ekler|pryanik|sdobn|donut|ponc|ponk|kulca|patir|tvist|dragi|jvaka|bonbon|lizun|sirok glaz|tvisty|mikado|krem\\b|kremli|glazur|rosen|cokopi|coco pie|cokopie|coko\\b|crakers|kraker|pretzel|tik tak|tik-tak|tic tac|jevatel|zevatel|rezink|sakiz|marsmel|marsimel|marmela|holva|medovik|napalon|napalion|napoleon|pahlava|sandvic|sandvic|gofret|lastok|alonka|alenka|krafers|sipuka|jely|jely|kand\\b|cups\\b|pie\\b|cake\\b|bite\\b|biscuic|totli|mumtoz|koly|tadele|sirin\\b|sirinlik|kandalat|nisolda|nisolda|halvo|croisant|kruasan|kazinak|marsmal|masmal|svit boh|plitka|asorti|asorti)"
 },
 {
  "label": "Sut mahsulotlari",
  "group": "food",
  "section": "SUT_TUXUM",
  "pattern": "(?<![a-z])(sut\\b|suti\\b|sutli\\b|moloko|molocn|milk\\b|kefir|katik|ayron|smetana|kaymok|kaymog|slivk|slivoc|tvorog|suzma|sir\\b|siri\\b|sirok|cese|cedar|ogurt|ogurt|danone|lactel|president|rasmilk|ras milk|prostokvas|sariog|sarog|maslo slivo|maselko|maslenko|margarin|spred|plavlen|hohland|sgusen|kuyultirilgan|ryajenk|varenec|puremilky|biokefir|bifido|doren|tvorojok|tvoroj|pislok|tvarog|sgusonk|malako|slivicn|slivocn|sarigog|sariog|maselk|mocarel|mazarel|matzarel|mozarel|actimel|aktivia|activia|pepy|alsafi|krem cis|cream cese|kaymak|brinza)"
 },
 {
  "label": "Ichimliklar",
  "group": "food",
  "section": "ICHIMLIK",
  "pattern": "(?<![a-z])(suv\\b|suvi\\b|voda|mineral|gazlangan|gazlanmagan|napitok|icimlik|kola\\b|kola,|cola|pepsi|fanta|sprite|mirinda|7up|fuse|ice tea|dyuses|limonad|sok\\b|sarbat|nektar|kvas|enerj|energy|flas|adrenalin|red bul|big bear|gorila|monster|a su|asu\\b|t su\\b|hydrolife|borjomi|cernogolovk|bonakv|dizi|mohito|moito|mojito|tarhun|pro100sok|da da|musafo|nestle pure|akua|akva|tonik|toniz|kokteyl|smuzi|ayron|ayran|sarbati|alyumin|pet butilk|tetra pak|sisa butilk|stekl butilk|\\d[.,]?\\d* ?l\\b|\\d ?lt\\b|drink|sotut|satut|satot|tarmita|banicniy|bancniy|mfnster|jesco|zer\\b|sprayt)"
 },
 {
  "label": "Go'sht va kolbasa",
  "group": "food",
  "section": "GOSHT_KOLBASA",
  "pattern": "(?<![a-z])(kolbas|sosisk|sardelk|govyadin|tusonk|tusen|tovuk|kurica|kurin|ciken|gost|farm\\b|delikates|doktorsk|vetcin|salyam|kazi\\b|baranin|cucvar|pelmen|manti|nagec|naget|steyk|kotlet|file kur|bedro|okorok|kuriniy|indeyk|govyaj|barani|kaklang|basturma|hasip|cebupeli|bekon|sasisk|mol tili|kfc|govyaj)"
 },
 {
  "label": "Baliq va dengiz mahsulotlari",
  "group": "food",
  "section": "GOSHT_KOLBASA",
  "pattern": "(?<![a-z])(kilka|seld|skumbri|sprot|sprat|tunec|tuna\\b|balik|losos|forel|ikra\\b|krab|saira|sardin|kalmar|krevet|kambal|mintay|hek\\b|bicok|sudak|gorbusa|seledoc|selodka)"
 },
 {
  "label": "Tuxum",
  "group": "food",
  "section": "SUT_TUXUM",
  "pattern": "(?<![a-z])(tuhum\\b|tuhumi\\b|yayco|yayca|bedana tuh|kurinoe yayco)"
 },
 {
  "label": "Ziravorlar",
  "group": "food",
  "section": "YORMA_DON",
  "pattern": "(?<![a-z])(ziravor|priprav|speci|perec|murc|zira|lavr|ajinomot|vegeta|bulon|kubik|magi\\b|magi|knor|kori\\b|kari|darcin|koric|vanilin|vanil|razrihl|paprik|kurkum|imbir|zanjabil|sirka|uksus|soya sous|kuzikorin|kunjut\\b|kunjut urug)"
 },
 {
  "label": "Konservalar",
  "group": "food",
  "section": "YORMA_DON",
  "pattern": "(?<![a-z])(konserv|marinov|bonduel|kukuruza|gorosek|zeleniy goros|olivk|maslin|ogurc|leco|ikra kabac|tomat|tomatnaya|pomidor|bodring|tuzlam|fasol|kapersi|sampinon|griby|grib\\b|kompot\\b)"
 },
 {
  "label": "Yorma, un va makaron",
  "group": "food",
  "section": "YORMA_DON",
  "pattern": "(?<![a-z])(guruc|ris\\b|risoviy|grek|grecih|perlovk|ovsan|ovsyan|gerkules|manka|mana kras|mosna|mos\\b|nohat|loviy|lovia|yasmik|cecevic|bulgur|kuskus|hlopa|hlopya|musli|zavtrak|makaron|spaget|vermisel|funcoz|un\\b|unli\\b|muka|hamirturus|droj|krahmal|sakar|sahar|rafinad|tuz\\b|tuzi\\b|sol\\b|soda\\b|hamir\\b|yupka|lavas|non\\b|nonlar|hleb|baton\\b|lepesk|buloka|bulka|suhari|panir|kukuruz muk|krahmal|jarma|tolkan|pasta\\b|krupa|tarik|aralasma|aralavma|don\\b|nohot|cecevic|cecivic|gurunc|lagmon|lagman|makfa|agar|zagustit|kopca|ris )"
 },
 {
  "label": "Quruq meva, yong'oq va gazaklar",
  "group": "food",
  "section": "SHIRINLIK_GAZAK",
  "pattern": "(?<![a-z])(ongok|ongok|bodom|pista|kesu|kesyu|funduk|oreh|arahis|mayiz|kisma|uruk|kurag|cernosliv|finik|hurmo kuruk|kuruk meva|semik|semik|semek|semik|kungabokar urug|urugi|kurt\\b|kurut|tos kurt|cips|lays|leys|pringl|cirs|kiriesk|suharik|popkorn|kukuruz palok|kakos|djin\\b|jin\\b|snek|snak|cak\\b|kalampir cips|tukmac|dates|finik|mazafati|grenki|kukruz|popcorn|semeka|jarenie)"
 },
 {
  "label": "Meva va sabzavotlar",
  "group": "food",
  "section": "MEVA_SABZAVOT",
  "pattern": "(?<![a-z])(olma\\b|olmasi|nok\\b|banan|apelsin|mandarin|limon\\b|uzum\\b|anor\\b|kivi\\b|ananas|mango\\b|hurmo\\b|anjir|behi|gilos|olca\\b|olho|ork\\b|sabzi|pioz|kartos|kartof|karam\\b|kapust|sarimsok|kokat|ukrop|petrusk|kinza|rayhon|jag jag|ismalok|kok pioz|bakajon|kabacok|kovok|tarvuz|kovun|kalampir|bolgar|rediska|lavla|turp|pomidor kg|bodring kg|greka kg|meva\\b|sabzavot\\b|zelen\\b|ogurec|avokad|pitay|dragon|pioz|pioz|pamidor|bodiring|brokol|klubnika|malina|ciliy|cili\\b|gufan|balgar|bolgar|kartoska|lovrov|apelsin)"
 },
 {
  "label": "Ro'zg'or buyumlari",
  "group": "excluded",
  "section": null,
  "pattern": "(?<![a-z])(paket|stakan|koropka|korobka|karopka|kuti\\b)"
 }
];

/** Brand-only names ("Milter", "Saber") with no product word: the brand's usual section. */
export const BRAND_SECTIONS: Array<{ key: string; label: string; group: ImportGroup; section: ProductCategoryId | null }> = [{"key": "milter", "label": "Sous va mayonez", "group": "food", "section": "YORMA_DON"}, {"key": "mahiv", "label": "Sous va mayonez", "group": "food", "section": "YORMA_DON"}, {"key": "sloboda", "label": "Sous va mayonez", "group": "food", "section": "YORMA_DON"}, {"key": "tanho", "label": "Sous va mayonez", "group": "food", "section": "YORMA_DON"}, {"key": "saber", "label": "Muzqaymoq", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "svitlogore", "label": "Muzqaymoq", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "yaskino", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "ulker", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "oreo", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "kent", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "jovi", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "krember", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "albeni", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "lacte", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "mulato", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "kity", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "kinder", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "nuc", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "element", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "flavis", "label": "Ichimliklar", "group": "food", "section": "ICHIMLIK"}, {"key": "hydrolife", "label": "Ichimliklar", "group": "food", "section": "ICHIMLIK"}, {"key": "pepsi", "label": "Ichimliklar", "group": "food", "section": "ICHIMLIK"}, {"key": "fanta", "label": "Ichimliklar", "group": "food", "section": "ICHIMLIK"}, {"key": "koka kola", "label": "Ichimliklar", "group": "food", "section": "ICHIMLIK"}, {"key": "nescafe", "label": "Choy va kofe", "group": "food", "section": "ICHIMLIK"}, {"key": "jakobs", "label": "Choy va kofe", "group": "food", "section": "ICHIMLIK"}, {"key": "makofi", "label": "Choy va kofe", "group": "food", "section": "ICHIMLIK"}, {"key": "elma", "label": "Gigiyena", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "colgate", "label": "Gigiyena", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "nivea", "label": "Gigiyena", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "persil", "label": "Maishiy kimyo", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "sanfor", "label": "Maishiy kimyo", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "gras", "label": "Maishiy kimyo", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "bref", "label": "Maishiy kimyo", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "ermak", "label": "Sut mahsulotlari", "group": "food", "section": "SUT_TUXUM"}, {"key": "haley", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "rosen", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "cococream", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "cocotela", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "toblerone", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "tablerone", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "vivident", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "trident", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "hals", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "oneo", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "zarkand", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "today", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "strobar", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "grizly", "label": "Quruq meva, yong'oq va gazaklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "airvik", "label": "Maishiy kimyo", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "areon", "label": "Ro'zg'or buyumlari", "group": "excluded", "section": null}, {"key": "old spice", "label": "Gigiyena", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "duru", "label": "Gigiyena", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "valio", "label": "Sut mahsulotlari", "group": "food", "section": "SUT_TUXUM"}, {"key": "milkurt", "label": "Quruq meva, yong'oq va gazaklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "novasvit", "label": "Ziravorlar", "group": "food", "section": "YORMA_DON"}, {"key": "fansvit", "label": "Ziravorlar", "group": "food", "section": "YORMA_DON"}, {"key": "nes cafe", "label": "Choy va kofe", "group": "food", "section": "ICHIMLIK"}, {"key": "papia", "label": "Gigiyena", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "lody", "label": "Gigiyena", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "tifal", "label": "Ro'zg'or buyumlari", "group": "excluded", "section": null}, {"key": "ayuba", "label": "Elektronika", "group": "excluded", "section": null}, {"key": "pulit", "label": "Ro'zg'or buyumlari", "group": "excluded", "section": null}, {"key": "milenium", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "musafo", "label": "Ichimliklar", "group": "food", "section": "ICHIMLIK"}, {"key": "lactel", "label": "Sut mahsulotlari", "group": "food", "section": "SUT_TUXUM"}, {"key": "bonduele", "label": "Konservalar", "group": "food", "section": "YORMA_DON"}, {"key": "samyang", "label": "Tez tayyor ovqatlar", "group": "food", "section": "YORMA_DON"}, {"key": "rolton", "label": "Tez tayyor ovqatlar", "group": "food", "section": "YORMA_DON"}, {"key": "nutrilak", "label": "Bolalar ovqati", "group": "food", "section": "YORMA_DON"}, {"key": "hugies", "label": "Bolalar gigiyenasi", "group": "household", "section": "MAISHIY_KIMYO"}, {"key": "hoco", "label": "Elektronika", "group": "excluded", "section": null}, {"key": "borofone", "label": "Elektronika", "group": "excluded", "section": null}, {"key": "samsung", "label": "Elektronika", "group": "excluded", "section": null}, {"key": "zinura", "label": "O'simlik yog'i", "group": "food", "section": "YORMA_DON"}, {"key": "olivia", "label": "O'simlik yog'i", "group": "food", "section": "YORMA_DON"}, {"key": "afrosiob", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "arfa", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "serin", "label": "Shirinliklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "cirs", "label": "Quruq meva, yong'oq va gazaklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "djin", "label": "Quruq meva, yong'oq va gazaklar", "group": "food", "section": "SHIRINLIK_GAZAK"}, {"key": "jek", "label": "Quruq meva, yong'oq va gazaklar", "group": "food", "section": "SHIRINLIK_GAZAK"}];

/** Extra brand spellings: [brand, other spellings]. */
export const IMPORT_BRANDS: Array<[string, string[]]> = [["Coca-Cola", ["coca cola", "coca-cola", "кока кола", "кока-кола", "coka cola", "cocacola"]], ["Pepsi", ["пепси"]], ["Fanta", ["фанта"]], ["Sprite", ["спрайт"]], ["Mirinda", ["миринда"]], ["7Up", ["7 up", "7-up"]], ["Fuse Tea", ["fuse tea", "fuse", "фьюз", "fusetea"]], ["Lipton", ["липтон"]], ["Flash", ["флеш", "флэш"]], ["Big Bear", ["big bear", "бигбеар", "биг беар"]], ["Dizzy", ["dizy", "диззи"]], ["Red Bull", ["red bull", "редбул", "ред булл"]], ["Adrenaline Rush", ["adrenaline rush", "adrenalin"]], ["A'SU", ["a su", "asu", "a'su"]], ["T-SU", ["t su", "t-su"]], ["Hydrolife", ["hydrolife", "гидролайф"]], ["Borjomi", ["боржоми"]], ["Chernogolovka", ["черноголовка", "chernogolovka"]], ["Musaffo", ["мусаффо", "musafo"]], ["Pro100sok", ["pro100sok", "pro100 sok"]], ["Da Da", ["da da", "дада"]], ["Bonaqua", ["бонаква", "bonakva"]], ["Snickers", ["сникерс", "snikers", "snikers", "snickers", "sniker", "snkers", "сникерс"]], ["Mars", ["марс"]], ["Twix", ["твикс", "tviks"]], ["Bounty", ["баунти", "baunti"]], ["KitKat", ["kit kat", "kitkat", "киткат", "кит кат"]], ["Milka", ["милка"]], ["Alpen Gold", ["alpen gold", "альпен гольд", "алпен голд"]], ["Kinder", ["киндер"]], ["Raffaello", ["raffaelo", "rafaelo", "raffaello", "рафаэлло", "рафаелло"]], ["Ferrero Rocher", ["ferrero rocher", "ферреро роше"]], ["Nutella", ["нутелла", "nutela"]], ["Chocotella", ["chocotella", "шокотелла"]], ["Haribo", ["харибо"]], ["Mentos", ["ментос"]], ["Skittles", ["скиттлес", "skitles", "skittles"]], ["M&M's", ["m&m's", "m&m", "mms", "m&ms", "эм энд эмс"]], ["Chupa Chups", ["chupa chups", "чупа чупс"]], ["Orbit", ["орбит"]], ["Dirol", ["дирол"]], ["Bebeto", ["бебето"]], ["Oreo", ["орео"]], ["Ulker", ["улкер", "ülker"]], ["Albeni", ["албени", "альбени"]], ["Biskrem", ["бискрем"]], ["Halley", ["haley", "halley", "халлей", "хаЛлей"]], ["Krember", ["крембер"]], ["Mikado", ["микадо"]], ["Yashkino", ["яшкино", "yashkino", "jashkino"]], ["Lotus Biscoff", ["lotus biscoff", "лотус бискофф"]], ["Maheev", ["махеевъ", "махеев", "maheev", "mahеev", "тм махеевъ"]], ["Milter", ["milter", "millter", "милтер"]], ["Sloboda", ["слобода"]], ["Tanho", ["танхо"]], ["Heinz", ["хайнц"]], ["Nestle", ["нестле", "нестлe"]], ["Nescafe", ["нескафе", "nesсafe"]], ["Jacobs", ["якобс", "yakobs", "jakobs"]], ["MacCoffee", ["maccoffee", "макcoffee", "mac coffee", "маккофе", "макофе", "macofi"]], ["Ahmad Tea", ["ahmad tea", "ахмад", "ahmad", "axmad"]], ["Akbar", ["акбар"]], ["Richard", ["ричард"]], ["Greenfield", ["гринфилд", "green field"]], ["Danone", ["данон"]], ["Prostokvashino", ["простоквашино"]], ["Hochland", ["хохланд", "hohland", "hochland"]], ["President", ["президент"]], ["Lactel", ["лактель", "лактел"]], ["Rash Milk", ["рашмилк", "rashmilk", "rash milk", "раш милк"]], ["PureMilky", ["puremilky", "pure milky"]], ["Pure-Milk", ["pure milk"]], ["Doren", ["дорен"]], ["Nutrilak", ["нутрилак"]], ["Nutrilon", ["нутрилон"]], ["Nestogen", ["нестожен", "нестоген"]], ["Malyutka", ["малютка"]], ["NAN", ["nan", "нан"]], ["Samyang", ["самьянг", "самянг"]], ["Rollton", ["роллтон", "rolton"]], ["Doshirak", ["доширак"]], ["Big Bon", ["big bon", "биг бон"]], ["Nongshim", ["нонгшим", "ноншим"]], ["Lay's", ["lays", "lay's", "leys", "лейс", "лэйс"]], ["Pringles", ["принглс"]], ["Cheers", ["чирс", "cheers", "chirs"]], ["Bonduelle", ["bonduele", "бондюэль", "бондюель", "bonduelle"]], ["Makfa", ["макфа"]], ["Foodmaxx", ["foodmaxx", "фудмакс"]], ["Huggies", ["хаггис", "хаггиес", "huggies", "hugies", "xaggis"]], ["Pampers", ["памперс"]], ["Libero", ["либеро"]], ["Molfix", ["молфикс"]], ["Bella", ["белла"]], ["Kotex", ["котекс"]], ["Always", ["олвейс"]], ["Johnson's Baby", ["жонсон", "джонсон", "johnson's", "johnsons", "jonson"]], ["Elma", ["элма", "эльма"]], ["Aist", ["аист"]], ["Zewa", ["зева"]], ["Colgate", ["колгейт", "colgat", "колгате"]], ["Blend-a-med", ["blend a med", "бленд а мед", "blendamed"]], ["Splat", ["сплат"]], ["Nivea", ["нивея", "нивеа"]], ["Dove", ["дав"]], ["Garnier", ["гарньер", "garner"]], ["Head & Shoulders", ["head shoulders", "head & shoulders", "хед энд шолдерс", "head soulders"]], ["Clear", ["клир"]], ["Kerasys", ["керасис"]], ["L'Oreal", ["loreal", "лореаль"]], ["Elseve", ["эльсев"]], ["Chistaya Liniya", ["чистая линия"]], ["Pantene", ["пантин", "пантене"]], ["Persil", ["персил"]], ["Ariel", ["ариель", "ариэль"]], ["Tide", ["тайд"]], ["Mif", ["миф"]], ["Fairy", ["фейри", "фери"]], ["Domestos", ["доместос"]], ["Sanfor", ["санфор"]], ["Grass", ["грасс", "gras"]], ["Bref", ["бреф"]], ["Vim", ["вим"]], ["Sunlight", ["санлайт", "sanlayt"]], ["Comfort", ["комфорт"]], ["Lenor", ["ленор"]], ["Mey Fu", ["мэй фу", "мей фу", "mey fu"]], ["ChisTin", ["чистин", "chistin"]], ["Krot", ["крот"]], ["Pemolux", ["пемолюкс"]], ["Raptor", ["раптор"]], ["Samsung", ["самсунг"]], ["Hoco", ["хоко"]], ["Borofone", ["борофон"]], ["Energizer", ["энерджайзер"]], ["Svitlogorye", ["свитлогорье", "svitlogore", "svitlogorie"]], ["Saber", ["сабер"]], ["Kent", ["кент"]], ["Jovi", ["джови"]], ["Element", ["элемент"]], ["Mulatto", ["мулатто"]], ["Lacte", ["лакте"]], ["Millennium", ["миллениум", "милленниум", "milenium"]], ["Bic", ["бик"]], ["Staff", ["стафф"]], ["Erich Krause", ["erich krause", "эрих краузе"]]];

/** Common misspellings: [importKey of the wrong word, Latin form, Cyrillic form]. */
export const SPELLING_FIXES: Array<[string, string, string]> = [["rukla", "rukola", "рукола"], ["rukola", "rukola", "рукола"], ["pistalet", "pistolet", "пистолет"], ["dinazavr", "dinozavr", "динозавр"], ["sokolat", "shokolad", "шоколад"], ["sokolad", "shokolad", "шоколад"], ["cokolate", "chocolate", "chocolate"], ["maonez", "mayonez", "майонез"], ["maoneza", "mayonez", "майонез"], ["mayonez", "mayonez", "майонез"], ["morojnoe", "morojenoe", "мороженое"], ["marojna", "morojenoe", "мороженое"], ["morojna", "morojenoe", "мороженое"], ["marojenoe", "morojenoe", "мороженое"], ["blaknot", "bloknot", "блокнот"], ["gorcitca", "gorchitsa", "горчица"], ["gorcica", "gorchitsa", "горчица"], ["ketcup", "ketchup", "кетчуп"], ["pecene", "pechenye", "печенье"], ["pecenya", "pechenye", "печенье"], ["pecenye", "pechenye", "печенье"], ["peceni", "pechenye", "печенье"], ["velosiped", "velosiped", "велосипед"], ["samalot", "samolyot", "самолёт"], ["samolot", "samolyot", "самолёт"], ["naturalniy", "naturalniy", "натуральный"], ["kogoz", "qog'oz", "қоғоз"], ["kelay", "kley", "клей"], ["stiraniya", "stiraniya", "стирания"], ["mosina", "moshina", "мошина"], ["masinka", "mashinka", "машинка"], ["semika", "semechka", "семечка"], ["semicka", "semechka", "семечка"], ["simcotka", "shimchotka", "шимчотка"], ["dasmol", "dazmol", "дазмол"], ["samalaot", "samolyot", "самолёт"], ["pasuda", "posuda", "посуда"], ["detiski", "detskiy", "детский"], ["detskiy", "detskiy", "детский"], ["oyincok", "o'yinchoq", "ўйинчоқ"], ["uencok", "o'yinchoq", "ўйинчоқ"], ["nausnik", "naushnik", "наушник"], ["navusni", "naushnik", "наушник"], ["nausni", "naushnik", "наушник"], ["zaprafka", "zapravka", "заправка"], ["britya", "britva", "бритва"], ["sgusenoe", "sgushchonnoe", "сгущённое"], ["tusonka", "tushonka", "тушонка"], ["cucvara", "chuchvara", "чучвара"], ["muzikalni", "muzikalniy", "музыкальный"], ["lazir", "lazer", "лазер"], ["pufak", "pufak", "пуфак"], ["strujkasi", "struzhkasi", "стружкаси"], ["orginal", "original", "оригинал"], ["kopenhacen", "Copenhagen", "Copenhagen"], ["copenhacen", "Copenhagen", "Copenhagen"]];

/** Words that make two otherwise equal names different products (flavour, colour, gender, variant numbers). */
export const VARIANT_WORDS: string[] = ["gold", "duo", "cafeine", "caffeine", "kofein", "kofeinsiz", "kofeina", "1", "2", "3", "4", "5", "6", "7", "8", "acik", "americano", "ananas", "anor", "apelsin", "apelsinoviy", "arabika", "asorti", "banan", "bananli", "brusnicnoe", "brusnika", "cernika", "devoka", "ekzotik", "espreso", "gilos", "golden", "grusa", "kapucino", "karamel", "kivi", "kiz", "kizil", "klubnika", "klukva", "kokos", "kora", "kulupnay", "kulupnayli", "late", "lavanda", "light", "limon", "limoniy", "limonli", "lite", "malcik", "malina", "mango", "mentol", "mohito", "moito", "myata", "nok", "ogil", "ok", "olca", "olcali", "olma", "olmali", "ongok", "orik", "persik", "roza", "saftoli", "saftolili", "sliviocni", "sliviocniy", "smorodina", "sokolad", "sokoladli", "sor", "sutli", "svetliy", "temniy", "tropik", "tuzlangan", "tuzlanmagan", "tuzli", "tvorogli", "uzum", "vanil", "visnevi", "visnya", "yabloko", "yalpiz", "yasil", "zero"];

/** Words that change what a product is for (shower sponge vs sponge, kids vs adult). */
export const PURPOSE_WORDS: string[] = ["aol", "kizlar", "ogil", "ogilar", "devocek", "malcikov", "jenskiy", "jenskoy", "jenskaya", "mujskoy", "mujskiy", "mujskaya", "erkaklar", "avto", "baby", "balzam", "big", "bolalar", "dekaya", "dekiy", "dus", "dusa", "erkak", "gel", "idis", "jen", "jidkiy", "kapsula", "kata", "kicik", "kids", "kir", "kol", "kondicioner", "krem", "kuhnya", "kuruk", "mahi", "maksi", "masina", "men", "mini", "muj", "nam", "obuv", "orta", "oshona", "oyna", "parasok", "pol", "porosok", "posuda", "poyabzal", "ruk", "salfetka", "sampun", "smal", "soc", "sovun", "sprey", "suyuk", "tabletka", "tana", "tis", "uk", "vana", "vanaga", "vomen", "yuz"];

/** Packaging and description words that don't change the product. */
export const DESCRIPTION_WORDS: string[] = ["icimliklar", "tarkibli", "mineral", "sirin", "vitamin", "vitaminli", "c", "aluminiy", "alyumin", "alyuminiy", "banka", "butilka", "cay", "cistyasci", "clasic", "coy", "dlya", "dona", "energetik", "flakon", "gazlangan", "gazlanmagan", "icimlik", "karton", "katik", "kefir", "ketcup", "kg", "kgli", "klasik", "kofe", "konfet", "kuti", "li", "maonez", "metal", "moloko", "morojenoe", "moyusci", "napitok", "nev", "ogurt", "original", "pak", "paket", "pasta", "pecene", "pet", "pislok", "plastik", "plastmasa", "plombir", "polietilen", "polipropilen", "salfetki", "sarbat", "sir", "smetana", "sok", "sokolad", "sredstvo", "st", "stakan", "sut", "suv", "tali", "tami", "tamli", "tetra", "tovar", "vafli", "vlajnie", "vlajniy", "zubnaya"];

/** Words ignored when comparing names. */
export const FILLER_WORDS: string[] = ["b", "bilan", "dlya", "dona", "fr", "g", "gr", "i", "j", "kg", "l", "li", "lik", "ml", "na", "ov", "s", "sht", "tali", "ucun", "v", "va"];
// "ov" / "fr": a till's section mark in front of produce ("OV. KAPUSTA", "FR. OLMA" = ovoshi / frukti)

/**
 * Flavour words in Uzbek, Russian and English that mean the same flavour:
 * [one form, other spellings]. Two names with the same flavour in different
 * words are one product; different flavours are different products.
 */
export const FLAVOR_SYNONYMS: Record<string, string[]> = {
  apelsin: ["orange", "апельсин", "apelsinli", "апельсинли", "апельсиновый", "апельсиновая", "apelsinoviy", "оранж"],
  limon: ["lemon", "лимон", "limonli", "лимонли", "лимонный", "лимонная", "limoniy"],
  uzum: ["grape", "узум", "uzumli", "узумли", "виноград", "виноградный", "виноградная", "vinograd"],
  anor: ["pomegranate", "анор", "anorli", "анорли", "гранат", "гранатовый", "гранатовая"],
  saftoli: ["peach", "персик", "persik", "персиковый", "персиковая", "шафтоли", "saftolili", "шафтолили"],
  kulupnay: ["strawberry", "клубника", "klubnika", "клубничный", "клубничная", "қулупнай", "kulupnayli", "қулупнайли", "земляника"],
  olma: ["apple", "олма", "olmali", "олмали", "яблоко", "yabloko", "яблочный", "яблочная"],
  nok: ["pear", "нок", "nokli", "нокли", "груша", "grusha", "грушевый", "грушевая"],
  dyushes: ["дюшес", "duchess", "dushes"],
  olcha: ["cherry", "олча", "olchali", "олчали", "вишня", "vishnya", "вишневый", "вишнёвый", "вишневая"],
  gilos: ["гилос", "черешня", "chereshnya", "gilosli"],
  malina: ["raspberry", "малина", "малиновый", "малиновая", "malinali"],
  mango: ["манго", "mangoli"],
  ananas: ["pineapple", "ананас", "ananasli", "ананасовый", "ананасовая"],
  banan: ["banana", "банан", "bananli", "бананли", "банановый", "банановая"],
  kokos: ["coconut", "кокос", "kokosli", "кокосовый", "кокосовая"],
  kivi: ["kiwi", "киви"],
  tarvuz: ["watermelon", "тарвуз", "арбуз", "arbuz", "арбузный"],
  qovun: ["melon", "қовун", "дыня", "dynya", "дынный"],
  vanil: ["vanilla", "ваниль", "vanilli", "ванилли", "ванильный", "ванильная"],
  yalpiz: ["mint", "мята", "myata", "ялпиз", "yalpizli", "мятный"],
  karamel: ["caramel", "карамель", "karamelli", "карамельный"],
  laym: ["lime", "лайм"],
  kok: ["ko'k", "кўк", "green", "зелёный", "зеленый", "zeleniy"],
  kora: ["қора", "black", "черный", "чёрный", "cerniy"],
  oq: ["оқ", "white", "белый", "белая", "beliy"],
  orik: ["apricot", "ўрик", "урик", "o'rik", "o'rikli", "ўрикли", "урикли", "абрикос", "абрикосовый", "абрикосовая"],
  zero: ["shakarsiz", "шакарсиз", "diet", "sugarfree", "зеро"],
  light: ["lite", "лайт", "layt"],
};

/**
 * Package kinds. A plastic bottle, a glass bottle and a can of the same drink
 * are different products. "Banka" and "butilka" alone don't say the kind
 * (a jar can be glass, a bottle plastic or glass), so they are not here.
 */
export const PACKAGE_WORDS: Record<string, string[]> = {
  pet: ["pet", "пэт", "пет", "plastik", "пластик", "plastmassa", "пластмасса", "пластиковая", "пластиковой"],
  glass: ["shisha", "шиша", "shishali", "шишали", "стекло", "стеклянная", "стеклянной", "steklo", "glass"],
  can: ["aluminiy", "алюминий", "alyuminiy", "alyumin", "алюминиевая", "temir", "темир", "tunuka", "тунука", "tunka", "тунка", "жестяная", "can"],
  carton: ["tetra", "тетра", "tetrapak", "тетрапак"],
};

/**
 * Containers named by a noun: "butilka", "banka", "stakan", "paket"… They say
 * less than PACKAGE_WORDS: "butilka" alone is plastic or glass, so it is its
 * own kind ("bottle") and never equal to "pet" or "glass"; "banka" on a drink
 * is the tin can. Said on one name only, such a word is no difference (the
 * owner's rule: "Coca-Cola 0,5 L" = "Coca-Cola, PET butilka 0,5 L"); both
 * names saying different ones go to a person. A noun at the start of a name
 * is the product itself ("Paket mayka", "Stakan bir martalik"), not its pack.
 */
export const PACKAGE_NOUNS: Record<string, string[]> = {
  bottle: ["butilka", "бутилка", "бутылка", "butilkali", "бутилкали", "but", "бут"],
  can: ["banka", "банка", "bank", "банк", "bankali", "банкали", "banish", "баниш"],
  cup: ["stakan", "стакан", "stakanli", "стаканли"],
  bag: ["paket", "пакет", "paketli", "пакетли"],
  pack: ["pachka", "пачка", "pachkali", "пачкали"],
  box: ["karobka", "коробка", "korobka", "карабка", "karobkali", "коробкали", "quti", "қути", "кути"],
  vacuum: ["vakum", "vakuum", "вакуум", "vakumli", "vakuumli", "вакуумли", "вакуумная", "вакуумной"],
};

/** The flavour a brand's plain product has ("Fanta" = orange). */
export const BRAND_DEFAULT_FLAVOR: Record<string, string> = {
  fanta: "apelsin",
  mirinda: "apelsin",
};

/**
 * What the product is, when a brand sells several kinds in one size ("Bliss"
 * juice and "Bliss" tea). These words alone don't separate two names, but two
 * different ones do. [one form, other spellings]
 */
export const PRODUCT_KIND_WORDS: Record<string, string[]> = {
  choy: ["чой", "чай", "cay", "coy", "tea"],
  sok: ["сок", "sharbat", "шарбат", "sharbati", "шарбати", "sharbatlari", "шарбатлари", "sharbatli", "шарбатли", "juice", "nektar", "нектар"],
  suv: ["сув", "вода", "voda", "water"],
  kofe: ["кофе", "qahva", "қаҳва", "coffee"],
  sut: ["сут", "молоко", "moloko", "milk"],
  kefir: ["кефир"],
  qatiq: ["қатиқ", "katik"],
  smetana: ["сметана"],
  yogurt: ["йогурт", "ogurt", "йўгурт"],
};

/**
 * Produce and staple foods named in Uzbek, Russian or a local spelling: one
 * thing, many words ("ukrop" = "shivit" = "ikrop"). [Uzbek form, other words]
 * Only pairs that always mean the same thing go here; a word that can mean two
 * things (smetana / qaymoq, no'xat / goroh) stays out, because two names that
 * share a form here are taken as the same product when everything else agrees.
 */
export const PRODUCE_SYNONYMS: Record<string, string[]> = {
  pomidor: ["pamidor", "помидор", "помидоры", "памидор", "pomidori", "pamidori", "tomat", "томат", "томаты", "tomati"],
  pushti: ["розовый", "розовые", "rozoviy", "roziviy", "rozovi", "rozivi", "rozovie", "пушти"],
  bodring: ["bodiring", "огурец", "огурцы", "ogurets", "ogurec", "ogurci", "ogursi", "бодринг"],
  kartoshka: ["картошка", "картофель", "kartofel", "kartovka", "kartoska", "kartowka"],
  piyoz: ["лук", "luk", "piyez", "пиёз"],
  sabzi: ["морковь", "morkov", "морковка", "morkovka", "сабзи"],
  shivit: ["укроп", "ukrop", "ikrop", "икроп", "ukrob", "шивит"],
  kashnich: ["кинза", "kinza", "кашнич", "oshko'k", "oshkok", "oshkuk", "ошкўк", "ошкук", "kashnch"],
  rayhon: ["базилик", "bazilik", "райхон", "rayxon", "reyhon", "reyxon"],
  karam: ["капуста", "kapusta", "карам"],
  sarimsoq: ["чеснок", "chesnok", "chisnok", "чеснок", "саримсоқ"],
  qalampir: ["перец", "perets", "perec", "қалампир"],
  qizilcha: ["свекла", "свёкла", "svekla", "sveklo", "lavlagi", "лавлаги", "қизилча"],
  baqlajon: ["баклажан", "baklajan", "baklajon", "бақлажон"],
  qovoq: ["тыква", "tikva", "қовоқ"],
  turp: ["редька", "redka", "турп"],
  ismaloq: ["шпинат", "shpinat", "исмалоқ"],
  zanjabil: ["имбирь", "imbir", "имбир", "занжабил"],
  rukola: ["рукола", "rukla", "rukkola"],
  aysberg: ["айсберг", "aysberg"],
  brokkoli: ["брокколи", "brokoli", "brokkoli"],
  selderey: ["сельдерей", "selder", "selderey", "сельдер"],
  petrushka: ["петрушка"],
  rediska: ["редиска", "redis"],
  mandarin: ["мандарин"],
  greypfrut: ["грейпфрут", "грейфрут", "greyfrut", "grapefruit", "greypfrukt"],
  pomelo: ["помело", "памелло", "pamelo", "pamella", "pamello"],
  anjir: ["инжир", "injir", "анжир"],
  behi: ["айва", "ayva", "bexi", "беҳи"],
  avokado: ["авокадо", "avakado"],
  tuxum: ["яйцо", "яйца", "yaytso", "yayco", "tuhum", "тухум"],
  guruch: ["рис", "ris", "гуруч"],
  non: ["хлеб", "xleb", "hleb", "нон"],
  "go'sht": ["мясо", "myaso", "гўшт"],
  tovuq: ["курица", "kuritsa", "kurica", "товуқ"],
};

/**
 * Till misspellings of one word that are too far apart for the spelling
 * likeness to pair them ("Ayzberk" / "Aysberg", "Bruklin" / "Brokkoli",
 * "Prostakvasha" / "Prostokvashino", "Duppi" / "Doppi"). Used only for
 * matching, and a pair joined through this list (or through a one-letter
 * slip, see autoMatch.ts) goes to the review list, never straight to one card.
 * [the word, its misspellings]
 */
export const MATCH_SPELLINGS: Record<string, string[]> = {
  aysberg: ["ayzberg", "ayzberk", "aysberk", "ayzberik"],
  brokkoli: ["broklen", "bruklin", "broklin", "brokli", "brokolli"],
  // only the "a" slip: "prostokvasha" itself is the plain soured-milk product, not the brand
  prostokvashino: ["prostakvasha", "prostakvashino", "простаквашино"],
  doppi: ["duppi", "dupi"],
};

/** Herbs: with one of these, "zelen" / "ko'kat" (greens) only repeats what the name says. */
export const HERB_WORDS: string[] = ["shivit", "kashnich", "rayhon", "petrushka", "ismaloq", "rukola", "selderey", "jusay"];

/**
 * Checked first, before IMPORT_RULES: products whose name says plainly what
 * they are, but which the general rules used to put among drinks (a cocoa
 * powder, an air freshener in a "PET flakon", a thermos, cooking oil in a
 * bottle). Patterns run on importKey() of the name.
 */
export const PRIORITY_RULES: ImportRule[] = [
  { label: "Maishiy kimyo", group: "household", section: "MAISHIY_KIMYO", pattern: "(?<![a-z])(idis yuvis|oyna tozala|havo tozala|osvejitel|iki kavatli|pet flakon)" },
  { label: "Gigiyena", group: "household", section: "GIGIYENA", pattern: "(?<![a-z])(sampun|sovun|tis pasta|atir\\b|dezodorant|comilis|okartiruv|soclar|teri ucun)" },
  { label: "Sut mahsulotlari", group: "food", section: "SUT_TUXUM", pattern: "^(?!.*mogu)(?:.*(?<![a-z]))(ogurt|ermigurt|alpenland|suhie slivk|slivki suh|kuruk krem|sutim sut)" },
  { label: "Shirinliklar", group: "food", section: "SHIRINLIK_GAZAK", pattern: "(?<![a-z])(sakic|popkorn|poncik|vafli|vafel|marmelad|pecene|pecenye|cukie|rosen\\b|skitles|muzkaymok|kruasan|biskrem|lindt|duplo|krendel|sokoladna\\S* pasta|pista\\b)" },
  { label: "Non mahsulotlari", group: "food", section: "NON", pattern: "(?<![a-z])(bulocka)" },
  { label: "Baliq va dengiz mahsulotlari", group: "food", section: "GOSHT_KOLBASA", pattern: "(?<![a-z])(sprot)" },
  { label: "O'simlik yog'i", group: "food", section: "YORMA_DON", pattern: "(?<![a-z])(osimlik yog|pahta yog|kungaboar|olio\\b|rafinir|dezodor|maslo\\b)" },
  { label: "Sous va mayonez", group: "food", section: "YORMA_DON", pattern: "(?<![a-z])(sous\\b|sousi\\b|sirka|uksus)" },
  { label: "Konservalar", group: "food", section: "YORMA_DON", pattern: "(?<![a-z])(tomat|pomidor|bodring|juhori|marinad|sampinon|kozikorin|veseka)" },
  { label: "Yorma, un va makaron", group: "food", section: "YORMA_DON", pattern: "(?<![a-z])(tayor nonusta|tayyor nonusta|sarcalar|soda,? kukun)" },
  { label: "Ichimliklar", group: "food", section: "ICHIMLIK", pattern: "(?<![a-z])(icimlik|napitok|gazlangan|limonad)" },
  { label: "Kakao kukuni", group: "food", section: "YORMA_DON", pattern: "^(?!.*(nesk|hrutk|tez eri))(.*(?<![a-z])(kakao poros|kakao kukun)|[a-z ]*kakao( [0-9.,]+ g)?$)" },
];
