# LumbungEmas 🏆

**Production-Ready Precious Metal Portfolio Management Application**

A Flutter mobile application for managing personal gold and silver portfolios with Google Sign-In and local SQLite storage.

---

## 📱 Features

### Core Features
- ✅ **Multi-Brand Portfolio Management** - Support for Antam, UBS, EmasKu, Pegadaian, and custom brands
- ✅ **Real-Time Profit/Loss Calculation** - Automatic calculation with current market prices
- ✅ **Daily Price Updates** - Refresh provider prices or update them manually
- ✅ **Local SQLite Storage** - Portfolio, transactions, summaries, and prices are stored on this device
- ✅ **Firebase Authentication** - Secure Google Sign-In
- ✅ **Offline-First Architecture** - Portfolio data is available offline; price refresh requires internet

### Smart Features
- 📊 **Portfolio Analytics Dashboard** - Comprehensive charts and statistics
- 🥧 **Asset Allocation Pie Chart** - Visual breakdown of gold vs silver
- ⚖️ **Gold vs Silver Comparison** - Performance comparison charts
- 🔔 **Price Reminder** - Reminder to update today's selling price
- 💰 **IDR Currency Formatting** - Indonesian Rupiah support
- 🔒 **Account Isolation** - Local rows are scoped by Firebase UID

---

## 🏗️ Architecture

### Clean Architecture + MVVM

```
┌─────────────────────────────────────────┐
│        Presentation Layer               │
│  (Screens, ViewModels, Widgets)         │
└─────────────────────────────────────────┘
                  ↓ ↑
┌─────────────────────────────────────────┐
│          Domain Layer                    │
│  (Entities, Use Cases, Repositories)     │
└─────────────────────────────────────────┘
                  ↓ ↑
┌─────────────────────────────────────────┐
│           Data Layer                     │
│  (Models, Data Sources, Services)        │
└─────────────────────────────────────────┘
```

### Key Principles
- **SOLID Principles** - Maintainable and scalable code
- **Dependency Injection** - Using Riverpod
- **Repository Pattern** - Abstract data access
- **Local-First** - SQLite is the source of truth; there is no background cloud sync
- **Error Handling** - Comprehensive failure handling
- **Type Safety** - Strong typing with Dart

---

## 🛠️ Technology Stack

| Category | Technology |
|----------|-----------|
| **Framework** | Flutter 3.10.7+ |
| **Language** | Dart 3.10.7+ |
| **State Management** | Riverpod 2.5.0+ |
| **Authentication** | Firebase Auth + Google Sign-In |
| **Database** | SQLite (`sqflite`, local-only) |
| **Charts** | FL Chart |
| **Design** | Material 3 |

---

## 📂 Project Structure

### Data storage

Google Sign-In and Firebase Authentication identify the account. Portfolio data is stored in the app's local SQLite database, separated by Firebase UID. It is not synchronized to other devices and is removed when app data is cleared or the app is uninstalled. Use **Settings → Hapus data lokal akun ini** to remove one account's local rows. REST price refreshes save results to the same local database.

```
lumbungemas/
├── lib/
│   ├── core/
│   │   ├── constants/          # App constants
│   │   ├── data/               # Local SQLite database
│   │   ├── errors/             # Error handling
│   │   ├── services/           # Notifications
│   │   ├── theme/              # App theming
│   │   └── utils/              # Input validation
│   ├── features/
│   │   ├── auth/               # Authentication
│   │   ├── portfolio/          # Portfolio management
│   │   ├── pricing/            # Price management
│   └── shared/
│       ├── data/providers/     # Dependency injection
│       └── presentation/       # Shared widgets
├── test/                       # Tests
├── assets/                     # Assets
├── ARCHITECTURE.md             # Architecture docs
├── SETUP.md                    # Setup instructions
└── README.md                   # This file
```

---

## 🚀 Getting Started

See [SETUP.md](SETUP.md). Google Sign-In with Firebase remains the authentication flow. Portfolio rows, prices, and summaries are stored in local SQLite per Firebase UID and are not synchronized between devices.

### Prerequisites

- Flutter SDK 3.10.7 or higher
- Dart SDK 3.10.7 or higher
- Android Studio / VS Code
- Firebase account

### Installation

1. **Clone the repository**
   ```bash
   cd d:/05-Labs/01-flutter/lumbungemas
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run code generation**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Configure Firebase**
   - Create a Firebase project
   - Add Android app
   - Download `google-services.json`
   - Place in `android/app/`

6. **Run the app**
   ```bash
   flutter run
   ```

### Build Release

#### Build APK (release)
```bash
dart run .\tool\build.dart
```

#### Build App Bundle / AAB (release)
```bash
flutter build appbundle --release
```

For detailed setup instructions, see [SETUP.md](SETUP.md).

---

## 📊 Database Schema

### SQLite tables

- `transactions`: account-scoped portfolio transactions and soft-delete state
- `daily_prices`: account-scoped current provider prices
- `portfolio_summaries`: account-scoped calculated totals

---

## 🎨 Screenshots

*(Screenshots will be added after UI implementation)*

---

## 🧪 Testing

### Run all tests
```bash
flutter test
```

### Run specific test
```bash
flutter test test/features/portfolio/data/datasources/portfolio_local_datasource_test.dart
```

### Generate coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

---

## 📈 Roadmap

### Phase 1: MVP (Current)
- [x] Project setup
- [x] Architecture design
- [x] Core entities and models
- [x] Local SQLite storage
- [ ] Firebase authentication
- [ ] Basic UI screens
- [ ] Profit/loss calculation

### Phase 2: Enhanced Features
- [ ] Advanced analytics
- [ ] Price alerts
- [ ] PDF export
- [ ] Dark mode
- [ ] Notifications

### Phase 3: Optimization
- [ ] Performance optimization
- [ ] Comprehensive testing
- [ ] Error handling improvements
- [ ] UI/UX refinements

### Phase 4: Production
- [ ] Production build
- [ ] Play Store deployment
- [ ] User documentation
- [ ] Support system

---

## 🔐 Security

- **Firebase Authentication** - Secure Google Sign-In
- **Google Sign-In** - Firebase account authentication
- **Secure Storage** - Encrypted token storage
- **Input Validation** - Comprehensive form validation
- **Error Handling** - Graceful error management

---

## 🤝 Contributing

This is a personal project, but suggestions and feedback are welcome!

---

## 📄 License

This project is for personal use.

---

## 👨‍💻 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- Email: your.email@example.com

---

## 📚 Documentation

- [Architecture Documentation](ARCHITECTURE.md)
- [Setup Instructions](SETUP.md)
- [Privacy Policy](PRIVACY_POLICY.md)

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Riverpod for excellent state management
- Firebase for authentication services
- SQLite for local data persistence

---

## 📞 Support

For support, email your.email@example.com or open an issue in the repository.

---

**Built with ❤️ using Flutter**
