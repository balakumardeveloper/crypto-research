# Crypto Research App

A mini **CoinGecko-style crypto research app**: a Flutter mobile client backed by a small Node.js API that proxies CoinGecko, caches responses and stores each device's watchlist.

> **Live backend (Render):** [`https://crypto-research-api-i0mk.onrender.com/api/health`](https://crypto-research-api-i0mk.onrender.com/api/health)

## Screenshots

| Market | Coin details | Market stats | Watchlist |
|---|---|---|---|
| <img src="docs/screenshots/market.png" width="200"> | <img src="docs/screenshots/details.png" width="200"> | <img src="docs/screenshots/stats.png" width="200"> | <img src="docs/screenshots/watchlist.png" width="200"> |

## Features

- **Market list**: price, 24h change, market cap, 7-day sparkline, infinite-scroll pagination
- **Search, filter, sort**: debounced search; All / Gainers / Losers; sort by market cap, price, volume, 24h change or name
- **Coin details**: price, **interactive price chart** (1D / 7D / 30D / 90D / 1Y with touch tooltip), market cap, 24h volume, 24h high/low, 7d/30d change, all-time high/low, circulating / total / max supply
- **Market statistics**: global market cap, 24h volume, active coins, BTC / ETH dominance chart, top gainers and losers
- **Watchlist**: add or remove from the details screen or by swiping, with Undo; saved on the backend per device
- **API states**: shimmer loading, error screens with Retry, empty states, pull-to-refresh
- **Live or mock data**: a LIVE / CACHED / DEMO badge shows where the data comes from
- **Polished dark UI**: animated splash screen, custom app icon, Manrope font

## Two ways to run it

The backend is deployed on Render **and** runs on localhost. Both setups work with the same app.

| Setup | Backend | What you need | Status |
|---|---|---|---|
| **A. Localhost** | `http://localhost:3000` (Node.js on your machine) | Flutter + Node.js 18+ | Tested: backend and Flutter app run fully on localhost with the Android emulator |
| **B. Deployed backend** | `https://crypto-research-api-i0mk.onrender.com` (Render) | Flutter only | Tested: Android emulator and release APK connect to the Render backend |

**Fastest way to try the app** (no Node.js needed):

```bash
git clone https://github.com/balakumardeveloper/crypto-research.git
cd crypto-research/app
flutter pub get
flutter run --dart-define=API_BASE_URL=https://crypto-research-api-i0mk.onrender.com
```

## Architecture

```
Flutter app  ──HTTP──▶  Node.js (Express)  ──HTTPS──▶  CoinGecko public API
 (Provider)              │  • 60 s in-memory cache
                         │  • mock-data fallback
                         └─ • per-device watchlist (JSON file)
```

Why a backend instead of calling CoinGecko directly?

- The free CoinGecko API is rate limited. The backend fetches the top 100 coins in **one** call and does search, filter, sort and pagination itself, so very few upstream requests are made.
- Responses fall back in this order: **fresh cache → live API → stale cache → mock data**, so the app keeps working if CoinGecko is slow or rate limiting.
- The app never talks to a third-party API directly, and the watchlist lives in one place.

## Tech stack

| Layer | Tools |
|---|---|
| Mobile | Flutter, Dart, Provider, Dio, fl_chart, cached_network_image, shimmer, intl, shared_preferences |
| Backend | Node.js 18+, Express, cors, dotenv |
| Hosting | Render (free web service) |
| Data | CoinGecko public API (`/coins/markets`, `/coins/{id}`, `/coins/{id}/market_chart`, `/global`) |

## Project structure

```
crypto-research/
├── backend/                 Node.js API
│   ├── server.js            routes
│   └── src/
│       ├── coingecko.js     API client + cache + fallback
│       ├── mock.js          mock data
│       └── watchlist.js     per-device watchlist storage
└── app/                     Flutter app
    ├── assets/              fonts and app icon images
    └── lib/
        ├── models/          Coin, MarketStats, ChartPoint
        ├── services/        ApiService (Dio)
        ├── providers/       Market, MarketStats, Watchlist state
        ├── screens/         Splash, Market, CoinDetail, Stats, Watchlist
        ├── widgets/         CoinTile, PriceChart, Sparkline, cards ...
        └── utils/           theme, formatters, config
```

## Getting started

**Requirements:** [Flutter SDK](https://docs.flutter.dev/get-started/install), an Android emulator or device. Node.js 18 or newer is only needed for the localhost setup.

### 0. Clone the repository

```bash
git clone https://github.com/balakumardeveloper/crypto-research.git
cd crypto-research
```

### Setup A: Run everything on localhost

**1. Start the backend**

```bash
cd backend
npm install
cp .env.example .env     # optional; the defaults work
npm start                # http://localhost:3000
```

On Windows PowerShell, use `copy .env.example .env` instead of `cp`.

Check it: open `http://localhost:3000/api/health` (should return `{"status":"ok"}`) and `http://localhost:3000/api/coins?perPage=5`. The response contains `"source": "live"` when CoinGecko is reachable, or `"mock"` when it is not.

**2. Run the Flutter app** (in a second terminal)

```bash
cd app
flutter pub get
flutter run
```

On the Android emulator no extra settings are needed: the app uses `http://10.0.2.2:3000` by default, which is the emulator's address for your computer's localhost.

### Setup B: Use the deployed backend (Render)

```bash
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=https://crypto-research-api-i0mk.onrender.com
```

### Choosing the backend URL

| Where the app runs | Command |
|---|---|
| Android emulator + local backend | `flutter run` (default `http://10.0.2.2:3000`) |
| iOS simulator + local backend | `flutter run --dart-define=API_BASE_URL=http://localhost:3000` |
| Real phone on the same Wi-Fi + local backend | `flutter run --dart-define=API_BASE_URL=http://<laptop-ip>:3000` |
| Any device + deployed backend | `flutter run --dart-define=API_BASE_URL=https://crypto-research-api-i0mk.onrender.com` |

### Build a release APK

```bash
cd app
flutter build apk --release --dart-define=API_BASE_URL=https://crypto-research-api-i0mk.onrender.com
```

The file is created at `app/build/app/outputs/flutter-apk/app-release.apk`. The build uses the deployed backend, so the phone does not need your computer.

## Deployed backend (Render)

The backend runs as a free Render web service (root directory `backend`, build `npm install`, start `npm start`).

Try it in a browser:

- [`/api/health`](https://crypto-research-api-i0mk.onrender.com/api/health)
- [`/api/coins?perPage=5`](https://crypto-research-api-i0mk.onrender.com/api/coins?perPage=5)
- [`/api/market/stats`](https://crypto-research-api-i0mk.onrender.com/api/market/stats)

Good to know:

- **Cold start:** free instances sleep when idle, so the first request can take 30–60 seconds. Open `/api/health` once and then use the app normally.
- **Data source:** every response has a `source` field. `live` = fresh from CoinGecko, `cache` = served from the 60 s cache, `stale-cache` = CoinGecko failed so the last good data was used (shown as **CACHED** in the app), `mock` = sample data (shown as **DEMO**).
- On a shared cloud host the free CoinGecko API can rate limit requests, so **CACHED** appears more often on the deployed backend than on localhost.
- The watchlist file is stored on Render's temporary disk and can reset when the service restarts.

## Backend API

| Method | Path | Description |
|---|---|---|
| GET | `/api/health` | Health check |
| GET | `/api/coins` | Query: `page`, `perPage` (max 50), `search`, `filter` (all / gainers / losers), `sort` (market_cap / price / volume / change24h / name), `order` (asc / desc) |
| GET | `/api/coins/:id` | Coin details |
| GET | `/api/coins/:id/chart?days=` | `days`: 1, 7, 30, 90 or 365; returns `[[timestampMs, price], ...]` |
| GET | `/api/market/stats` | Global stats plus top gainers and losers |
| GET | `/api/watchlist` | Uses the `x-device-id` header |
| POST | `/api/watchlist` | Body: `{ "coinId": "bitcoin" }` |
| DELETE | `/api/watchlist/:id` | Remove a coin |

Every data response includes `source`: `live`, `cache`, `stale-cache` or `mock`.

More backend details (environment variables, deployment): see [backend/README.md](backend/README.md).

## Design notes

- **State management:** Provider (`ChangeNotifier`). Market list requests carry a request id, so slow responses from an old search or filter never overwrite newer results.
- **Watchlist** uses optimistic updates and rolls back if the backend call fails.
- **Search** is debounced (400 ms) and runs against the top 100 coins by market cap.
- **Charts** use the index of each point as the x value, so labels and tooltips read the real timestamp from the data.
- **Rate-limit friendly backend:** simultaneous requests for the same data share one CoinGecko call, and a rate-limited call is retried once.

## Known limitations

- No user accounts. The watchlist is tied to a random device id created on first launch.
- Prices are in USD only.
- The watchlist is stored in a JSON file. On free hosting with an ephemeral disk it can be reset when the server restarts.
- A free-tier host may take 30–60 seconds to wake up on the first request.

## Author

Built by Balakumar V · [GitHub](https://github.com/balakumardeveloper) · [LinkedIn](https://www.linkedin.com/in/balakumar--v)
