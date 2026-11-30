import { readFile, mkdir, writeFile, copyFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import vm from 'node:vm';
import { createHash } from 'node:crypto';
import { createRequire } from 'node:module';

const root = fileURLToPath(new URL('../', import.meta.url));
const { createEnvironment } = createRequire(import.meta.url)('../runtime-config.js');

export async function build(environment, output, variables = process.env) {
  if (!['production', 'staging'].includes(environment)) throw new Error('Usage: node scripts/build.mjs <production|staging> [output]');
  const context = vm.createContext({});
  vm.runInContext(await readFile(path.join(root, 'config.js'), 'utf8'), context);
  const defaults = environment === 'production' ? context.WDC_CONFIG : {};
  const config = {
    environment,
    supabaseUrl: variables.SUPABASE_URL || defaults.supabaseUrl,
    supabaseAnonKey: variables.SUPABASE_ANON_KEY || defaults.supabaseAnonKey
  };
  createEnvironment(config); // Fail before producing a deployable artifact.
  const destination = path.resolve(output || path.join(root, 'dist', environment));
  // Never let a mistaken output path overwrite the source app.
  if (destination === root.replace(/[\\/]$/, '') || root.startsWith(destination + path.sep)) {
    throw new Error('Choose a build output directory outside the source files.');
  }
  await mkdir(destination, { recursive: true });
  const configText = `// Generated public browser configuration.\nglobalThis.WDC_CONFIG = Object.freeze(${JSON.stringify(config, null, 2)});\n`;
  await writeFile(path.join(destination, 'config.js'), configText);
  const assets = ['index.html', 'runtime-config.js', 'manifest.json', 'WDC_fieldApp.png'];
  const hash = createHash('sha256').update(configText);
  for (const asset of assets) {
    const contents = await readFile(path.join(root, asset));
    hash.update(contents);
    if (asset === 'manifest.json' && environment === 'staging') {
      const manifest = JSON.parse(contents);
      manifest.name = 'WDC Field App — Staging';
      manifest.short_name = 'WDC Staging';
      await writeFile(path.join(destination, asset), JSON.stringify(manifest, null, 2) + '\n');
    } else await copyFile(path.join(root, asset), path.join(destination, asset));
  }
  const worker = await readFile(path.join(root, 'sw.js'), 'utf8');
  hash.update(worker);
  const revision = hash.digest('hex').slice(0, 16);
  await writeFile(path.join(destination, 'sw.js'), worker.replace("'source-v21'", `'${revision}'`));
  await writeFile(path.join(destination, '.nojekyll'), '');
  return destination;
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try { console.log('Built ' + await build(process.argv[2], process.argv[3])); }
  catch (error) { console.error(error.message); process.exitCode = 1; }
}
