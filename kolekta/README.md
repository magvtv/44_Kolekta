# KOLEKTA

**Digital Cultural Capital × Behavioral Economics × Kenyan Pop Culture 🇰🇪**

> **Tagline:** *Collect the Culture. Unlock the Hype.*

KOLEKTA is a localized blind-box collectibles platform tapping into the dopaminergic loops of Gashapon culture, reimagined for the Kenyan market. I am transforming fan enthusiasm for local artists, influencers, and cultural icons into tangible (and digital) collectible assets.

---

## The Vision

The Japanese blind box economy is a multi-billion yen industry rooted in emotional consumption and scarcity. Kenya has the culture, the artists, and the youth demographic; but lacks the infrastructure to monetize fan loyalty beyond streaming and concerts.

**KOLEKTA aims to:**
1.  **Monetize Hype:** Align collectible drops with artist release cycles (albums, concerts, viral moments).
2.  **Gamify Fandom:** Use the "blind box" mechanic to trigger collection completionism and social flexing.
3.  **Bridge Physical & Digital:** Physical blind boxes contain QR codes that unlock verified digital twins (NFT-lite) in the app.
4.  **Empower Artists:** Provide a new revenue stream for Kenyan creatives without upfront licensing costs (revenue share model).

---

## Core Mechanics

1.  **The Drop:** Limited edition collectibles released around specific cultural events (e.g., "Nyashinski Album Launch Series").
2.  **The Blind Box:** Users purchase a physical envelope/package at retail outlets (supermarkets, campus shops) without knowing which specific collectible is inside.
3.  **The Unlock:** Users scan a unique QR code in the KOLEKTA app to reveal their item.
4.  **The Flex:** Users build a digital vault, trade duplicates, and showcase rare items on social media.

---

## Validation Strategy (The "Hack")

Before investing in 3D modeling or mass production, I am running a **48-Hour Lean Validation Sprint** to test demand and psychology.

| Phase | Goal | Strategy | Cost Cap |
|-------|------|----------|----------|
| **Phase 0: Hack** | Validate Demand | **Silhouette Cards:** Sell mystery envelopes with 2D silhouette art. No physical figurines yet. | < KES 5,000 |
| **Phase 1: MVP** | Validate Retention | **Low-Poly 3D:** Introduce simple GLTF models for top 5 artists. Add trading features. | < KES 50,000 |
| **Phase 2: Scale** | Validate Profitability | **PVC Figurines:** Full production, retail partnerships (Naivas/Carrefour), M-PESA integration. | > KES 200,000 |

**⚠️ IP Safety Note:** During Phase 0, I will use **stylized silhouettes + iconic props** (e.g., microphone, hat) to avoid likeness rights issues until formal artist partnerships are signed.

---

## Tech Stack

### Current (Validation & MVP)
*   **Frontend:** Flutter (Dart) - Single codebase for Android/iOS.
*   **Backend:** Firebase (Firestore, Auth, Storage, Analytics) - Speed over complexity.
*   **Design:** Pitch Black (`#000000`) & Blood Red (`#D50000`) - OLED optimized, high contrast.
*   **Payments:** M-PESA Daraja API (STK Push) + Cash on Delivery for retail.

### Future (Scale)
*   **Backend:** Go (Golang) + PostgreSQL - For high-concurrency drops and complex inventory.
*   **3D Engine:** Unity/Flutter `model_viewer_plus` - For AR previews.
*   **Infrastructure:** Docker + Kubernetes (if needed) on Railway/Render.

---

## Project Structure

