// ALD-001: Arduino Light Dashboard Firmware
// Serial protocol: LIGHT:ON, LIGHT:OFF, LIGHT:STATE

const int LED_PIN = LED_BUILTIN;
bool lightOn = false;

void setup() {
  pinMode(LED_PIN, OUTPUT);
  Serial.begin(9600);
  applyLightState();
  Serial.println("LIGHT:OFF");
}

void loop() {
  if (Serial.available() > 0) {
    String command = Serial.readStringUntil('\n');
    command.trim();

    if (command == "LIGHT:ON") {
      lightOn = true;
      applyLightState();
      Serial.println("LIGHT:ON");
    } else if (command == "LIGHT:OFF") {
      lightOn = false;
      applyLightState();
      Serial.println("LIGHT:OFF");
    } else if (command == "LIGHT:TOGGLE") {
      lightOn = !lightOn;
      applyLightState();
      Serial.println(lightOn ? "LIGHT:ON" : "LIGHT:OFF");
    } else if (command == "LIGHT:STATE") {
      Serial.println(lightOn ? "LIGHT:ON" : "LIGHT:OFF");
    }
  }
}

void applyLightState() {
  digitalWrite(LED_PIN, lightOn ? HIGH : LOW);
}
