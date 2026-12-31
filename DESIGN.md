# KampusTrade v3.0 Design System (Google Stitch Sync)

## Identity & Purpose
KampusTrade is a peer-to-peer campus goods and services marketplace for Universiti Malaysia Terengganu (UMT) supporting UN SDG 8 (Target 8.3: student micro-entrepreneurship).

## 60-30-10 Color Architecture (Coastal Lagoon & Sunlit Marigold)
All neutral surfaces share the same 185 deg seafoam-pearl hue so light and dark themes stay crisp, breezy, and coastal without mixed undertones.

| Ratio | Role | Light Mode | Dark Mode | Why (R-31) |
|---|---|---|---|---|
| **60%** | Main Canvas & Surfaces | Canvas `#F4FAFA`, Card/Dock `#FFFFFF`, Input `#E6F3F4`, Border `#CDE3E5` | Canvas `#0B1B1E`, Card/Dock `#13282C`, Input `#1B353A`, Border `#26464D` | Gives student product photos, prices, and safe-zone meetup cards calm breathing room across 60% of every viewport. |
| **30%** | Secondary Brand Anchor | Fresh Lagoon Teal `#10828C` (`4.57:1` w/ white), Deep Lagoon Teal `#0E7C86` (`4.95:1` on white), Service Teal `#2A6F77`, Ink `#0F2F33` (`13.49:1`), Muted `#46686D` (`5.75:1`) | Lagoon Tint `#38BEC9` (`6.86:1` on `#13282C`), Text `#EDF6F7` (`16.08:1`), Muted `#94B6BA` (`7.06:1`) | Expresses UMT's coastal lagoon identity across headers, prices, active navigation indicators, chat bubbles, and the SDG 8 impact dashboard. |
| **10%** | Loud Pop Accent | Sunlit Marigold `#F4A226` paired with Deep Lagoon Ink `#0F2F33` (`6.81:1` AA+) | Sunlit Marigold `#F6AD2B` paired with Deep Ink `#0B1B1E` (`9.19:1` AAA) | Reserved strictly for the elevated Center `+` Sell Action Button, primary CTAs (`Make Offer`, `Submit Listing`, `Boost Ad`, `+ Sell Item`), Sponsored badges, and live unread/offer counts. |

## Harmonized Status Tokens (Always Icon + Word, Never Color Alone)
- Available / Accepted: `#0F7B4F` (`5.29:1` with white) + check circle icon
- Reserved / Pending: `#B45309` (`5.02:1` with white) + clock icon
- Sold / Declined / Destructive: `#B91C1C` (`6.47:1` with white; `#FF7A7A` on dark surfaces) + cancel/alert icon

## Responsive Multi-Platform Navigation (Mobile + Desktop Web)
- **Mobile (`< 900px`):** Style 04 Floating Pill Bottom Navigation Bar (`Home`, `Explore`, **Elevated Sunlit Marigold `+` Center Action Button**, `My Hub`, `Profile`) with a smooth concave cradle and bordered square AppBar icon buttons (`40x40`, `12px` radius).
- **Desktop Web (`>= 900px`):** Sticky 72px Top Navigation Bar (`max-width: 1280px`) with KampusTrade Lagoon Teal logo, wide `#E6F3F4` pill search bar, horizontal `Home | Explore | My Hub | Chats` nav links, Sunlit Marigold `+ Sell Item` button, and clickable circular student avatar. Featured listings expand to a 3-column strip and marketplace listings expand to a 4-column grid.
