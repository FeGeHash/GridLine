# GRIDLINE Flutter Project

## Setup

1. Install Flutter SDK (3.2.0+)
2. Run `flutter pub get`
3. Run `flutter run`

## Project Structure

```
lib/
├── main.dart                    # App entry point, navigation
├── core/
│   ├── api/
│   │   └── jolpica_api.dart     # Jolpica F1 API integration
│   ├── models/
│   │   ├── driver.dart          # Driver model
│   │   ├── constructor.dart     # Constructor/team model
│   │   ├── race.dart            # Race, Circuit, Session models
│   │   └── standing.dart        # Standings models
│   ├── providers/
│   │   ├── theme_provider.dart  # Theme state + persistence
│   │   ├── favorites_provider.dart # Favorite driver/team
│   │   ├── drivers_provider.dart   # Drivers data
│   │   ├── standings_provider.dart # Standings data
│   │   └── races_provider.dart    # Races data
│   └── theme/
│       ├── app_theme.dart       # ThemeData factory
│       └── theme_data.dart      # 6 themes + team colors
├── screens/
│   ├── widgets_screen.dart      # Widgets tab (Home)
│   ├── news_screen.dart         # News tab
│   └── settings_screen.dart     # Settings tab
└── widgets/
    ├── favorite_driver_card.dart
    ├── championship_card.dart
    └── upcoming_race_card.dart
```

## Features

- 3-tab navigation: Widgets, News, Settings
- 6 themes: Carbon Red, Midnight Blue, Titanium Silver, Racing Green, Championship Gold, Alpine Purple
- Live F1 data from Jolpica API
- Driver/Team favorites
- Countdown timer to next race
- Championship standings
- News section with article links
- Team-colored indicators throughout

## Assets Needed

Create these directories and add images:
```
assets/images/
assets/images/drivers/     # Driver portraits (e.g., max_verstappen.webp)
assets/images/teams/       # Team logos
assets/images/circuits/    # Circuit illustrations
assets/images/general/     # General images
assets/images/placeholders/# Placeholder images
assets/fonts/              # Inter font files
```

## Building APK

```bash
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`
