#include <OneWire.h>
#include <DallasTemperature.h>
#include <SoftwareSerial.h>

// ===== UART ke ESP32 =====
SoftwareSerial espSerial(10, 11); // RX, TX

// ===== PIN SENSOR =====
const int phPin = A2;
const int tdsPin = A0;
const int turbidityPin = A1;
const int suhuPin = 2; // Dallas Temperature Sensor

#define ONE_WIRE_BUS 2

OneWire oneWire(ONE_WIRE_BUS);
DallasTemperature sensors(&oneWire);

// ===== pH calibration =====
float slope = -9.72;
float intercept = 32.92;

// ===== TDS factor =====
float k = 0.5;

// ===== READ VOLTAGE =====
float readVoltage(int pin) {
  long sum = 0;
  for (int i = 0; i < 20; i++) {
    sum += analogRead(pin);
    delay(5);
  }
  float adc = sum / 20.0;
  return adc * (5.0 / 1023.0);
}

// ===== SUHU =====
float getTemperature() {
  sensors.requestTemperatures();
  float temp = sensors.getTempCByIndex(0);
  if (temp == DEVICE_DISCONNECTED_C) return 25.0;
  return temp;
}

// ===== TDS =====
float getTDS(float voltage, float temperature) {
  float ec = (133.42 * voltage) / (1 + 0.02 * (temperature - 25));
  float tds = ec * k;
  return tds;
}

// ===== TURBIDITY =====
float getTurbidity(float voltage) {
  float ntu = -1120.4 * voltage * voltage + 5742.3 * voltage - 4352.9;
  if (ntu < 0) ntu = 0;
  return ntu;
}

String turbidityStatus(float ntu) {
  if (ntu < 5) return "Jernih";
  if (ntu < 20) return "Sedikit Keruh";
  if (ntu < 50) return "Keruh";
  return "Sangat Keruh";
}

void setup() {
  Serial.begin(115200);
  espSerial.begin(4800);
  sensors.begin();

  // Beri waktu ESP32 siap sebelum mulai kirim
  delay(3000);

  Serial.println("System Start...");
}

void loop() {
  float temperature = getTemperature();

  float phVoltage = readVoltage(phPin);
  float phValue = slope * phVoltage + intercept;

  float tdsVoltage = readVoltage(tdsPin);
  float tdsValue = getTDS(tdsVoltage, temperature);

  float turbVoltage = readVoltage(turbidityPin);
  float turbNTU = getTurbidity(turbVoltage);
  String turbStatus = turbidityStatus(turbNTU);

  // ===== DEBUG SERIAL =====
  Serial.println("========== WATER QUALITY ==========");
  Serial.print("Temp: ");
  Serial.println(temperature);
  Serial.print("pH: ");
  Serial.print(phValue);
  Serial.print(" | V: ");
  Serial.println(phVoltage);
  Serial.print("TDS: ");
  Serial.print(tdsValue);
  Serial.print(" ppm | V: ");
  Serial.println(tdsVoltage);
  Serial.print("Turb: ");
  Serial.print(turbNTU);
  Serial.print(" | ");
  Serial.println(turbStatus);
  Serial.println("===================================");

  // ===== SEND KE ESP32 (JSON) =====
  espSerial.flush();

  String json = "{\"temp\":";
  json += String(temperature, 2);
  json += ",\"ph\":";
  json += String(phValue, 2);
  json += ",\"tds\":";
  json += String((int)tdsValue);
  json += ",\"turb\":";
  json += String((int)turbNTU);
  json += ",\"status\":\"";
  json += turbStatus;
  json += "\"}";

  espSerial.println(json);
  espSerial.flush();

  delay(2000);
}
