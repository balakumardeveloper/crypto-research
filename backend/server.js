require('dotenv').config();
const express = require('express');
const cors = require('cors');
const gecko = require('./src/coingecko');
const watchlist = require('./src/watchlist');

const app = express();
app.use(cors());
app.use(express.json());

const COIN_ID = /^[a-z0-9-]{1,60}$/; // blocks anything weird before we build upstream URLs
const SORTS = ['market_cap', 'price', 'volume', 'change24h', 'name'];
const DAYS = [1, 7, 30, 90, 365];

const deviceId = (req) => String(req.header('x-device-id') || 'default').slice(0, 64);
const num = (v, d) => (Number.isFinite(parseInt(v, 10)) ? parseInt(v, 10) : d);

app.get('/api/health', (_req, res) => res.json({ status: 'ok' }));

// ---------- Coin list: search, filter, sort, pagination ----------
app.get('/api/coins', async (req, res) => {
  const { data, source } = await gecko.getMarkets();

  const page = Math.max(1, num(req.query.page, 1));
  const perPage = Math.min(50, Math.max(1, num(req.query.perPage, 20)));
  const search = String(req.query.search || '').trim().toLowerCase();
  const filter = String(req.query.filter || 'all');
  const sort = SORTS.includes(req.query.sort) ? req.query.sort : 'market_cap';
  const order = req.query.order === 'asc' ? 'asc' : 'desc';

  let list = data.slice();
  if (search) {
    list = list.filter((c) => c.name.toLowerCase().includes(search) || c.symbol.toLowerCase().includes(search));
  }
  if (filter === 'gainers') list = list.filter((c) => (c.change24h ?? 0) > 0);
  if (filter === 'losers') list = list.filter((c) => (c.change24h ?? 0) < 0);

  const key = { market_cap: 'marketCap', price: 'price', volume: 'volume', change24h: 'change24h', name: 'name' }[sort];
  list.sort((a, b) => {
    const x = a[key] ?? 0;
    const y = b[key] ?? 0;
    const cmp = typeof x === 'string' ? x.localeCompare(y) : x - y;
    return order === 'asc' ? cmp : -cmp;
  });

  const total = list.length;
  const coins = list.slice((page - 1) * perPage, page * perPage);
  res.json({ source, page, perPage, total, totalPages: Math.ceil(total / perPage), coins });
});

// ---------- Coin detail ----------
app.get('/api/coins/:id', async (req, res) => {
  const id = req.params.id;
  if (!COIN_ID.test(id)) return res.status(400).json({ error: 'Invalid coin id' });

  const { data, source, error } = await gecko.getCoinDetail(id);
  if (!data) {
    const notFound = !error || error.includes('404');
    return res.status(notFound ? 404 : 503).json({ error: notFound ? 'Coin not found' : 'Market data temporarily unavailable' });
  }
  res.json({ source, coin: data });
});

// ---------- Price chart ----------
app.get('/api/coins/:id/chart', async (req, res) => {
  const id = req.params.id;
  if (!COIN_ID.test(id)) return res.status(400).json({ error: 'Invalid coin id' });
  const days = DAYS.includes(num(req.query.days, 7)) ? num(req.query.days, 7) : 7;

  const { data, source, error } = await gecko.getChart(id, days);
  if (!data) {
    const notFound = !error || error.includes('404');
    return res.status(notFound ? 404 : 503).json({ error: notFound ? 'Coin not found' : 'Chart data temporarily unavailable' });
  }
  res.json({ source, days, prices: data });
});

// ---------- Market statistics ----------
app.get('/api/market/stats', async (_req, res) => {
  const [g, m] = await Promise.all([gecko.getGlobal(), gecko.getMarkets()]);
  const withChange = m.data.filter((c) => c.change24h != null);
  const byChange = withChange.slice().sort((a, b) => b.change24h - a.change24h);
  res.json({
    source: g.source === 'live' && m.source === 'live' ? 'live' : g.source === 'mock' || m.source === 'mock' ? 'mock' : 'cache',
    global: g.data,
    topGainers: byChange.slice(0, 5),
    topLosers: byChange.slice(-5).reverse(),
  });
});

// ---------- Watchlist ----------
app.get('/api/watchlist', async (req, res) => {
  const ids = watchlist.getIds(deviceId(req));
  const { data, source } = await gecko.getMarkets();
  const coins = ids.map((id) => data.find((c) => c.id === id)).filter(Boolean);
  res.json({ source, ids, coins });
});

app.post('/api/watchlist', (req, res) => {
  const coinId = req.body?.coinId;
  if (typeof coinId !== 'string' || !COIN_ID.test(coinId)) return res.status(400).json({ error: 'coinId is required' });
  res.status(201).json({ ids: watchlist.add(deviceId(req), coinId) });
});

app.delete('/api/watchlist/:id', (req, res) => {
  if (!COIN_ID.test(req.params.id)) return res.status(400).json({ error: 'Invalid coin id' });
  res.json({ ids: watchlist.remove(deviceId(req), req.params.id) });
});

// ---------- Fallbacks ----------
app.use((_req, res) => res.status(404).json({ error: 'Route not found' }));
app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: 'Something went wrong' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Crypto backend running on http://localhost:${PORT}`));
