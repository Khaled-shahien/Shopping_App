# Shopping App

Shopping App is a Flutter commerce interface with onboarding, authentication,
product discovery, filtering, favorites, order details, notifications, and
profile flows. Firebase provides account and product data for the project.

> Portfolio project. Payment, delivery, and store-release flows are UI
> demonstrations rather than production commerce services.

## Interface

<p align="center">
  <img src="screenshot/Screenshot_1.png" width="23%" alt="Shopping App onboarding">
  <img src="screenshot/Screenshot_2.png" width="23%" alt="Shopping App authentication">
  <img src="screenshot/Screenshot_3.png" width="23%" alt="Shopping App home">
  <img src="screenshot/Screenshot_4.png" width="23%" alt="Shopping App product details">
</p>

<p align="center">
  <img src="screenshot/Screenshot_5.png" width="23%" alt="Shopping App favorites">
  <img src="screenshot/Screenshot_6.png" width="23%" alt="Shopping App order details">
  <img src="screenshot/Screenshot_7.png" width="23%" alt="Shopping App profile">
</p>

## Technical overview

- Flutter and responsive size utilities
- BLoC and Cubit for authentication and product state
- Firebase Authentication and Cloud Firestore
- Google and Facebook sign-in packages
- `go_router` navigation and reusable feature widgets

The code uses a pragmatic feature-first structure with shared routing, styling,
Firebase access, and reusable widgets under `lib/core`. It does not claim
uniform Clean Architecture layers across every feature.

## Run locally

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

## Quality status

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

## Roadmap

- Add widget tests for loading, empty, and error states
- Add Firebase emulator coverage
- Replace demonstration order and payment screens with service-backed flows

## License

Released under the [MIT License](LICENSE).

## Maintainer

Built and maintained by [Khaled Shahien](https://github.com/Khaled-shahien).
