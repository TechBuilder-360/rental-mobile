# Rental Mobile

Cross-platform Flutter mobile application (`rental_mobile`) built with a **feature-first** architecture.

## Tech Stack

- **Framework:** Flutter (`>=3.38.10`) / Dart (`^3.10.9`)
- **State Management:** [Riverpod](https://riverpod.dev/) (`flutter_riverpod`)
- **Routing:** [GoRouter](https://pub.dev/packages/go_router) (`go_router`)
- **Networking:** [Dio](https://pub.dev/packages/dio) (`dio`) with auth & logging interceptors and typed error handling
- **Environment Config:** [flutter_dotenv](https://pub.dev/packages/flutter_dotenv) (`flutter_dotenv`)
- **UI & Theming:** Material 3 light & dark themes with centralized design tokens

## Prerequisites

- Flutter SDK `3.38.10` or compatible (Dart `^3.10.9`)
- Xcode (for iOS / macOS builds) and/or Android Studio & Android SDK (for Android builds)

## Getting Started

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd rental-mobile
   ```

2. **Configure environment variables**
   ```bash
   cp .env.example .env
   ```
   Edit `.env` with your local API URL and settings. (`.env` is gitignored; `.env.example` is tracked.)

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Environment Variables

Defined in `.env` (see `.env.example`) and accessed via `EnvConfig` (`lib/core/config/env_config.dart`):

| Variable | Default | Description |
| --- | --- | --- |
| `APP_NAME` | `Rental Mobile` | Application display name |
| `APP_ENV` | `development` | Active environment (`development`, `staging`, `production`) |
| `API_BASE_URL` | `http://localhost:8000/api/v1` | Base URL for Dio API requests |
| `API_TIMEOUT_MS` | `30000` | Connect, send, and receive timeout in milliseconds |
| `ENABLE_NETWORK_LOGS` | `false` | Enables debug HTTP request/response logging when `true` |

## Project Structure

```text
rental-mobile/
├── assets/
│   ├── fonts/
│   ├── icons/
│   └── images/
├── lib/
│   ├── main.dart                     # App bootstrap (bindings, dotenv, ProviderScope)
│   ├── app.dart                      # Root MaterialApp.router + light/dark themes
│   ├── core/
│   │   ├── config/env_config.dart    # Typed .env accessor
│   │   ├── constants/                # App constants & API endpoint paths
│   │   ├── errors/app_exception.dart # Sealed AppException hierarchy + Dio error mapper
│   │   ├── network/                  # Dio client, providers, auth & logging interceptors
│   │   ├── router/                   # GoRouter config & centralized route names/paths
│   │   ├── theme/                    # Material 3 colors, spacing, typography, ThemeModeNotifier
│   │   └── utils/logger.dart         # Debug-friendly structured logger
│   ├── shared/
│   │   ├── extensions/               # BuildContext theme/media helpers
│   │   └── widgets/                  # Reusable widgets (AppLogo, AppButton, AppErrorView, AppLoadingIndicator)
│   └── features/
│       └── home/
│           ├── data/repositories/    # Repository implementations
│           ├── domain/               # Entities & repository interfaces
│           └── presentation/         # Providers, screens (SplashScreen, HomeScreen), widgets
└── test/
    ├── core/config/env_config_test.dart
    └── widget_test.dart
```

## Splash Screen & Branding

- **Native Launch Screens:** Android (`launch_background.xml` + Android 12+ `values-v31/styles.xml`), iOS (`LaunchScreen.storyboard` + `LaunchImage.imageset`), and Web (`web/index.html`) are configured with matching light/dark backgrounds (`#F8FAFC` / `#0F172A`) and the brand emblem to prevent a blank white flash on startup.
- **Flutter Splash Screen:** `SplashScreen` (`lib/features/home/presentation/screens/splash_screen.dart`) is the initial route (`/`), displays `AppLogo` for `5 seconds` (`AppConstants.splashDuration`), and navigates to `/home` via `context.go`.
- **Custom Logo:** Update `AppLogo` (`lib/shared/widgets/app_logo.dart`) and the native launch assets once your final brand logo asset is ready.

## Adding a New Feature

Follow the feature-first structure under `lib/features/<feature_name>/`:

```text
lib/features/<feature_name>/
├── data/
│   └── repositories/
├── domain/
│   ├── entities/
│   └── repositories/
└── presentation/
    ├── providers/
    ├── screens/
    └── widgets/
```

Register new routes in `lib/core/router/route_names.dart` and `lib/core/router/app_router.dart`.

## Common Commands

```bash
# Run static analysis
flutter analyze

# Run all unit and widget tests
flutter test

# Format Dart files
dart format .
```
