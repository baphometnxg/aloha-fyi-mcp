-- Cloud Agent dev-environment schema + seed data for the aloha.fyi MCP server.
--
-- This is NOT the production schema (production runs on Supabase/Railway with
-- richer columns and an embedding vector). It contains only the columns the MCP
-- tools in http.ts / index.ts actually SELECT, plus a small, representative
-- seed so tours / deals / restaurants / day-plan tools return real rows during
-- local development and Cloud Agent runs.
--
-- Idempotent: safe to run repeatedly (tables are created if missing and the
-- seed rows are fully replaced on each run).

-- ── experiences (tours, activities, deals, day-plan) ──
CREATE TABLE IF NOT EXISTS experiences (
  id            BIGSERIAL PRIMARY KEY,
  title         TEXT NOT NULL,
  description   TEXT,
  category      TEXT,
  area          TEXT,
  price_cents   INTEGER,
  price_band    TEXT,
  source        TEXT,
  affiliate_url TEXT,
  rating        NUMERIC(2,1),
  review_count  INTEGER,
  active        BOOLEAN NOT NULL DEFAULT TRUE,
  -- Production stores a pgvector embedding here; index.ts only checks
  -- `embedding IS NOT NULL`, so a non-null text placeholder is sufficient
  -- for local dev without requiring the pgvector extension.
  embedding     TEXT,
  search_text   TEXT
);

-- ── waikiki_directory (restaurants / food spots) ──
CREATE TABLE IF NOT EXISTS waikiki_directory (
  id           BIGSERIAL PRIMARY KEY,
  name         TEXT NOT NULL,
  category     TEXT,
  neighborhood TEXT,
  description  TEXT,
  rating       NUMERIC(2,1),
  review_count INTEGER,
  price_level  TEXT,
  website      TEXT,
  phone        TEXT
);

-- ── Seed: reset then insert ──
TRUNCATE experiences RESTART IDENTITY;
TRUNCATE waikiki_directory RESTART IDENTITY;

INSERT INTO experiences
  (title, description, category, area, price_cents, price_band, source, affiliate_url, rating, review_count, active, embedding, search_text)
VALUES
  ('Hanauma Bay Snorkeling Adventure', 'Guided snorkeling at Oahu''s most famous marine-life preserve with gear and transport included.', 'tour', 'east_oahu', 8900, 'mid', 'viator', 'https://www.viator.com/tours/Oahu/hanauma-bay-snorkel', 4.7, 2341, TRUE, '[]', 'snorkeling snorkel turtles reef hanauma bay marine life oahu family kids beach'),
  ('Diamond Head Sunrise Hike & Tour', 'Early-morning guided hike up Diamond Head crater with panoramic Waikiki views.', 'tour', 'diamond_head', 5500, 'budget', 'gyg', 'https://www.getyourguide.com/oahu/diamond-head-sunrise', 4.6, 1897, TRUE, '[]', 'diamond head hike hiking sunrise crater waikiki oahu views family kids'),
  ('North Shore Circle Island Day Trip', 'Full-day tour of Oahu''s North Shore: turtles, Dole plantation, and famous surf beaches.', 'tour', 'north_shore', 12900, 'mid', 'viator', 'https://www.viator.com/tours/Oahu/north-shore-circle-island', 4.8, 3120, TRUE, '[]', 'north shore circle island turtles dole surf oahu day trip family kids beach'),
  ('Waikiki Beach Surf Lesson', 'Beginner-friendly group surf lesson on the gentle waves of Waikiki with certified instructors.', 'activity', 'waikiki', 7500, 'budget', 'klook', 'https://www.klook.com/activity/waikiki-surf-lesson', 4.5, 980, TRUE, '[]', 'surf surfing lesson waikiki beach beginner oahu family kids'),
  ('Polynesian Cultural Center Luau', 'Evening luau and Polynesian cultural show with island feast at the Polynesian Cultural Center.', 'culture', 'north_shore', 17900, 'premium', 'viator', 'https://www.viator.com/tours/Oahu/polynesian-cultural-center', 4.9, 5210, TRUE, '[]', 'luau polynesian cultural center show feast hawaiian culture oahu family kids'),
  ('Pearl Harbor & USS Arizona Memorial Tour', 'Guided historical tour of Pearl Harbor including the USS Arizona Memorial and Battleship Missouri.', 'culture', 'pearl_harbor', 9900, 'mid', 'gyg', 'https://www.getyourguide.com/oahu/pearl-harbor-tour', 4.8, 4102, TRUE, '[]', 'pearl harbor uss arizona memorial history battleship oahu tour family kids'),
  ('Molokini Crater Snorkel Cruise', 'Half-day catamaran snorkel trip to the Molokini Crater marine preserve off Maui.', 'tour', 'wailea', 13900, 'mid', 'viator', 'https://www.viator.com/tours/Maui/molokini-snorkel', 4.7, 2760, TRUE, '[]', 'molokini crater snorkel snorkeling cruise catamaran maui reef'),
  ('Road to Hana Full-Day Adventure', 'Guided small-group tour along the legendary Road to Hana with waterfalls and rainforest stops.', 'tour', 'hana', 15900, 'premium', 'gyg', 'https://www.getyourguide.com/maui/road-to-hana', 4.8, 3410, TRUE, '[]', 'road to hana waterfalls rainforest maui scenic drive tour'),
  ('Maui Sunset Dinner Cruise', 'Romantic sunset catamaran cruise off Lahaina with dinner, drinks, and live music.', 'activity', 'lahaina', 14500, 'premium', 'klook', 'https://www.klook.com/activity/maui-sunset-cruise', 4.6, 1540, TRUE, '[]', 'sunset dinner cruise catamaran lahaina maui romantic'),
  ('Haleakala Sunrise Summit Tour', 'Pre-dawn guided tour to the 10,000ft summit of Haleakala for a legendary sunrise above the clouds.', 'tour', 'haleakala', 12500, 'mid', 'viator', 'https://www.viator.com/tours/Maui/haleakala-sunrise', 4.7, 2210, TRUE, '[]', 'haleakala sunrise summit volcano maui crater tour'),
  ('Big Island Volcano National Park Tour', 'Full-day guided tour of Hawaii Volcanoes National Park with lava landscapes and steam vents.', 'tour', 'volcano', 16900, 'premium', 'gyg', 'https://www.getyourguide.com/big-island/volcanoes-national-park', 4.8, 2980, TRUE, '[]', 'volcano volcanoes national park lava big island kilauea tour'),
  ('Kona Manta Ray Night Snorkel', 'Evening boat trip off Kona to snorkel with giant manta rays under the lights.', 'activity', 'kona', 11900, 'mid', 'viator', 'https://www.viator.com/tours/Big-Island/kona-manta-ray', 4.9, 3600, TRUE, '[]', 'manta ray night snorkel kona big island boat'),
  ('Napali Coast Boat Snorkel Tour', 'Scenic Napali Coast catamaran cruise on Kauai with snorkeling, sea caves, and waterfalls.', 'tour', 'napali', 17500, 'premium', 'klook', 'https://www.klook.com/activity/kauai-napali-coast', 4.7, 1980, TRUE, '[]', 'napali coast boat snorkel catamaran kauai sea caves waterfalls'),
  ('Waimea Canyon Scenic Helicopter Tour', 'Breathtaking helicopter flight over Waimea Canyon and the Napali Coast on Kauai.', 'tour', 'waimea_canyon', 28900, 'premium', 'viator', 'https://www.viator.com/tours/Kauai/waimea-canyon-helicopter', 4.9, 1420, TRUE, '[]', 'helicopter tour waimea canyon napali kauai scenic flight'),
  ('Oahu Snorkel Groupon Value Deal', 'Discounted small-group snorkeling excursion off south Oahu — great budget option.', 'tour', 'waikiki', 4900, 'budget', 'groupon', 'https://www.groupon.com/deals/oahu-snorkel-value', 4.3, 640, TRUE, '[]', 'snorkeling snorkel budget deal groupon oahu value'),
  ('Big Island Luau Budget Ticket', 'Value-priced evening luau near Kona with buffet dinner and Polynesian dance show.', 'culture', 'kona', 6900, 'budget', 'groupon', 'https://www.groupon.com/deals/big-island-luau', 4.2, 410, TRUE, '[]', 'luau budget deal groupon kona big island dinner show family');

