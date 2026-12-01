-- Idempotently append the 18 catalog positions requested on 2026-12-01.
-- Existing D1 products, including administrator-edited matching rows, are preserved.
-- Each statement is independently retry-safe and increments the document version only on change.

-- Fail closed before any catalog write. Without this guard, a missing or corrupt
-- products document would turn every UPDATE below into a no-op while Wrangler
-- could still mark the migration as applied.
CREATE TABLE requested_products_20261201_guard (
  valid INTEGER NOT NULL CHECK (valid = 1)
);
INSERT INTO requested_products_20261201_guard(valid)
SELECT CASE
  WHEN COUNT(*) = 1
   AND MIN(json_valid(content)) = 1
   AND MIN(CASE
     WHEN json_valid(content) THEN CASE WHEN json_type(content) = 'array' THEN 1 ELSE 0 END
     ELSE 0
   END) = 1
  THEN 1 ELSE 0
END
FROM shop_documents
WHERE pathname = 'data/products.json';
DROP TABLE requested_products_20261201_guard;

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_dermafirm_001","slug":"dermafirm-rx-melavita-c-exosome-cream-50","name":"Dermafirm RX Melavita-C Exosome Cream — освітлювальний крем","brand":"Dermafirm","sku":"00-0093811","subcategory_slugs":["cream"],"product_line":"RX","price":3870,"size":"50 мл","image_url":"https://dermafirm.com.ua/content/images/30/597x600l80mc0/osvitliuiuchyi-krem-rx-melavita-c-exosome-cream-50ml-52702926834382.webp","short_description":"Освітлювальний крем з екзосомами, стабілізованим вітаміном C і ніацинамідом.","description":"Крем для шкіри з нерівним тоном, пігментацією та слідами постакне. Допомагає вирівняти тон, підтримує антиоксидантний захист і тривале зволоження без липкого або жирного фінішу.","how_to_use":"Нанесіть невелику кількість після тонізації, рівномірно розподіліть і легко поплескайте до вбирання. Використовуйте вранці та ввечері.","key_ingredients":["Makino Exosome™","Melavita-C™ Liposome","ніацинамід","вітамін C"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Освітлювальний крем з екзосомами, стабілізованим вітаміном C і ніацинамідом.","hover_text":"50 мл","inci":null,"seo_title":"Dermafirm RX Melavita-C Exosome Cream — освітлювальний крем — купити в RESET Clinic","seo_description":"Dermafirm RX Melavita-C Exosome Cream — освітлювальний крем, 50 мл. Професійний догляд у RESET Clinic.","seo_keywords":["Dermafirm","RX","Dermafirm RX Melavita-C Exosome Cream"],"featured":false,"sort_order":280,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'dermafirm-rx-melavita-c-exosome-cream-50'
       OR json_extract(value, '$.id') = 'requested_20261201_dermafirm_001'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_dermafirm_002","slug":"dermafirm-peptology-boosting-cream-pdrn-50","name":"Dermafirm Peptology Boosting Cream PDRN — крем-бустер з PDRN","brand":"Dermafirm","sku":null,"subcategory_slugs":["cream"],"product_line":"Peptology","price":2100,"size":"50 мл","image_url":"https://ncosmetics.com.ua/content/images/41/418x600l80mc0/61037220465935.webp","short_description":"Антивіковий крем-бустер з PDRN-4D™ 1% і ліфтинг-пептидами.","description":"Крем-бустер для шкіри зі зниженими пружністю та тонусом. Комплекс PDRN-4D™ і пептидів підтримує відновлення, допомагає розгладити мікрорельєф, а пантенол та ектоїн зміцнюють захисний бар’єр.","how_to_use":"Нанесіть після сироватки на очищену шкіру обличчя. Розподіліть масажними рухами вранці та ввечері; вранці завершіть догляд SPF.","key_ingredients":["PDRN-4D™ 1%","Sodium DNA","Acetyl Hexapeptide-8","ектоїн","пантенол"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Антивіковий крем-бустер з PDRN-4D™ 1% і ліфтинг-пептидами.","hover_text":"50 мл","inci":null,"seo_title":"Dermafirm Peptology Boosting Cream PDRN — крем-бустер з PDRN — купити в RESET Clinic","seo_description":"Dermafirm Peptology Boosting Cream PDRN — крем-бустер з PDRN, 50 мл. Професійний догляд у RESET Clinic.","seo_keywords":["Dermafirm","Peptology","Dermafirm Peptology Boosting Cream PDRN"],"featured":false,"sort_order":281,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'dermafirm-peptology-boosting-cream-pdrn-50'
       OR json_extract(value, '$.id') = 'requested_20261201_dermafirm_002'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_dermafirm_003","slug":"dermafirm-rx-hydra-exosome-toner-200","name":"Dermafirm RX Hydra Exosome Toner — зволожувальний тонер","brand":"Dermafirm","sku":"00-00000680","subcategory_slugs":["toning"],"product_line":"RX","price":2580,"size":"200 мл","image_url":"https://dermafirm.com.ua/content/images/47/600x600l80mc0/50080639075117.webp","short_description":"Зволожувальний тонер з екзосомами лотосу та комплексом для підтримки бар’єра.","description":"Тонер для сухої, зневодненої та чутливої шкіри, зокрема після процедур. Поєднання екзосом, церамідів, холестеролу, пантенолу й гіалуронової кислоти допомагає зменшити сухість і реактивність.","how_to_use":"Нанесіть долонями або ватним диском на очищене обличчя та розподіліть до повного вбирання. Використовуйте вранці та ввечері.","key_ingredients":["екзосоми лотосу","Ceramide NP","пантенол","ніацинамід","гіалуронова кислота"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Зволожувальний тонер з екзосомами лотосу та комплексом для підтримки бар’єра.","hover_text":"200 мл","inci":null,"seo_title":"Dermafirm RX Hydra Exosome Toner — зволожувальний тонер — купити в RESET Clinic","seo_description":"Dermafirm RX Hydra Exosome Toner — зволожувальний тонер, 200 мл. Професійний догляд у RESET Clinic.","seo_keywords":["Dermafirm","RX","Dermafirm RX Hydra Exosome Toner"],"featured":false,"sort_order":282,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'dermafirm-rx-hydra-exosome-toner-200'
       OR json_extract(value, '$.id') = 'requested_20261201_dermafirm_003'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_sensilis_001","slug":"sensilis-skin-glow-pearl-30","name":"Sensilis Skin Glow Pearl — хайлайтер для сяйва шкіри","brand":"Sensilis","sku":"2323","subcategory_slugs":[],"product_line":"Skin Glow","price":1493.5,"size":"30 мл","image_url":"https://sensilis.ua/uploaded/products/SKINGLOWPEARL_PDR.webp","short_description":"Доглядовий хайлайтер з ультрадрібними перламутровими частинками.","description":"Хайлайтер для чутливої шкіри, що створює рівне зволожене сяйво. Ніацинамід допомагає освітлити тон, гіалуронова кислота підтримує зволоження, а пантенол заспокоює.","how_to_use":"Нанесіть до макіяжу для делікатного сяйва або поверх макіяжу на вилиці, перенісся, зону під бровами та підборіддя. Розтушуйте пальцем.","key_ingredients":["ніацинамід","гіалуронова кислота","пантенол"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Доглядовий хайлайтер з ультрадрібними перламутровими частинками.","hover_text":"30 мл","inci":null,"seo_title":"Sensilis Skin Glow Pearl — хайлайтер для сяйва шкіри — купити в RESET Clinic","seo_description":"Sensilis Skin Glow Pearl — хайлайтер для сяйва шкіри, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["Sensilis","Skin Glow","Sensilis Skin Glow Pearl"],"featured":false,"sort_order":283,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'sensilis-skin-glow-pearl-30'
       OR json_extract(value, '$.id') = 'requested_20261201_sensilis_001'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_sensilis_002","slug":"sensilis-origin-pro-egf5-serum-30","name":"Sensilis Origin Pro EGF5 Serum — регенерувальна сироватка","brand":"Sensilis","sku":"D3001L170","subcategory_slugs":["serums"],"product_line":"Origin Pro","price":5404,"size":"30 мл","image_url":"https://sensilis.com.ua/image/cache/catalog/products/Products/Origin%20Pro/Origin-Pro-EGF5-Serum/01-750x1000.png","short_description":"Сироватка з екстрактами рослинних стовбурових клітин і пептидами.","description":"Інтенсивна сироватка для шкіри з ознаками старіння. Формула підтримує природні процеси регенерації, допомагає зміцнити шкіру, підвищити її пружність і покращити рівень зволоження.","how_to_use":"Нанесіть 2–5 крапель на суху очищену шкіру вранці або ввечері, розподіліть масажними рухами, уникаючи зони навколо очей.","key_ingredients":["рослинні стовбурові клітини","EGF-пептиди","гіалуронат натрію","пантенол"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Сироватка з екстрактами рослинних стовбурових клітин і пептидами.","hover_text":"30 мл","inci":"Aqua (Water); Glycerin; Isononyl Isononanoate; Propylene Glycol; Caprylic/Capric Triglyceride; Cyclopentasiloxane; Butylene Glycol; Isostearyl Alcohol; Nylon-6/12; Butylene Glycol Cocoate; Cetyl Ricinoleate; Dimethicone; Tocopheryl Acetate; Panthenol; Avena Sativa (Oat) Kernel Extract; Xanthan Gum; Acrylates/C10-30 Alkyl Acrylate Crosspolymer; Prunus Armeniaca Fruit Extract; Isomalt; Alumina; Ethylcellulose; Trisodium EDTA; Malus Domestica Fruit Cell Culture Extract; Ginkgo Biloba Leaf Extract; Sodium Hydroxide; Phenoxyethanol; PEG-8; Sodium Hyaluronate; Lecithin; Acetyl Glutamine; Sodium Benzoate; Potassium Sorbate; Ethylhexylglycerin; Tocopherol; 1,2-Hexanediol; Bacillus/Folic Acid Ferment Extract; Vitis Vinifera (Grape) Fruit Cell Extract; sh-Oligopeptide-1; sh-Oligopeptide-2; sh-Polypeptide-1; sh-Polypeptide-11; sh-Polypeptide-9; Nelumbo Nucifera Flower Extract; Lactic Acid; Caprylyl Glycol; Ascorbyl Palmitate; Tin Oxide; Hydrolyzed Viola Tricolor Extract; Maltodextrin; Ascorbic Acid; Citric Acid; Pentapeptide-31; Pentapeptide-28; CI 77891 (Titanium Dioxide); Parfum (Fragrance).","seo_title":"Sensilis Origin Pro EGF5 Serum — регенерувальна сироватка — купити в RESET Clinic","seo_description":"Sensilis Origin Pro EGF5 Serum — регенерувальна сироватка, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["Sensilis","Origin Pro","Sensilis Origin Pro EGF5 Serum"],"featured":false,"sort_order":284,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'sensilis-origin-pro-egf5-serum-30'
       OR json_extract(value, '$.id') = 'requested_20261201_sensilis_002'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_sensilis_003","slug":"sensilis-supreme-booster-30","name":"Sensilis Supreme Booster — антиоксидантна сироватка","brand":"Sensilis","sku":"D3001K160","subcategory_slugs":["serums"],"product_line":"Supreme","price":3283,"size":"30 мл","image_url":"https://sensilis.com.ua/image/cache/catalog/products/Products/Supreme/Supreme-Booster/01-750x1000.png","short_description":"Ультралегка антиоксидантна сироватка з вітаміном C і феруловою кислотою.","description":"Сироватка для захисту шкіри від оксидативного стресу й забруднення. Допомагає запобігати передчасним віковим змінам, підтримує рівний тон і надає шкірі свіжого вигляду.","how_to_use":"Нанесіть 2–5 крапель на суху очищену шкіру вранці та/або ввечері, розподіліть масажними рухами, уникаючи зони навколо очей.","key_ingredients":["Ascorbyl Glucoside","ферулова кислота","гіалуронат натрію","вітамін E"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Ультралегка антиоксидантна сироватка з вітаміном C і феруловою кислотою.","hover_text":"30 мл","inci":"Aqua (Water); Methylpropanediol; Alcohol Denat.; Ascorbyl Glucoside; Glycerin; Propylene Glycol; PPG-26-Buteth-26; Sodium Hyaluronate; Ginkgo Biloba Leaf Extract; Argania Spinosa Leaf Extract; Caviar Extract; Moringa Oleifera Seed Extract; PEG-40 Hydrogenated Castor Oil; Ferulic Acid; Ethylhexylglycerin; Tocopheryl Acetate; Disodium EDTA; Sodium Hydroxide; Phenoxyethanol; Potassium Sorbate; Sodium Benzoate; Parfum (Fragrance).","seo_title":"Sensilis Supreme Booster — антиоксидантна сироватка — купити в RESET Clinic","seo_description":"Sensilis Supreme Booster — антиоксидантна сироватка, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["Sensilis","Supreme","Sensilis Supreme Booster"],"featured":false,"sort_order":285,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'sensilis-supreme-booster-30'
       OR json_extract(value, '$.id') = 'requested_20261201_sensilis_003'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_001","slug":"hydropeptide-vital-eyes-15","name":"HydroPeptide Vital Eyes — антивікова сироватка для повік","brand":"HydroPeptide","sku":null,"subcategory_slugs":["eye-care"],"product_line":"Anti-Wrinkle","price":5090.4,"size":"15 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2020/04/012224_new_retail_packaging_vitaleyes_pdp_720x.jpg","short_description":"Охолоджувальна сироватка для повік з бакучіолом, кофеїном та пептидами.","description":"Легка сироватка для зони навколо очей, що допомагає зменшити видимість темних кіл, набряків і дрібних зморшок. Бакучіол та антиоксиданти підтримують оновлення без характерного для ретинолу подразнення.","how_to_use":"Легко натисніть на упаковку, розподіліть засіб металевим аплікатором навколо очей і делікатно вбийте залишок подушечками пальців.","key_ingredients":["бакучіол","кофеїн","ARGIRELOX™","вітамін C"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Охолоджувальна сироватка для повік з бакучіолом, кофеїном та пептидами.","hover_text":"15 мл","inci":"Water, Glycerin, Pentylene Glycol, Polyglyceryl-6 Distearate, Bellis Perennis (Daisy) Flower Extract, Ethyl Macadamiate, Jojoba Esters, 1,2-Hexanediol, Diethylhexyl Carbonate, Sodium Stearoyl Glutamate, Hieracium Pilosella (Hawkweed) Extract, Bakuchiol, Hydroxyacetophenone, Ammonium Acryloyldimethyltaurate/VP Copolymer, Leontopodium Alpinium Callus Culture Extract, Propanediol, Cetyl Alcohol, Polyglyceryl-3 Beeswax, Caffeine, Xanthan Gum, Acrylates/C10-30 Alkyl Acrylate Crosspolymer, Dipotassium Glycyrrhizate, Sclareolide, Tetrahexyldecyl Ascorbate, Tocopherol, Tetrasodium Glutamate Diacetate, Tephrosia Purpurea Seed Extract, Vitis Vinifera (Grape) Seed Extract, Cucumis Sativus (Cucumber) Fruit Extract, Pentapeptide-18, Acetyl Hexapeptide-8","seo_title":"HydroPeptide Vital Eyes — антивікова сироватка для повік — купити в RESET Clinic","seo_description":"HydroPeptide Vital Eyes — антивікова сироватка для повік, 15 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Anti-Wrinkle","HydroPeptide Vital Eyes"],"featured":false,"sort_order":286,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-vital-eyes-15'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_001'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_002","slug":"hydropeptide-cashmere-cleanse-200","name":"HydroPeptide Cashmere Cleanse — очищувальне молочко","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cleansing"],"product_line":"Calm","price":2454.3,"size":"200 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2019/09/012224_new_retail_packaging_cashmerecleanse_pdp_720x.jpg","short_description":"Ніжне молочко з трояндовою водою для сухої та чутливої шкіри.","description":"М’який засіб для очищення і видалення забруднень без порушення захисного бар’єра. Молочні протеїни, трояндова вода, соняшникова олія та алое допомагають заспокоїти й пом’якшити шкіру.","how_to_use":"Нанесіть на суху або вологу шкіру, помасажуйте круговими рухами приблизно хвилину, змийте водою або зніміть теплим рушником.","key_ingredients":["гідролізовані молочні протеїни","трояндова вода","соняшникова олія","алое"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Ніжне молочко з трояндовою водою для сухої та чутливої шкіри.","hover_text":"200 мл","inci":"Water, Isopropyl Palmitate, Helianthus Annuus (Sunflower) Seed Oil, Isohexadecane, Glycerin, Butylene Glycol, Pentylene Glycol, Polyglyceryl-6 Distearate, Hydroxyacetophenone, Steareth-2, Steareth-21, Xanthan Gum, Citronellol, Jojoba Esters, Geraniol, Benzyl Alcohol, Allantoin, Hydrolyzed Milk Protein, Cetyl Alcohol, Polyglyceryl-3 Beeswax, Bisabolol, Rosa Damascena Flower Water, Tetrasodium Glutamate Diacetate, Citral, Fragrance, Linalool, Centella Asiatica Extract, Aloe Barbadensis Leaf Juice, Phenoxyethanol, Sodium Hyaluronate, Glycolipids, Soybean Phytosterols","seo_title":"HydroPeptide Cashmere Cleanse — очищувальне молочко — купити в RESET Clinic","seo_description":"HydroPeptide Cashmere Cleanse — очищувальне молочко, 200 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Calm","HydroPeptide Cashmere Cleanse"],"featured":false,"sort_order":287,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-cashmere-cleanse-200'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_002'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_003","slug":"hydropeptide-micellar-facial-cloths-30","name":"HydroPeptide Micellar Facial Cloths — міцелярні серветки","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cleansing"],"product_line":"Clarify","price":909,"size":"30 серветок","image_url":"https://hydropeptide.ua/wp-content/uploads/2019/02/new-packaging-hydroactivecleanse.png","short_description":"Текстуровані міцелярні серветки для швидкого очищення та зняття макіяжу.","description":"Серветки з міцелярною водою та зволожувальними пептидами швидко видаляють макіяж, себум і забруднення, залишаючи шкіру свіжою без липкості. Зручні для подорожей і спортзалу.","how_to_use":"Протріть обличчя і шию однією серветкою м’якими круговими рухами. Не змивайте; після використання щільно закрийте клапан упаковки.","key_ingredients":["міцелярна вода","гідролізований колаген","екстракт лотосу","зволожувальні пептиди"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Текстуровані міцелярні серветки для швидкого очищення та зняття макіяжу.","hover_text":"30 серветок","inci":"Water, PEG-16 Macadamia Glycerides, Cyclopentasiloxane, Ethylhexyl Palmitate, Hexylene Glycol, Cyclohexasiloxane, Citric Acid, Levan, Sodium Benzoate, Caprylyl Glycol, Ethylhexylglycerin, Fragrance, Butylene Glycol, Glycerin, Adenosine, Tocopheryl Acetate, Acetyl Hexapeptide-37, 1,2-Hexanediol, Rosmarinus Officinalis (Rosemary) Extract, Nelumbo Nucifera Flower Extract, Polyglyceryl-4 Caprate, Hydrolyzed Collagen","seo_title":"HydroPeptide Micellar Facial Cloths — міцелярні серветки — купити в RESET Clinic","seo_description":"HydroPeptide Micellar Facial Cloths — міцелярні серветки, 30 серветок. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Clarify","HydroPeptide Micellar Facial Cloths"],"featured":false,"sort_order":288,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-micellar-facial-cloths-30'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_003'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_004","slug":"hydropeptide-face-lift-30","name":"HydroPeptide Face Lift — ультралегкий ліфтинг-крем","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cream"],"product_line":"Firm","price":3772.35,"size":"30 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2015/12/010924_new_retail_facelift_pdp_720x.jpg","short_description":"Ультралегкий зволожувальний крем з пептидами для пружності й рівного тону.","description":"Щоденний крем для нормальної, комбінованої, жирної та зрілої шкіри. Пептидний комплекс допомагає підтримувати пружність, зменшити видимість дрібних зморшок і захистити шкіру від стресу.","how_to_use":"Нанесіть невелику кількість на очищені обличчя та шию після сироватки. Використовуйте вранці та ввечері; вдень завершіть догляд SPF.","key_ingredients":["нейропептиди","амінопептиди","сквалан","гіалуронат натрію"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Ультралегкий зволожувальний крем з пептидами для пружності й рівного тону.","hover_text":"30 мл","inci":"Water, Diethylhexyl Carbonate, Glycerin, Behenyl Alcohol, Dimethicone, Isopentyldiol, Lactococcus Ferment Lysate, Polyglyceryl-10 Pentastearate, Squalane, Pentylene Glycol, Simmondsia Chinensis (Jojoba) Seed Oil, Cetearyl Alcohol, Olea Europaea (Olive) Fruit Unsaponifiables, Jojoba Oil/Macadamia Seed Oil Esters, Sodium Stearoyl Lactylate, Caprylyl Glycol, Ammonium Acryloyldimethyltaurate/VP Copolymer, Hydroxyacetophenone, Phenylpropanol, Propanediol, Butyrospermum Parkii (Shea) Butter, 1,2-Hexanediol, Sodium Methyl Stearoyl Taurate, Caprylic/Capric Triglyceride, Squalene, Citrus Limon (Lemon) Peel Extract, Cyamopsis Tetragonoloba (Guar) Gum, Tetrahexyldecyl Ascorbate, Xanthan Gum, Solanum Lycopersicum (Tomato) Fruit Extract, Sodium Hyaluronate, Simmondsia Chinensis (Jojoba) Leaf Extract, Citrus Aurantium Dulcis (Orange) Peel Extract, Citrus Paradisi (Grapefruit) Fruit Extract, Sodium Phytate, Hydrogenated Lecithin, Asteriscus Graveolens Flower/Fruit/Leaf/Stem Extract, Phytosteryl Macadamiate, Citrus Aurantium Bergamia (Bergamot) Fruit Extract, Citrus Aurantifolia (Lime) Peel Extract, Citrus Nobilis (Mandarin Orange) Fruit Extract, Citrus Tangerina (Tangerine) Peel Extract, Carrageenan, Barosma Betulina Leaf Extract, Phytosterols, Vanilla Planifolia Fruit Extract, Vitis Vinifera (Grape) Fruit Extract, Tocopherol, Sea Salt, Acetyl sh-Heptapeptide-1.","seo_title":"HydroPeptide Face Lift — ультралегкий ліфтинг-крем — купити в RESET Clinic","seo_description":"HydroPeptide Face Lift — ультралегкий ліфтинг-крем, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Firm","HydroPeptide Face Lift"],"featured":false,"sort_order":289,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-face-lift-30'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_004'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_005","slug":"hydropeptide-miracle-mask-30","name":"HydroPeptide Miracle Mask — крем-маска з пептидами","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cream"],"product_line":"Anti-Wrinkle","price":2181.6,"size":"30 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2015/12/miracle-mask-1-1.jpg","short_description":"Очищувальна крем-маска для миттєвого ліфтингу та вирівнювання текстури.","description":"Крем-маска з глиною, ферментами, пептидами й гіалуроновою кислотою допомагає очистити пори, вирівняти рельєф і повернути шкірі свіжість та пружність без відчуття сухості.","how_to_use":"Нанесіть тонким шаром на очищену шкіру, залиште на 10 хвилин і ретельно змийте теплою водою. Використовуйте 1–2 рази на тиждень.","key_ingredients":["каолін","бентоніт","Argireline®","Trylagen®","гіалуронова кислота"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Очищувальна крем-маска для миттєвого ліфтингу та вирівнювання текстури.","hover_text":"30 мл","inci":"Water, Bentonite, Glycerin, Hydrogenated Castor Oil, Propanediol, Cetyl Alcohol, Glyceryl Stearate, Kaolin, Stearic Acid, PEG-100 Stearate, Ricinus Communis (Castor) Seed Oil, Glyceryl Caprylate, Butyrospermum Parkii (Shea) Butter, Menthyl Lactate, Lecithin, Dimethicone, Leuconostoc/Radish Root Ferment Filtrate, Panthenol, Titanium Dioxide, Caprylyl Glycol, 1,2-Hexanediol, Butylene Glycol, Xanthan Gum, Carrageenan, Vaccinium Myrtillus Fruit Extract, Pseudoalteromonas Ferment Extract, Camellia Sinensis Leaf Extract, Rosmarinus Officinalis (Rosemary) Leaf Extract, Arctostaphylos Uva-Ursi Leaf Extract, Cucumis Sativus (Cucumber) Fruit Extract, Tocopheryl Acetate, PEG-8, Aminopeptidase, Protease, Saccharum Officinarum (Sugarcane) Extract, Triethyl Citrate, Citric Acid, Glyceryl Undecylenate, Hydrolyzed Wheat Protein, Lavandula Angustifolia (Lavender) Flower/Leaf/Stem Extract, Hydrolyzed Soy Protein, Acer Saccharum (Sugar Maple) Extract, Citrus Aurantium Dulcis (Orange) Fruit Extract, Phenoxyethanol, Citrus Medica Limonum (Lemon) Fruit Extract, Citrus Limon (Lemon) Peel Extract, Sodium Hyaluronate, Tetrahexyldecyl Ascorbate, Pyrus Malus (Apple) Fruit Extract, Rubus Idaeus (Raspberry) Fruit Extract, Bupleurum Falcatum Root Extract, Potassium Sorbate, Acetyl Hexapeptide-8, Retinyl Palmitate, Salvia Officinalis (Sage) Leaf Extract, Ubiquinone, Vanilla Planifolia Fruit Extract, Tripeptide-10 Citrulline, Carbomer, Caffeine, Coenzyme A, Salvia Sclarea (Clary) Extract, Vaccinium Macrocarpon (Cranberry) Fruit Extract, Zingiber Officinale (Ginger) Root Extract, Triethanolamine, Tripeptide-1.","seo_title":"HydroPeptide Miracle Mask — крем-маска з пептидами — купити в RESET Clinic","seo_description":"HydroPeptide Miracle Mask — крем-маска з пептидами, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Anti-Wrinkle","HydroPeptide Miracle Mask"],"featured":false,"sort_order":290,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-miracle-mask-30'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_005'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_006","slug":"hydropeptide-daily-drench-30","name":"HydroPeptide Daily Drench — пептидний зволожувальний бустер","brand":"HydroPeptide","sku":null,"subcategory_slugs":["serums"],"product_line":"Restore","price":3590.55,"size":"30 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2022/08/newecopackaging_retail_dailydrench_pdp_950x.progressive.jpg","short_description":"Гелевий бустер з потрійною гіалуроновою кислотою для інтенсивного зволоження.","description":"Бустер для тьмяної та зневодненої шкіри поєднує три форми гіалуронової кислоти і зволожувальні пептиди. Допомагає зміцнити бар’єр, розгладити дрібні лінії та повернути пружність.","how_to_use":"Нанесіть невелику кількість на очищену, злегка вологу шкіру й дайте вбратися. Після цього використайте зволожувальний крем, а вранці — SPF.","key_ingredients":["потрійна гіалуронова кислота","SYN®-HYCAN","CellRenew-16","Hydrosella™"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Гелевий бустер з потрійною гіалуроновою кислотою для інтенсивного зволоження.","hover_text":"30 мл","inci":"Water (Aqua), Sodium Hyaluronate, Glycerin, 1,2-Hexanediol, Caprylyl Glycol, Myristoyl Pentapeptide-16, Phenoxyethanol, Potassium Sorbate, Ethylhexylglycerin, Erythritol, Tetradecyl Aminobutyroylvalylaminobutyric Urea Trifluoroacetate, Hibiscus Sabdariffa Fruit Extract, Magnesium Chloride","seo_title":"HydroPeptide Daily Drench — пептидний зволожувальний бустер — купити в RESET Clinic","seo_description":"HydroPeptide Daily Drench — пептидний зволожувальний бустер, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Restore","HydroPeptide Daily Drench"],"featured":false,"sort_order":291,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-daily-drench-30'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_006'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_007","slug":"hydropeptide-travel-size-cashmere-cleanse-30","name":"HydroPeptide Travel Size Cashmere Cleanse — очищувальне молочко","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cleansing"],"product_line":"Calm","price":909,"size":"30 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2025/11/cashmere-travel-30-2.webp","short_description":"Дорожній формат ніжного очищувального молочка для сухої та чутливої шкіри.","description":"Мініверсія Cashmere Cleanse з тією ж м’якою формулою на основі молочних протеїнів, трояндової води, соняшникової олії та алое. Очищує, пом’якшує і підтримує захисний бар’єр.","how_to_use":"Нанесіть на суху або вологу шкіру, помасажуйте круговими рухами приблизно хвилину, змийте водою або зніміть теплим рушником.","key_ingredients":["гідролізовані молочні протеїни","трояндова вода","соняшникова олія","алое"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Дорожній формат ніжного очищувального молочка для сухої та чутливої шкіри.","hover_text":"30 мл","inci":"Water, Isopropyl Palmitate, Helianthus Annuus (Sunflower) Seed Oil, Isohexadecane, Glycerin, Butylene Glycol, Pentylene Glycol, Polyglyceryl-6 Distearate, Hydroxyacetophenone, Steareth-2, Steareth-21, Xanthan Gum, Citronellol, Jojoba Esters, Geraniol, Benzyl Alcohol, Allantoin, Hydrolyzed Milk Protein, Cetyl Alcohol, Polyglyceryl-3 Beeswax, Bisabolol, Rosa Damascena Flower Water, Tetrasodium Glutamate Diacetate, Citral, Fragrance, Linalool, Centella Asiatica Extract, Aloe Barbadensis Leaf Juice, Phenoxyethanol, Sodium Hyaluronate, Glycolipids, Soybean Phytosterols","seo_title":"HydroPeptide Travel Size Cashmere Cleanse — очищувальне молочко — купити в RESET Clinic","seo_description":"HydroPeptide Travel Size Cashmere Cleanse — очищувальне молочко, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Calm","HydroPeptide Travel Size Cashmere Cleanse"],"featured":false,"sort_order":292,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-travel-size-cashmere-cleanse-30'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_007'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_008","slug":"hydropeptide-firm-a-fix-nectar-50","name":"HydroPeptide Firm-A-Fix Nectar — ліфтинг-сироватка для шиї","brand":"HydroPeptide","sku":null,"subcategory_slugs":["serums"],"product_line":"Firm","price":5454,"size":"50 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2019/01/012224_new_retail_packaging_firm-a-fixnectar_pdp_731x@2x.progressive.jpg.webp","short_description":"Сироватка-нектар з антигравітаційними пептидами для шиї та декольте.","description":"Спеціальний догляд для тонкої шкіри шиї та декольте. Поєднання пептидів, гідролізованого колагену й потрійної гіалуронової кислоти допомагає підвищити пружність, зволожити та вирівняти тон.","how_to_use":"Нанесіть 1–2 натискання на очищену шкіру шиї та декольте рухами вгору — від ключиць до лінії щелепи. Вранці використовуйте SPF.","key_ingredients":["антигравітаційні пептиди","гідролізований колаген","потрійна гіалуронова кислота","алантоїн"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Сироватка-нектар з антигравітаційними пептидами для шиї та декольте.","hover_text":"50 мл","inci":"Water, Glycerin, PEG/PPG-17/6 Copolymer, Alcohol, Bis-PEG-18 Methyl Ether Dimethyl Silane, Sodium Hyaluronate, Hydrolyzed Hyaluronic Acid, Sodium Acetylated Hyaluronate, Hydrolyzed Collagen, Acetyl Hexapeptide-22, Acetyl Hexapeptide-8, Oligopeptide-28, sh-Octapeptide-4, sh-Pentapeptide-19, Caffeoyl Tripeptide-1, sh-Decapeptide-7, Palmitoyl Pentapeptide-4, Palmitoyl Tetrapeptide-7, Grifola Frondosa Extract, Cordyceps Sinensis Extract, Poria Cocos Extract, Agaricus Blazei (Mushroom) Extract, Phellinus Linteus Extract, Ganoderma Lucidum (Mushroom) Extract, Tremella Fuciformis (Mushroom) Extract, Coptis Japonica Root Extract, Illicium Verum (Anise) Fruit Extract, Scutellaria Baicalensis Root Extract, Panthenol, Allantoin, Trehalose, Olea Europaea (Olive) Fruit Oil, Beta-Glucan, Biosaccharide Gum-1, Cellulose Gum, Xanthan Gum, Hydrolyzed Jojoba Esters, Carbomer, 1,2-Hexanediol, Butylene Glycol, Ethylhexylglycerin, Polysorbate 20, Triethanolamine, PEG-60 Hydrogenated Castor Oil, Disodium EDTA, Fragrance","seo_title":"HydroPeptide Firm-A-Fix Nectar — ліфтинг-сироватка для шиї — купити в RESET Clinic","seo_description":"HydroPeptide Firm-A-Fix Nectar — ліфтинг-сироватка для шиї, 50 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Firm","HydroPeptide Firm-A-Fix Nectar"],"featured":false,"sort_order":293,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-firm-a-fix-nectar-50'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_008'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_009","slug":"hydropeptide-rejuvenating-mask-30","name":"HydroPeptide Rejuvenating Mask — відновлювальна чорнична маска","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cream"],"product_line":"Calm","price":2181.6,"size":"30 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2018/02/new-retail-packaging-rejuvenatingmask.webp","short_description":"Заспокійлива чорнична маска для зволоження, рівного тону та комфорту шкіри.","description":"Кремова маска з чорницею, пептидами, пантенолом і гіалуроновою кислотою допомагає зменшити почервоніння та відчуття подразнення, підтримує судини й повертає шкірі м’якість та сяйво.","how_to_use":"Нанесіть рівним шаром на очищену шкіру, залиште приблизно на 10 хвилин і змийте теплою водою. Використовуйте 1–2 рази на тиждень.","key_ingredients":["екстракт чорниці","Palmitoyl Tripeptide-8","пантенол","гіалуронат натрію"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Заспокійлива чорнична маска для зволоження, рівного тону та комфорту шкіри.","hover_text":"30 мл","inci":"Water, Bentonite, Glyceryl Stearate, Ricinus Communis (Castor) Seed Oil, Magnesium Aluminum Silicate, Cetyl Alcohol, Glycerin, Stearic Acid, Hydrogenated Castor Oil, Propanediol, Glyceryl Caprylate, Dimethicone, Leuconostoc/Radish Root Ferment Filtrate, Titanium Dioxide, Vanilla Planifolia Fruit Extract, 1,2-Hexanediol, Caprylyl Glycol, Globularia Cordifolia Callus Culture Extract, Carrageenan, Butyrospermum Parkii (Shea) Butter, Vaccinium Angustifolium (Blueberry) Fruit Extract, Glyceryl Undecylenate, Lecithin, Panthenol, Sodium Hyaluronate, Acetyl Hexapeptide-37, Caprylic/Capric Triglyceride, Citrus Aurantium Dulcis (Orange) Fruit Extract, Coffea Arabica (Coffee) Leaf/Seed Extract, Dextran, Gardenia Florida Flower Extract, Jasminum Officinale (Jasmine) Flower/Leaf Extract, Kaolin, Lavandula Angustifolia (Lavender) Flower/Leaf/Stem Extract, Mica, Montmorillonite, Palmitoyl Tripeptide-8, Prunus Armeniaca (Apricot) Fruit Extract, Pyrus Malus (Apple) Fruit Extract, Rubus Idaeus (Raspberry) Fruit Extract, Triethyl Citrate, Vitis Vinifera (Grape) Fruit Extract, Citric Acid, Alcohol, Butylene Glycol","seo_title":"HydroPeptide Rejuvenating Mask — відновлювальна чорнична маска — купити в RESET Clinic","seo_description":"HydroPeptide Rejuvenating Mask — відновлювальна чорнична маска, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Calm","HydroPeptide Rejuvenating Mask"],"featured":false,"sort_order":294,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-rejuvenating-mask-30'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_009'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_010","slug":"hydropeptide-balancing-mask-30","name":"HydroPeptide Balancing Mask — заспокійлива антистрес-маска","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cream"],"product_line":"Clarify","price":2181.6,"size":"30 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2018/04/new-retail-packaging-balancingmask.jpg","short_description":"Балансувальна маска для жирної, комбінованої та стресованої шкіри.","description":"Маска для шкіри з надлишком себуму, помітними порами й нерівним тоном. Глини, рослинні екстракти та пептиди допомагають заспокоїти, вирівняти рельєф і підтримати природне оновлення.","how_to_use":"Нанесіть тонким рівним шаром на очищену шкіру, залиште на 10 хвилин і змийте теплою водою. Використовуйте 1–2 рази на тиждень.","key_ingredients":["бентоніт","каолін","Acetyl Hexapeptide-37","Palmitoyl Tripeptide-8","пантенол"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Балансувальна маска для жирної, комбінованої та стресованої шкіри.","hover_text":"30 мл","inci":"Water, Bentonite, Glyceryl Stearate, Ricinus Communis (Castor) Seed Oil, Magnesium Aluminum Silicate, Cetyl Alcohol, Glycerin, Stearic Acid, Hydrogenated Castor Oil, Propanediol, Glyceryl Caprylate, Dimethicone, Leuconostoc/Radish Root Ferment Filtrate, Titanium Dioxide, Vanilla Planifolia Fruit Extract, 1,2-Hexanediol, Caprylyl Glycol, Globularia Cordifolia Callus Culture Extract, Carrageenan, Butyrospermum Parkii (Shea) Butter, Vaccinium Angustifolium (Blueberry) Fruit Extract, Glyceryl Undecylenate, Lecithin, Panthenol, Sodium Hyaluronate, Acetyl Hexapeptide-37, Caprylic/Capric Triglyceride, Citrus Aurantium Dulcis (Orange) Fruit Extract, Coffea Arabica (Coffee) Leaf/Seed Extract, Dextran, Gardenia Florida Flower Extract, Jasminum Officinale (Jasmine) Flower/Leaf Extract, Kaolin, Lavandula Angustifolia (Lavender) Flower/Leaf/Stem Extract, Mica, Montmorillonite, Palmitoyl Tripeptide-8, Prunus Armeniaca (Apricot) Fruit Extract, Pyrus Malus (Apple) Fruit Extract, Rubus Idaeus (Raspberry) Fruit Extract, Triethyl Citrate, Vitis Vinifera (Grape) Fruit Extract, Citric Acid, Alcohol, Butylene Glycol.","seo_title":"HydroPeptide Balancing Mask — заспокійлива антистрес-маска — купити в RESET Clinic","seo_description":"HydroPeptide Balancing Mask — заспокійлива антистрес-маска, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Clarify","HydroPeptide Balancing Mask"],"featured":false,"sort_order":295,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-balancing-mask-30'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_010'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_011","slug":"hydropeptide-aquaboost-30","name":"HydroPeptide AquaBoost — зволожувальна безолійна емульсія-крем","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cream"],"product_line":"Clarify","price":3136.05,"size":"30 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2016/05/aquaboost-new-2.jpg","short_description":"Ультралегка безолійна емульсія для комбінованої та жирної шкіри.","description":"Легка емульсія-крем з матувальною та себорегулювальною дією. Пептиди, фруктові екстракти й гіалуронова кислота допомагають зволожити без обтяження, зменшити почервоніння та вирівняти тон.","how_to_use":"Нанесіть невелику кількість після сироватки на очищені обличчя та шию. Використовуйте вранці й увечері; вдень завершіть догляд SPF.","key_ingredients":["Bodyfensine®","AcquaCell","Telangyn™","гіалуронова кислота","саліцилова кислота"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Ультралегка безолійна емульсія для комбінованої та жирної шкіри.","hover_text":"30 мл","inci":null,"seo_title":"HydroPeptide AquaBoost — зволожувальна безолійна емульсія-крем — купити в RESET Clinic","seo_description":"HydroPeptide AquaBoost — зволожувальна безолійна емульсія-крем, 30 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Clarify","HydroPeptide AquaBoost"],"featured":false,"sort_order":296,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-aquaboost-30'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_011'
  );

