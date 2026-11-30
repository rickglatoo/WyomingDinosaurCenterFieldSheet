// Public browser configuration for the existing production site.
// Staging builds generate their own file; never put server secrets here.
globalThis.WDC_CONFIG = Object.freeze({
  "environment": "production",
  "supabaseUrl": "https://xgvulkoqtqvgyprggvay.supabase.co",
  "supabaseAnonKey": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhndnVsa29xdHF2Z3lwcmdndmF5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI0MjEwNTUsImV4cCI6MjA5Nzk5NzA1NX0.-918Ro2JqRI251SgZPpMmpi0gfxrM6jUSGuXz7tBYVE"
});
