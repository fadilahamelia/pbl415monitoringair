# IoT Architecture - Arduino Uno + ESP32

## Ringkasan

Sistem menggunakan dua mikrokontroler:

- Arduino Uno: akuisisi 4 sensor kualitas air.
- ESP32: gateway jaringan (WiFi) dan pengirim data ke backend/database melalui MQTT.

## Sensor yang Digunakan

- Turbidity sensor -> keluaran NTU.
- pH sensor -> keluaran nilai pH (0-14).
- TDS sensor -> keluaran total dissolved solids (ppm).
- Sensor suhu -> keluaran temperatur air (Celsius).

## Alur Data

1. Arduino Uno membaca seluruh sensor berdasarkan interval sampling.
2. Arduino Uno mengirim frame data ke ESP32 melalui UART (default 9600 baud).
3. ESP32 memvalidasi dan menambahkan metadata gateway (timestamp, RSSI, status).
4. ESP32 publish payload JSON ke topik MQTT `iot/water_quality`.
5. Backend subscribe topik dan menyimpan data ke database time-series.
6. Modul AI mengonsumsi data historis untuk forecasting/anomali.

## Catatan Implementasi

- Karena Arduino Uno tidak memiliki WiFi native, seluruh komunikasi internet dilakukan melalui ESP32.
- Jika koneksi internet putus, ESP32 menyimpan buffer sementara lalu retry publish.
- Skema payload ada di `iot/protocols/payload_schema/turbidity.telemetry.schema.json`.
