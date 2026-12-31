# KampusTrade Google Stitch Redesign Prompt Kit

Use this prompt kit inside **Google Stitch** (Mobile mode first, 390px viewport) to generate a cohesive, signature redesign across all 12 KampusTrade screens, with a bonus Web Adaptation prompt ready when you expand to desktop web.

---

## Signature Brand Identity: "Coastal Lagoon & Sunlit Marigold" (60-30-10)

Designed specifically for **KampusTrade** (UMT coastal campus goods & services marketplace supporting UN SDG 8) so students recognize your brand immediately, distinct from Facebook Marketplace (blue), Carousell (red), and Shopee (orange).

### Light Mode Tokens (Primary for Stitch)
| Share | Role | Token | Hex | Verified Contrast |
|---|---|---|---|---|
| **60%** | Main Canvas | Seafoam Pearl Canvas | `#F4FAFA` | Base background |
| **60%** | Card & Dock Surface | Pure White | `#FFFFFF` | Clean elevated cards |
| **60%** | Input & Chip Fill | Soft Seafoam | `#E6F3F4` | Same 185 deg hue |
| **60%** | Hairline Borders | Mist Border | `#CDE3E5` | Same 185 deg hue |
| **30%** | Secondary Brand Anchor | Fresh Lagoon Teal | `#10828C` | `4.57:1` w/ `#FFFFFF` (AA) |
| **30%** | Brand Prices & Links | Deep Lagoon Teal | `#0E7C86` | `4.95:1` on `#FFFFFF` (AA) |
| **30%** | Soft Brand Tint | Lagoon Wash | `#D9F1F3` | Active pills & icon wells |
| **30%** | Primary Ink | Deep Lagoon Ink | `#0F2F33` | `13.49:1` on `#F4FAFA` (AAA) |
| **30%** | Secondary Text | Muted Lagoon | `#46686D` | `5.75:1` on `#F4FAFA` (AA) |
| **10%** | Loud Pop Accent | Sunlit Marigold | `#F4A226` | `6.81:1` w/ `#0F2F33` ink (AA+) |
| **10%** | Warm Pop Shadow | Marigold Tint | `rgba(212, 126, 8, 0.34)` | Tinted shadow on pop CTAs |

### Semantic Status Tokens (Always Paired with Icon + Label)
- **Available / Accepted:** `#0F7B4F` (white text) + check icon
- **Reserved / Pending:** `#B45309` (white text) + clock icon
- **Sold / Declined / Logout:** `#B91C1C` (white text) + cancel/alert icon

### Dark Mode Token Block (For Later Dark Theme / Flutter Sync)
- **60% Main:** Canvas `#0B1B1E`, Card `#13282C`, Input `#1B353A`, Border `#26464D`
- **30% Secondary:** Brand Teal Accent `#38BEC9` (`6.86:1`), Primary Text `#EDF6F7` (`16.08:1`), Muted Text `#94B6BA` (`7.06:1`)
- **10% Loud Pop:** Luminous Marigold `#F6AD2B` with `#0B1B1E` ink (`9.19:1` AAA)

---

## How to Run This in Google Stitch
1. Open **Google Stitch**, select **Mobile** mode, and start a new project named `KampusTrade Redesign`.
2. Paste **Prompt 0 (Master Design System + Home Feed)** first. This locks your visual identity, typography, cards, and Style 04 floating Center Action Button navbar.
3. Review the Home Feed output. Once you like the look, stay in the **same Stitch project** and paste the screen prompts from **Batches 1 to 4** one by one so Stitch reuses the exact same design system.
4. When ready to compare on desktop browser, open a **Web** canvas in Stitch and paste the **Bonus Web Adaptation Prompt** at the bottom.

---

## Prompt 0: Master Design System + Anchor Screen (Screen 4: Home Feed)

Copy and paste this entire block as your **first prompt** in Google Stitch:

