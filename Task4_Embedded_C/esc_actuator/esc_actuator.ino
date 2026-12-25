const uint8_t PIN_PWM = 9;
const uint8_t PIN_FAULT_LED = 13;

const unsigned long RAMP_MS = 25;     // Step interval for smooth accel/decel
const unsigned long TELEMETRY_MS = 500;

uint8_t targetPct = 0;      // Requested throttle (0..100%)
uint8_t currentPct = 0;     // Ramped throttle (0..100%)
bool faultLatched = false;

unsigned long lastRampMs = 0;
unsigned long lastTelemMs = 0;
String rxLine = "";

void applyPwmFromPct(uint8_t pct) {
  uint8_t duty = faultLatched ? 0 : (uint8_t)((pct * 255UL) / 100UL);
  analogWrite(PIN_PWM, duty);
  digitalWrite(PIN_FAULT_LED, faultLatched ? HIGH : LOW);
}

void handleCommand(String cmd) {
  cmd.trim();
  cmd.toUpperCase();
  if (cmd.length() == 0) return;

  if (cmd == "STOP" || cmd == "S") {
    targetPct = 0;
  } else if (cmd == "FAULT" || cmd == "F") {
    faultLatched = true;
    targetPct = 0;
    applyPwmFromPct(0);
  } else if (cmd == "CLEAR" || cmd == "C") {
    faultLatched = false;
  } else {
    int val = cmd.toInt();
    if (val >= 0 && val <= 100) {
      targetPct = (uint8_t)val;
    }
  }
}

void setup() {
  pinMode(PIN_PWM, OUTPUT);
  pinMode(PIN_FAULT_LED, OUTPUT);
  Serial.begin(115200);
  applyPwmFromPct(0);
  Serial.println("ESC_READY: send 0..100, STOP, FAULT, CLEAR");
}

void loop() {
  while (Serial.available() > 0) {
    char ch = (char)Serial.read();
    if (ch == '\n' || ch == '\r') {
      if (rxLine.length() > 0) {
        handleCommand(rxLine);
        rxLine = "";
      }
    } else {
      rxLine += ch;
    }
  }

  unsigned long now = millis();

  if (now - lastRampMs >= RAMP_MS) {
    lastRampMs = now;
    if (faultLatched) {
      currentPct = 0;
    } else if (currentPct < targetPct) {
      currentPct++;
    } else if (currentPct > targetPct) {
      currentPct--;
    }
    applyPwmFromPct(currentPct);
  }

  if (now - lastTelemMs >= TELEMETRY_MS) {
    lastTelemMs = now;
    uint8_t duty = faultLatched ? 0 : (uint8_t)((currentPct * 255UL) / 100UL);
    Serial.print("tgt:"); Serial.print(targetPct);
    Serial.print("% cur:"); Serial.print(currentPct);
    Serial.print("% pwm:"); Serial.print(duty);
    Serial.print(" fault:"); Serial.println(faultLatched ? 1 : 0);
  }
}