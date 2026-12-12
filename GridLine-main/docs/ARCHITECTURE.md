# GRIDLINE — Technical Architecture

## Overview
GRIDLINE is a production-quality Android application for motorsport fans, providing home screen widgets,
driver/team profiles, race calendars, championship standings, and extensive widget customization.

## Technology Stack
| Component | Technology | Version |
|-----------|-----------|---------|
| Language | Kotlin | 2.1.0 |
| UI Framework | Jetpack Compose | BOM 2024.12.01 |
| Widget Framework | Jetpack Glance | 1.1.1 |
| Architecture | MVVM + Repository | — |
| Async | Coroutines + Flow | 1.9.0 |
| Networking | Retrofit + Kotlin Serialization | 2.11.0 / 1.7.3 |
| Local DB | Room | 2.6.1 |
| Preferences | DataStore | 1.1.1 |
| Background Tasks | WorkManager | 2.10.0 |
| Navigation | Navigation Compose | 2.8.4 |
| Lifecycle | Lifecycle ViewModel Compose | 2.8.7 |
| Build | AGP 8.7.2, Gradle 8.9 | — |
| Min SDK | 26 (Android 8.0) | — |
| Target SDK | 35 (Android 15) | — |
| Compile SDK | 35 | — |

## Architecture Diagram
```
┌─────────────────────────────────────────────────┐
│                   UI Layer                       │
│  ┌───────────┐  ┌──────────┐  ┌──────────────┐ │
│  │  Screens  │  │ Widgets  │  │  Components  │ │
│  │ (Compose) │  │ (Glance) │  │  (Reusable)  │ │
│  └─────┬─────┘  └────┬─────┘  └──────┬───────┘ │
│        │              │               │          │
│  ┌─────┴──────────────┴───────────────┴───────┐ │
│  │              ViewModels                     │ │
│  │   (State holders, business logic)           │ │
│  └──────────────────┬─────────────────────────┘ │
└─────────────────────┼───────────────────────────┘
                      │
┌─────────────────────┼───────────────────────────┐
│               Domain Layer                       │
│  ┌──────────────────┴─────────────────────────┐ │
│  │           Repository Interfaces            │ │
│  │  + Domain Models (Driver, Race, etc.)      │ │
│  └──────────────────┬─────────────────────────┘ │
└─────────────────────┼───────────────────────────┘
                      │
┌─────────────────────┼───────────────────────────┐
│                Data Layer                        │
│  ┌──────────┐  ┌───┴────┐  ┌────────────────┐  │
│  │  Remote  │  │  Room  │  │   DataStore    │  │
│  │ (Retrofit│  │  (DB)  │  │ (Preferences)  │  │
│  │  + Jolpica)│ │        │  │                │  │
│  └──────────┘  └────────┘  └────────────────┘  │
└──────────────────────────────────────────────────┘
```

## Module Structure
Single-module project (app) for simplicity. Internal package organization:

```
com.gridline.app/
├── data/          # Data layer
│   ├── local/     # Room DB, DAOs, Entities
│   ├── remote/    # Retrofit API, DTOs
│   ├── repository/# Repository implementations
│   └── preferences/# DataStore preferences
├── domain/        # Domain layer
│   └── model/     # Domain models
├── ui/            # UI layer
│   ├── theme/     # Colors, typography, shapes
│   ├── components/# Reusable composables
│   ├── navigation/# Nav graph
│   └── screens/   # Feature screens + ViewModels
├── widget/        # Glance widgets
├── di/            # Manual dependency injection
├── worker/        # WorkManager workers
└── util/          # Utilities, extensions, constants
```

## Data Flow
1. User opens app → ViewModel requests data from Repository
2. Repository checks Room cache first (offline-first)
3. If stale or empty, fetches from Jolpica API via Retrofit
4. Response is mapped from DTOs → Domain models → stored in Room
5. Flow emits updated data to ViewModel → UI recomposes
6. Widgets use WorkManager for periodic background updates

## API Integration (Jolpica F1)
- Base URL: `https://api.jolpi.ca/ergast/f1/`
- Rate limit: 4 requests/second, 500/hour
- Cache-Control: max-age=600 (10 min)
- No API key required, custom User-Agent required
- All values returned as Strings (must be parsed)

## Widget Strategy
- 4 widget types: Next Race, Favorite Driver, Championship, Race Weekend
- Built with Jetpack Glance (Compose-style API for RemoteViews)
- DataStore for widget customization preferences
- WorkManager for periodic refresh (respects Android background limits)
- Countdowns calculated from stored timestamps (no second-by-second updates)

## Cost Analysis
- Jolpica F1 API: FREE, no key required
- No paid services for MVP
- Future: Google Play Billing for subscriptions (no cost to implement)
- All dependencies are open-source and free
