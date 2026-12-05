# StockLink next development stages

## Stage 1 — Run the starter
- Install Flutter and Android Studio.
- `flutter pub get`
- `dart format lib`
- Configure Firebase with `flutterfire configure`.
- Enable Email/Password sign-in.
- Deploy reviewed Firestore and Storage rules.

## Stage 2 — Populate the marketplace
- Create approved company and wholesaler accounts using the trusted admin workflow.
- Add a few products to Firestore for testing.
- Test search, product details, comparison, cart and order records.

## Stage 3 — Production order integrity
- Move checkout and stock reservation to Cloud Functions.
- Add multi-seller checkout by splitting the cart into one order per seller.
- Add payment-provider integration only after deciding which provider is available in the target market.

## Stage 4 — Complete screens
- Business verification document upload and admin review.
- Seller order accept/reject and dispatch screens.
- Delivery request creation, quote comparison, booking and status timeline.
- Invoices, saved addresses, favourites, return requests, complaints and support.
- Analytics dashboards based on actual Firestore data.

## Stage 5 — Hardening
- Add unit/widget/integration tests.
- Add pagination and Firestore indexes.
- Add audit logging, App Check, rate limiting and privacy/retention policies.
- Test every Firestore rule with the Firebase Emulator Suite.
