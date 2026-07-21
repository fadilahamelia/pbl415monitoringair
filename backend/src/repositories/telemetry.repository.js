const db = require('../db/db');

function toNumberOrNull(v) {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

async function ensureDevice(deviceId, { deviceName, ipAddress, location } = {}) {
  if (!deviceId) return;

  // devices table uses device_id (varchar UNIQUE)
  const sql = `
    INSERT INTO devices (device_id, device_name, ip_address, location)
    VALUES ($1, $2, $3, $4)
    ON CONFLICT (device_id) DO NOTHING;
  `;

  await db.query(sql, [deviceId, deviceName || null, ipAddress || null, location || null]);
}

async function insertTelemetry(payload = {}) {
  const deviceId = String(payload.deviceId || payload.device_id || 'unknown-device');

  const turbidity = toNumberOrNull(payload.turbidity);
  const ph = toNumberOrNull(payload.ph);
  const tds = toNumberOrNull(payload.tds);
  const temperature = toNumberOrNull(payload.temperature);

  const sensor_timestamp = payload.timestamp ? new Date(payload.timestamp) : new Date();
  if (Number.isNaN(sensor_timestamp.getTime())) {
    // If timestamp is invalid, default to now.
    // eslint-disable-next-line no-param-reassign
    payload.timestamp = null;
  }

  // If your schema wants NOT NULL sensor_timestamp, ensure we always insert a valid time.
  const finalTimestamp = payload.timestamp ? sensor_timestamp : new Date();

  // Insert device row if missing.
  await ensureDevice(deviceId);

  const sql = `
    INSERT INTO telemetry (device_id, turbidity, ph, tds, temperature, sensor_timestamp)
    VALUES ($1, $2, $3, $4, $5, $6)
    RETURNING
      id,
      device_id,
      turbidity,
      ph,
      tds,
      temperature,
      sensor_timestamp,
      received_at;
  `;

  const params = [deviceId, turbidity, ph, tds, temperature, finalTimestamp.toISOString()];

  const { rows } = await db.query(sql, params);
  return rows[0] || null;
}

async function getLatestTelemetry() {
  const sql = `
    SELECT
      id,
      device_id,
      turbidity,
      ph,
      tds,
      temperature,
      sensor_timestamp,
      received_at
    FROM telemetry
    ORDER BY sensor_timestamp DESC
    LIMIT 1;
  `;

  const { rows } = await db.query(sql);
  return rows[0] || null;
}

async function getPreviousTelemetry(latestId) {
  const sql = `
    SELECT
      id,
      device_id,
      turbidity,
      ph,
      tds,
      temperature,
      sensor_timestamp,
      received_at
    FROM telemetry
    WHERE id < $1
    ORDER BY sensor_timestamp DESC
    LIMIT 1;
  `;

  const { rows } = await db.query(sql, [latestId]);
  return rows[0] || null;
}

async function getTelemetryInWindow(period) {
  // period values expected: 1h | 6h | 24h
  const resolved = String(period || '24h');
  const windowInterval =
    resolved === '1h'
      ? '1 hour'
      : resolved === '6h'
        ? '6 hours'
        : '24 hours';

  const sql = `
    SELECT
      id,
      device_id,
      turbidity,
      ph,
      tds,
      temperature,
      sensor_timestamp
    FROM telemetry
    WHERE sensor_timestamp >= NOW() - INTERVAL '${windowInterval}'
    ORDER BY sensor_timestamp ASC;
  `;

  const { rows } = await db.query(sql);
  return rows;
}

module.exports = {
  insertTelemetry,
  getLatestTelemetry,
  getPreviousTelemetry,
  getTelemetryInWindow,
};

