# KampusTrade Changelog

Versioning convention:
- **Minor updates** (small features, UI tweaks, bug fixes): `1.0` -> `1.1` -> `1.2` (`1.1.0+2`, `1.2.0+3`, ...)
- **Major updates** (big new modules, major redesigns): `1.0` -> `2.0` (`2.0.0+N`)

## v4.2 (4.2.0+7)
- Wired real-time **Chat & Offer Notifications** (`NotificationService` + `LiveNotificationListener`) directly to the **Push Notifications** switch in Settings.
- Added `flutter_local_notifications` with Android 13+ `POST_NOTIFICATIONS` permission, core library desugaring, and a high-importance heads-up Android notification channel (`kampustrade_alerts`) plus tappable in-app floating alert banners on both Android and Web.
- Automatically notifies sellers on new incoming offers, buyers on Accepted (with 4-digit PIN prompt) / Declined / Completed offers, and both users on new chat messages (skipping alerts for whichever chat room is already open).

## v4.1 (4.1.0+6)
- Upgraded Sponsored Ad checkout (`boost_ad_sheet.dart`) to a real **DuitNow QR + Receipt Upload** transaction flow: displays DuitNow QR (`assets/images/duitnow_qr.png` or built-in QR card), copyable Order Ref (`KT-BOOST-XXXX`), payment method selector (`DuitNow QR`, `Touch 'n Go eWallet`, `Online Banking (FPX)`), bank/e-Wallet reference input, and compressed receipt screenshot saved atomically to Firestore `boost_transactions`.
- Removed all academic/assignment references (`UN SDG 8`, `CSM3114`, `FSKM UMT`, `Simulated`) and rebranded to community-focused copy: **"Built by Students, for Campus"**, **"My Campus Impact"**, **"Our Campus Mission"**, and **"Zero-Commission Promise"**.
- Updated `firestore.rules` with immutable `/boost_transactions/{txId}` receipt logging rules.

## v4.0 (4.0.0+5)
- Major Security & Anti-Scam Release (**Campus Trust & Safety Suite**):
  - **Campus Identity Verification:** Enforced `.edu.my` university email domain + Matric ID format validation on new sign-ups, automatic Firebase Email Verification links, live `EmailVerificationBanner` (Resend / Refresh), and verification gating before posting, chatting, or making offers (while letting existing test accounts verify cleanly).
  - **Two-Party 4-Digit Safe-Zone Meetup Handover PIN:** Accepting an offer reserves the listing and generates a secret 4-digit PIN for the buyer; the seller confirms physical handover at the campus Safe-Zone by entering the buyer's PIN to mark the trade `Completed` / `Sold` and unlock SDG 8 metrics.
  - **Live On-Device Chat Scam Shield:** Pinned campus safety notice + deterministic regex/keyword detector flagging upfront deposit requests (`deposit`, `bayar dulu`, `bank in dulu`), external phishing links, and off-app chat migration (`wa.me`, `t.me`) with inline bubble warnings and pre-send alerts.
  - **Community Scam Reporting & User Blocking:** Report suspicious listings/users to Firestore `reports` collection (auto-hiding listings flagged by 3+ distinct students) and block/unblock users from Item Details, Chat, and Settings.
  - **Mutual Verified Trade Ratings (1-5 Stars):** Both buyer and seller can rate each other once per PIN-confirmed completed trade, updating live star ratings (`★ 4.9`), trust tier badges (`Trusted Student` / `Campus Verified`), and verified reviews on Profile & Item Details.
- Hardened `firestore.rules` for `reports`, `reviews`, PIN-gated offer transitions, community report counts, and verified rating increments.

