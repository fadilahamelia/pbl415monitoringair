const { Pool } = require('pg');

function getEnv(name, fallback) {
  const value = process.env[name];
  if (value === undefined || value === null || value === '') return fallback;
  return value;``
}

let SUPABASE_DB_URL = getEnv('SUPABASE_DB_URL');
// Normalize: user may paste the Supabase REST endpoint by mistake.
if (SUPABASE_DB_URL) {
  if (SUPABASE_DB_URL.includes('/rest/v1/')) {
    console.warn(
      '[db] SUPABASE_DB_URL looks like a REST endpoint (contains /rest/v1/). Must be a Postgres connection string (postgresql://...).'
    );
    SUPABASE_DB_URL = null;
  }
  // If user mistakenly pastes the REST base URL (ends with /rest/v1/) we already null it above.
}



// Alternative env names if you prefer not to store full URL.
const PGHOST = getEnv('PGHOST');
const PGPORT = getEnv('PGPORT', 5432);
const PGUSER = getEnv('PGUSER');
const PGPASSWORD = getEnv('PGPASSWORD');
const PGDATABASE = getEnv('PGDATABASE', 'postgres');

if (!SUPABASE_DB_URL && (!PGHOST || !PGUSER || !PGPASSWORD)) {
  // eslint-disable-next-line no-console
  console.warn('[db] Missing DB configuration. Set SUPABASE_DB_URL or set PGHOST/PGPORT/PGUSER/PGPASSWORD.');
}

function looksLikeRestEndpoint(s) {
  return typeof s === 'string' && s.includes('/rest/v1/') && (s.endsWith('/') || s.includes('/'));
}

// If user mistakenly pasted Supabase REST endpoint (looks like ...supabase.co/rest/v1/), do not use it.
if (SUPABASE_DB_URL && looksLikeRestEndpoint(SUPABASE_DB_URL)) {
  SUPABASE_DB_URL = null;
}


let pool;

function makePoolFromUrl(connectionString) {
// Supabase connection strings often include password with special chars.
// In .env, the password MUST NOT be quoted and MUST be complete.
// Supabase format: postgresql://postgres:<password>@db.<ref>.supabase.co:5432/postgres
try {
  return new Pool({ connectionString, ssl: { rejectUnauthorized: false } });
} catch (e) {
  // eslint-disable-next-line no-console
  console.error('[db] Invalid SUPABASE_DB_URL value. Ensure password is not truncated or quoted in .env.');
  throw e;
}


}


function makePoolFromParts() {
  return new Pool({
    host: PGHOST,
    port: PGPORT,
    user: PGUSER,
    password: PGPASSWORD,
    database: PGDATABASE,
    ssl: { rejectUnauthorized: false },
  });
}

try {
  pool = SUPABASE_DB_URL ? makePoolFromUrl(SUPABASE_DB_URL) : makePoolFromParts();
} catch (err) {
  // eslint-disable-next-line no-console
  console.error('[db] Failed to create pg pool. Check SUPABASE_DB_URL format.');
  throw err;
}


pool.on('error', (err) => {
  // eslint-disable-next-line no-console
  console.error('[db] pool error:', err);
});


async function query(text, params) {
  return pool.query(text, params);
}

module.exports = {
  query,
  pool,
};