UPDATE shop_documents
SET content = json_insert(content, '$[#]', json('{"id":"requested_20261201_hydropeptide_012","slug":"hydropeptide-purifying-cleanser-200","name":"HydroPeptide Purifying Cleanser — очищувальний засіб для обличчя","brand":"HydroPeptide","sku":null,"subcategory_slugs":["cleansing"],"product_line":"Clarify","price":2545.2,"size":"200 мл","image_url":"https://hydropeptide.ua/wp-content/uploads/2015/12/new-retail-packaging-purifyingcleanser.jpg","short_description":"Очищувальний засіб із саліциловою та мигдальною кислотами для шкіри з висипаннями.","description":"Засіб для комбінованої, жирної та схильної до висипань шкіри. Допомагає видалити забруднення і надлишок себуму, очистити пори, вирівняти текстуру та зменшити видиме почервоніння.","how_to_use":"Нанесіть на вологу шкіру, м’яко масажуйте круговими рухами приблизно хвилину, потім ретельно змийте та промокніть рушником.","key_ingredients":["саліцилова кислота","мигдальна кислота","каолін","олігопептид-10","олія чайного дерева"],"category":"face","status":"active","currency":"UAH","stock_quantity":0,"track_stock":true,"inventory_status":"unknown","secondary_image_url":null,"hover_label":"ПРИЗНАЧЕННЯ","hover_title":"Очищувальний засіб із саліциловою та мигдальною кислотами для шкіри з висипаннями.","hover_text":"200 мл","inci":"Water, Sodium Lauroyl Sarcosinate, Sodium Cocoyl Isethionate, Kaolin, Glycerin, PEG-150 Distearate, Decyl Glucoside, Chondrus Crispus (Carrageenan), Chamomilla Recutita (Matricaria) Flower Extract, Salicylic Acid, Citric Acid, Menthyl Lactate, Melaleuca Alternifolia (Tea Tree) Leaf Oil, Leuconostoc/Radish Root Ferment Filtrate, Citrus Grandis (Grapefruit) Peel Oil, Xanthan Gum, Cellulose Gum, Bentonite, Mandelic Acid, Disodium EDTA, Butylene Glycol, Yeast Polysaccharides, Oryza Sativa (Rice) Bran Extract, Honey (Mel) Extract, Boswellia Serrata Extract, Oligopeptide-10, Phenoxyethanol, Sodium Benzoate","seo_title":"HydroPeptide Purifying Cleanser — очищувальний засіб для обличчя — купити в RESET Clinic","seo_description":"HydroPeptide Purifying Cleanser — очищувальний засіб для обличчя, 200 мл. Професійний догляд у RESET Clinic.","seo_keywords":["HydroPeptide","Clarify","HydroPeptide Purifying Cleanser"],"featured":false,"sort_order":297,"published_at":"2026-12-01T00:00:00.000Z","created_at":"2026-12-01T00:00:00.000Z","updated_at":"2026-12-01T00:00:00.000Z"}')),
    version = version + 1,
    updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND json_valid(content)
  AND json_type(content) = 'array'
  AND NOT EXISTS (
    SELECT 1 FROM json_each(content)
    WHERE json_extract(value, '$.slug') = 'hydropeptide-purifying-cleanser-200'
       OR json_extract(value, '$.id') = 'requested_20261201_hydropeptide_012'
  );
