const { test } = require('node:test');
const assert = require('node:assert/strict');
const { readFileSync, mkdtempSync, rmSync, existsSync } = require('node:fs');
const { tmpdir } = require('node:os');
const path = require('node:path');
const vm = require('node:vm');
const { createEnvironment, PRODUCTION_REF } = require('../runtime-config.js');

const config = (environment, projectRef, role = 'anon') => ({
  environment,
  supabaseUrl: `https://${projectRef}.supabase.co`,
  supabaseAnonKey: 'header.' + Buffer.from(JSON.stringify({ role, ref: projectRef })).toString('base64url') + '.signature'
});

test('staging rejects production project, wrong-project keys and server credentials', () => {
  assert.throws(() => createEnvironment(config('staging', PRODUCTION_REF)), /separate/);
  assert.throws(() => createEnvironment(config('production', 'stagingref')), /separate/);
  assert.throws(() => createEnvironment(config('staging', 'stagingref', 'service_role')), /anon key/);
  assert.throws(() => createEnvironment({ ...config('staging', 'stagingref'), supabaseAnonKey: 'sb_secret_test' }), /never/);
  assert.throws(() => createEnvironment({ ...config('staging', 'stagingref'), supabaseAnonKey: config('production', PRODUCTION_REF).supabaseAnonKey }), /belong/);
  assert.throws(() => createEnvironment(config('production', PRODUCTION_REF), '/app/staging/'), /staging URL/);
  assert.throws(() => createEnvironment({ ...config('staging', 'stagingref'), supabaseAnonKey: '' }), /required/);
});

test('staging cannot read legacy production queues, photos, cached sites or sessions', () => {
  const production = createEnvironment(config('production', PRODUCTION_REF));
  const staging = createEnvironment(config('staging', 'stagingref'));
  for (const key of ['wdc_offline_queue', 'wdc_sites_cache', 'wdc_active_site']) {
    assert.equal(production.storageKey(key), key);
    assert.notEqual(staging.storageKey(key), key);
    assert.notEqual(staging.storageKey(key), createEnvironment(config('staging', 'otherref')).storageKey(key));
  }
  assert.equal(production.photoDBName, 'wdc-field-photos');
  assert.notEqual(staging.photoDBName, production.photoDBName);
  assert.deepEqual(production.authOptions, {});
  assert.ok(staging.authOptions.storageKey.includes('stagingref'));
});

test('both builds are complete and invalid staging inputs produce no artifact', async () => {
  const { build } = await import('../scripts/build.mjs');
  const directory = mkdtempSync(path.join(tmpdir(), 'wdc-build-'));
  try {
    await assert.rejects(build('staging', path.join(directory, 'invalid'), {}));
    assert.equal(existsSync(path.join(directory, 'invalid')), false);
    const prod = await build('production', path.join(directory, 'production'), {});
    const staged = config('staging', 'stagingref');
    const stage = await build('staging', path.join(directory, 'staging'), { SUPABASE_URL: staged.supabaseUrl, SUPABASE_ANON_KEY: staged.supabaseAnonKey });
    for (const dir of [prod, stage]) {
      for (const asset of ['config.js', 'runtime-config.js', 'index.html', 'sw.js', 'manifest.json', 'WDC_fieldApp.png', '.nojekyll']) {
        assert.doesNotThrow(() => readFileSync(path.join(dir, asset)));
      }
      const html = readFileSync(path.join(dir, 'index.html'), 'utf8');
      for (const match of html.matchAll(/<script>([\s\S]*?)<\/script>/g)) new vm.Script(match[1]);
    }
    const stageConfig = {};
    vm.runInNewContext(readFileSync(path.join(stage, 'config.js'), 'utf8'), stageConfig);
    assert.equal(stageConfig.WDC_CONFIG.environment, 'staging');
    assert.ok(!readFileSync(path.join(stage, 'config.js'), 'utf8').includes(PRODUCTION_REF));
    assert.notEqual(readFileSync(path.join(stage, 'sw.js'), 'utf8'), readFileSync(path.join(prod, 'sw.js'), 'utf8'));
    assert.match(JSON.parse(readFileSync(path.join(stage, 'manifest.json'))).name, /Staging/);
  } finally { rmSync(directory, { recursive: true, force: true }); }
});

test('fresh database baseline matches the setup schema and verified production field types', () => {
  const schema = readFileSync(path.join(__dirname, '../supabase-schema.sql'), 'utf8');
  assert.equal(schema, readFileSync(path.join(__dirname, '../supabase/migrations/20261130000000_initial_schema.sql'), 'utf8'));
  assert.match(schema, /"is_archived"\s+boolean/);
  // Preserve production's current types; boolean conversion is a future migration.
  assert.match(schema, /"approx_position_known"\s+text/);
  assert.match(schema, /"ready_for_removal"\s+text/);
});
