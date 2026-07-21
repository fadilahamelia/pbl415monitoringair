function resolvePeriod(period) {
  const normalized = String(period || '24h').toLowerCase();
  if (normalized === '1h' || normalized === '6h' || normalized === '24h') {
    return normalized;
  }
  return '24h';
}

const telemetryRepository = require('../repositories/telemetry.repository');


function toNumber(value) {
  if (value === null || value === undefined || value === '') {
    return null;
  }

  const parsed = Number(value);
  return Number.isFinite(parsed) ? parsed : null;
}

function formatTimeLabel(timestamp) {
  const date = new Date(timestamp);

  if (Number.isNaN(date.getTime())) {
    return '--:--';
  }

  return date.toLocaleTimeString('en-GB', {
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
  });
}

function formatTrendValue(value) {
  if (!Number.isFinite(value) || value === 0) {
    return 'Stabil';
  }

  const formatted = Math.abs(value).toFixed(1).replace(/\.0$/, '');
  return `${value > 0 ? '+' : '-'}${formatted}`;
}

function classifyTurbidity(value) {
  if (!Number.isFinite(value)) {
    return { status: 'Tidak diketahui', statusLevel: 'warning' };
  }

  if (value <= 5) {
    return { status: 'Jernih', statusLevel: 'good' };
  }

  if (value <= 10) {
    return { status: 'Sedang', statusLevel: 'warning' };
  }

  return { status: 'Keruh', statusLevel: 'danger' };
}

function classifyPh(value) {
  if (!Number.isFinite(value)) {
    return { status: 'Tidak diketahui', statusLevel: 'warning' };
  }

  if (value >= 6.5 && value <= 8.5) {
    return { status: 'Normal', statusLevel: 'good' };
  }

  return { status: 'Perlu dicek', statusLevel: 'warning' };
}

function classifyTds(value) {
  if (!Number.isFinite(value)) {
    return { status: 'Tidak diketahui', statusLevel: 'warning' };
  }

  if (value < 300) {
    return { status: 'Baik', statusLevel: 'good' };
  }

  if (value < 350) {
    return { status: 'Sedang', statusLevel: 'warning' };
  }

  return { status: 'Tinggi', statusLevel: 'danger' };
}

function classifyTemperature(value) {
  if (!Number.isFinite(value)) {
    return { status: 'Tidak diketahui', statusLevel: 'warning' };
  }

  if (value >= 24 && value <= 30) {
    return { status: 'Normal', statusLevel: 'good' };
  }

  return { status: 'Perlu dicek', statusLevel: 'warning' };
}

function getMetricValue(reading, key, fallback) {
  const value = reading ? reading[key] : null;
  return Number.isFinite(value) ? value : fallback;
}

async function recordTelemetry(payload = {}) {
  // keep original validation behavior: require at least one numeric sensor
  const turbidity = toNumber(payload.turbidity);
  const ph = toNumber(payload.ph);
  const tds = toNumber(payload.tds);
  const temperature = toNumber(payload.temperature);

  const hasValue = [turbidity, ph, tds, temperature].some((value) => Number.isFinite(value));
  if (!hasValue) return null;

  return telemetryRepository.insertTelemetry({
    ...payload,
    deviceId: payload.deviceId || payload.device_id,
    turbidity,
    ph,
    tds,
    temperature,
  });
}

async function getLatestReading() {
  const row = await telemetryRepository.getLatestTelemetry();
  if (!row) return null;

  // normalize to old shape expected by the rest of service
  return {
    id: row.id,
    deviceId: row.device_id,
    turbidity: row.turbidity,
    ph: row.ph,
    tds: row.tds,
    temperature: row.temperature,
    timestamp: row.sensor_timestamp,
  };
}

async function getPreviousReading() {
  const latest = await telemetryRepository.getLatestTelemetry();
  if (!latest) return null;

  const prev = await telemetryRepository.getPreviousTelemetry(latest.id);
  if (!prev) return null;

  return {
    id: prev.id,
    deviceId: prev.device_id,
    turbidity: prev.turbidity,
    ph: prev.ph,
    tds: prev.tds,
    temperature: prev.temperature,
    timestamp: prev.sensor_timestamp,
  };
}

