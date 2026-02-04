# ☀️ Akhanddeep Solar Quotation App

<p align="center">
  <img src="assets/images/app_logo.png" alt="Solar Quotation App Logo" width="150"/>
</p>

<p align="center">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter&logoColor=white" alt="Flutter"></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart&logoColor=white" alt="Dart"></a>
  <a href="https://firebase.google.com"><img src="https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black" alt="Firebase"></a>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green" alt="Platform">
  <img src="https://img.shields.io/badge/License-MIT-blue" alt="License">
</p>

## 📱 Overview

A comprehensive mobile application designed for solar installation companies and sales executives to generate accurate solar power system quotations with automated calculations, subsidy applications, and PDF generation.

**Course:** IT366 - Mobile Application Development  
**Student ID:** 23IT059

---

## ✨ Features

### 🔐 Authentication
- Email/Password login with Firebase Authentication
- Secure user session management
- Profile management

### 👥 Customer Management
- Add, edit, and delete customer records
- Customer property details (Residential/Commercial)
- Contact information management
- Search and filter customers

### 📝 Quotation Generation
- Create detailed solar system quotations
- Automatic price calculations
- Component selection (panels, inverters, batteries)
- Subsidy calculations based on government schemes
- Multiple quotation templates

### 📄 PDF Export
- Professional PDF quotation generation
- Company branding support
- Share and print quotations
- Save quotations locally

### ⚙️ Settings & Preferences
- Company profile customization
- Default pricing configuration
- Theme preferences
- Data backup options

---

## 🏗️ Architecture

This project follows **Clean Architecture** with **MVVM** pattern for scalable and maintainable code.

```
lib/
├── core/                 # Core utilities, constants, theme
│   ├── constants/        # App-wide constants
│   ├── errors/           # Error handling
│   ├── network/          # Network configuration
│   ├── theme/            # App theming
│   └── utils/            # Utility functions
├── data/                 # Data layer
│   ├── datasources/      # Local & Remote data sources
│   ├── models/           # Data models
│   └── repositories/     # Repository implementations
├── domain/               # Business logic layer
│   ├── entities/         # Business entities
│   ├── repositories/     # Repository interfaces
│   └── usecases/         # Use cases
├── presentation/         # UI layer
│   ├── providers/        # State management
│   ├── screens/          # App screens
│   └── widgets/          # Reusable widgets
├── routes/               # App navigation
├── app.dart              # App configuration
├── injection_container.dart  # Dependency injection
└── main.dart             # Entry point
```

---

## 🛠️ Tech Stack

| Category | Technology |
|----------|------------|
| **Framework** | Flutter 3.0+ |
| **Language** | Dart 3.0+ |
| **State Management** | Provider |
| **Backend** | Firebase (Auth, Firestore) |
| **Local Database** | SQLite (sqflite) |
| **PDF Generation** | pdf, printing |
| **Dependency Injection** | GetIt |
| **Forms** | flutter_form_builder |
| **Networking** | Dio |

---

## 📦 Dependencies

```yaml
# Core
flutter, cupertino_icons

# State Management
provider

# Database
sqflite, path_provider, cloud_firestore

# Authentication
firebase_core, firebase_auth

# PDF
pdf, printing

# Forms & Validation
flutter_form_builder, form_builder_validators

# UI Components
flutter_svg, cached_network_image, shimmer, 
flutter_slidable, google_fonts

# Utilities
intl, dio, get_it, uuid, logger, 
connectivity_plus, dartz, equatable
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.0+
- Dart SDK 3.0+
- Android Studio / VS Code
- Firebase project setup

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/solar-quotation-app.git
   cd solar-quotation-app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Add Android and iOS apps to your Firebase project
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the respective platform directories
   - Run FlutterFire CLI to generate `firebase_options.dart`:
     ```bash
     flutterfire configure
     ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Build for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

## 📱 Screenshots

<p align="center">
  <i>Screenshots coming soon...</i>
</p>

---

## 📁 Project Structure

```
akhanddeep/
├── android/              # Android platform files
├── ios/                  # iOS platform files
├── lib/                  # Main Dart source code
├── assets/               # Images, fonts, etc.
├── test/                 # Unit and widget tests
├── web/                  # Web platform files
├── linux/                # Linux platform files
├── macos/                # macOS platform files
├── windows/              # Windows platform files
├── pubspec.yaml          # Dependencies
└── README.md             # This file
```

---

## 🧪 Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage
```

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Student ID:** 23IT059  
**Course:** IT366 - Mobile Application Development

---

## 🙏 Acknowledgments

- [Flutter](https://flutter.dev/) - UI Framework
- [Firebase](https://firebase.google.com/) - Backend Services
- [Provider](https://pub.dev/packages/provider) - State Management
- All the amazing open-source packages used in this project

---

<p align="center">
  Made with ❤️ using Flutter
</p>