INSERT INTO waikiki_directory
  (name, category, neighborhood, description, rating, review_count, price_level, website, phone)
VALUES
  ('Ono Seafood', 'poke', 'kapahulu', 'Beloved hole-in-the-wall poke shop serving fresh ahi bowls to a daily line of locals.', 4.7, 3200, '$', 'https://example.com/ono-seafood', '+1-808-555-0101'),
  ('Marukame Udon Waikiki', 'casual', 'waikiki', 'Fast, cheap, hand-made udon with a cafeteria line — a Waikiki institution.', 4.6, 8100, '$', 'https://example.com/marukame-udon', '+1-808-555-0102'),
  ('Helena''s Hawaiian Food', 'local-plate', 'kalihi', 'James Beard-honored spot for classic Hawaiian plates: kalua pig, pipikaula, laulau.', 4.8, 2600, '$$', 'https://example.com/helenas', '+1-808-555-0103'),
  ('Leonard''s Bakery', 'bakery', 'kapahulu', 'Iconic bakery famous for hot, sugary malasadas since 1952.', 4.7, 5400, '$', 'https://example.com/leonards', '+1-808-555-0104'),
  ('Rainbow Drive-In', 'local-plate', 'kapahulu', 'Classic Hawaiian plate-lunch drive-in serving loco moco and mix plates since 1961.', 4.5, 4700, '$', 'https://example.com/rainbow-drive-in', '+1-808-555-0105'),
  ('Roy''s Waikiki', 'fine-dining', 'waikiki', 'Upscale Hawaiian fusion from chef Roy Yamaguchi — misoyaki butterfish and island fish.', 4.6, 3900, '$$$', 'https://example.com/roys-waikiki', '+1-808-555-0106'),
  ('Island Vintage Coffee', 'coffee', 'waikiki', 'Popular cafe for 100% Kona coffee, acai bowls, and breakfast in Royal Hawaiian Center.', 4.5, 6200, '$$', 'https://example.com/island-vintage', '+1-808-555-0107'),
  ('Marugame Ramen Kaimuki', 'ramen', 'kaimuki', 'Rich tonkotsu ramen and gyoza in the laid-back Kaimuki neighborhood.', 4.4, 1500, '$$', 'https://example.com/ramen-kaimuki', '+1-808-555-0108'),
  ('Highway Inn', 'local-plate', 'kakaako', 'Three generations of Hawaiian comfort food — poi, kalua pig, and laulau in Kakaako.', 4.5, 2100, '$$', 'https://example.com/highway-inn', '+1-808-555-0109'),
  ('Sugar''s Waikiki Cafe', 'cafe', 'waikiki', 'Cozy breakfast cafe known for loco moco, pancakes, and strong local coffee.', 4.3, 900, '$', 'https://example.com/sugars-cafe', '+1-808-555-0110');
