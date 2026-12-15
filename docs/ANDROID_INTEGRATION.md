# GridLine Android 1.0.0 (12)

Run Flutter commands at the repository root. The Flutter app in lib/ uses the Android host in android/. The separate root Gradle project does not build this interface. The Flutter host compiles the domain directory in app/src/main/java/com/gridline/app/domain so the Pit Wall channel uses the same Kotlin calculations as the unit tests.

## Build and checks

- Run `flutter pub get`, then `flutter test`.
- From android/ run `gradlew.bat :app:testDebugUnitTest` to execute the domain tests.
- From the root run `flutter build apk --release`. The current release configuration uses the local debug certificate for sideload testing. Configure upload signing before distributing a Play build.

## Compact APK for Android phones

Run the following from the repository root. The ARM64 APK includes the same assets and features. Android extracts the compressed native libraries at install time, so the download savings exceed the storage savings. Use the universal APK if the device ABI is unknown.

```powershell
flutter build apk --release --target-platform android-arm64,android-x64 --split-per-abi --android-project-arg=compactApk=true --android-project-arg=force-version-code-ignoring-abi=true
```

The phone build is `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Use the x86_64 file for compatible emulators. The second setting keeps the same version code as the universal build so a later ordinary update can replace it.

## App checks

- The first launch after installing or upgrading to this tutorial opens a free tour. Choose a driver, a team and a theme. Based on team follows the favorite team, falling back to the driver’s team. Color keeps a fixed swatch across team changes. Finish opens the Pro gallery. Skip goes straight back to the app. Finish or skip and relaunch to verify the tour stays closed. Settings → Help & privacy → Replay tutorial opens it again.
- In Settings, Show Pro Features opens four zoomable screenshots followed by And more. Anyone can view these examples. The plans button opens the normal Play billing screen.

- On Main open Pit Wall. Compare one stop and two stops over the same lap count. Run a championship simulation with both sprint and race points. The simulation changes only the displayed table.
- In Predictions save pole and podium picks for a round. Reload them and score against Jolpica qualifying and race results. Only the last entry saved before qualifying is eligible for points. Use Score saved picks & claim points after both classifications are available. Each round pays once, including a zero score. An exact pole or podium place earns 30 points and a misplaced podium pick earns 10. Legacy and late practice picks cannot earn points.
- Driver DNA uses an internet connection to fetch race results. Classified finishes contribute to the mean and deviation. Only paired classified results count toward the rivalry.
- Open Widgets → Widget Studio. Add items to up to four slots. Save and tap Add to home screen under the layout on the Widgets tab. The same button is available for all four free presets, including during the tour. Confirm placement in Android, change the theme and check that the pinned card updates. Launchers without pin support can use the Android widgets menu. Open GridLine to update launcher images. Deleting a saved layout requires confirmation.
- Daily quiz on Main and Settings rotates five questions from the offline driver records at midnight UTC. Each correct answer earns 10 points once. One calendar month of Pro costs 1,000 points and expires at the same UTC time the following month, capped at the last day. Redemption requires confirmation and never initiates a purchase. An active pass or paid plan blocks repeat redemption.
- The beta stores points, quiz progress, saved entries and passes in device preferences. Clearing data can erase them. There is no account sync or trusted clock. For a public rewards economy, validate submissions, balances and pass expiry on a server.
- Paid Pro access comes from Google Play ownership. Debug unlock is memory-only and debug builds only. The client queries owned subscriptions and one-time purchases on startup, resume, purchase updates and manual restore. It acknowledges eligible purchases. There is no backend token verification or server notification handling.
- Use the three product IDs in GOOGLE_PLAY_SETUP.md with monthly and yearly base plans and a non-consumable lifetime product. The screen selects base plans without introductory offers. Test prices, cancellation, pending approval, acknowledgement, restore and revocation on a Play test track before launch.
