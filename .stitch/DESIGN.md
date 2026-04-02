# Design System: AquaFlow
**Project ID:** 5262912645864245334

## 1. Visual Theme & Atmosphere

The AquaFlow design language evokes a **clean, refreshing, and health-conscious** aesthetic. The overall mood is **airy and modern** — dominated by a crisp white canvas with vibrant blue accents that recall clear water and open skies. The interface breathes with generous whitespace and soft card-based layouts, creating a calm, encouraging environment for daily health tracking. The design feels **approachable yet polished**, balancing functional clarity with playful hydration-themed iconography (water drops, waves).

**Key Descriptors:** Airy · Refreshing · Modern · Encouraging · Clean

## 2. Color Palette & Roles

| Descriptive Name | Hex Code | Functional Role |
|---|---|---|
| **Ocean Sky Blue** | `#2B8CEE` | Primary brand color — used for main CTAs, active nav items, progress indicators, and accent elements. The heartbeat of the entire palette. |
| **Deep Azure** | `#1A6FCC` | Pressed/hover state for primary buttons and links. Adds depth to interactive elements. |
| **Soft Mist Blue** | `#E8F4FD` | Light tint backgrounds for cards, chip selections, and secondary containers. Creates subtle layering without visual weight. |
| **Pure White** | `#FFFFFF` | Primary canvas and card backgrounds. The dominant surface color, reinforcing the clean aesthetic. |
| **Smoke Grey** | `#F5F7FA` | Page-level background. A whisper off-white that separates content cards from the underlying surface. |
| **Charcoal Ink** | `#1A1A2E` | Primary text color for headings and high-emphasis content. Provides strong contrast without harsh black. |
| **Slate Text** | `#6B7280` | Secondary text — used for descriptions, timestamps, and supportive labels. |
| **Silver Divider** | `#E5E7EB` | Borders, dividers, and deselected toggle outlines. Subtle visual separators. |
| **Fresh Mint Green** | `#34D399` | Success state — streak badges, goal completion, and positive feedback indicators. |
| **Warm Sunset Amber** | `#F59E0B` | Warning/attention — approaching bedtime, reminder alerts, partial progress. |
| **Coral Alert** | `#EF4444` | Error state and destructive actions. Used sparingly for critical notifications. |

## 3. Typography Rules

- **Font Family:** Manrope — a geometric sans-serif with friendly, rounded terminals that complement the health/wellness theme
- **Headings (H1/H2):** Manrope ExtraBold (800), tracking tight (-0.02em). Large headings feel bold and confident
- **Section Titles:** Manrope Bold (700), standard letter-spacing. Used for card titles and section headers
- **Body Text:** Manrope Medium (500), relaxed line-height (1.5). Comfortable reading for descriptions and log entries
- **Captions/Labels:** Manrope SemiBold (600), uppercase with wide tracking (+0.05em) for section labels. Regular weight for timestamps. Font sizes range 11–12sp
- **Numeric Display:** Manrope ExtraBold (800) at large scale (32–48sp) for water amount and goal numbers — creates visual impact for the dashboard's main metric

## 4. Component Stylings

* **Buttons:**
  - **Primary:** Pill-shaped (fully rounded ends), filled with Ocean Sky Blue (`#2B8CEE`), white text in SemiBold. Generous horizontal padding (24px). Subtle shadow on elevation
  - **Secondary/Outline:** Pill-shaped, transparent background with Ocean Sky Blue border (1.5px), blue text. Switches to Soft Mist Blue fill on hover
  - **Quick-Add Chips:** Gently rounded (12px radius), Soft Mist Blue background with blue text. Tap animation scales slightly (0.95). Icon + label layout

* **Cards/Containers:**
  - **Elevated Cards:** Rounded corners (12px radius), Pure White background, whisper-soft diffused shadow (`0 2px 8px rgba(0,0,0,0.06)`). 16–20px internal padding
  - **Stat Cards:** Same rounding, but with Soft Mist Blue background for secondary metrics
  - **Modal Bottom Sheets:** Top corners generously rounded (24px), white background, handle indicator centered at top

* **Inputs/Forms:**
  - **Text Fields:** Rounded borders (12px), Silver Divider stroke (1.5px), white fill. Focus state switches border to Ocean Sky Blue with subtle blue glow
  - **Sliders:** Custom track in Silver Divider, active fill in Ocean Sky Blue. Thumb is a white circle with blue border and soft shadow
  - **Time Pickers:** Card-style containers with segmented controls, same rounded styling

* **Progress Indicators:**
  - **Circular Progress:** Bold stroke (8–10px), track in Silver Divider, progress in Ocean Sky Blue. Animated fill on water addition. Center shows current amount in large numeric display
  - **Linear Progress:** Rounded caps, 6px height, same color scheme

* **Navigation:**
  - **Bottom Nav:** Clean white bar with subtle top border. Active item uses Ocean Sky Blue icon + label, inactive uses Slate Text. No heavy borders

## 5. Layout Principles

- **Whitespace Strategy:** Generous — 24px page margins, 16px gaps between cards, 12px internal element spacing. The design breathes and never feels cramped
- **Grid:** Single-column mobile layout with full-width cards. Quick-add area uses 2-column or wrap-flow grid for chips
- **Content Hierarchy:** Dashboard uses a strong top-to-bottom flow: greeting → main progress ring → quick actions → daily summary. Clear Z-pattern reading on stat cards
- **Vertical Rhythm:** Consistent 8px base unit. All spacing values are multiples of 8 (8, 16, 24, 32, 48)
- **Safe Areas:** Status bar and bottom navigation respected with appropriate insets
- **Motion:** Smooth ease-in-out transitions (300ms default). Water fill animations use spring curves for a satisfying, liquid-like feel
