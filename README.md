

Architecture & Approach

Clean Architecture

The application is built using Clean Architecture with a feature-first structure to ensure scalability, testability, and maintainability.

```
lib/
├── core/                     # Shared infrastructure
│   ├── di/                   # Dependency injection (GetIt)
│   ├── network/              # Dio HTTP client setup
│   ├── router/               # Navigation (GoRouter)
│   └── theme/                # App theming + ThemeCubit
├── features/
│   ├── services/             # Service listing & details
│   ├── booking/              # Booking flow
│   ├── wallet/               # Wallet management
│   ├── history/              # Booking history
│   ├── pets/                 # Pet profile management
│   └── shell/                # Bottom navigation shell
└── main.dart
```

Each feature is modularized into:

* Data Layer — API + repository implementations
* Domain Layer — Entities + abstract contracts
* Presentation Layer — UI + BLoC/Cubit

Dependencies strictly follow inward flow, ensuring the domain layer remains framework-independent.

## State Management 

The app uses flutter_bloc, balancing BLoC and Cubit based on complexity:

### BLoC (Complex Flows)

* `ServicesBloc` — Handles API fetching with explicit loading, success, and error states
* `BookingBloc` — Manages complete booking flow using a unified state + `copyWith`

### Cubit (Lightweight State)

* `WalletCubit` — Balance management & transactions
* `HistoryCubit` — Stores confirmed bookings
* `PetsCubit` — Pet profile CRUD
* `ThemeCubit` — Light/Dark mode toggle

Optimizations:

* `buildWhen` used to reduce unnecessary widget rebuilds
* Immutable state handling with `equatable`


## API Integration

A real API call is implemented using Dio:

* Endpoint
  `https://jsonblob.com/api/jsonBlob/019d3ed6-6d3d-7914-b2b2-73358a931b41`

* Configuration

  * Base URL setup
  * 15-second timeout
  * JSON headers
  * `LogInterceptor` for debugging

* Data Flow

  ```
  Remote Data Source → Repository → BLoC → UI
  ```

* Error Handling
  Robust handling of:

  * Timeout errors
  * Bad responses
  * Network failures
  * Unknown exceptions

Each error is mapped to user-friendly UI states with retry support.

## Navigation

Navigation is handled via go_router:

| Route             | Description                              |
| ----------------- | ---------------------------------------- |
| `/`               | Main shell (Home, History, Pets, Wallet) |
| `/service-detail` | Service details                          |
| `/booking`        | Booking form                             |
| `/confirmation`   | Booking success screen                   |


## UI/UX Highlights

* Material 3 design system with Poppins font
* Clean, pet-friendly color palette with contextual accents
* Responsive layout (1 → 4 columns based on screen size)
* Smooth animations:

  * Staggered service cards
  * Press-scale interactions
  * Shimmer loading states
  * Confirmation bounce animation
* Dark mode support
* Pull-to-refresh on home screen
* Form constraints for better large-screen usability

## Tech Stack

| Package        | Purpose              |
| -------------- | -------------------- |
| `flutter_bloc` | State management     |
| `go_router`    | Navigation           |
| `get_it`       | Dependency injection |
| `dio`          | API communication    |
| `equatable`    | Value equality       |
| `intl`         | Date formatting      |
| `google_fonts` | Typography           |

---

## Assumptions & Limitations

1. Mock API
   Uses jsonblob as a placeholder. Easily replaceable with production backend.

2. Persistence Layer
   Data stored in SharedPreferences.

3. Static Time Slots
   Fixed slots (9 AM – 5 PM). Backend-driven slots recommended.

4. Mock Wallet System
   Starts with $500 balance; supports simulated top-ups.

5. Static Pet Types in Booking
   Not yet synced with user-created pet profiles.

6. No Authentication
   Assumes a single user session.

7. Simulated Booking API
   1.2-second delay mimics real API behavior.

---

## How to Run

```bash
flutter pub get
flutter run
```

Requirements: Flutter 3.10+ / Dart 3.10+



## Core Screens

1. Home — Service grid, wallet preview, theme toggle
2. Service Detail** — Rich UI with pricing, rating, CTA
3. Booking — Full form with validation + wallet integration
4. Confirmation — Animated success + summary
5. Wallet — Balance, transactions, add funds
6. History — Past bookings overview
7. Pets — Manage pet profiles


## Bonus Features

* Wallet integration with deduction logic
* Booking history tracking
* Pet profile management (CRUD)
* Dark mode support
* Micro-interactions & animations
