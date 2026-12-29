# Security Quick Reference

- Sign-in uses Google Sign-In with Firebase Authentication.
- Portfolio transactions, prices, and summaries are stored in local SQLite by
  Firebase UID. They do not sync between devices.
- Logout keeps local rows. Settings can delete data for the active account.
- The app uses the operating system's private app storage and does not enable
  separate SQLite encryption.
- Biometric session details use `flutter_secure_storage`.
- Never commit Firebase config files, signing keys, passwords, or local signing
  properties.
- `.env` is not loaded by the app.

Run the checks before a release:

```sh
flutter test
flutter analyze
```
