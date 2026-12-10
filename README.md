# StockLink — Flutter + Firebase

A modular starter project for a wholesale marketplace connecting companies, wholesalers,
shopkeepers, transporters, and administrators.

## Requirements
- Flutter stable and Dart compatible with `pubspec.yaml`
- Android Studio / VS Code
- Firebase project
- Android/iOS platform tooling

## Setup
1. Extract this folder.
2. Open a terminal in the project directory.
3. Run `flutter pub get`.
4. Create a Firebase project in the Firebase Console.
5. Install FlutterFire CLI and run `flutterfire configure`.
6. Enable Email/Password in Firebase Authentication.
7. Create a Cloud Firestore database and Firebase Storage bucket.
8. Deploy the rules configured in `firebase.json` with `firebase deploy --only firestore:rules,storage`.
9. Run `flutter run`.

The `lib/firebase_options.dart` file is intentionally not included: it is generated for
your own Firebase project by `flutterfire configure`.

## Important security notes
- Fleet and audit access requires a Firebase Auth `admin` custom claim, a trusted
  `admins/{uid}` document, or the verified `admin@stocklink.com` account.
  Grant privileges through Firebase Console or a trusted backend. The app profile's
  administrator role controls navigation.
- New businesses are created with `approvalStatus: pending`.
- Never trust prices, totals, roles, stock quantities, or delivery charges supplied by a client.
  Production order creation and stock updates should be implemented in Cloud Functions using
  Firestore transactions.
- The starter rules are restrictive. Review them carefully before deploying to production.
- Demo catalogue items are local sample data, not real seller offers.

## Structure
- `core/`: theme, constants, utilities
- `models/`: typed domain models
- `services/`: Firebase authentication, catalog, order, profile services
- `providers/`: session and cart state
- `routing/`: role-aware route guards
- `screens/`: authentication, shared, and role-specific pages
- `widgets/`: reusable components
- `firebase/`: example security rules and backend notes

## Current scope
Includes a modular screen foundation, email/password authentication, role-aware dashboards,
catalogue search, price comparison, local cart interactions, and starter order/profile flows.
Some advanced operations are scaffolded with clear extension points and require backend
implementation before real-world deployment.
