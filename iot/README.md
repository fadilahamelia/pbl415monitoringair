# IoT Module

Modul IoT untuk akuisisi data kualitas air dari 4 sensor (turbidity, pH, TDS, suhu) dan pengiriman data real-time ke backend.

## Arsitektur Perangkat

- Arduino Uno bertugas membaca sensor: turbidity, pH, TDS, dan suhu.
- ESP32 bertugas sebagai gateway komunikasi karena memiliki WiFi/internet.
- Arduino Uno mengirim hasil baca sensor ke ESP32 (serial UART/I2C).
- ESP32 memvalidasi payload lalu publish data ke broker MQTT/backend.

## Tanggung Jawab

- Firmware `arduino_uno_sensor_node` untuk akuisisi 4 sensor dan kalibrasi dasar.
- Firmware `esp32_gateway` untuk konektivitas WiFi, MQTT, retry, dan buffering.
- Normalisasi payload telemetri multi-sensor untuk konsumsi backend dan AI.
- Simulator data sensor untuk pengujian pipeline end-to-end.

## Struktur Singkat

- `firmware/arduino_uno_sensor_node/` -> Kode baca sensor di Arduino Uno.
- `firmware/esp32_gateway/` -> Kode gateway ESP32 untuk publish telemetri.
- `firmware/shared_lib/` -> Library util bersama untuk firmware.
- `gateway/mqtt_bridge/` -> Bridge MQTT ke backend/API.
- `gateway/edge_processor/` -> Preprocessing ringan di edge.
- `simulator/sensor_stream/` -> Generator stream data multi-sensor.
- `protocols/mqtt/` -> Topik, QoS, dan aturan komunikasi MQTT.
- `protocols/payload_schema/` -> Kontrak schema payload telemetri.
- `tests/` -> Pengujian unit dan integrasi IoT.

## Setup Firmware ESP32

- Isi `WIFI_SSID` dan `WIFI_PASSWORD` di `firmware/esp32_gateway/esp32_gateway.ino`.
- Ganti `BACKEND_URL` ke alamat backend yang bisa diakses ESP32.
- ESP32 menerima JSON dari Arduino Uno lewat serial, lalu mengirim payload ke `POST /api/v1/telemetry`.
