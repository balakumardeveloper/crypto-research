const mock = require('./mock');

const BASE_URL = 'https://api.coingecko.com/api/v3';
const TTL_MS = (parseInt(process.env.CACHE_TTL_SECONDS, 10) || 60) * 1000;
const cache = new Map();

async function request(path) {
  const headers = { accept: 'application/json' };
  if (process.env.COINGECKO_API_KEY) headers['x-cg-demo-api-key'] = process.env.COINGECKO_API_KEY;

  const res = await fetch(`${BASE_URL}${path}`, { headers, signal: AbortSignal.timeout(8000) });
  if (!res.ok) throw new Error(`CoinGecko HTTP ${res.status}`);
  return res.json();
}

/**
 * Cache-first helper with graceful fallback:
 * fresh cache -> live API -> stale cache -> mock data
 * Returns { data, source, error? } where source tells the app where the data came from.
 */
async function cached(key, fetcher, mockFn) {
  const hit = cache.get(key);
  if (hit && Date.now() - hit.at < TTL_MS) return { data: hit.data, source: 'cache' };

  try {
    if (process.env.FORCE_MOCK === 'true') throw new Error('FORCE_MOCK enabled');
    const data = await fetcher();
    cache.set(key, { data, at: Date.now() });
    return { data, source: 'live' };
  } catch (err) {
    if (hit) return { data: hit.data, source: 'stale-cache', error: err.message };
    return { data: mockFn(), source: 'mock', error: err.message };
  }
}

const mapCoin = (c) => ({
  id: c.id,
  symbol: c.symbol,
  name: c.name,
  image: c.image,
  price: c.current_price,
  marketCap: c.market_cap,
  marketCapRank: c.market_cap_rank,
  volume: c.total_volume,
  high24h: c.high_24h,
  low24h: c.low_24h,
  change24h: c.price_change_percentage_24h,
  circulatingSupply: c.circulating_supply,
  totalSupply: c.total_supply,
  maxSupply: c.max_supply,
  sparkline: c.sparkline_in_7d?.price || [],
});

// One call returns top 100 coins; search/sort/filter/pagination is done in our backend
// so we make very few upstream calls (important for the free-tier rate limit).
function getMarkets() {
  return cached(
    'markets',
    async () => {
      const raw = await request(
        '/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=true&price_change_percentage=24h'
      );
      return raw.map(mapCoin);
    },
    mock.mockCoins
  );
}

function getCoinDetail(id) {
  return cached(
    `coin:${id}`,
    async () => {
      const c = await request(
        `/coins/${id}?localization=false&tickers=false&community_data=false&developer_data=false&sparkline=false`
      );
      const m = c.market_data || {};
      return {
        id: c.id,
        symbol: c.symbol,
        name: c.name,
        image: c.image?.large || c.image?.small,
        description: (c.description?.en || '').replace(/<[^>]*>/g, '').slice(0, 800),
        homepage: c.links?.homepage?.[0] || null,
        price: m.current_price?.usd,
        marketCap: m.market_cap?.usd,
        marketCapRank: c.market_cap_rank,
        volume: m.total_volume?.usd,
        high24h: m.high_24h?.usd,
        low24h: m.low_24h?.usd,
        change24h: m.price_change_percentage_24h,
        change7d: m.price_change_percentage_7d,
        change30d: m.price_change_percentage_30d,
        ath: m.ath?.usd,
        atl: m.atl?.usd,
        circulatingSupply: m.circulating_supply,
        totalSupply: m.total_supply,
        maxSupply: m.max_supply,
      };
    },
    () => mock.mockCoinDetail(id)
  );
}

function getChart(id, days) {
  return cached(
    `chart:${id}:${days}`,
    async () => {
      const raw = await request(`/coins/${id}/market_chart?vs_currency=usd&days=${days}`);
      return raw.prices; // [[timestampMs, price], ...]
    },
    () => mock.mockChart(id, days)
  );
}

function getGlobal() {
  return cached(
    'global',
    async () => {
      const { data } = await request('/global');
      return {
        totalMarketCap: data.total_market_cap?.usd,
        totalVolume24h: data.total_volume?.usd,
        marketCapChange24h: data.market_cap_change_percentage_24h_usd,
        btcDominance: data.market_cap_percentage?.btc,
        ethDominance: data.market_cap_percentage?.eth,
        activeCryptocurrencies: data.active_cryptocurrencies,
      };
    },
    mock.mockGlobal
  );
}

module.exports = { getMarkets, getCoinDetail, getChart, getGlobal };
