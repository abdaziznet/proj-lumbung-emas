# LumbungEmas Architecture

## Overview

The app uses Flutter with a feature-oriented Clean Architecture structure. Google Sign-In and Firebase Authentication provide account identity. Portfolio and pricing data are stored in the local SQLite database and are not synchronized between devices.

## Layers

- **Presentation:** Flutter screens and Riverpod state providers.
- **Domain:** Entities, repository contracts, and use cases. Widgets do not issue SQL.
- **Data:** SQLite datasources and repository implementations. The price API datasource retrieves provider prices over HTTPS; the pricing notifier persists them through the local repository.
- **Core:** Database lifecycle, app constants, errors, and shared services.

## Local database

`LocalAppDatabase` owns `lumbungemas.db` and enables SQLite foreign-key handling. Current tables:

- `transactions`: portfolio transactions, soft-delete flag, and Firebase UID.
- `daily_prices`: latest prices keyed by Firebase UID, brand, and metal type.
- `portfolio_summaries`: calculated totals keyed by Firebase UID.

All user-facing queries include the active Firebase UID. Logout clears provider state but retains that account's database rows. Settings provides an explicit, confirmed deletion action for the active account. Deletion uses a transaction and is scoped to the account UID.

The database uses the operating system's app-private storage. It does not use SQLCipher or separate database encryption. Local data is not backed up or synced by this application and may be removed when app data is cleared or the app is uninstalled.

## Price and valuation flow

The dashboard obtains current provider prices from the configured REST API. The pricing repository writes each provider price to SQLite. The dashboard reloads portfolio data and summary calculation reads the latest saved prices, so valuations update after a successful refresh.

## Authentication

Google Sign-In exchanges credentials with Firebase Authentication. OAuth scopes are limited to `email` and `profile`.

## Testing

SQLite datasource tests use `sqflite_common_ffi` and an in-memory database. REST price tests use a fake HTTP boundary. Tests do not require production accounts or services.
