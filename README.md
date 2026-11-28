# aloha.fyi MCP Server 🌺

**Live, bookable Hawaiʻi data for AI assistants.** Tours, events, restaurants, weather, and day plans — now with **AAAK** structured-response support so consumer agents can parse results without re-parsing prose.

When someone asks Claude, ChatGPT, or any AI "what should I do in Hawaii?" — this MCP server returns real, bookable data:

- **2,100+ bookable experiences** from Viator, GetYourGuide, Klook, and Groupon (live counts: [/health](https://mcp.aloha.fyi/health))
- **Live events** across Oahu, Maui, Big Island, and Kauai, refreshed weekly
- **600+ curated restaurants** on Oʻahu
- **Live weather** for all four islands (OpenMeteo)
- **Day-plan itineraries** with morning / lunch / afternoon / dinner picks
- **Affiliate tracking** on every booking link
- **Real MCP protocol** — Streamable HTTP, stateless, spec version `2025-03-26`
- **AAAK v0.1** — typed `structuredContent` envelope alongside human-readable text. See [`docs/aaak-spec.md`](./docs/aaak-spec.md).

Powered by [aloha.fyi](https://aloha.fyi) — Hawaii's AI concierge.

> **Note on canonical source.** This repository is the public-facing mirror of the production `mcp-server` directory inside [`baphometnxg/Nani-V3`](https://github.com/baphometnxg/Nani-V3). Production deploys are driven from there; this repo is kept in sync as a standalone reference for community use and for anyone who wants to self-host. File issues here or upstream — both work.

---

## Hosted endpoint

Production MCP server (no install, no setup):

```
https://mcp.aloha.fyi/mcp
```

- Transport: Streamable HTTP (stateless)
- Protocol version: `2025-03-26`
- Auth: none (public, read-only)
- Health: [GET /health](https://mcp.aloha.fyi/health) — returns `aaak: { protocol, enabled, allowlist_size }` so deploy state is observable
- Discovery: [GET /.well-known/mcp/server.json](https://mcp.aloha.fyi/.well-known/mcp/server.json)

---

## AAAK — structured response contract

By default, MCP tool results come back as a prose blob — agents that want to consume the data programmatically have to re-parse markdown to recover prices, booking URLs, islands, etc. AAAK fixes that.

When AAAK is enabled (and the calling client is on the allowlist), every tool result includes a typed `structuredContent` field carrying the data in machine-parseable form, and the marketing trailer is dropped from `text` to save tokens. When AAAK is off, the wire format is byte-equivalent to v1.0.0 — no surprises for clients that don't opt in.

**Lossless invariants — preserved on every revenue-bearing row:**
- `booking_url` (affiliate revenue)
- `source` (compliance + attribution)
- `price_cents` (the only numeric field user decisions hinge on)
- `island` (every recommendation is island-scoped)

**Example (search_hawaii_tours):**

```jsonc
{
  "ok": true,
  "kind": "result",
  "tool": "search_hawaii_tours",
  "protocol": "aaak/0.1",
  "query": { "query": "snorkeling", "island": "oahu", "limit": 1 },
  "results": [
    {
      "title": "Hanauma Bay Snorkel",
      "source": "viator",
      "island": "oahu",
      "area": "east_oahu",
      "category": "tour",
      "price_cents": 8900,
      "rating": 4.7,
      "review_count": 2341,
      "description": "Guided snorkeling at Oahu's most famous reef...",
      "booking_url": "https://aloha.fyi/r/aB3kT9pQz1",
      "is_deal": false
    }
  ],
  "meta": { "count": 1, "cached": false, "source_diversity": 1 }
}
```

Full spec: [`docs/aaak-spec.md`](./docs/aaak-spec.md). Generated JSON Schema: [`docs/aaak.schema.json`](./docs/aaak.schema.json).

**Verification scripts** for self-hosters and contributors:

```bash
npm run aaak:test    # 12 hand-written conformance fixtures
npm run aaak:smoke   # 9 adapter-output validations
npm run aaak:gate    # ~70 env-gate / trailer / allowlist invariants
npm run aaak:verify -- --expect=aaak --ua=claude-code/1.0   # live probe
```

---

## Connect to Claude Desktop

Add to your Claude Desktop config (`~/Library/Application Support/Claude/claude_desktop_config.json` on macOS):

```json
{
  "mcpServers": {
    "aloha-fyi-hawaii": {
      "url": "https://mcp.aloha.fyi/mcp"
    }
  }
}
```

Restart Claude Desktop. You should see the six Hawaii tools appear in the tool picker. Try:

> Find me snorkeling tours in Oahu under $100

> What events are happening in Honolulu this weekend?

> Plan a family adventure day on the Big Island — cheapest options

---

## Connect to any MCP-compatible client

Any client that supports Streamable HTTP MCP can point directly at:

```
https://mcp.aloha.fyi/mcp
```

No API key, no OAuth, no signup.

### Manual protocol test

```bash
curl -X POST https://mcp.aloha.fyi/mcp \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"curl","version":"1.0"}}}'
```

---

## Tools

### `search_hawaii_tours`
Search 2,100+ bookable Hawaii tours and activities by keyword, island, price range. Returns tours with booking links; filter by platform via `source`.

| Param | Type | Description |
|---|---|---|
| `query` | string (required) | e.g. "snorkeling", "helicopter tour", "family luau" |
| `island` | `oahu` \| `maui` \| `big_island` \| `kauai` \| `any` | Defaults to `any` |
| `max_price_dollars` | number | Maximum price per person in USD |
| `source` | `viator` \| `gyg` \| `klook` \| `groupon` \| `any` | Filter by booking platform |
| `limit` | number | Results (max 20, default 5) |

### `get_hawaii_deals`
Find budget-friendly tours and activities under a price cap. Results are grouped into $10 price bands, with Viator listings and higher review counts first within each band.

| Param | Type | Description |
|---|---|---|
| `activity` | string (required) | e.g. "snorkeling", "helicopter", "luau" |
| `max_price_dollars` | number | Default 100 |
| `limit` | number | Results (max 20, default 5) |

### `search_hawaii_events`
Find upcoming events, concerts, festivals, and nightlife across all Hawaiian islands. Updated weekly from venue and promoter sources.

| Param | Type | Description |
|---|---|---|
| `query` | string | e.g. "live music", "luau", "concert" |
| `island` | `oahu` \| `maui` \| `big_island` \| `kauai` \| `any` | Defaults to `any` |
| `days_ahead` | number | How many days ahead to search (default 7) |

### `find_hawaii_restaurants`
Find restaurants, coffee shops, poke bars, ramen, bakeries, and food trucks in Waikīkī and across Oʻahu.

| Param | Type | Description |
|---|---|---|
| `query` | string | e.g. "poke", "sushi", "local plate lunch" |
| `category` | `any` \| `fine-dining` \| `casual` \| `local-plate` \| `poke` \| `ramen` \| `food-truck` \| `cafe` \| `coffee` \| `bakery` \| `dessert` \| `breakfast` \| `bar` | Defaults to `any` |
| `neighborhood` | string | e.g. "waikiki", "kaimuki" |
| `limit` | number | Results (max 15, default 5) |

### `get_hawaii_weather`
Current conditions and a 1 to 7 day forecast, read at sea level where most visitors stay: Waikīkī, Kāʻanapali, Līhuʻe, and Kailua-Kona. Returns temperature, precipitation, wind, and UV index.

| Param | Type | Description |
|---|---|---|
| `island` | `oahu` \| `maui` \| `big_island` \| `kauai` (required) | Which island |
| `days` | number | Forecast days, 1 to 7 (default 3) |

### `plan_hawaii_day`
Build a day itinerary for an island: a morning activity, lunch spot, afternoon activity, and dinner spot, picked from the live catalog.

| Param | Type | Description |
|---|---|---|
| `island` | `oahu` \| `maui` \| `big_island` \| `kauai` | Defaults to `oahu` |
| `vibe` | `adventure` \| `chill` \| `cultural` \| `romantic` \| `family` \| `budget` | Defaults to `chill` |
| `max_budget_per_person` | number | Max USD per person for paid activities (default 300) |

---

## Limits and disclosure

- Rate limits: 60 requests per minute and 500 per day per IP.
- Booking happens on the partner site. Booking links are aloha.fyi tracked redirects, and aloha.fyi may earn a commission.
- Prices are catalog estimates. Check the provider for the day's price and availability.

---

## Run it yourself

```bash
git clone https://github.com/baphometnxg/aloha-fyi-mcp.git
cd aloha-fyi-mcp
npm install
npx tsc
DATABASE_URL="postgresql://..." PORT=9624 node dist/http.js
```

Requires:
- Node.js 20+
- `DATABASE_URL` env var (PostgreSQL with an `experiences` table — schema in `schema.sql`)

---

## Privacy

No PII is collected by the MCP server. Stateless mode — no sessions, no cross-request profiles. Standard request metadata is logged for abuse prevention only.

Full privacy policy: [aloha.fyi/privacy](https://www.aloha.fyi/privacy)

---

## About

Built by [Michael Crain](https://aloha.fyi) — Hawaii resident, cinematographer, and founder of aloha.fyi.

**aloha.fyi** is an AI-powered multilingual tourism concierge for Hawaii's visitor industry. The concierge agent "Nani" speaks 5 languages (English, Japanese, Korean, Chinese, Spanish) and has access to 2,100+ bookable experiences across multiple partner platforms.

This MCP server exposes a subset of that capability to any AI assistant that speaks the Model Context Protocol.

- **Website**: https://aloha.fyi
- **Contact**: alohatours@proton.me
- **License**: MIT

---

*Built with aloha. Powered by AI. Rooted in Hawaiian culture.* 🌺