async function getReadingsInWindow(period) {
  const rows = await telemetryRepository.getTelemetryInWindow(period);
  return rows.map((row) => ({
    id: row.id,
    deviceId: row.device_id,
    turbidity: row.turbidity,
    ph: row.ph,
    tds: row.tds,
    temperature: row.temperature,
    timestamp: row.sensor_timestamp,
  }));
}


async function getLatestDashboard(period) {
  const resolvedPeriod = resolvePeriod(period);
  const latestReading = await getLatestReading();
  const previousReading = await getPreviousReading();


  if (!latestReading) {
    return {
      period: resolvedPeriod,
      updatedLabel: null,
      warning: null,
      metrics: {
        turbidity: null,
        ph: null,
        tds: null,
        temperature: null,
      },
      currentCondition: 'Belum ada data sensor yang masuk dari ESP.',
    };
  }

  const turbidity = getMetricValue(latestReading, 'turbidity', 2.4);
  const ph = getMetricValue(latestReading, 'ph', 7.2);
  const tds = getMetricValue(latestReading, 'tds', 312);
  const temperature = getMetricValue(latestReading, 'temperature', 26.8);
  const previousTurbidity = getMetricValue(previousReading, 'turbidity', turbidity);
  const previousPh = getMetricValue(previousReading, 'ph', ph);
  const previousTds = getMetricValue(previousReading, 'tds', tds);
  const previousTemperature = getMetricValue(previousReading, 'temperature', temperature);
  const latestTimestamp = new Date(latestReading.timestamp);
  const isTimestampValid = !Number.isNaN(latestTimestamp.getTime());
  const updatedLabel = isTimestampValid
    ? `UPDATED ${latestTimestamp.toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit', hour12: false })}`
    : 'UPDATED JUST NOW';
  const warningLevel = classifyTds(tds).statusLevel;
  const currentConditionParts = [];

  if (Number.isFinite(turbidity)) {
    currentConditionParts.push(`Kekeruhan ${turbidity.toFixed(1)} NTU`);
  }

  if (Number.isFinite(ph)) {
    currentConditionParts.push(`pH ${ph.toFixed(1)}`);
  }

  if (Number.isFinite(tds)) {
    currentConditionParts.push(`TDS ${Math.round(tds)} ppm`);
  }

  if (Number.isFinite(temperature)) {
    currentConditionParts.push(`Suhu ${temperature.toFixed(1)}°C`);
  }

  const aiRecommendation = getAiRecommendation(latestReading);

  return {
    period: resolvedPeriod,
    updatedLabel,
    warning: {
      title: warningLevel === 'danger' ? 'TDS melewati batas aman' : 'TDS mendekati batas atas (350 ppm)',
      subtitle: warningLevel === 'danger' ? 'Perlu tindakan segera' : 'Pantau perkembangan',
      level: warningLevel,
    },
    metrics: {
      turbidity: {
        value: turbidity,
        unit: 'NTU',
        ...classifyTurbidity(turbidity),
        trend: formatTrendValue(turbidity - previousTurbidity),
        trendUp: turbidity >= previousTurbidity,
      },
      ph: {
        value: ph,
        unit: '',
        ...classifyPh(ph),
        trend: formatTrendValue(ph - previousPh),
        trendUp: ph >= previousPh,
      },
      tds: {
        value: tds,
        unit: 'ppm',
        ...classifyTds(tds),
        trend: formatTrendValue(tds - previousTds),
        trendUp: tds >= previousTds,
      },
      temperature: {
        value: temperature,
        unit: '°C',
        ...classifyTemperature(temperature),
        trend: formatTrendValue(temperature - previousTemperature),
        trendUp: temperature >= previousTemperature,
      },
    },
    currentCondition: currentConditionParts.length
      ? `Kondisi air saat ini: ${currentConditionParts.join(', ')}.`
      : 'Kondisi air saat ini stabil dan masih dalam pantauan.',
    recommendation: aiRecommendation,
  };
}

