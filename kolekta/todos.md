# Firebase Integration Tasks

Based on the **Phase 0: Hack** and **Phase 1: MVP** roadmap in the README.

## Infrastructure & Setup
- [ ] **FlutterFire Configuration**: Run `flutterfire configure` to generate `lib/firebase_options.dart`.
- [ ] **Android Config**: Add `google-services.json` to `android/app/`.
- [ ] **iOS Config**: Add `GoogleService-Info.plist` to `ios/Runner/`.
- [ ] **Security Rules**: Define Firestore rules to protect `collectibles` and `codes` from public writes.
- [ ] **Crashlytics**: Add `firebase_crashlytics` to track initialization failures and runtime errors.

## Firestore Data Seeding (Phase 0)
- [ ] **Collectibles**: Seed the `collectibles` collection with Phase 0 silhouette data (ID, name, rarity, imagePath).
- [ ] **Redemption Codes**: Generate and upload unique QR code hashes to the `codes` collection.
- [ ] **Indexes**: Ensure an index is created for the `users` collection query on `deviceToken`.

## Analytics & Engagement
- [ ] **Production Analytics**: Uncomment `firebase_analytics` in `FirebaseService` and fix the `vendor.*` import error.
- [ ] **Custom Events**: Track `qr_scan_attempt`, `collectible_revealed`, and `email_captured` events.
- [ ] **Waitlist**: Create a Cloud Function or Trigger to notify admin when a new email is added to the `waitlist`.

## Identity (Phase 1 Ready)
- [ ] **Firebase Auth**: Transition from device-token logic to Firebase Anonymous Auth or Google Sign-In.
- [ ] **User Profiles**: Link Firestore `users` documents to Firebase Auth UIDs.

## Storage (Phase 2)
- [ ] **Asset Hosting**: Migrate local assets (images/models) to Firebase Storage for OTA updates.
