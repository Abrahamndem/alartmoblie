# Environment Setup for Alarttrade Mobile

The mobile application is configured to use environment variables for flexible backend configuration.

## Current Implementation

In `lib/core/network/api_service.dart`, the API URL is configured as:
```dart
const String defaultUrl = 'https://alarttrade-alarttrade-ihgl6q-ac98e3-69-62-105-67.traefik.me/api/v1';
const String baseUrl = String.fromEnvironment('API_URL', defaultValue: defaultValue);
```

## Setting the API_URL Environment Variable

To point the mobile app to your backend at `https://alarttrade.instructionss.com`, use one of these methods:

### Method 1: Using --dart-define (Recommended for development)
```bash
flutter run -d web-server --web-port 8080 --dart-define=API_URL=https://alarttrade.instructionss.com/api/v1
```

### Method 2: For web builds
```bash
flutter build web --dart-define=API_URL=https://alarttrade.instructionss.com/api/v1
```

### Method 3: For Android builds
```bash
flutter build apk --dart-define=API_URL=https://alarttrade.instructionss.com/api/v1
```

### Method 4: For iOS builds
```bash
flutter build ios --dart-define=API_URL=https://alarttrade.instructionss.com/api/v1
```

## Default Behavior
If no API_URL is provided, the app will default to:
```
https://alarttrade-alarttrade-ihgl6q-ac98e3-69-62-105-67.traefik.me/api/v1
```

## Verification
You can verify the environment variable is being used correctly by checking the console output when the app starts, or by inspecting network requests in your browser's developer tools.