async function getSensorHistory(period) {
  const resolvedPeriod = resolvePeriod(period);
  const readingsInWindow = await getReadingsInWindow(resolvedPeriod);


  if (readingsInWindow.length === 0) {
    return {
      period: resolvedPeriod,
      points: [],
    };
  }

  const turbidityReadings = readingsInWindow
    .filter((reading) => Number.isFinite(reading.turbidity))
    .slice(-12);

  return {
    period: resolvedPeriod,
    points: turbidityReadings.map((reading, index) => ({
      label: formatTimeLabel(reading.timestamp),
      x: index,
      y: reading.turbidity,
    })),
  };
}

async function getDeviceStatus() {
  const latestReading = 
  await getLatestReading();
  const latestTimestamp = latestReading ? new Date(latestReading.timestamp) : null;

  const isOnline = latestTimestamp && !Number.isNaN(latestTimestamp.getTime())
    ? Date.now() - latestTimestamp.getTime() <= 5 * 60 * 1000
    : true;

  return {
    name: latestReading?.deviceId || 'ESP32 DevKit V1',
    ip: '192.168.1.100',
    online: isOnline,
    lastSeen: latestReading ? latestReading.timestamp : null,
    sensors: [
      { name: 'Sensor Turbidity', online: Number.isFinite(latestReading?.turbidity) },
      { name: 'Sensor pH', online: Number.isFinite(latestReading?.ph) },
      { name: 'Sensor TDS', online: Number.isFinite(latestReading?.tds) },
      { name: 'Sensor Suhu', online: Number.isFinite(latestReading?.temperature) },
    ],
  };
}

// --- AI recommendation helpers ---
function shouldRunRecommendation(reading) {
  if (!reading) return false;
  // require at least 3 valid numeric sensors
  const validSensors = ['turbidity', 'ph', 'tds', 'temperature'].filter((k) => Number.isFinite(reading[k]));
  if (validSensors.length < 3) return false;

  // timestamp must be fresh (within 5 minutes)
  const ts = new Date(reading.timestamp).getTime();
  if (Number.isNaN(ts) || (Date.now() - ts) > 5 * 60 * 1000) return false;

  return true;
}

function modelPredictStub(reading) {
  // Simple heuristic-based probability proxy.
  // Increase score for each parameter outside safe range.
  let score = 0;
  if (Number.isFinite(reading.tds) && reading.tds > 350) score += 0.5;
  if (Number.isFinite(reading.turbidity) && reading.turbidity > 10) score += 0.4;
  if (Number.isFinite(reading.ph) && (reading.ph < 6.5 || reading.ph > 8.5)) score += 0.25;
  if (Number.isFinite(reading.temperature) && (reading.temperature < 20 || reading.temperature > 35)) score += 0.1;

  // normalize to 0..1
  const prob = Math.min(1, score);
  return prob;
}

function getAiRecommendation(reading) {
  if (!shouldRunRecommendation(reading)) {
    return { action: null, reason: 'insufficient_sensor_data', confidence: 0 };
  }

  const prob = modelPredictStub(reading);
  const CONF_THRESHOLD = 0.65;

  // Simple additional rule: require at least two sensor votes (safety net)
  let sensorVotes = 0;
  if (Number.isFinite(reading.tds) && reading.tds > 350) sensorVotes++;
  if (Number.isFinite(reading.turbidity) && reading.turbidity > 10) sensorVotes++;
  if (Number.isFinite(reading.ph) && (reading.ph < 6.5 || reading.ph > 8.5)) sensorVotes++;

  if (prob >= CONF_THRESHOLD && sensorVotes >= 2) {
    return { action: 'recommend_water', reason: 'high_confidence_and_votes', confidence: prob };
  }

  return { action: null, reason: prob < CONF_THRESHOLD ? 'low_confidence' : 'sensor_rules_not_met', confidence: prob };
}

module.exports = {
  recordTelemetry,
  getLatestReading,
  getLatestDashboard,
  getSensorHistory,
  getDeviceStatus,
  getAiRecommendation,
};