```text
Design a modern, clean mobile app screen (390x844, Light Mode) for "KampusTrade", a peer-to-peer campus goods and micro-services marketplace for university students at a coastal Malaysian campus (UMT), supporting UN SDG 8 (student micro-entrepreneurship).

BRAND & 60-30-10 COLOR SYSTEM (strictly follow these exact hex codes so all neutrals share one coastal teal hue):
- 60% Main Canvas & Surfaces: Seafoam Pearl background #F4FAFA, Pure White cards #FFFFFF, Soft Seafoam input/chip fills #E6F3F4, subtle hairline borders #CDE3E5. Never mix warm gray with cool gray.
- 30% Secondary Signature Brand Color: Fresh Lagoon Teal #10828C for brand marks, active navigation states, Goods/Services badges, and structural accents; Deep Lagoon Teal #0E7C86 for RM prices; Lagoon Wash #D9F1F3 for soft icon containers; Deep Lagoon Ink #0F2F33 for headings/body text; Muted Lagoon #46686D for metadata.
- 10% Loud Pop Accent: Sunlit Marigold #F4A226 with crisp Deep Lagoon Ink #0F2F33 text/icons (high contrast 6.8:1), reserved strictly for the Center "+" Sell Action Button, primary CTAs, live unread badges, and "Sponsored" tags. Give colored pop elements a soft warm marigold-tinted shadow rgba(212, 126, 8, 0.34), never muddy black/gray drop shadow.

DESIGN POLISH RULES:
- Typography: Clean geometric sans-serif (Plus Jakarta Sans or DM Sans), tight bold headings, never thin weights on small labels (minimum medium weight 500 for 11-12px text), tabular figures and slashed zeros for all RM prices and Matric IDs.
- Button labels always fit on ONE single line without wrapping.
- Fewer alignment lines: align headers, cards, and controls on clean shared vertical edges (16px horizontal screen margin).
- Radius hierarchy: 16px cards, 12px inputs and buttons, 8px status chips, full pill exclusively for the floating bottom navigation dock and circular center action button.
- Every status badge uses an icon plus clear text (never color alone). Any text over a product photo sits on a smooth multi-stop eased dark scrim.
- No decorative emojis, no purple-blue AI gradients, no fake marketing stats.

SCREEN TO GENERATE: "4. Home Feed"
1. Top App Bar (clean #F4FAFA): Left hamburger menu icon, centered KampusTrade rounded-square Fresh Lagoon Teal #10828C bag icon + bold "KampusTrade" wordmark, right chat bubble icon with a small Sunlit Marigold #F4A226 unread badge ("2").
2. "Featured on Campus" Section: Header row with "Featured on Campus" on left and compact label "RM5 / 7d Ads" on right. Horizontal carousel of 2 rounded cards (16px radius) with realistic student product/service photography (e.g., wireless mouse RM85, peer coding tutoring RM25), each with a compact Sunlit Marigold #F4A226 "Sponsored" tag with a tiny bolt icon in the bottom-right corner of the photo.
3. Quick Filter Chips Row: Horizontally scrollable chips ("All" active in Fresh Lagoon Teal #10828C with white text; inactive chips "Electronics", "Books", "Services", "Room", "Tutoring" in #FFFFFF with #CDE3E5 border).
4. Main Feed Header: "Campus Marketplace" on the left and a compact "Active Only" toggle button on the right.
5. 2-Column Product & Service Grid: 4 cards with 16px radius, 1px #CDE3E5 border, crisp photo area with top-left "Goods" (#10828C) or "Service" (#2A6F77) tag, title (1 line), bold RM price in Deep Lagoon Teal #0E7C86, and safe-zone meetup row with pin icon ("Library PSNZ", "FSKM Foyer", "Kompleks Siswa").
6. BOTTOM NAVIGATION (STYLE 04: FLOATING CENTER ACTION BUTTON):
   - Floating white pill-shaped bottom dock (#FFFFFF with 1px #CDE3E5 border and soft teal-tinted shadow, floating 12px above the bottom safe area with 16px side margins).
   - Smooth sculpted concave cradle dipping down in the center of the pill dock.
   - Elevated 60px circular Sunlit Marigold #F4A226 "+" Center Action Button with Deep Lagoon Ink #0F2F33 plus icon and warm marigold glow shadow, dedicated to posting a new item to sell.
   - 2 nav tabs on the left ("Home" active in Fresh Lagoon Teal #10828C with small underline pill, "Explore" inactive in #46686D) and 2 tabs on the right ("My Hub" with tiny unread count badge, "Profile").
   - Leave generous bottom scroll clearance so the floating dock does not cover the bottom grid cards.
```

