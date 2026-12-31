# KampusTrade

**Campus Goods & Services Marketplace Supporting UN SDG 8 (Target 8.3)**
CSM3114 Framework Based Mobile Application Development • FSKM UMT

## Features (12 Screens)
1. **Splash Screen** — Firebase Auth session check & automatic routing
2. **Login Screen** — Validated email/password login + Forgot Password reset
3. **Register Screen** — 6-field validated student registration & Firestore profile creation
4. **Home Feed** — Featured on Campus carousel (RM5/7d Sponsored Ads), filter chips, active/sold toggle, adaptive responsive GridView, unread chat badge, and Style 04 floating Center Action Button navbar (`+` Sell)
5. **Explore & Search** — Real-time keyword search, All/Goods/Services toggle, category chips, and price sorting
6. **Item Detail Screen** — Live-updating listing stream, bookmarking, seller verification info, Chat Seller, and Make Offer modal
7. **Add / Edit Listing Form** — Camera/Gallery photo upload (plus optional Image URL), Goods/Services toggle, validated CRUD fields, and campus safe-zone meetup selector
8. **My Hub** — Manage Listings (Edit, Available/Reserved/Sold status, Delete, simulated RM5/7d Boost Ad) and Offers (Incoming Accept/Decline + Outgoing Withdraw)
9. **In-App Chat** — Real-time Firestore listing-linked chat with pinned item strip, unread badges, and quick Make Offer
10. **Profile & SDG 8 Impact** — Editable profile photo, Verified Student badge, live SDG 8 Economic Impact card (`Total Earned` & `Completed Trades`), Active Chats, and Saved Items
11. **Settings Screen** — Persistent Dark Mode (`ThemeProvider` + `SharedPreferences`), Push Notifications preference, Edit Profile, Reset Password, and Logout
12. **About & SDG 8 Info** — UN SDG 8 Target 8.3 alignment and RM5/week freemium sustainability model

## Architecture
- **State Management:** `Provider` (`MultiProvider` with `AuthProvider`, `ListingProvider`, `OfferProvider`, `ChatProvider`, `ThemeProvider`)
- **Backend:** Firebase Authentication + Cloud Firestore (`users`, `listings`, `offers`, `chats/{chatId}/messages`)
- **Security Rules:** See [`firestore.rules`](./firestore.rules)

## Running in Android Studio
1. Open `D:\Project\kampustrade` in Android Studio.
2. Run `flutter pub get`.
3. In Firebase Console (`kampustrade-app`), ensure **Email/Password Auth** is enabled and publish the rules from [`firestore.rules`](./firestore.rules) under **Firestore Database → Rules**.
4. Select an Android Emulator or USB device and click **Run ▶** on `lib/main.dart`.
