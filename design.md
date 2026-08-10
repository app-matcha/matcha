# Matcha — Design System

> Matcha is a gamified restaurant-discovery app. This document consolidates the full visual identity system: colors, typography, illustration & iconography, UI components, UX principles, and brand inspiration. (Where Notion had Version A/B duplicates, they've been merged — content was substantively identical.)

**Status:** In Progress 🔨

---

## 1. Color Palette

The color system is designed to feel energetic, fresh, and appetizing.

### Primary Colors

| Name | Hex | RGB | Usage |
|---|---|---|---|
| Sunset Orange | `#FF6B35` | rgb(255, 107, 53) | Primary CTA buttons, highlights, key actions |
| Mint Green | `#2EC4B6` | rgb(46, 196, 182) | Secondary actions, success states, fresh accents |
| Sunflower Yellow | `#FFD166` | rgb(255, 209, 102) | Alerts, gamification badges, rewards highlights |
| Soft Gray | `#F5F5F5` | rgb(245, 245, 245) | Backgrounds, cards, readability base |

### Extended Neutrals

| Name | Hex |
|---|---|
| White | `#FFFFFF` |
| Light Gray | `#E8E8E8` |
| Medium Gray | `#999999` |
| Dark Gray | `#333333` |
| Near Black | `#1A1A1A` |

### Alert & Feedback

| Name | Hex | Usage |
|---|---|---|
| Success Green | `#2ECC71` | Confirmations, match found, save success |
| Warning Amber | `#F1C40F` | Alerts, expired deals, low connectivity |
| Error Red | `#E74C3C` | Errors, failed actions, destructive actions |
| Info Blue | `#3498DB` | Tooltips, onboarding hints, informational |

### Usage Guidelines

- Sunset Orange is the hero color — use it sparingly for maximum impact.
- Mint Green provides visual balance and freshness.
- Never use Sunflower Yellow for body text (low contrast).
- Maintain a 4.5:1 contrast ratio for all text on backgrounds.
- Use Soft Gray (`#F5F5F5`) as the default page/card background.

---

## 2. Typography

A type system designed for readability, personality, and clear hierarchy.

### Heading Font — Poppins
Geometric sans-serif; friendly, round, approachable. Used for all headings and display text.
- Weights: SemiBold (600) for H1–H2, Medium (500) for H3–H4
- Line height: 1.3× for headings
- Letter spacing: −0.02em at display sizes
- Source: Google Fonts (free, open source)

### Body Font — Inter
Highly legible screen-optimized sans-serif for UI text at small sizes.
- Weights: Regular (400) body, Medium (500) emphasis, SemiBold (600) labels
- Line height: 1.5× for body
- Source: Google Fonts (free, open source)

### Alternative Fonts
- **Baloo 2** — extra-playful contexts: gamification screens, achievement pop-ups, marketing banners.
- **Roboto** — Inter substitute in Android-first contexts for better system integration.

### Type Scale

| Style | Font / Weight | Size | Line height |
|---|---|---|---|
| Display | Poppins SemiBold | 36px | 1.2 |
| H1 | Poppins SemiBold | 32px | 1.3 |
| H2 | Poppins SemiBold | 24px | 1.3 |
| H3 | Poppins Medium | 20px | 1.3 |
| H4 | Poppins Medium | 16px | 1.4 |
| Body | Inter Regular | 16px | 1.5 |
| Body Small | Inter Regular | 14px | 1.5 |
| Caption | Inter Medium | 12px | 1.4 |
| Button | Inter SemiBold | 14px | 1.0 |

### Guidelines
- Never use more than 2 font families on a single screen.
- Headings are always Poppins; body is always Inter/Roboto.
- Use font weight — not size — for emphasis within body text.
- Minimum touch-target text: 14px.
- All text must meet WCAG AA contrast requirements.

---

## 3. Illustration & Iconography

### Illustration Principles
- Cartoonish, slightly exaggerated food and restaurant imagery
- Warm, inviting palette using Sunset Orange, Mint Green, and Sunflower Yellow
- Round, soft shapes — no sharp corners or harsh lines
- Characters should be diverse, expressive, and friendly
- Illustrations should evoke curiosity, discovery, and appetite

### Icon System
- Style: minimalist line icons for utility functions
- Stroke: consistent 2px weight
- Grid: 24×24px base
- Corners: rounded (2px radius)
- Filled variants for active/selected states; outlined for inactive/default
- Icons inherit text color by default; brand colors only for emphasis

### Motion & Animation

| Interaction | Spec |
|---|---|
| Card swipe | Spring physics, 300ms ease-out |
| Like overlay | Heart scale-up + fade, 200ms |
| Skip overlay | X slide-out, 200ms |
| Save animation | Bookmark bounce, 300ms |
| Badge unlock | Confetti burst + scale-in, 500ms |
| Page transitions | Slide-in from right, 250ms ease-in-out |
| Loading | Pulsing food emoji or skeleton cards |

Micro-interactions should feel snappy and delightful, never slow.

### Do's
- Use warm, appetizing imagery
- Keep illustrations simple and readable at small sizes
- Use motion to provide feedback and delight
- Maintain consistent stroke weights and corner radii

### Don'ts
- Use realistic photography in illustration contexts
- Over-animate — subtlety is key
- Mix icon styles in the same context
- Use colors outside the brand palette for illustrations

---

## 4. Core UI Components

### Restaurant Cards
- Full-width or slightly inset with 16px horizontal padding
- 16px border-radius
- Content: hero image/video carousel; name + cuisine tags; price range + distance + rating; Like ❤️ and Pass ✕ actions
- Shadow: `0 4px 12px rgba(0,0,0,0.08)`
- Overlay micro-interactions on swipe gestures

### Swipe Interface
- Gesture-based card swiping
- Right → Like (heart overlay, Sunset Orange)
- Left → Skip (X overlay, Medium Gray)
- Up → Save for later (bookmark overlay, Sunflower Yellow)
- Tap → expand to Restaurant Detail
- Snap back when swipe doesn't reach 40% of screen width
- Next 2 cards visible behind current card, each scaled down 5%

### Navigation
- Bottom nav: Home (Swipe), Saved, Rewards, Profile
- Tab icons: 24px — outlined when inactive; filled + Sunset Orange when active
- Floating filter button: bottom-right, 56px circle, Mint Green
- Toasts: top of screen, slide down, auto-dismiss after 3 seconds

### Buttons

| Type | Style | Height | Type spec |
|---|---|---|---|
| Primary | Filled, rounded — White on Sunset Orange | 48px | Inter SemiBold 14px |
| Secondary | Outlined, rounded — Sunset Orange on White | 48px | Inter SemiBold 14px |
| Tertiary | Text only — Mint Green | 40px | Inter Medium 14px |
| Destructive | Filled, rounded — White on Error Red | 48px | Inter SemiBold 14px |
| Ghost | Text only — Dark Gray | 40px | Inter Regular 14px |

### Form Elements
- Inputs: 48px high, 12px radius, 1px Light Gray border, 16px padding
- Focus: 2px Mint Green border
- Error: 2px Error Red border + 12px message below
- Multi-select chips: pill, Soft Gray; Sunset Orange when selected
- Toggles: 24px high — Mint Green on, Light Gray off

### Gamification Elements
- Points display: top-right of profile, pill shape, Sunflower Yellow
- Streak counter: flame emoji + number, animated on milestones
- Circular illustrated achievement badges with tier system
- Rounded progress bars: Sunset Orange → Sunflower Yellow gradient
- Confetti + badge reveal on unlock

---

## 5. UX Principles

### 1. Thumb-Optimized Design
- Primary actions within bottom ⅔ of screen
- Minimum touch target: 44×44px
- Bottom navigation for core actions
- Swipe gestures as primary interaction
- One-handed operation by default

### 2. Scannable in 3 Seconds
- Cards communicate key info in under 3 seconds
- Hierarchy: image → name → details
- Icons + short text instead of paragraphs
- Progressive disclosure: summary → full detail
- No information overload

### 3. Motion & Feedback
- Every action gets visual or haptic feedback
- Spring-physics card transitions
- Animated badges and achievement unlocks
- Celebratory microcopy: "Great taste! 🎉", "Saved for later ⭐"
- Always animate loading states; never show blank screens

### 4. Fast & Personalized
- AI suggestions based on swipe behavior
- Collaborative filtering: "People like you also loved…"
- Content filtering: cuisine, price, location similarity
- Personalization should feel magical, not creepy
- Provide "Why you're seeing this" transparency

### 5. Social & Shareable
- Group Mode solves group dining decisions
- Shareable lists enable viral loops
- Subtle friend-activity indicators as social proof
- Easy WhatsApp and Instagram Stories sharing

---

## 6. Moodboard & Inspiration

### Brand Mood
- Fun, vibrant, social, gamified
- Feels like discovering a hidden gem with a friend
- Energy of a food festival meets the ease of swiping
- Playful but trustworthy — never gimmicky

### Key Inspirations
- **🔥 Tinder — Swipe UX:** card-swipe mechanics, gesture-first interaction, "It's a Match" celebration moment, stack-card visual metaphor
- **🦉 Duolingo — Gamification:** streaks, XP, badges; playful illustrations and mascot energy; celebration animations; habit-loop mechanics
- **📈 Robinhood — Visual Design:** bright, clean visuals; bold use of color; simple data presentation; confidence-inspiring minimalism

### Visual Language
Matcha combines the gestural simplicity of Tinder, the delightful gamification of Duolingo, and the clean boldness of Robinhood — all wrapped in a warm, food-centric aesthetic that makes discovering restaurants feel like an adventure.

### Color Mood
- Warm sunset tones for energy and appetite
- Cool mint for freshness and balance
- Bright yellow for celebration and reward
- Neutrals for breathing room and readability
