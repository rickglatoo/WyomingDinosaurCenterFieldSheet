const { test } = require('node:test');
const assert = require('node:assert/strict');
const vm = require('node:vm');
const { readFileSync } = require('node:fs');
const path = require('node:path');

function worker(scope, cacheNames = []) {
  const handlers = {};
  const deleted = [];
  const precached = [];
  const lookups = [];
  const entries = new Map();
  const prefix = 'wdc-field:' + scope + ':';
  const cache = {
    addAll: async urls => precached.push(...urls),
    match: async request => { lookups.push(request); return entries.get(request.url || request); },
    put: async (request, response) => entries.set(request.url || request, response)
  };
  const context = {
    URL,
    self: {
      registration: { scope },
      addEventListener: (name, handler) => { handlers[name] = handler; },
      skipWaiting: async () => {},
      clients: { claim: async () => {} }
    },
    caches: {
      open: async name => { assert.equal(name, prefix + 'source-v21'); return cache; },
      keys: async () => cacheNames,
      delete: async name => { deleted.push(name); return true; }
    },
    fetch: async () => { throw new Error('offline'); }
  };
  vm.runInNewContext(readFileSync(path.join(__dirname, '../sw.js'), 'utf8'), context);
  return { handlers, deleted, precached, entries, lookups };
}

test('worker precaches relative to its own Pages path and deletes only its own old caches', async () => {
  const scope = 'https://example.github.io/WDC/staging/';
  const prefix = 'wdc-field:' + scope + ':';
  const parent = 'wdc-field:https://example.github.io/WDC/:old';
  const unrelated = 'another-app-cache';
  const app = worker(scope, [prefix + 'old', prefix + 'source-v21', parent, unrelated]);
  let completed;
  app.handlers.install({ waitUntil: task => { completed = task; } });
  await completed;
  assert.equal(app.precached.length, 5);
  assert.ok(app.precached.every(url => url.startsWith(scope)));
  app.handlers.activate({ waitUntil: task => { completed = task; } });
  await completed;
  assert.deepEqual(app.deleted, [prefix + 'old']);
});

test('production worker bypasses staging, database calls and writes', () => {
  const app = worker('https://example.github.io/WDC/');
  for (const [url, method] of [
    ['https://example.github.io/WDC/staging/config.js', 'GET'],
    ['https://stage.supabase.co/rest/v1/locations', 'GET'],
    ['https://stage.supabase.co/storage/v1/object/sign/media/photo', 'GET'],
    ['https://example.github.io/WDC/index.html', 'POST']
  ]) {
    let intercepted = false;
    app.handlers.fetch({ request: { url, method }, respondWith: () => { intercepted = true; } });
    assert.equal(intercepted, false, url);
  }
});

test('offline staging navigation falls back to the staging shell', async () => {
  const scope = 'https://example.github.io/WDC/staging/';
  const app = worker(scope);
  const shell = { body: 'staging shell' };
  app.entries.set(scope + 'index.html', shell);
  let response;
  app.handlers.fetch({
    request: { url: scope, method: 'GET', mode: 'navigate' },
    respondWith: task => { response = task; }
  });
  assert.equal(await response, shell);
  assert.equal(app.lookups.at(-1), scope + 'index.html');
});
