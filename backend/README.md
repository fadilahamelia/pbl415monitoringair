# Backend Service

Backend untuk sistem monitoring kejernihan air real-time.

## Tanggung Jawab

- Menerima data sensor turbidity dari perangkat IoT.
- Menyediakan REST API untuk mobile/dashboard.
- Menyimpan data time-series ke database.
- Menyediakan endpoint untuk konsumsi hasil prediksi AI.

## Struktur Singkat

- `src/api/v1/` -> Versi API.
- `src/controllers/` -> Handler request/response.
- `src/services/` -> Logic bisnis.
- `src/repositories/` -> Akses data.
- `src/models/` -> Definisi model data.
- `src/middleware/` -> Middleware HTTP/API.
- `tests/` -> Unit dan integration test.

## Endpoint Inti

- `POST /api/v1/telemetry` -> menerima payload sensor dari ESP32.
- `GET /api/v1/telemetry/latest` -> mengambil data sensor terakhir.
- `GET /api/v1/sensors/history?period=1h|6h|24h` -> mengambil riwayat turbidity.
- `GET /api/v1/device/status` -> mengambil status device dan sensor.
- `GET /api/v1/dashboard/latest?period=1h|6h|24h` -> mengambil ringkasan dashboard.

## Contoh Payload

```json
{
	"deviceId": "esp32-01",
	"timestamp": "2026-05-04T12:30:00Z",
	"turbidity": 2.7,
	"ph": 7.1,
	"tds": 318,
	"temperature": 26.4
}
```

Contoh kirim dari ESP32 atau `curl`:

```bash
curl -X POST http://localhost:3000/api/v1/telemetry \
	-H 'Content-Type: application/json' \
	-d '{"deviceId":"esp32-01","turbidity":2.7,"ph":7.1,"tds":318,"temperature":26.4}'
```