```text
kolekta/
├── android/                 # Android native build files
├── ios/                     # iOS native build files
├── lib/
│   ├── main.dart            # Entry point
│   ├── config/
│   │   ├── theme.dart       # Pitch Black & Red theme config
│   │   └── routes.dart      # Navigation paths
│   ├── models/
│   │   ├── artist.dart      # Artist data model
│   │   ├── collectible.dart # Collectible item model
│   │   └── user.dart        # User profile model
│   ├── screens/
│   │   ├── dropz_screen.dart# Home feed (Hype & Drops)
│   │   ├── vault_screen.dart# User collection (The Dopamine Hub)
│   │   └── unlock_screen.dart# QR Scanner & Reveal Animation
│   ├── services/
│   │   ├── firebase_service.dart
│   │   ├── spotify_service.dart # (Optional) Artist metadata
│   │   └── mpesa_service.dart   # Payments
│   ├── widgets/
│   │   ├── collectible_card.dart
│   │   ├── hype_counter.dart    # Countdown timer
│   │   └── rarity_badge.dart
│   └── utils/
│       ├── hype_manager.dart    # Logic for drop windows
│       └── constants.dart
├── assets/
│   ├── images/                  # Logos, silhouettes
│   ├── models/                  # GLTF files (Phase 2+)
│   └── fonts/
├── test/                        # Unit & widget tests
├── pubspec.yaml                 # Dependencies
└── README.md
```

---

## Design System

*   **Background:** `#000000` (True Black for OLED battery saving)
*   **Primary Accent:** `#D50000` (Blood Red for CTAs, Legendary items)
*   **Secondary Accent:** `#00E5FF` (Neon Cyan for Rare items, Tech feel)
*   **Typography:** `Outfit` (Geometric, modern, bold weights)
*   **Vibe:** Aggressive, Premium, Street Culture.

---

## 🗓Roadmap

### Phase 1: The Validation Hack (Weeks 1-2)
- [ ] Finalize 11 Artist Silhouette Designs
- [ ] Build Flutter Unlock Screen + Email Capture
- [ ] Print 100 Mystery Envelopes
- [ ] Deploy to 3 Campus Locations + Instagram
- [ ] **Metric:** Achieve 60% sell-through & 40% scan rate

### Phase 2: The MVP (Months 1-3)
- [ ] Secure 1 Formal Artist Partnership
- [ ] Integrate M-PESA Payments
- [ ] Add 3D GLTF Previews
- [ ] Implement User Accounts (Firebase Auth)
- [ ] **Metric:** 500+ Active Users, 20% Repeat Purchase Rate

### Phase 3: The Scale (Months 4+)
- [ ] Migrate Backend to Go/Postgres
- [ ] Mass Produce PVC Figurines
- [ ] Retail Partnerships (Supermarkets)
- [ ] Trading Marketplace (P2P)
- [ ] **Metric:** Profitable Unit Economics, National Distribution

---

## Getting Started

### Prerequisites
*   Flutter SDK (>= 3.0)
*   Firebase Project created
*   Android Studio / VS Code

### Installation
```bash
# Clone the repo
git clone https://github.com/yourusername/kolekta.git
cd kolekta

# Install dependencies
flutter pub get

# Configure Firebase
# 1. Download google-services.json (Android) & GoogleService-Info.plist (iOS)
# 2. Place in android/app/ and ios/Runner/ respectively

# Run the app
flutter run
```

### Environment Variables
Create a `.env` file in the root (do not commit):
```env
SPOTIFY_CLIENT_ID=your_id
SPOTIFY_CLIENT_SECRET=your_secret
MPESA_CONSUMER_KEY=your_key
MPESA_CONSUMER_SECRET=your_secret
```

---

## Legal & Ethics

*   **Gambling Compliance:** KOLEKTA is structured as a **collectible merchandise** platform, not a game of chance. No cash prizes are awarded. Items have perceived cultural value.
*   **IP Rights:** All artist likenesses require written permission. Phase 0 uses stylized silhouettes to mitigate risk during validation.
*   **Age Rating:** Targeted at 13+ due to collectible mechanics.

---

## Contributing

This is currently a private venture undergoing validation. However, insights on **Flutter performance**, **Firebase security rules**, or **Kenyan retail logistics** are welcome.

**Contact:** [magutujr@gmail.com] | [https://www.linkedin.com/in/ph-magutu-588685265/]

---

*© 2026 KOLEKTA Kenya. Built with 🇰🇪 Youth Pride.*