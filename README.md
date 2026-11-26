# Flutter Weather App

A modern, cross-platform weather application built with **Flutter** and **GetX**. It delivers real-time location-based weather updates, global city forecasts, city search, persistent favorite locations, and dynamic light/dark theme switching powered by [WeatherAPI.com](https://www.weatherapi.com/).

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![GetX](https://img.shields.io/badge/State_Management-GetX-8A2BE2?style=for-the-badge)
![WeatherAPI](https://img.shields.io/badge/API-WeatherAPI.com-orange?style=for-the-badge)

---

## Features

* **GPS Location Weather:** Automatically detects the user's current coordinates (with permission handling via a custom location dialog) to display live local weather conditions.
* **Global City Search:** Search for any city worldwide to fetch up-to-date weather metrics with graceful error handling that preserves the last valid state if a lookup fails.
* **Weather Around the World:** Displays a curated carousel of live weather cards for featured international cities (London, Cairo, Alaska) with interactive dot indicators.
* **Favorite Cities Persistence:** Save and remove favorite cities locally using `shared_preferences`. Saved cities automatically load and refresh their live weather cards on app startup.
* **Light & Dark Theme Switching:** Toggle smoothly between light and dark modes with theme preferences persisted locally.
* **Resilient Networking:** Built on a centralized `BaseClient` using Dio with structured API call states (`loading`, `success`, `error`) and automatic UI state management.

---

## Tech Stack

| Category | Technology / Package |
| :--- | :--- |
| **Framework** | Flutter (Dart) |
| **State Management & Routing** | GetX (`get`) |
| **Networking** | Dio (via custom `BaseClient`) |
| **Local Storage** | `shared_preferences` |
| **Weather Data Provider** | [WeatherAPI.com](https://www.weatherapi.com/) (`/v1/current.json`, `/v1/forecast.json`) |
| **Animations & Assets** | Lottie JSON animations (`weather_animation.json`) & SVG icons |

---

## Project Structure

```text
├── assets/
│   ├── data/                  # Lottie weather animations
│   ├── images/                # App icons and illustrations
│   └── vectors/               # SVG weather and UI icons
├── lib/
│   ├── app/
│   │   ├── data/
│   │   │   ├── local/         # Local theme & preference storage (my_shared_pref.dart)
│   │   │   └── models/        # Weather JSON data models (weather_model.dart)
│   │   ├── modules/
│   │   │   └── home/
│   │   │       ├── controllers/  # HomeController (weather, search, favorites, theme)
│   │   │       └── views/        # Home UI and LocationDialog widget
│   │   └── services/          # BaseClient, ApiCallStatus, and LocationService
│   ├── config/
│   │   └── theme/             # Light and dark theme definitions (my_theme.dart)
│   └── utils/
│       └── constants.dart     # API endpoints, keys, and asset paths
├── pubspec.yaml
└── README.md
```

---

## Prerequisites

* [Flutter SDK](https://docs.flutter.dev/get-started/install) installed and added to your system PATH
* Dart SDK (bundled with Flutter)
* Android Studio / VS Code with Flutter & Dart extensions
* A free API key from [WeatherAPI.com](https://www.weatherapi.com/)

---

## Getting Your Own WeatherAPI Key

For security reasons, no personal API key is committed to this repository. To run the app, you must generate your own free key:

1. Go to [https://www.weatherapi.com/](https://www.weatherapi.com/) and create a free account.
2. Log in and navigate to your **Dashboard**.
3. Copy your **API Key**.

---

## Installation & Setup

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/rahulroy-developer/](https://github.com/rahulroy-developer/)<your-repo-name>.git
   cd <your-repo-name>
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app with your API key:**

   **Option A: Pass the key at runtime (Recommended)**
   Keep your source code clean and pass your key directly via `--dart-define`:
   ```bash
   flutter run --dart-define=WEATHER_API_KEY=your_actual_api_key_here
   ```

   **Option B: Set the key directly in code (Local development only)**
   Open `lib/utils/constants.dart` (and `home_controller.dart` if overridden) and replace `'YOUR_WEATHERAPI_KEY'` with your actual key:
   ```dart
   static const mApiKey = String.fromEnvironment(
     'WEATHER_API_KEY',
     defaultValue: 'YOUR_WEATHERAPI_KEY', // Replace here for local testing only
   );
   ```
   Then run:
   ```bash
   flutter run
   ```

---

## Troubleshooting & Notes

* **API Key Security:** Never commit your real WeatherAPI key to public repositories. Always use `--dart-define` or reset the placeholder before pushing changes.
* **Location Permissions:** On Android emulators or physical devices, make sure Location/GPS services are enabled and granted when prompted so the app can fetch your local weather automatically.
* **Network Access:** Ensure the emulator or device has an active internet connection to reach `api.weatherapi.com`.

---

## Author

**Rahul Roy**
* GitHub: [@rahulroy-developer](https://github.com/rahulroy-developer)
