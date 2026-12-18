# Android 1.1.0 build 15

The APK is a private ARM64 build signed with the local Android debug key for update compatibility. Keep it out of Play. The Play candidate uses a separate upload signature. The two builds share an application ID and cannot directly update one another when installed with different signatures. Use a separate device or profile for Play testing and preserve existing local data.

## Before distribution

- Verify com.gridline.app, available version code and upload certificate against Play Console. Back up the upload key and credentials securely before registration. A Windows DPAPI file depends on the originating Windows profile.
- Confirm ownership or licensing for driver portraits, team and racing artwork, trademarks, news and data. Maintain the F1DB attribution in the Career gallery.
- Finalize and host the privacy policy. Complete Data safety, content rating, audience, support details and pricing in Play Console.
- Check every plan ID in lib/core/services/iap_service.dart against active Play products. Test purchase, pending, cancellation, refund, expiration and restore using licensed Play testers. Ownership currently relies on the client. Add server verification before relying on it for paid access.
- The release kit includes Android emulator screenshots. Review the content, dates and image rights before publishing.
- On a physical phone, check notification permissions, background updates, time zones, launcher masks, transparent boards, photo replacement and offline recovery. Compare startup, battery and memory before claiming improvements.

## Local build

Run flutter pub get first. Use the private flag only for private testing. The compact Gradle switch selects the local debug certificate when no upload credentials are supplied. For Play install Android SDK Command-line Tools including apkanalyzer and use tool/build-play.ps1 under the Windows profile that created the candidate key. Never commit signing material.
