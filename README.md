# Shopping App

[![Flutter Quality Checks](https://github.com/Khaled-shahien/Shopping_App/actions/workflows/flutter-quality.yml/badge.svg?branch=main)](https://github.com/Khaled-shahien/Shopping_App/actions/workflows/flutter-quality.yml)

A fashion storefront in Flutter: look around without an account, keep what you
love, fill a bag that is still there tomorrow, and place demo orders. Firebase
provides the accounts and the product catalog.

> Portfolio project. Orders are a demonstration: nothing is charged, sent to a
> server, or delivered.

## Screenshots

Captured on an Android emulator from the demo entry point
(`tool/demo_main.dart`), which uses a sample catalog and no Firebase project.

| Shop | Product | Bag |
|---|---|---|
| <img src="docs/screenshots/shop.png" width="240" alt="Shop front with search, a banner, categories and products"> | <img src="docs/screenshots/product.png" width="240" alt="Product page with a photo, price and sizes"> | <img src="docs/screenshots/bag.png" width="240" alt="Bag with two products, quantities and the total"> |

| First start | Order | Dark theme |
|---|---|---|
| <img src="docs/screenshots/first-start.png" width="240" alt="First page with photos and two buttons"> | <img src="docs/screenshots/order.png" width="240" alt="A placed demo order"> | <img src="docs/screenshots/shop-dark.png" width="240" alt="Shop front in the dark theme"> |

On a tablet:

<img src="docs/screenshots/tablet.png" width="480" alt="Shop front on a tablet with four products in a row">

## Features

- **No account needed.** The bag, favorites and demo orders stay on the phone.
  Signing in or creating an account adds the bag and favorites to it, and from
  then on they are on every phone of that person.
- **A shop front** with categories from the catalog, recently seen products,
  search in names, categories and descriptions, a price range and four orders.
- **Product page** with a photo to zoom, similar products, and the size of last
  time already chosen for the same category.
- **Bag** with quantities, undo, "move to favorites" and exact totals: prices
  are counted in cents.
- **Orders** are kept on the phone, separately for every account, with "Buy
  again".
- **Works without a connection.** The last catalog is shown, and changes are
  sent when the connection is back.
- **Account:** change the name, reset the password, delete the account with
  everything stored for it.
- Light and dark theme, like the phone or chosen in the app.

## Accessibility

- Every page is tested in both themes for contrast (WCAG AA), 48 dp touch
  targets and screen reader labels.
- Every page is tested with text at 200% on a small phone, and on a tablet.
- The carousel and other motion stop when the device asks for reduced motion.

## Tech stack

- Flutter (Material 3) and Dart
- `flutter_bloc` cubits
- Firebase Authentication and Cloud Firestore
- `shared_preferences` for what stays on the phone, `cached_network_image` for
  photos
- Bodoni Moda and DM Sans, bundled under the SIL Open Font License

## Architecture

The code is organised by feature, with shared theme, storage, Firebase access
and widgets under `lib/core`. It does not claim Clean Architecture layers.

```text
lib/
├── core/
│   ├── errors/          friendly messages for Firebase errors
│   ├── firebase/        all Auth and Firestore calls
│   ├── storage/         small JSON values on the phone
│   ├── theme/ utils/
│   └── widget/          product photo, mascot, notices, status messages
├── feature/
│   ├── onboarding_screen/ authentication/ profile_screen/
│   ├── home/            the four tabs
│   ├── home_screen/     catalog, filter, shop front
│   ├── show_product_details/
│   ├── favorite_screen/
│   └── cart/ orders/ order_details/
└── main.dart
tool/
├── demo_main.dart       run the app without Firebase
└── memory_database.dart stands in for Firebase in the demo and the tests
```

### Data flow

1. `FirebaseDataBase` is the only class that talks to Firebase. It is created in
   `main.dart` and passed to the cubits.
2. `ProductCubit` follows the catalog and `UserCubit` follows the account, both
   as streams that start with the copy on the phone.
3. `FavoritesCubit` and `CartCubit` change what is on the screen at once and
   write only the difference. If the server refuses it, they go back and say so.
4. Without an account the same cubits write to `JsonStore`. After a sign-in the
   copy on the phone is removed only when the account has it.

### Firestore data

| Collection | Fields |
|---|---|
| `users/{uid}` | `id`, `name`, `email`, `favList` (product ids), `bag` (map of `productId`, `size`, `quantity`) |
| `products/{id}` | `name`, `price`, `image`, `description`, `category` |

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

To use a Firebase project of your own, create it with a Firestore database, then
connect the app and turn on email sign-in and the security rules:

```bash
flutterfire configure --project=<your-project>
firebase deploy --only auth,firestore:rules --project <your-project>
```

The shop stays empty until the `products` collection has documents with the
fields listed above. Add them in the Firebase console, because the rules let no
app write there.

### Security

- Firebase client keys identify the project and are not secrets. The keys of this
  project work with Firebase services only. Before a store release, also
  restrict the Android key to the package name and the signing certificate.
- Sign-in does not tell strangers whether an email address has an account.
- [`firestore.rules`](firestore.rules) lets people read and write only their own
  `users` document, never accepts a password there, and makes products
  read-only. A change here protects nobody until it is deployed. `.firebaserc`
  names the project of this app, so its owner needs no project name:

  ```bash
  firebase deploy --only firestore:rules
  ```

## Testing

```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze --no-pub
flutter test
```

The tests cover the models, every cubit (with and without an account, offline,
refused writes, restarts, two accounts on one phone, data of version 1.0.0) and
the whole app: buying without an account, signing in, favorites, search, and
every page for contrast, touch targets and large text. They run on an in-memory
replacement for Firebase, so they need no network. CI runs these commands, the rules tests and an Android
release build on every pull request.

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
- Product photos with a clear licence: the sample catalog links to other sites
- An application id other than `com.example.shopping_app` before any store release

## License

Released under the [MIT License](LICENSE).

## Maintainer

Built and maintained by [Khaled Shahien](https://github.com/Khaled-shahien).
