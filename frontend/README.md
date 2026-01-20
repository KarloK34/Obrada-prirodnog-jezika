# VoiceBrief Flutter Frontend

Flutter mobilna aplikacija za snimanje govora i prikaz NLP analize.

## Preduvjeti

- Flutter SDK (>=3.0.0)
- Android Studio / Xcode (za build)
- Backend server pokrenut i dostupan preko lokalne mreže

## Instalacija

### 1. Instaliraj Flutter dependencies

```bash
cd frontend
flutter pub get
```

### 2. Konfiguriraj IP adresu backend-a

Otvorite `lib/services/api_service.dart` i promijenite `baseUrl` na IP adresu vašeg laptopa:

```dart
static const String baseUrl = 'http://192.168.1.100:8000'; // Zamijeni s tvojom IP adresom
```

**Kako pronaći IP adresu:**
- **Windows**: Otvori Command Prompt i pokreni `ipconfig`, traži "IPv4 Address"
- **Linux/Mac**: Otvori Terminal i pokreni `ifconfig` ili `ip addr`, traži IP adresu

### 3. Konfiguriraj dozvole (Android)

Dodaj u `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
```

### 4. Konfiguriraj dozvole (iOS)

Dodaj u `ios/Runner/Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Potrebna dozvola za snimanje govora</string>
```

## Pokretanje

### Development

```bash
cd frontend
flutter run
```

### Build za Android

```bash
flutter build apk
```

### Build za iOS

```bash
flutter build ios
```

## Korištenje

1. Pokreni aplikaciju
2. Pritisni veliki plavi gumb za snimanje
3. Govori na hrvatskom jeziku
4. Pritisni crveni gumb za zaustavljanje snimanja
5. Aplikacija će automatski poslati audio na backend i prikazati rezultate:
   - Transkript govora
   - Prepoznate entitete (osobe, lokacije)
   - Ključne riječi (imenice i glagoli)

## Struktura Projekta

```
lib/
├── main.dart              # Glavna aplikacija
├── models/                # Data modeli
│   └── voice_response.dart
├── services/              # Business logika
│   ├── api_service.dart
│   └── recording_service.dart
└── screens/              # UI ekrani
    └── home_screen.dart
```

## Troubleshooting

### Problem: "Connection refused"
- Provjeri je li backend server pokrenut
- Provjeri je li IP adresa ispravna u `api_service.dart`
- Provjeri je li backend sluša na `0.0.0.0:8000`
- Provjeri firewall postavke

### Problem: "Permission denied" za mikrofon
- Provjeri je li dozvola za mikrofon dodana u AndroidManifest.xml / Info.plist
- Ručno omogući dozvolu u postavkama uređaja

### Problem: Audio se ne snima
- Provjeri je li mikrofon ispravan
- Provjeri dozvole aplikacije
- Provjeri logove u Flutter konzoli
