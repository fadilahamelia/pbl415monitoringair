#include <ArduinoJson.h>
#include <WiFi.h>
#include <HTTPClient.h>

HardwareSerial MySerial(2);

// ======================
// WiFi
// ======================
const char* WIFI_SSID = "Pelangi 2";
const char* WIFI_PASSWORD = "Prs11111";

// Ganti dengan IP laptop
const char* BACKEND_URL = "http://192.168.0.160:3000/api/v1/telemetry";

const char* DEVICE_ID = "esp32";

// ======================
// Global
// ======================
String buffer = "";
bool receiving = false;

// ======================
// Connect WiFi
// ======================
void connectWiFi() {

  if (WiFi.status() == WL_CONNECTED) {
    return;
  }

  Serial.print("Connecting WiFi");

  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

  unsigned long start = millis();

  while (WiFi.status() != WL_CONNECTED &&
         millis() - start < 15000) {

    delay(500);
    Serial.print(".");
  }

  Serial.println();

  if (WiFi.status() == WL_CONNECTED) {

    Serial.println("WiFi Connected");
    Serial.print("IP : ");
    Serial.println(WiFi.localIP());

  } else {

    Serial.println("WiFi Failed");

  }
}

// ======================
// Send Data
// ======================
bool postTelemetry(
  float temp,
  float ph,
  int tds,
  int turb,
  const char* status) {

  if (WiFi.status() != WL_CONNECTED) {
    connectWiFi();
  }

  if (WiFi.status() != WL_CONNECTED) {
    return false;
  }

  HTTPClient http;

  http.begin(BACKEND_URL);
  http.addHeader("Content-Type", "application/json");

  StaticJsonDocument<256> doc;

  doc["deviceId"] = DEVICE_ID;
  doc["temperature"] = temp;
  doc["ph"] = ph;
  doc["tds"] = tds;
  doc["turbidity"] = turb;
  doc["status"] = status;

  String body;
  serializeJson(doc, body);

  Serial.println("--------------------------------");
  Serial.print("POST URL : ");
  Serial.println(BACKEND_URL);

  Serial.print("Payload : ");
  Serial.println(body);

  int httpCode = http.POST(body);

  Serial.print("HTTP Code : ");
  Serial.println(httpCode);

  if (httpCode < 0) {

    Serial.print("HTTP Error : ");
    Serial.println(http.errorToString(httpCode));

    http.end();
    return false;
  }

  String response = http.getString();

  Serial.print("Response : ");
  Serial.println(response);

  http.end();

  return httpCode >= 200 && httpCode < 300;
}

// ======================
// Setup
// ======================
void setup() {

  Serial.begin(115200);

  MySerial.begin(
    4800,
    SERIAL_8N1,
    16,
    17
  );

  connectWiFi();

  Serial.println("ESP32 Ready...");
}

// ======================
// Loop
// ======================
void loop() {

  while (MySerial.available()) {

    char c = MySerial.read();

    if (c == '{') {

      buffer = "{";
      receiving = true;
      continue;

    }

    if (!receiving) continue;

    if (c >= 32 && c <= 126) {

      buffer += c;

    }

    if (c == '}') {

      receiving = false;

      Serial.println("RAW :");
      Serial.println(buffer);

      StaticJsonDocument<256> doc;

      DeserializationError error =
          deserializeJson(doc, buffer);

      if (error) {

        Serial.print("JSON Error : ");
        Serial.println(error.c_str());

      } else {

        float temp = doc["temp"] | 0;
        float ph = doc["ph"] | 0;
        int tds = doc["tds"] | 0;
        int turb = doc["turb"] | 0;
        const char* status =
            doc["status"] | "Unknown";

        Serial.println("===== DATA =====");

        Serial.print("Temp : ");
        Serial.println(temp);

        Serial.print("pH : ");
        Serial.println(ph);

        Serial.print("TDS : ");
        Serial.println(tds);

        Serial.print("Turbidity : ");
        Serial.println(turb);

        Serial.print("Status : ");
        Serial.println(status);

        Serial.println("================");

        bool sent =
            postTelemetry(
              temp,
              ph,
              tds,
              turb,
              status);

        if (sent) {

          Serial.println("Telemetry SUCCESS");

        } else {

          Serial.println("Telemetry FAILED");

        }

      }

      buffer = "";

    }

  }

}