---

## Batch 1: Onboarding & Authentication (Screens 1 to 3)

### Prompt 1A — Screen 1: Splash Screen
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system, design "1. Splash Screen" (390x844 mobile).
- Full-bleed Fresh Lagoon Teal #10828C background with a subtle, smooth radial ocean lightness near the top center (no noisy patterns or blobs).
- Centered brand mark: 96px rounded-square Pure White #FFFFFF card with a crisp Fresh Lagoon Teal #10828C shopping bag icon and a small overlapping Sunlit Marigold #F4A226 circular "+" badge at the bottom-right corner.
- Below logo: Bold white "KampusTrade" title, clean subtitle "Campus Goods & Services Marketplace" in soft seafoam white #D9F1F3, and a minimalist Sunlit Marigold #F4A226 circular loading indicator.
- Bottom safe area: Clean pill label "Supporting UN SDG 8 • v2.0" in translucent white container with crisp readable white text.
```

### Prompt 1B — Screen 2: Login Screen
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system, design "2. Login Screen" (390x844 mobile, Light Mode on #F4FAFA).
- Top centered compact brand mark (64px Fresh Lagoon Teal #10828C rounded square with white bag icon), bold heading "Welcome Back" (#0F2F33), and 1-line subtitle "Sign in with your campus account to buy, sell, and trade." (#46686D).
- Clean Pure White #FFFFFF card (16px radius, 1px #CDE3E5 border, 20px padding) containing:
  1. "Campus Email" input field (#E6F3F4 fill, 12px radius, email icon, placeholder "student@campus.edu.my").
  2. "Password" input field with lock icon, eye visibility toggle, focused #10828C 2px ring, and helper text "Min. 6 characters".
  3. Right-aligned "Forgot Password?" text link in #0E7C86.
  4. Full-width 10% Loud Pop Sunlit Marigold #F4A226 primary button labeled "Login" (single line, bold #0F2F33 text, soft marigold-tinted shadow).
- Below card: Centered row "Don't have an account? Register" with "Register" bold in #0E7C86.
```

