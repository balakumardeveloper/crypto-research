const fs = require('fs');
const path = require('path');

const FILE = path.join(__dirname, '..', 'data', 'watchlist.json');

function readAll() {
  try {
    return JSON.parse(fs.readFileSync(FILE, 'utf8'));
  } catch {
    return {};
  }
}

function writeAll(data) {
  fs.mkdirSync(path.dirname(FILE), { recursive: true });
  fs.writeFileSync(FILE, JSON.stringify(data, null, 2));
}

// Watchlists are stored per device id so multiple testers don't overwrite each other.
function getIds(deviceId) {
  return readAll()[deviceId] || [];
}

function add(deviceId, coinId) {
  const all = readAll();
  const list = all[deviceId] || [];
  if (!list.includes(coinId)) list.push(coinId);
  all[deviceId] = list;
  writeAll(all);
  return list;
}

function remove(deviceId, coinId) {
  const all = readAll();
  all[deviceId] = (all[deviceId] || []).filter((id) => id !== coinId);
  writeAll(all);
  return all[deviceId];
}

module.exports = { getIds, add, remove };
