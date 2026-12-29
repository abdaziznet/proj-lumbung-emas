# Setup Instructions

## Requirements

- Flutter SDK and Dart SDK compatible with `pubspec.yaml`
- Android Studio or VS Code
- Firebase project with Google Sign-In enabled

## Configure Firebase

1. Add the Android app in Firebase and place its `google-services.json` at `android/app/google-services.json`.
2. Enable Google as a Firebase Authentication provider.
3. Add the Android signing certificate fingerprints required by the Firebase project.
4. For iOS, add the app and place `GoogleService-Info.plist` at `ios/Runner/GoogleService-Info.plist`.

## Install and run

```sh
flutter pub get
flutter run
```

The app uses Google Sign-In and Firebase Authentication for account identity. Portfolio, transaction, summary, and price data live in local SQLite, partitioned by Firebase UID. Existing data stored outside the app must be re-entered manually.

Data is local to the device and is not synchronized across devices. Logout keeps local data. Clearing app data or uninstalling removes it. The app does not enable separate SQLCipher encryption; Android/iOS app sandbox protections apply. Users can delete the active account's local rows from Settings.

## Tests and analysis

```sh
flutter test
dart analyze
```

SQLite tests use an in-memory database through `sqflite_common_ffi` and fake HTTP responses. They do not require production accounts or services.
