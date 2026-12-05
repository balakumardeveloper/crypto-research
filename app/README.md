# Crypto Research App: Flutter client

Mobile client for the Crypto Research project: coin list, coin details with an interactive price chart, market statistics and a watchlist, backed by the Node.js API in [`../backend`](../backend).

Full project documentation (features, architecture, API, deployment): see the [main README](../README.md).

## Run

```bash
flutter pub get
flutter run
```

The app needs a backend. Pick one:

| Backend | Command |
|---|---|
| Local backend on the Android emulator | `flutter run` (default `http://10.0.2.2:3000`; start the backend first, see [`../backend`](../backend)) |
| Deployed backend (Render), any device | `flutter run --dart-define=API_BASE_URL=https://crypto-research-api-i0mk.onrender.com` |
| Local backend on a real phone (same Wi-Fi) | `flutter run --dart-define=API_BASE_URL=http://<laptop-ip>:3000` |
| Local backend on the iOS simulator | `flutter run --dart-define=API_BASE_URL=http://localhost:3000` |

The deployed backend runs on a free Render instance, so the first request after a period of inactivity can take 30–60 seconds.

## Release APK

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://crypto-research-api-i0mk.onrender.com
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Structure

```
lib/
├── models/       Coin, MarketStats, ChartPoint
├── services/     ApiService (Dio)
├── providers/    Market, MarketStats and Watchlist state (Provider)
├── screens/      Splash, Market, CoinDetail, Stats, Watchlist
├── widgets/      CoinTile, PriceChart, Sparkline, AppCard ...
└── utils/        Theme, formatters, app config
assets/
├── fonts/        Manrope (SIL Open Font License)
└── icon/         App icon source images
```

## Main packages

`provider`, `dio`, `fl_chart`, `cached_network_image`, `shimmer`, `intl`, `shared_preferences`

## Data source badge

The Market screen shows where the data comes from:

- **LIVE**: fresh data from CoinGecko, or from the backend's short cache
- **CACHED**: CoinGecko was unavailable, so the backend returned its last good data
- **DEMO**: sample data, used only when no earlier data exists
