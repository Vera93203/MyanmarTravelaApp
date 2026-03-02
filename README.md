# Myanmar Travel App 🇲🇲

A Booking.com-style travel booking app for Myanmar, built with Flutter 3+.

## Tech Stack

| Layer | Technology |
|-------|-----------|
| State Management | Flutter Riverpod 2.x |
| Navigation | go_router 13.x |
| Networking | Dio 5.x with auth interceptor |
| Localization | easy_localization (EN + MY) |
| Image Caching | cached_network_image |
| Secure Storage | flutter_secure_storage |
| Currency | intl (MMK formatting) |
| Loading States | shimmer skeleton loaders |

## Project Structure

```
lib/
├── main.dart                          # Entry point
├── app.dart                           # MaterialApp.router
├── core/
│   ├── constants/app_constants.dart   # API URL, keys, timeouts
│   ├── network/
│   │   ├── dio_client.dart            # Dio + auth interceptor
│   │   └── api_exception.dart        # Error wrapper
│   ├── router/app_router.dart         # GoRouter config
│   ├── storage/storage_service.dart   # JWT secure storage
│   ├── theme/app_theme.dart           # Booking.com-like theme
│   └── utils/
│       ├── currency_formatter.dart    # MMK formatting
│       ├── date_formatter.dart        # Date helpers
│       └── mock_data.dart             # Dev mock data
├── features/
│   ├── language_select/               # Screen 1: Lang select
│   ├── auth/                          # Screen 2-3: Phone + OTP
│   ├── search/                        # Screen 4: Search
│   ├── properties/                    # Screen 5-6: Results + Detail
│   ├── booking/                       # Screen 7-8: Rooms + Checkout + Confirmation
│   └── my_bookings/                   # Screen 9: My Bookings + Detail
└── shared/
    └── widgets/
        ├── skeleton_loader.dart       # Shimmer skeletons
        ├── network_image_widget.dart  # CachedNetworkImage wrapper
        ├── rating_badge.dart          # Rating badge
        └── app_error_widget.dart     # Error state
```

## Screens

1. **Language Select** — Choose English or Myanmar (မြန်မာ)
2. **Phone Login** — Enter Myanmar phone number
3. **OTP Verify** — 6-digit OTP with countdown resend
4. **Search** — City, check-in/out, guests picker
5. **Results** — Paginated list with sort + price/rating filters
6. **Property Detail** — Photo gallery, tabs (About/Amenities/Rooms)
7. **Room Select** — Room types with price breakdown per room
8. **Checkout** — Guest info form + pay-at-property
9. **Booking Confirmation** — Success screen with booking summary
10. **My Bookings** — List of past/upcoming bookings
11. **Booking Detail** — Full booking info

## API Endpoints

```
POST /auth/otp/request { phone }
POST /auth/otp/verify { phone, code } → { token, user }
GET  /properties?city=&checkin=&checkout=&guests=&minPrice=&maxPrice=&page=
GET  /properties/{id}?checkin=&checkout=&guests=
POST /bookings { propertyId, roomTypeId, checkin, checkout, guests, customerName, phone }
GET  /bookings/my  (Bearer token)
```

## Development Notes

- Mock data is enabled by default in repositories (search for `// Mock:` comments)
- To switch to real API, uncomment the `// Real API:` blocks in each repository
- JWT is stored in `flutter_secure_storage` with Android encrypted prefs
- All text supports EN/MY via `easy_localization` with `.tr()` extension
- Low-bandwidth: uses `cached_network_image` + skeleton loaders + pagination
- Currency displayed as `MMK` using `intl` package

## Setup

```bash
flutter pub get
flutter run
```

## Build

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```
