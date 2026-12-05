# Crypto Research Backend (Node.js + Express)

Small API for the Flutter crypto research app. It proxies the CoinGecko public API, caches responses, falls back to mock data when the API is unavailable, and stores each device's watchlist.

> **Live (Render):** [`https://crypto-research-api-i0mk.onrender.com/api/health`](https://crypto-research-api-i0mk.onrender.com/api/health)

The backend runs in two places: **locally on `http://localhost:3000`** (tested with the Flutter app on the Android emulator) and **deployed on Render** (used by the release build of the app).

## Run locally

```bash
npm install
cp .env.example .env     # optional; the defaults work (PowerShell: copy .env.example .env)
npm start                # http://localhost:3000
```

Requires Node.js 18 or newer. Use `npm run dev` for auto-restart while developing.

Check it:

- `http://localhost:3000/api/health` returns `{"status":"ok"}`
- `http://localhost:3000/api/coins?perPage=5` returns coins; `"source": "live"` means CoinGecko answered, `"mock"` means the fallback data was used

## Environment variables

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `3000` | Server port (hosting platforms such as Render set this automatically) |
| `COINGECKO_API_KEY` | empty | Optional CoinGecko demo API key. Recommended on shared hosting, where the keyless public API is rate limited more often |
| `CACHE_TTL_SECONDS` | `60` | How long responses are cached |
| `FORCE_MOCK` | `false` | Set `true` to always serve mock data (offline demos) |

Never commit a real API key. Put it in `.env` locally, or in the hosting dashboard's environment settings.

## Endpoints

| Method | Path | Notes |
|---|---|---|
| GET | `/api/health` | Health check |
| GET | `/api/coins` | `page`, `perPage` (max 50), `search`, `filter` (all / gainers / losers), `sort` (market_cap / price / volume / change24h / name), `order` (asc / desc) |
| GET | `/api/coins/:id` | Coin details |
| GET | `/api/coins/:id/chart?days=` | `days`: 1, 7, 30, 90 or 365; returns `prices: [[timestampMs, price], ...]` |
| GET | `/api/market/stats` | Global stats plus top gainers and losers |
| GET | `/api/watchlist` | Reads the device id from the `x-device-id` header |
| POST | `/api/watchlist` | Body: `{ "coinId": "bitcoin" }` |
| DELETE | `/api/watchlist/:id` | Removes a coin |

Every data response includes a `source` field:

| `source` | Meaning | Shown in the app as |
|---|---|---|
| `live` | Fetched from CoinGecko just now | LIVE |
| `cache` | Served from the cache (younger than `CACHE_TTL_SECONDS`) | LIVE |
| `stale-cache` | CoinGecko failed, so the last good data was returned | CACHED |
| `mock` | CoinGecko failed and there was no earlier data, so sample data was returned | DEMO |

## How it works

- **Few upstream calls:** one request fetches the top 100 coins; search, filter, sort and pagination are done in this backend, which keeps usage inside the free CoinGecko rate limit.
- **Cache and fallback order:** fresh cache → live API → stale cache → mock data. Mock responses are never cached, so the live API is retried on the next request.
- **Shared requests:** if several requests need the same data at the same moment (for example the app opening its Market, Stats and Watchlist screens together), they share one CoinGecko call.
- **Rate-limit retry:** if CoinGecko answers with HTTP 429, the backend waits briefly and retries once before falling back.
- **Input validation:** coin ids are checked against a strict pattern before they are used in upstream URLs.
- **Watchlist:** saved per device in `data/watchlist.json`, keyed by the `x-device-id` header sent by the app.
- **Logging:** when a CoinGecko call fails, the reason is printed as `[coingecko] "<key>" failed: ...`.

## Project structure

```
backend/
├── server.js           routes and request validation
├── package.json
├── .env.example
└── src/
    ├── coingecko.js    CoinGecko client, cache, shared requests, fallback
    ├── mock.js         sample data used by the fallback
    └── watchlist.js    per-device watchlist storage
```

## Deploy on Render

This is how the live service was set up:

1. Push the repository to GitHub.
2. In Render: **New → Web Service**, select the repository.
3. Settings:
   - **Root Directory:** `backend`
   - **Build Command:** `npm install`
   - **Start Command:** `npm start`
   - **Instance type:** Free
4. Optional but recommended: under **Environment**, add `COINGECKO_API_KEY` with a free CoinGecko demo key.
5. After the deploy finishes, open `https://crypto-research-api-i0mk.onrender.com/api/coins?perPage=5` to check it.

Notes for the free tier:

- The service sleeps when idle and needs 30–60 seconds to wake up on the first request. Open `/api/health` once before a demo.
- The disk is ephemeral, so `data/watchlist.json` can be reset when the service restarts.

## Troubleshooting

**The deployed app shows CACHED (or DEMO) often, localhost shows LIVE.**
Render's free servers share IP addresses, and the keyless CoinGecko API rate limits shared addresses more strictly. Open the Render **Logs** and look for `[coingecko]` lines (for example `HTTP 429`). To reduce it:

- add a free CoinGecko demo key as `COINGECKO_API_KEY` in Render's environment settings;
- optionally raise `CACHE_TTL_SECONDS` (for example `120`) so fewer calls are made.

**The first request takes very long.**
The free instance was asleep. Wait up to a minute, then retry; later requests are fast.

**The Stats tab shows demo data.**
Check `/api/market/stats` in the browser and read the `source` field, then check the logs for the failure reason.

## Flutter base URL

| Where the app runs | Base URL |
|---|---|
| Android emulator + local backend | `http://10.0.2.2:3000` |
| iOS simulator + local backend | `http://localhost:3000` |
| Real phone, same Wi-Fi + local backend | `http://<laptop-ip>:3000` |
| Any device + deployed backend | `https://crypto-research-api-i0mk.onrender.com` |

Pass it to the app with `--dart-define=API_BASE_URL=<url>`; the app's default is `http://10.0.2.2:3000`.
