# PBL415 - Sistem Monitoring Kejernihan Air Real-Time Berbasis IoT

Repository ini disusun untuk pengembangan sistem monitoring kualitas/kejernihan air real-time menggunakan 4 sensor (turbidity, pH, TDS, suhu) dan analisis data deret waktu berbasis AI.

## Struktur Proyek

- `mobile/` -> Aplikasi mobile (sudah tersedia).
- `backend/` -> Layanan API, ingest data sensor, autentikasi, dan integrasi data.
- `ai/` -> Pipeline data science/ML untuk analisis deret waktu, training, dan inferensi model.
- `iot/` -> Akuisisi 4 sensor via Arduino Uno dan pengiriman data ke backend via ESP32 (WiFi/MQTT).

## Ringkasan Folder Baru

```text
backend/
  src/
    api/v1/
    config/
    controllers/
    services/
    repositories/
    models/
    middleware/
    routes/
    utils/
  tests/
    unit/
    integration/
  scripts/
  docs/
  .env.example
  README.md

ai/
  src/
    data/
      raw/
      processed/
      external/
    features/
    models/
    training/
    inference/
    evaluation/
    pipelines/
    utils/
  configs/
  notebooks/
  experiments/
  deployments/
  tests/
  requirements.txt
  README.md

iot/
  firmware/
    arduino_uno_sensor_node/
    esp32_gateway/
    shared_lib/
  gateway/
    mqtt_bridge/
    edge_processor/
  simulator/
    sensor_stream/
  protocols/
    mqtt/
    payload_schema/
  configs/
  docs/
  scripts/
  tests/
    unit/
    integration/
  README.md
```

## Catatan

Folder `api_production/` lama tetap dipertahankan agar tidak mengganggu kode yang sudah ada.
Jika diinginkan, proses migrasi dari `api_production/` ke `backend/` bisa dilakukan bertahap.
