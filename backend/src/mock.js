// Mock data used when CoinGecko is unreachable / rate-limited, or FORCE_MOCK=true.
// Values are static sample numbers, NOT real market data.

const base = [
  ['bitcoin', 'btc', 'Bitcoin', 97000, 1920e9, 45e9, 19.8e6, 21e6, 21e6, 1.2],
  ['ethereum', 'eth', 'Ethereum', 3600, 433e9, 22e9, 120.4e6, null, null, -0.8],
  ['tether', 'usdt', 'Tether', 1, 140e9, 80e9, 140e9, null, null, 0.01],
  ['binancecoin', 'bnb', 'BNB', 690, 100e9, 2.1e9, 145e6, 145e6, 200e6, 2.4],
  ['solana', 'sol', 'Solana', 235, 112e9, 5.5e9, 477e6, null, null, 4.7],
  ['ripple', 'xrp', 'XRP', 2.4, 137e9, 9e9, 57e9, 100e9, 100e9, -2.1],
  ['usd-coin', 'usdc', 'USDC', 1, 42e9, 7e9, 42e9, null, null, 0.0],
  ['cardano', 'ada', 'Cardano', 1.05, 37e9, 1.8e9, 35.6e9, 45e9, 45e9, -3.3],
  ['dogecoin', 'doge', 'Dogecoin', 0.42, 62e9, 4.2e9, 147e9, null, null, 6.8],
  ['tron', 'trx', 'TRON', 0.27, 23e9, 1.1e9, 86e9, null, null, 1.9],
  ['avalanche-2', 'avax', 'Avalanche', 48, 19.5e9, 0.9e9, 407e6, 720e6, 720e6, -1.4],
  ['chainlink', 'link', 'Chainlink', 24, 15e9, 0.8e9, 626e6, 1e9, 1e9, 3.1],
  ['polkadot', 'dot', 'Polkadot', 8.9, 13.7e9, 0.5e9, 1.5e9, null, null, -0.6],
  ['litecoin', 'ltc', 'Litecoin', 108, 8.1e9, 0.7e9, 75e6, 84e6, 84e6, 0.9],
  ['shiba-inu', 'shib', 'Shiba Inu', 0.000027, 15.9e9, 0.9e9, 589e12, 1e15, null, -4.2],
];

// small seeded PRNG so mock charts look the same every time
function rng(seedStr) {
  let h = 2166136261;
  for (const ch of seedStr) h = Math.imul(h ^ ch.charCodeAt(0), 16777619);
  return () => {
    h += 0x6d2b79f5;
    let t = Math.imul(h ^ (h >>> 15), 1 | h);
    t ^= t + Math.imul(t ^ (t >>> 7), 61 | t);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function priceSeries(id, price, days, points) {
  const rand = rng(`${id}-${days}`);
  const out = [];
  let p = price;
  const vol = days === 1 ? 0.004 : days <= 7 ? 0.01 : 0.02;
  for (let i = 0; i < points; i++) {
    out.unshift(p);
    p = p * (1 + (rand() - 0.5) * 2 * vol);
  }
  return out;
}

const coins = base.map(([id, symbol, name, price, marketCap, volume, circ, total, max, change], i) => ({
  id,
  symbol,
  name,
  image: `https://assets.coingecko.com/coins/images/${i + 1}/small/${id}.png`,
  price,
  marketCap,
  marketCapRank: i + 1,
  volume,
  high24h: price * 1.03,
  low24h: price * 0.97,
  change24h: change,
  circulatingSupply: circ,
  totalSupply: total,
  maxSupply: max,
  sparkline: priceSeries(id, price, 7, 56),
}));

function mockCoins() {
  return coins;
}

function mockCoinDetail(id) {
  const c = coins.find((x) => x.id === id);
  if (!c) return null;
  return {
    ...c,
    description: `${c.name} is shown with sample (mock) data because the live API is currently unavailable.`,
    homepage: null,
    ath: c.price * 1.4,
    atl: c.price * 0.02,
    change7d: c.change24h * 2.1,
    change30d: c.change24h * 4.3,
  };
}

function mockChart(id, days) {
  const c = coins.find((x) => x.id === id);
  if (!c) return null;
  const points = days === 1 ? 96 : 120;
  const series = priceSeries(id, c.price, days, points);
  const end = Date.now();
  const step = (days * 24 * 3600 * 1000) / points;
  return series.map((p, i) => [Math.round(end - (points - 1 - i) * step), p]);
}

function mockGlobal() {
  return {
    totalMarketCap: 3.6e12,
    totalVolume24h: 160e9,
    marketCapChange24h: 1.4,
    btcDominance: 53.2,
    ethDominance: 12.1,
    activeCryptocurrencies: 14000,
  };
}

module.exports = { mockCoins, mockCoinDetail, mockChart, mockGlobal };
