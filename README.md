# GRIDLINE

**YOUR RACE. YOUR GRID.**

A polished Android application for motorsport fans, featuring beautiful home screen widgets, personalized driver/team profiles, race calendars, championship standings, and extensive widget customization.

## Features

- 🏁 **Next Race Widget** — Countdown to the next Grand Prix
- 👤 **Favorite Driver Widget** — Track your favorite driver's standings
- 🏆 **Championship Widget** — Top 5 driver standings at a glance
- 📅 **Race Weekend Widget** — Full session schedule for race weekends
- 🎨 **Widget Studio** — Deep customization of widget appearance
- 📊 **Live Standings** — Driver and constructor championships
- 🗓️ **Race Calendar** — Complete season schedule with local times
- 🌙 **Premium Dark Theme** — Motorsport-inspired dark aesthetic

## Tech Stack

| Component | Technology |
|-----------|-----------|
| Language | Kotlin 2.1.0 |
| UI | Jetpack Compose + BOM 2024.12.01 |
| Widgets | Jetpack Glance 1.1.1 |
| Architecture | MVVM + Repository |
| Networking | Retrofit + Kotlin Serialization |
| Database | Room 2.6.1 |
| Preferences | DataStore 1.1.1 |
| Background | WorkManager 2.10.0 |
| Data | Jolpica F1 API (Free) |

## Building

### Prerequisites

- Android Studio Ladybug (2024.2.x) or newer
- JDK 17
- Android SDK 35
- Gradle 8.9 (included via wrapper)

### Steps

1. Clone this repository:
   ```bash
   git clone <repo-url>
   cd GridLine
   ```

2. Open in Android Studio:
   - File → Open → Select the GridLine directory
   - Wait for Gradle sync to complete

3. Build the project:
   ```bash
   ./gradlew assembleDebug
   ```

4. The APK will be at:
   ```
   app/build/outputs/apk/debug/app-debug.apk
   ```

5. Install on device:
   ```bash
   adb install app/build/outputs/apk/debug/app-debug.apk
   ```

## Project Structure

```
app/src/main/java/com/gridline/app/
├── data/           # Data layer (API, DB, repositories)
├── domain/         # Domain models
├── ui/             # UI layer (screens, components, theme)
├── widget/         # Home screen widgets (Glance)
├── worker/         # Background tasks (WorkManager)
├── di/             # Dependency injection
└── util/           # Utilities
```

## Data Source

GRIDLINE uses the [Jolpica F1 API](https://github.com/jolpica/jolpica-f1) — a free, open-source Formula 1 data API. No API key required.

- Rate limit: 4 requests/second, 500/hour
- Data covers 1950–present
- No paid services required for MVP

## Architecture Decisions

- **Single module**: Keeps things simple for solo development
- **Manual DI**: No Hilt/Koin dependency — lightweight service locator pattern
- **Offline-first**: Room cache serves data immediately, API refreshes in background
- **Dark-only theme**: Premium motorsport aesthetic
- **WorkManager for widgets**: Respects Android background execution limits

## License

Proprietary — All rights reserved.