## v3.1 (3.1.0+4)
- Fixed `[cloud_firestore/permission-denied]` when tapping **Chat Seller** for the first time (`ChatProvider.getOrCreateChatRoom` now queries the signed-in user's chats instead of reading a non-existent chat document directly).
- Fixed `[cloud_firestore/permission-denied]` when tapping **Accept Offer** in My Hub (`OfferProvider.respondToOffer` now scopes the competing-offers lookup by `sellerId` to satisfy Firestore security rules and safely checks listing/buyer existence before updating).
- Hardened `firestore.rules` to safely support `get` checks on non-existent chat documents and validate offer/message writes.
- Added whitespace-safe fallback for seller display names on the Item Details card.
- Final CSM3114 audit: aligned all form validators with `firestore.rules` bounds, added safe route argument guards in `main.dart`, wrapped My Hub/Settings Firestore mutations in `try/catch` with user-friendly error snackbars, sanitized sender/buyer/seller names across providers, updated Web title/meta to `KampusTrade`, and added `OfferModel`/`ListingModel` serialization tests.
- Fixed duplicate `Hero` tag exception (`listing_img_*`) by wrapping offstage `IndexedStack` tabs with `HeroMode(enabled: _selectedIndex == i)` in `main_shell.dart`.
- Centered `SplashScreen` horizontally across all phone/web screen sizes and updated native Android launch background (`#10828C` Coastal Lagoon Teal).
- Created original custom vector `KampusTradeLogo` (Lagoon Teal + Sunlit Marigold circular trade arrows, university graduation cap, and center peer handshake), wired it across Splash, Login, Home, Desktop Top Bar, and About, and added `tool/generate_icons_test.dart` to export matching Android launcher & Web favicon PNG icons.

## v3.0 (3.0.0+3)
- Implemented all 13 Google Stitch redesign screens (12 Mobile screens + 1 Desktop Web layout) in Flutter.
- Upgraded to the **Coastal Lagoon & Sunlit Marigold** WCAG AA+ verified 60-30-10 color system (Seafoam-Pearl `#F4FAFA` / Deep Lagoon `#0B1B1E`, Fresh Lagoon Teal `#10828C` / `#38BEC9`, and Sunlit Marigold `#F4A226` paired with Deep Lagoon Ink `#0F2F33`).
- Added responsive **Desktop Web Shell** (`>= 900px`): sticky 72px Top Navigation Bar with pill search bar, horizontal nav links, Sunlit Marigold `+ Sell Item` CTA, 3-column Featured on Campus strip, desktop filter toolbar, 4-column marketplace grid, and 2-column Item Detail layout.
- Refined mobile Stitch details: 40x40 bordered square AppBar buttons, Sunlit Marigold `+` Center Action Button with warm shadow, outside chat timestamps, segmented My Hub tabs with marigold offer badge, and Lagoon Wash profile action wells.

## v2.0 (2.0.0+2)
- Major UI/UX redesign using a WCAG AA verified **60-30-10** single-hue coastal ocean-slate + Deep Navy + Signal Crimson pop color architecture (both Light and Dark modes).
- Added **Style 04 Floating Pill Bottom Navigation Bar** with sculpted concave cradle and elevated Signal Crimson `+` **Center Action Button** dedicated to posting items/services to sell.
- Applied 17 UI polish upgrades: single-hue neutrals, hue-tinted shadows on colored surfaces, multi-stop eased image scrims, tabular figures + slashed zeros on RM prices and Matric IDs, single-line button labels, non-thin small text weights, icon + word status pills, Hero transitions, adaptive phone/tablet grids, and drawer highlight alignment.
- Removed all sample/demo listing seeders for a clean production release.

## v1.0 (1.0.0+1)
- Initial complete 12-screen release of KampusTrade (Flutter + Provider + Firebase Auth & Cloud Firestore).
- Multi-user authentication (Login, Register, Forgot/Reset Password, Edit Profile, Profile Avatar upload).
- Marketplace Home Feed (Featured on Campus carousel, filter chips, Active/Sold toggle, 2-column GridView) and Explore & Search (All/Goods/Services, categories, price sorting).
- Full listing CRUD with Camera/Gallery photo upload, Item Detail live updates, Bookmarking, Available/Reserved/Sold status, and simulated RM5/7d Featured Ad boost.
- Real-time listing-linked In-App Chat with unread badges and Make Offer / Accept / Decline / Withdraw workflow updating SDG 8 Impact metrics.
- Persistent Light/Dark Material 3 theme and notification settings.
