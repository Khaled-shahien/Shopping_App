# Shopping App

Shopping App is a Flutter commerce interface with onboarding, authentication,
product discovery, filtering, favorites, order details, notifications, and
profile flows. Firebase provides account and product data for the project.

> Portfolio project. Payment, delivery, and store-release flows are UI
> demonstrations rather than production commerce services.

## Screenshots

Captured from the running app on Android.

| Onboarding | Authentication | Home | Product details |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01-onboarding.png" width="200" alt="Shopping App onboarding"> | <img src="docs/screenshots/02-authentication.png" width="200" alt="Shopping App authentication"> | <img src="docs/screenshots/03-home.png" width="200" alt="Shopping App home"> | <img src="docs/screenshots/04-product-details.png" width="200" alt="Shopping App product details"> |

| Favorites | Order details | Profile |
|:---:|:---:|:---:|
| <img src="docs/screenshots/05-favorites.png" width="200" alt="Shopping App favorites"> | <img src="docs/screenshots/06-order-details.png" width="200" alt="Shopping App order details"> | <img src="docs/screenshots/07-profile.png" width="200" alt="Shopping App profile"> |

## Features

- Onboarding and email authentication, with Google and Facebook sign-in packages
- Product discovery with category, search, and price filters
- Favorites stored on the user's account
- Product details, order details, notifications, and profile screens

## Tech stack

- Flutter and responsive size utilities
- BLoC and Cubit for authentication and product state
- Firebase Authentication and Cloud Firestore
- Google and Facebook sign-in packages
- `go_router` navigation and reusable feature widgets

## Architecture

The code uses a pragmatic feature-first structure with shared routing, styling,
Firebase access, and reusable widgets under `lib/core`. It does not claim
uniform Clean Architecture layers across every feature.

```text
lib/
├── core/            color_manager, firebase, routes, style, utils, widget
├── feature/
│   ├── authentication/   cubit, models, login and sign-up screens
│   ├── home_screen/      product cubit, model, widgets
│   ├── favorite_screen/
│   ├── show_product_details/
│   ├── order_details/
│   ├── notification_screen/
│   ├── onboarding_screen/
│   ├── profile_screen/
│   ├── splash_screen/
│   └── home/             bottom-navigation shell
└── main.dart
```

## Getting started

```bash
git clone https://github.com/Khaled-shahien/Shopping_App.git
cd Shopping_App
flutter pub get
flutter run
```

To use a separate Firebase project:

```bash
flutterfire configure
```

Configure OAuth providers in Firebase and their platform consoles before using
social sign-in. Firebase client API keys should be restricted to the intended
applications and APIs.

## Testing

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test
```

Static analysis passes and 25 unit tests pass (Flutter 3.47.9, verified
2026-12-03). They cover the product and user models, the product Cubit
(loading, errors, category, search and price filters) and the user Cubit
(sign-up, sign-in, favorites, sign-out) against an in-memory fake of the
Firebase data layer, so they run without network access. CI runs all three
commands on every pull request.

User documents in Firestore store only `id`, `name`, `email` and `favList`;
passwords are handled exclusively by Firebase Authentication.

## Project status

Payment, delivery, and store-release flows are UI demonstrations. Planned work:

- Add widget tests for loading, empty, and error states
- Add Firebase emulator coverage
- Replace demonstration order and payment screens with service-backed flows

## License

Released under the [MIT License](LICENSE).

## Maintainer

Built and maintained by [Khaled Shahien](https://github.com/Khaled-shahien).
