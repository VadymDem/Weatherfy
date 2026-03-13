# Weatherfy

A Flutter mobile app that analyzes weather across your cities and curates music, activities, and daily recommendations based on your current mood.

## Screenshots

| Cities | Weather | Recommendations | Settings |
|--------|---------|-----------------|----------|
| ![Cities](screenshots/screen_cities.png) | ![Weather](screenshots/screen_weather.png) | ![Recommendations](screenshots/screen_recommendations.png) | ![Settings](screenshots/screen_settings.png) |

---

## Features

- 🏙️ **City Management** — add and remove cities, set a home city
- 🌤️ **Weather** — real-time weather data for each city with local caching
- 🎵 **Music of the Day** — Deezer tracks curated by weather and mood
- 💡 **Recommendations** — personalized tips on activities, clothing, food and wellness
- 🎨 **Themes** — dark, light and 4 seasonal themes with particle animations
- ⚙️ **Settings** — home city selection, theme switcher

---

## Architecture

```
┌─────────────────────────┐     HTTP      ┌──────────────────────────┐
│     Flutter (client)    │ ────────────▶ │   Weatherfy API (server) │
│                         │              │                           │
│  Riverpod providers     │              │  GET  /weather            │
│  Recommendation Engine  │              │  POST /mood               │
│  Local city storage     │              │  GET  /music              │
│  Theme / Particles      │              │  GET  /health             │
└─────────────────────────┘              └──────────────┬────────────┘
                                                        │
                                         ┌──────────────▼────────────┐
                                         │    External APIs          │
                                         │  OpenWeatherMap (weather) │
                                         │  Deezer (music)           │
                                         └───────────────────────────┘
```

**Key decisions:**
- API keys are stored server-side only — the client never sees them
- Mood Engine runs on the backend and calculates mood from 7 factors: temperature, cloudiness, precipitation, wind, time of day, season, and climate zone
- Recommendation Engine runs locally in Flutter — works fully offline
- Geocoding via Nominatim (OpenStreetMap) — no API key required

---

## Tech Stack

**Flutter (client)**
- Flutter 3.x / Dart 3
- Riverpod — state management
- just_audio — track preview playback
- shared_preferences — local city storage
- http — HTTP client

**Weatherfy API (server)**
- Dart / Shelf — HTTP server
- shelf_router — routing
- dotenv — environment configuration
- Docker — containerization

**Infrastructure**
- VPS (Ubuntu) + Docker
- Nominatim (OpenStreetMap) — geocoding
- OpenWeatherMap API — weather data
- Deezer API — music

---

## Running the Backend

### Local
```bash
cd weatherfy_api
nano .env
# Add your OPENWEATHER_API_KEY to .env

dart pub get
dart run bin/server.dart
```

### Docker (VPS)
```bash
git clone https://github.com/YOUR_ACCOUNT/weatherfy-api.git
cd weatherfy-api

nano .env  # insert OPENWEATHER_API_KEY

docker compose up -d --build

# Verify
curl http://localhost:8080/health
```

### Environment Variables
```env
OPENWEATHER_API_KEY=your_key_here
```

---

## Building the Flutter App

```bash
# Debug
flutter build apk --debug --dart-define=BACKEND_URL=http://YOUR_IP:8080

# Release
flutter build apk --release --dart-define=BACKEND_URL=http://YOUR_IP:8080
```

> **Android:** make sure `AndroidManifest.xml` includes:
> ```xml
> <uses-permission android:name="android.permission.INTERNET"/>
> <application android:usesCleartextTraffic="true" ...>
> ```

---

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/health` | Health check |
| `GET` | `/weather?lat=&lon=` | Weather by coordinates |
| `POST` | `/mood` | Calculate mood from weather data |
| `GET` | `/music?energy=&valence=&limit=` | Music recommendations |

---

## Roadmap

- [ ] **Font refinement** — consistent typography across the app
- [ ] **Performance improvements** — optimized redraws, lazy loading
- [ ] **Localization** — English, German and other languages
- [ ] **Low-end device mode** — reduced particle animations and simplified transitions
- [ ] **Units of measurement** — Celsius / Fahrenheit toggle