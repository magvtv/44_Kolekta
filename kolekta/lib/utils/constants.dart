class AppConstants {
  // App Info
  static const String appName = 'Kolekta';
  static const String appVersion = '1.0.0';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String collectiblesCollection = 'collectibles';
  static const String codesCollection = 'codes';
  static const String artistsCollection = 'artists';
  static const String waitlistCollection = 'waitlist';

  // Pricing
  static const int defaultPrice = 220; // KES
  static const int minPrice = 150;
  static const int maxPrice = 500;

  // Rarity Distribution (for blind box odds)
  static const double commonOdds = 0.70; // 70%
  static const double rareOdds = 0.25; // 25%
  static const double legendaryOdds = 0.05; // 5%

  // Validation Targets
  static const int validationSellThroughTarget = 60; // 60%
  static const int validationScanRateTarget = 40; // 40%
  static const int validationEmailCaptureTarget = 25; // 25%

  // Analytics Events
  static const String eventUnlock = 'collectible_unlocked';
  static const String eventPurchase = 'collectible_purchased';
  static const String eventEmailCapture = 'email_captured';
  static const String eventShare = 'collectible_shared';
}