# ArduControl

A universal Bluetooth serial controller for Arduino projects, built with Flutter.

![Flutter Version](https://img.shields.io/badge/Flutter-3.24.0-blue) ![Android](https://img.shields.io/badge/Android-Platform-brightgreen) [![Download APK](https://img.shields.io/github/v/release/[your-username]/ardu_control?label=Download%20APK&logo=android)](https://github.com/Kareem-Mahfouz1/ardu_control/releases/latest)


## Screenshots

| Main Screen | Connection Drawer | Terminal |
| --- | --- | --- |
| ![Main Screen](assets/screenshots/main.jpeg) | ![Connection Drawer](assets/screenshots/connection_drawer.jpeg) | ![Terminal](assets/screenshots/terminal.jpeg) |


## Features

- Customizable Bluetooth commands
- Three switchable control modes
- Split D-pad layout optimized for landscape
- Collapsible quick action tray with 5 configurable buttons
- Live serial terminal
- Battery voltage monitoring
- Persistent settings
- Dark and light theme with custom accent color

## Requirements

- Android 6.0 (API 23) or higher
- Bluetooth Classic module (HC-05, HC-06, or equivalent)
- Arduino or any microcontroller that reads serial over UART
- A battery voltage divider if using battery monitoring (explained in section 7)

## Getting Started
> **Don't want to build from source?** Download the latest APK directly from the [Releases page](https://github.com/Kareem-Mahfouz1/ardu_control/releases/latest) and install it on your Android device. You may need to enable *Install from unknown sources* in your Android settings.

1. ```bash
	git clone https://github.com/Kareem-Mahfouz1/ardu_control.git
	cd ardu_control
	```
2. Run `flutter pub get`
3. Pair your HC-05 (or equivalent) with Android before opening the app — default PIN is 1234 or 0000
4. Open the app, tap the hamburger icon, scan for devices, tap your module to connect
5. Select a mode and start sending commands


## Command Reference

| Button | Default Command | Configurable in Settings |
| --- | --- | --- |
| Forward | F | Yes |
| Backward | B | Yes |
| Left | L | Yes |
| Right | R | Yes |
| Stop | S | Yes |
| Latch Open | V | Yes |
| Latch Close | v | Yes |
| Mode 1 Tab | 1 | Yes |
| Mode 2 Tab | 2 | Yes |
| Mode 3 Tab | 3 | Yes |
| Quick Action 1 | a | Yes |
| Quick Action 2 | b | Yes |
| Quick Action 3 | c | Yes |
| Quick Action 4 | d | Yes |
| Quick Action 5 | e | Yes |

Note: all commands are single ASCII characters and can be changed in the app's Settings screen without modifying any code.

## Arduino Integration

### Minimal Example Sketch

```arduino
// ArduControl minimal example sketch
// - Reads single characters at 9600 baud
// - Echoes command confirmations like CMD:F
// - Tracks mode changes and prints MODE:1/2/3
// - Sends placeholder sensor data every 500ms

const unsigned long STATUS_INTERVAL_MS = 500;
unsigned long lastStatusMs = 0;
int currentMode = 1;

void setup() {
	Serial.begin(9600);
	Serial.println("READY");
}

void loop() {
	if (Serial.available() > 0) {
		char c = (char)Serial.read();

		switch (c) {
			case 'F':
				Serial.println("CMD:F");
				// TODO: add your hardware logic here
				break;
			case 'B':
				Serial.println("CMD:B");
				// TODO: add your hardware logic here
				break;
			case 'L':
				Serial.println("CMD:L");
				// TODO: add your hardware logic here
				break;
			case 'R':
				Serial.println("CMD:R");
				// TODO: add your hardware logic here
				break;
			case 'S':
				Serial.println("CMD:S");
				// TODO: add your hardware logic here
				break;
			case 'V':
				Serial.println("CMD:V");
				// TODO: add your hardware logic here
				break;
			case 'v':
				Serial.println("CMD:v");
				// TODO: add your hardware logic here
				break;
			case 'a':
				Serial.println("CMD:a");
				// TODO: add your hardware logic here
				break;
			case 'b':
				Serial.println("CMD:b");
				// TODO: add your hardware logic here
				break;
			case 'c':
				Serial.println("CMD:c");
				// TODO: add your hardware logic here
				break;
			case 'd':
				Serial.println("CMD:d");
				// TODO: add your hardware logic here
				break;
			case 'e':
				Serial.println("CMD:e");
				// TODO: add your hardware logic here
				break;
			case '1':
				currentMode = 1;
				Serial.println("MODE:1");
				// TODO: add your hardware logic here
				break;
			case '2':
				currentMode = 2;
				Serial.println("MODE:2");
				// TODO: add your hardware logic here
				break;
			case '3':
				currentMode = 3;
				Serial.println("MODE:3");
				// TODO: add your hardware logic here
				break;
			default:
				// Ignore unknown input
				break;
		}
	}

	if (millis() - lastStatusMs >= STATUS_INTERVAL_MS) {
		lastStatusMs = millis();
		Serial.println("SENS:f=0,l=0,r=0");
	}
}
```

### Serial Output Format

| Line Format | Meaning | Terminal Color |
| --- | --- | --- |
| `CMD:{char}` | Echoed command confirmation | White |
| `MODE:{1|2|3}` | Mode change confirmation | White |
| `SENS:f={n},l={n},r={n}` | Sensor data | White |
| `BATT:{voltage},{percent}` | Battery telemetry parsed by indicator | White (parsed) |
| Any line containing `OK` | Positive acknowledgement | Green |
| Any line containing `ERR` or `FAIL` | Error condition | Red |

### Battery Monitoring

Battery monitoring is optional. To enable it:

1. Build a voltage divider from the battery positive rail to an Arduino analog pin using R1=10kΩ and R2=4.7kΩ.
2. Use the formula below to ensure up to 12.6V maps safely below 5V:

```text
Vout = Vin × R2 / (R1 + R2)
Example: 12.6V × 4700 / (10000 + 4700) = 4.03V  ✓ safely below 5V
```

Arduino functions and output line:

```arduino
const int BATTERY_PIN = A0;
const float R1 = 10000.0; // 10k
const float R2 = 4700.0;  // 4.7k
const float ADC_REF_VOLTAGE = 5.0;
const float MIN_VOLTAGE = 9.0;   // 3S Li-ion minimum
const float MAX_VOLTAGE = 12.6;  // 3S Li-ion maximum

float readBatteryVoltage() {
	int raw = analogRead(BATTERY_PIN);
	float vOut = (raw / 1023.0) * ADC_REF_VOLTAGE;
	float vIn = vOut * (R1 + R2) / R2;
	return vIn;
}

int batteryPercent(float voltage) {
	if (voltage <= MIN_VOLTAGE) return 0;
	if (voltage >= MAX_VOLTAGE) return 100;
	float pct = (voltage - MIN_VOLTAGE) * 100.0 / (MAX_VOLTAGE - MIN_VOLTAGE);
	return (int)pct;
}

void sendBatteryTelemetry() {
	float v = readBatteryVoltage();
	int p = batteryPercent(v);
	Serial.print("BATT:");
	Serial.print(v, 2);
	Serial.print(",");
	Serial.println(p);
}
```

Calibration: the default voltage range assumes a 3S Li-ion pack (9.0V–12.6V). To calibrate for a different battery, measure the actual voltage with a multimeter, compare with what the app displays in the terminal, and adjust the R1/R2 values in the sketch or the min/max voltage constants in `batteryPercent()` to match. Recalculate the divider ratio with:

```text
R1/R2 ratio = (Vmax / 4.5) - 1
Example for 2S Li-ion (8.4V max): (8.4 / 4.5) - 1 = 0.87  →  use R1=8.7kΩ, R2=10kΩ
```

## Customization

All commands, mode names, quick action labels, colors, and theme can be changed in the Settings screen at runtime with no code changes required. Settings persist across app restarts.

## Troubleshooting

| Problem | Solution |
| --- | --- |
| App doesn't find the device | Make sure the device is paired in Android Bluetooth settings first, not just powered on |
| Commands send but nothing happens | Check baud rate matches (default 9600), verify the correct command characters in Settings |
| Battery shows "No data" | Confirm the Arduino is sending `BATT:{v},{p}` lines every 500ms and the format matches exactly |
| Battery voltage reads incorrectly | Recalibrate using the formula in section 7c |
| App crashes on connect | Grant Location permission (required by Android for Bluetooth Classic scanning) |
| Terminal shows nothing | Confirm `Serial.begin(9600)` is in setup() and lines are terminated with `println()` not `print()` |

