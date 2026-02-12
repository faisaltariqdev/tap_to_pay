# Tap to Pay

A Flutter mobile application for contactless payments using **NFC card detection** and **Stripe** for payment processing. Enter an amount, tap a card on the device, and complete the payment securely.

## Features

- **NFC card reading** – Detect and read real card data (card number, holder name, expiry) via NFC using the `nfc_manager` plugin
- **Stripe integration** – Create Payment Intents and process payments with [Stripe](https://stripe.com) (via `flutter_stripe`)
- **Real & test modes** – Use real NFC card data when available, with fallback to test card data for development
- **Clean architecture** – GetX for state management, clear separation of data/domain/presentation
- **Cross-platform** – Android and iOS (NFC support required on device)

## Tech Stack

| Category        | Technology                          |
|----------------|-------------------------------------|
| Framework      | Flutter 3.10+                       |
| State management | GetX, GetStorage                  |
| NFC            | nfc_manager                         |
| Payments       | flutter_stripe                      |
| HTTP           | http                                |
| UI             | Material Design, Lottie animations  |

## Project Structure

```
lib/
├── app/              # Routes, theme, bindings
├── core/             # Constants, utils, strings
├── data/             # Datasources, models, repositories
├── domain/           # Entities, repository interfaces
├── modules/          # Home, NFC, Payment (controllers, views, widgets)
├── shared/           # Services (NFC, Stripe), shared widgets
└── main.dart
```

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.10.0)
- Dart SDK >= 3.0.0
- Android device/emulator with NFC (real device recommended for NFC)
- iOS device with NFC (iPhone 7+)
- [Stripe](https://stripe.com) account (test/live keys)

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/faisaltariqdev/tap_to_pay.git
cd tap_to_pay
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Stripe

- Get your **Publishable key** and **Secret key** from the [Stripe Dashboard](https://dashboard.stripe.com/apikeys).
- Update `lib/core/constants/payment_constants.dart`:
  - Set `stripePublishableKey` (e.g. `pk_test_...` for test mode).
  - **Do not** commit your secret key. Use environment variables or a secure backend for the secret key in production; the app uses it via your backend when creating Payment Intents.

### 4. Run the app

```bash
# Android (NFC works on real device)
flutter run

# iOS
flutter run
```

## Configuration

### Stripe keys

- **Publishable key** – Used in the app (in `payment_constants.dart` or via env). Safe to ship in the client.
- **Secret key** – Must only be used on a secure backend. Your backend should create Payment Intents and return the `client_secret` to the app. Do not put the secret key in the app source.

### NFC permissions

- **Android** – NFC usage is declared in `AndroidManifest.xml`. No extra steps for basic NFC.
- **iOS** – Add NFC capability and `NFCReaderUsageDescription` in Xcode if not already set.

### Assets

Ensure these asset folders exist (can be empty): `assets/images/`, `assets/animations/`, `assets/lottie/`.

## Usage Flow

1. **Home** – Enter payment amount and tap **Tap to Pay**.
2. **Payment** – Hold the card near the device; NFC reads card data.
3. **Processing** – App creates/uses a Stripe payment method and confirms the Payment Intent.
4. **Result** – Success or error screen with option to retry or go back.

For detailed integration steps (NFC data structure, creating payment methods from NFC, Stripe flow), see **[NFC_STRIPE_INTEGRATION_GUIDE.md](NFC_STRIPE_INTEGRATION_GUIDE.md)**.

## Documentation

- [NFC & Stripe Integration Guide](NFC_STRIPE_INTEGRATION_GUIDE.md) – Real card detection, payment method creation, and payment flow.

## License

This project is provided as-is. Use Stripe in compliance with [Stripe’s terms](https://stripe.com/legal) and do not store or expose secret API keys in the app.
