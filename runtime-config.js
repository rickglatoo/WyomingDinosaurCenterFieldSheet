// Shared by the browser and build checks. Only public Supabase keys belong here.
(function (root) {
  const PRODUCTION_REF = 'xgvulkoqtqvgyprggvay';

  function createEnvironment(config, pathname = '') {
    if (!config || !['production', 'staging'].includes(config.environment)) {
      throw new Error('Choose a production or staging app configuration.');
    }
    const url = new URL(config.supabaseUrl);
    if (url.protocol !== 'https:' || !/^[a-z0-9]+\.supabase\.co$/.test(url.hostname) ||
        url.username || url.password || url.port || url.search || url.hash || url.pathname !== '/') {
      throw new Error('Use a Supabase project HTTPS URL.');
    }
    const projectRef = url.hostname.split('.')[0];
    const production = config.environment === 'production';
    if (production && /\/staging(?:\/|$)/i.test(pathname)) {
      throw new Error('A staging URL cannot load the production configuration.');
    }
    if (production !== (projectRef === PRODUCTION_REF)) {
      throw new Error('Staging and production must use separate Supabase projects.');
    }
    const key = config.supabaseAnonKey;
    if (typeof key !== 'string' || !key.trim()) throw new Error('A public Supabase key is required.');
    if (!/^sb_publishable_[A-Za-z0-9_-]+$/.test(key)) {
      let claims;
      try { claims = JSON.parse(atob(key.split('.')[1].replace(/-/g, '+').replace(/_/g, '/'))); }
      catch { throw new Error('Use an anon JWT or publishable key, never a secret/service-role key.'); }
      if (claims.role !== 'anon' || claims.ref !== projectRef) {
        throw new Error('The anon key must belong to the selected Supabase project.');
      }
    }
    // Keep existing production drafts/photos/sessions accessible after upgrading.
    // Staging never reads or migrates legacy production browser storage.
    const prefix = production ? '' : `staging_${projectRef}_`;
    return Object.freeze({
      ...config,
      supabaseUrl: url.origin,
      projectRef,
      storageKey: name => prefix + name,
      photoDBName: prefix + 'wdc-field-photos',
      authOptions: production ? {} : { storageKey: prefix + 'auth' }
    });
  }

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = { createEnvironment, PRODUCTION_REF };
  } else {
    try { root.WDC_ENV = createEnvironment(root.WDC_CONFIG, root.location.pathname); }
    catch (error) {
      document.addEventListener('DOMContentLoaded', () => {
        document.body.textContent = 'App configuration error: ' + error.message;
      });
      throw error;
    }
  }
})(globalThis);
