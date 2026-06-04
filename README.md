# Stock Konitor

Stock Konitor is a Flutter application designed for monitoring stock prices and market trends in real-time. It leverages modern Flutter libraries to provide an interactive and responsive user experience.

## Features

- **Real-time Data**: Fetches and displays up-to-date stock information via HTTP requests.
- **Interactive Charts**: Visualizes stock price history and trends using `fl_chart`.
- **State Management**: Uses `provider` for robust and scalable state management.
- **Local Storage**: Saves user preferences and watchlists locally using `shared_preferences`.
- **Cross-Platform**: Built with Flutter, supporting both Android and iOS from a single codebase.

## Prerequisites

Before you begin, ensure you have the following installed:
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Android SDK (for Android development)
- Xcode (for iOS development, requires macOS)

## Build Process

You can build the application for Android and iOS using the Flutter command-line interface. 

### Android

To build an application for Android, you can generate an APK or an App Bundle (AAB).

```bash
# Get the project dependencies
flutter pub get

# Build an APK (for direct installation or testing)
flutter build apk

# Build an App Bundle (recommended for Google Play Store upload)
flutter build appbundle
```
The output files will be located in:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- App Bundle: `build/app/outputs/bundle/release/app-release.aab`

### iOS

*Note: Building for iOS requires a macOS machine with Xcode configured.*

To build an iOS application:

```bash
# Get the project dependencies
flutter pub get

# Build an unsigned iOS app (for debugging or testing on a simulator)
flutter build ios --no-codesign

# Build an IPA for App Store distribution or TestFlight (requires Apple Developer account and provisioning profiles)
flutter build ipa
```
The output files will be located in:
- iOS App: `build/ios/iphoneos/`
- IPA: `build/ios/archive/` or `build/ios/ipa/`
