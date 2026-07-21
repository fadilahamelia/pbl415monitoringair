async function predictReading(reading, url = 'http://127.0.0.1:8000/predict') {
  if (typeof fetch !== 'function') {
    throw new Error('Global fetch is not available in this Node runtime. Please upgrade Node or install a fetch polyfill.');
  }

  const res = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(reading),
  });
  if (!res.ok) {
    throw new Error(`Inference server responded ${res.status}`);
  }
  return res.json();
}

module.exports = { predictReading };

// Example usage:
// (async () => {
//   const r = await predictReading({turbidity:12, ph:7.0, tds:420, temperature:27});
//   console.log(r);
// })();