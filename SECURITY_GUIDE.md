# Security Guide

## Authentication

Google Sign-In is used only to authenticate with Firebase. The app requests the
`email` and `profile` scopes. Firebase platform configuration files are ignored
by Git and must be supplied for each build environment.

## Local portfolio data

Transactions, prices, and portfolio summaries are stored in the app's private
SQLite database and partitioned by Firebase UID. Logout retains local rows for
that account. Users can remove them from Settings. Clearing app data or
uninstalling the app removes the database. The app does not enable SQLCipher or
another separate database encryption layer.

Biometric session details are stored through `flutter_secure_storage`; they are
not written to the SQLite database.

## Secrets and release signing

- Do not commit Firebase configuration, signing keys, passwords, or local
  signing properties.
- Keep release signing files in a password manager or another restricted
  storage location and maintain a backup.
- Do not add runtime secrets to source code or public build arguments.
- `.env` is not loaded by the application. Do not use it as app configuration
  unless a future implementation explicitly adds that support.

## Network and dependencies

Android cleartext traffic is disabled. Authentication uses Firebase and price
updates use the configured HTTPS price API. Review dependency changes and keep
the platform configuration aligned with the services the app actually uses.

## Before release

1. Confirm Firebase app identifiers and signing fingerprints for the release
   build.
2. Confirm signing files and Firebase configuration are absent from Git status.
3. Run `flutter test` and `flutter analyze`.
4. Verify the privacy policy describes local storage, account isolation, and
   the user's data deletion controls.
