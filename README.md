# MoveX - Premium Logistics & Relocation SaaS Application

MoveX is a premium enterprise-level Logistics, Packers & Movers, Truck Booking, Bike Delivery, Courier, and Warehousing platform built in Flutter using **Clean Architecture** and **MVVM**.

## Features

- **Premium UI/UX Design System**: Featuring glassmorphism, soft drop shadows, card blurs, rounded layout tokens, Google Fonts typography (Poppins & Inter), and fluid micro-animations.
- **Onboarding Journey**: 3-step modern onboarding slider with indicators and illustration cards.
- **Unified Authentication**: Toggle between Email log-ins and Mobile OTP confirmations with recovery flows.
- **Multi-Step Booking Wizard**: 11-step relocation manager that saves state inputs, checks labor requests, checklist selections, vehicle capacity metrics, scheduling, and payment.
- **Live Canvas Map Telemetry**: Simulated real-time tracking of courier captains drawing route paths and pins on custom canvases (works out-of-the-box on web and mobile without Google Maps APIs).
- **Core Operations Panels**: 
  - **Orders Screen**: Tabs filtering active, upcoming, completed, and canceled orders.
  - **Payments Screen**: Digital wallet recharging, transactions list, and tax invoices.
  - **Notifications Screen**: Organized order, payment, promo, and system updates.
  - **Account Screen**: Edit profile names, enter corporate GST Details, and toggles themes.
- **Dual-Mode Data Architecture**: Simulated repository layer powered by Hive caching to run offline instantly, with modular configurations to swap in live Dio APIs and Firebase auth.

---

## Clean Architecture Folder Structure

```
lib/
 ├── config/       # Constants, Banners, FAQs, and API configs
 ├── theme/        # Light and Dark theme palettes (Material 3)
 ├── routes/       # GoRouter routes mapping
 ├── models/       # Entity definitions (User, Driver, Vehicle, Order, Payments)
 ├── services/     # ApiService (Dio/Mock) and StorageService (Hive)
 ├── data/         # Repositories executing mock/cached payloads
 ├── providers/    # Riverpod state managers (Auth, Booking, Theme, Orders)
 ├── widgets/      # Reusable GlassCards, CustomButtons, BottomNavBars, and Shimmer boxes
 ├── presentation/ # UI views (Onboarding, Welcome, Login, Dashboard, Wizard, Tracking)
 └── main.dart     # App bootstrapper
```

---

## Getting Started

### Prerequisites

Ensure you have the Flutter SDK installed:
```bash
flutter --version # (Requires Flutter 3.0+ / Dart 3.0+)
```

### Installation

1. Fetch dependencies:
   ```bash
   flutter pub get
   ```

2. Run the application locally:
   ```bash
   flutter run -d web-server --web-port=8080
   ```

3. Expose the localhost address inside your browser.