### Prompt 1C — Screen 3: Register Screen
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system, design "3. Register Screen" (390x844 mobile, Light Mode on #F4FAFA).
- Clean top app bar with back arrow and bold centered title "Create Account" (#0F2F33).
- Single Pure White #FFFFFF card (16px radius, 1px #CDE3E5 border) containing 6 cleanly aligned stacked input fields (#E6F3F4 fill, 12px radius, leading icons):
  1. "Full Name"
  2. "Campus Email"
  3. "Matric ID" (tabular figures/slashed zero styling, e.g. S76229)
  4. "Phone Number"
  5. "Password" (with eye toggle)
  6. "Confirm Password" (with eye toggle)
- Full-width Sunlit Marigold #F4A226 primary CTA button labeled "Register" (single line, bold #0F2F33 text, warm tinted shadow).
- Bottom footer link: "Already have an account? Login" with "Login" bold in #0E7C86.
```

---

## Batch 2: Discovery & Item Detail (Screens 5 to 6)

### Prompt 2A — Screen 5: Explore & Search
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system and the exact same Style 04 floating Center Action Button bottom navigation bar ("Explore" active in Fresh Lagoon Teal #10828C), design "5. Explore & Search" (390x844 mobile).
- Top App Bar: Centered title "Explore & Search" with a right sort icon button (Newest / Price Low-High / Price High-Low).
- Rounded search bar (#FFFFFF with 1px #CDE3E5 border, search icon, placeholder "Search goods, services, or meetup zones...").
- Segmented type toggle bar (12px radius): "All" (active #10828C white text) | "Goods" | "Services".
- Horizontal category filter chips: "All", "Electronics", "Books", "Room Essentials", "Tutoring", "Tech Repair".
- 2-column responsive results grid of 4 listing cards showing real campus goods & services, bold RM prices in #0E7C86, type badge, and meetup zone.
- Reserve generous clearance above the floating Style 04 Center "+" Action Button bottom dock.
```

### Prompt 2B — Screen 6: Item Detail Screen (+ Make Offer Sheet)
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system, design "6. Item Detail Screen" (390x844 mobile, Light Mode on #F4FAFA).
- Top App Bar: Back arrow, centered title "Item Details", right Bookmark icon button.
- Large rounded-rectangle hero product photo (16px radius) with a compact Sunlit Marigold "Sponsored" badge in top-right.
- Price & Status Row: Bold tabular price "RM85" in Deep Lagoon Teal #0E7C86 on the left; "Goods" badge (#10828C) + "Available" status pill (check icon + green #0F7B4F) on the right.
- Bold item title ("Logitech G304 Wireless Mouse"), compact metadata chips ("Electronics", "Like New", "12 Dec 2026").
- Highlighted Campus Safe-Zone card (#FFFFFF with Lagoon Wash #D9F1F3 shield icon well): "Meetup: Library Safe-Zone (PSNZ)" and subtitle "Campus Safe-Zone • COD or DuitNow QR on meetup".
- Clean "Description" section with readable line height.
- Verified Seller Row: Circular student avatar, bold name, verified teal icon + "Verified Student • 14 trades".
- Sticky bottom action bar (#FFFFFF, 1px top #CDE3E5 border) with two equal single-line buttons:
  - Left: Outlined Fresh Lagoon Teal #10828C button "Chat Seller" with chat icon.
  - Right: Solid Sunlit Marigold #F4A226 primary button "Make Offer" (bold #0F2F33 text, offer icon, warm tinted shadow).
```

---

## Batch 3: Sell Form, My Hub & In-App Chat (Screens 7 to 9)

### Prompt 3A — Screen 7: Sell / Add-Edit Listing Form
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system, design "7. Sell Item or Service" (390x844 mobile, Light Mode on #F4FAFA).
- Top App Bar: Back arrow and centered title "Sell Item or Service".
- Prominent interactive "Upload Photo" card (168px tall, 16px radius, #E6F3F4 fill with dashed/hairline #CDE3E5 border, camera icon + "Upload Photo (Camera / Gallery)" label, plus subtle right-aligned "Or paste an Image URL" link underneath).
- Segmented Toggle: "Goods" (active #10828C white text) | "Services".
- Cleanly aligned vertical form fields (#E6F3F4 fill, 12px radius):
  1. "Title"
  2. "Category" dropdown
  3. Two-column row: "Price (RM)" (tabular numbers) + "Condition" dropdown
  4. "Meetup Zone" dropdown (e.g., Library Safe-Zone PSNZ)
  5. Tall multi-line "Description" box
- Full-width 10% Loud Pop Sunlit Marigold #F4A226 button labeled "Submit Listing" (single line, bold #0F2F33 text, warm marigold shadow).
```

### Prompt 3B — Screen 8: My Hub (Listings, Offers & Boost Ad)
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system and the Style 04 floating Center Action Button bottom dock ("My Hub" active in Fresh Lagoon Teal #10828C), design "8. My Hub" (390x844 mobile).
- Top App Bar: Centered title "My Hub".
- Segmented Tab Bar: "My Listings" (active #10828C) | "Offers (2)" with crisp count indicator.
- Listing Card 1 (#FFFFFF, 16px radius, 1px #CDE3E5 border): Left 78px square photo thumbnail; right column with bold title "Logitech G304 Mouse", bold price "RM85" (#0E7C86) + green "Available" status pill (icon + word), row of 3 single-line compact outlined buttons ("Edit", "Status v", red "Delete"); below that a full-width Sunlit Marigold #F4A226 button with bolt icon labeled "Boost Ad (RM5/7d)" (bold #0F2F33 text).
- Listing Card 2 (#FFFFFF, 16px radius): Left thumbnail; title "Java & Flutter Tutoring", price "RM25", green "Available" pill, and a Sunlit Marigold "Sponsored" badge on top-right.
- Include clear bottom clearance above the Style 04 floating pill bottom navigation bar.
```

### Prompt 3C — Screen 9: In-App Seller Chat
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system, design "9. In-App Chat" (390x844 mobile, Light Mode on #F4FAFA).
- Top App Bar: Back arrow, centered two-line header ("Seller Chat" bold + peer student name in #46686D).
- Pinned Listing Strip (#FFFFFF card, 14px radius, 1px #CDE3E5 border): 46px square item thumbnail on left, title "Logitech G304 Mouse" + "RM85 • Tap to view" (#0E7C86) in middle, compact Sunlit Marigold #F4A226 single-line button "Make Offer" (#0F2F33 bold text) on right.
- Real-time chat message list with crisp timestamps:
  - Right-aligned buyer bubble in Fresh Lagoon Teal #10828C with white text: "Hi, is this mouse still available?"
  - Left-aligned seller bubble in Pure White #FFFFFF with 1px #CDE3E5 border and #0F2F33 text: "Yes, still available! We can meet at Library PSNZ after 3 PM."
  - Right-aligned buyer bubble in #10828C: "Great, sending my offer now."
- Sticky bottom composer bar (#FFFFFF, 1px top border): Pill input field (#E6F3F4) with placeholder "Type a message..." and a circular 46px Sunlit Marigold #F4A226 send button with Deep Lagoon Ink #0F2F33 paper-plane icon.
```

---

## Batch 4: Profile, SDG 8 Impact, Settings & About (Screens 10 to 12)

### Prompt 4A — Screen 10: Profile & SDG 8 Impact Dashboard
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system and the Style 04 floating Center Action Button bottom dock ("Profile" active in Fresh Lagoon Teal #10828C), design "10. Profile & SDG 8 Impact" (390x844 mobile).
- Top App Bar: Centered title "Profile", right Settings gear icon.
- Centered Student Header: 88px circular avatar with small Sunlit Marigold #F4A226 camera edit badge at bottom-right, bold student name ("Zikry Zuhairi"), Fresh Lagoon Teal #10828C badge with verified check icon ("Verified Student"), and Matric ID ("S76229") in slashed-zero tabular font.
- Highlighted SDG 8 Economic Impact Card: Signature Fresh Lagoon Teal #10828C rounded container (18px radius) with trending icon in soft marigold #FEF4E2 + white title "SDG 8 Economic Impact", containing two crisp Pure White #FFFFFF stat tiles side by side:
  - Left tile: Bold tabular "RM420" (#0E7C86) + label "Total Earned" (#46686D)
  - Right tile: Bold tabular "14" (#0E7C86) + label "Completed Trades" (#46686D)
- Three clean single-row action cards (#FFFFFF, 16px radius, 1px #CDE3E5 border) with leading icons & right chevrons:
  1. "Active Chats" (with Sunlit Marigold unread badge "2")
  2. "Saved Items" (with Lagoon Teal count badge "4")
  3. "About & SDG 8 Mission"
- Leave bottom clearance for the Style 04 floating Center "+" Action Button bottom dock.
```

### Prompt 4B — Screen 11: Settings Screen
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system, design "11. Settings Screen" (390x844 mobile, Light Mode on #F4FAFA).
- Top App Bar: Back arrow and centered title "Settings".
- Single grouped Pure White #FFFFFF card (16px radius, 1px #CDE3E5 border) with crisp #CDE3E5 hairline dividers between 5 rows (each >= 56px touch height):
  1. Moon icon + "Dark Mode" + switch toggle (off)
  2. Bell icon + "Push Notifications" + switch toggle (on, active track in Fresh Lagoon Teal #10828C)
  3. Person icon + "Edit Profile" + right chevron
  4. Lock-reset icon + "Reset Password" + right chevron
  5. Info icon + "About KampusTrade" + right chevron
- Bottom safe area: Full-width outlined destructive button (1.5px #B91C1C border, #B91C1C logout icon + bold single-line label "Logout").
```

### Prompt 4C — Screen 12: About & SDG 8 Info
```text
Using the exact same KampusTrade Coastal Lagoon & Sunlit Marigold 60-30-10 design system, design "12. About & SDG 8 Info" (390x844 mobile, Light Mode on #F4FAFA).
- Top App Bar: Back arrow and centered title "About & SDG 8".
- Centered Brand Header: 76px rounded-square Fresh Lagoon Teal #10828C logo mark with white shopping bag icon and tiny Sunlit Marigold "+" dot, bold "KampusTrade" heading, and subtitle "Version 2.0".
- Info Card 1 (#FFFFFF, 16px radius, 1px #CDE3E5 border): Teal heading "UN SDG 8: Target 8.3" and clean body text "Empowering student micro-entrepreneurship through zero-commission campus trading of both pre-loved physical goods and peer micro-services."
- Info Card 2 (#FFFFFF, 16px radius, 1px #CDE3E5 border): Teal heading "Sustainability Model" and clean body text "Free basic listings for all verified university students, supported by optional RM5/week Featured Ad boosts that pin urgent items to the Home carousel."
- Bottom centered footer in Muted Lagoon #46686D: "CSM3114 Final Project • FSKM UMT".
```

---

## Bonus Prompt: Adapting KampusTrade to Desktop Web in Google Stitch

Once you finish testing the mobile screens in Stitch and want to preview the **Desktop Web** version side by side, switch Google Stitch to **Web (1440px)** mode and paste this:

```text
Adapt the exact KampusTrade "Coastal Lagoon & Sunlit Marigold" 60-30-10 mobile marketplace design system (#F4FAFA canvas, #FFFFFF cards, #10828C Fresh Lagoon Teal secondary brand, #F4A226 Sunlit Marigold + #0F2F33 ink 10% loud pop accent) into a responsive Desktop Web Marketplace Home page (1440x900, Light Mode).

MOBILE-TO-WEB NAVIGATION TRANSFORMATION:
- Replace the mobile Style 04 floating bottom pill dock with a clean sticky Top Navigation Bar (#FFFFFF, 72px height, 1px bottom #CDE3E5 border, max-width 1280px centered container):
  - Left: KampusTrade Fresh Lagoon Teal logo mark + wordmark.
  - Center: Wide pill search bar ("Search campus goods, services, or safe-zones...") + compact horizontal nav links ("Home", "Explore", "My Hub", "Chats" with badge).
  - Right: Prominent Sunlit Marigold #F4A226 "+ Sell Item" primary button (the desktop counterpart to the mobile Center Action Button, #0F2F33 bold text, warm marigold shadow) + circular student Profile avatar.

CONTENT LAYOUT (max-width 1280px centered, 24px gutters):
1. "Featured on Campus" horizontal 3-card sponsored showcase strip with Sunlit Marigold "Sponsored" badges and "RM5 / 7d Ads" label.
2. Filter Toolbar: Left segmented control ("All" | "Goods" | "Services") + category chips ("Electronics", "Books", "Room Essentials", "Tutoring", "Tech Repair"); right "Active Only" toggle and Sort dropdown.
3. 4-Column Responsive Marketplace Grid of 8 crisp listing cards (16px radius, photo + Goods/Service tag, 1-line title, bold tabular RM price in #0E7C86, campus safe-zone meetup location).
4. Clean compact footer bar with "KampusTrade • Supporting UN SDG 8: Target 8.3 • CSM3114 FSKM UMT".
```
