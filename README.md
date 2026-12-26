# Shopping App

Shopping App is a Flutter storefront with onboarding, email accounts, product
discovery, filters, favorites, a shopping bag, demo orders, and a profile.
Firebase provides the accounts and the product catalogue.

> Portfolio project. Orders are a demonstration: nothing is charged, sent to a
> server, or delivered.

## Screenshots

Captured on an Android emulator from the demo entry point (`tool/demo_main.dart`),
which uses the sample catalogue and no Firebase project.

| Onboarding | Sign in | Home | Product details |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01-onboarding.png" width="200" alt="Onboarding with a photo carousel and a Get Started button"> | <img src="docs/screenshots/02-authentication.png" width="200" alt="Sign-in form with email, password and forgot password"> | <img src="docs/screenshots/03-home.png" width="200" alt="Home with search, category chips and a product grid"> | <img src="docs/screenshots/04-product-details.png" width="200" alt="Product details with sizes and an Add to bag button"> |

| Favorites | Shopping bag | Order details | Updates | Profile |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/05-favorites.png" width="160" alt="Favorites list with category chips"> | <img src="docs/screenshots/06-bag.png" width="160" alt="Shopping bag with quantity controls and the total"> | <img src="docs/screenshots/07-order.png" width="160" alt="Demo order confirmation"> | <img src="docs/screenshots/08-updates.png" width="160" alt="Updates list with a placed demo order"> | <img src="docs/screenshots/09-profile.png" width="160" alt="Profile with favorites and order counts"> |

## Features

- Onboarding, email sign-up and sign-in, password reset, and sign-out
- The signed-in session is restored when the app starts
- Product grid with category, search, and price filters
- Favorites saved to the user's account
- Product details with size selection
- Shopping bag with quantities and a total
- Demo orders, listed under Updates, with an order details screen
- Loading, empty, and error states with retry

The bag and demo orders live in memory. They are cleared on sign-out and when
the app closes.

## Accessibility

- Layouts are tested at double text size
- Icon buttons, product photos, and the bag count have screen reader labels
- The carousel and fade animations stop when the device asks for reduced motion

## Tech stack

- Flutter (Material 3) and Dart
- `flutter_bloc` cubits for the session, products, favorites, bag, and orders
- Firebase Authentication and Cloud Firestore
- `google_fonts`

## Architecture

The code is organised by feature, with shared theme, Firebase access, and
widgets under `lib/core`. It does not claim Clean Architecture layers.

```text
lib/
├── core/
│   ├── errors/          friendly messages for Firebase errors
│   ├── firebase/        all Auth and Firestore calls, sample catalogue
│   ├── routes/ theme/ color_manager/ utils/
│   └── widget/          buttons, product image, avatar, status messages
├── feature/
│   ├── splash_screen/ onboarding_screen/ authentication/
│   ├── home/            bottom-navigation shell
│   ├── home_screen/     product cubit, model, grid, filters
│   ├── show_product_details/
│   ├── favorite_screen/
│   ├── cart/ orders/ order_details/
│   ├── notification_screen/   Updates tab
│   └── profile_screen/
└── main.dart
tool/demo_main.dart      run the app without Firebase
```

### Data flow

1. `FirebaseDataBase` is the only class that talks to Firebase. It is created in
   `main.dart` and passed to the cubits.
2. Cubits load data, turn exceptions into short messages, and emit states.
3. Screens show the state: a spinner, content, an empty message, or an error
   with a retry button.
4. Tests and the demo entry point pass an in-memory replacement for
   `FirebaseDataBase`.

### Firestore data

| Collection | Fields |
|---|---|
| `users/{uid}` | `id`, `name`, `email`, `favList` (product ids) |
| `products/{id}` | `id`, `name`, `price`, `image`, `description`, `category` |

Passwords are handled only by Firebase Authentication.

## Getting started

Requires Flutter 3.47.9 (the version CI uses).

```bash
git clone https://github.com/Khaled-shahien/Shopping_App.git
cd Shopping_App
flutter pub get
flutter run
```

To try the app without a Firebase project, run the demo. Any email and a
password of six or more characters can sign in:

```bash
flutter run -t tool/demo_main.dart
```

To use a separate Firebase project, enable email sign-in and Firestore in it,
then run:

```bash
flutterfire configure
```

### Security

- Firebase client keys identify the project and are not secrets, but they should
  be restricted to this app in the Google Cloud console.
- [`firestore.rules`](firestore.rules) lets people read and write only their own
  `users` document, never accepts a password there, and makes products
  read-only. The rules protect a project only after they are deployed to it:

  ```bash
  firebase deploy --only firestore:rules --project <your-project>
  ```

## Testing

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test
```

53 tests cover the models, every cubit, and the main flow in widget tests
(sign-in, search, filters, bag, demo order, sign-out, and double text size).
They use an in-memory replacement for Firebase, so they need no network. CI
runs all three commands on every pull request.

The security rules have tests of their own. They need Node.js and Java 21 or
newer, and run against a local emulator:

```bash
cd firestore-tests
npm ci
npx firebase-tools@15 emulators:exec --only firestore --project demo-shopping --config ../firebase.json "npm test"
```

## Project status

Planned work:

- Service-backed orders and payments
- An application id other than `com.example.shopping_app` before any store release

## License

Released under the [MIT License](LICENSE).

## Maintainer

Built and maintained by [Khaled Shahien](https://github.com/Khaled-shahien).
