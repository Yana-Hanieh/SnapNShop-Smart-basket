# SnapNShop (customer app) - Flutter

Screens: Splash (zoom-in / zoom-out animation, tap to skip), Auth (log in / register), Home (before / after pairing),
QR Scan (scanning / invalid / connected), Item Detail + alternatives sheet.

## Run it
1. Install Flutter (https://docs.flutter.dev/get-started/install) and check with `flutter doctor`.
2. `flutter create snapnshop`
3. Copy `pubspec.yaml` and the whole `lib/` folder from this project into the new folder (replace the existing ones).
4. Delete `test/widget_test.dart` (it refers to the default app).
5. Android: in `android/app/src/main/AndroidManifest.xml`, above `<application`, add:
   `<uses-permission android:name="android.permission.CAMERA"/>`
   and make sure `minSdkVersion` is at least 21.
6. iOS: in `ios/Runner/Info.plist` add the key `NSCameraUsageDescription` with a text such as
   "SnapNShop needs the camera to scan the basket QR code."
7. `flutter pub get`, then `flutter run`.

## Demo without a real basket
In debug mode the QR screen shows two small buttons: "Demo: valid code" (SNS-BASKET-07)
and "Demo: invalid code". A valid code looks like SNS-BASKET-07.
