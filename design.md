---
version: alpha
name: Matcha v2
description: >-
  Swipe to decide where to eat. A gamified restaurant-discovery app for iOS
  (Lisbon first). White ground, soft-grey text, bold rounded Nunito, colour
  only where it means something, chunky pressable controls on a 4 pt lip.
  Source of truth: design/matcha.pen → "Matcha v2". Token `x` here is the
  `v2-x` variable in the .pen file. Values are light mode, standard contrast;
  dark and Increase Contrast values are in the Colors section.
colors:
  # Neutrals
  bg: "#FFFFFF"
  surface: "#FFFFFF"
  subtle: "#F7F7F7"
  line: "#E5E5E5"
  disabled: "#AFAFAF"
  text: "#3C3C3C"
  text-2: "#6B6B6B"
  text-3: "#767676"
  on-color: "#FFFFFF"
  on-light: "#3C3C3C"
  focus: "#1F8FD6"
  # Strawberry: primary actions, Like, selected tab
  primary: "#E8406E"
  primary-lip: "#BE345A"
  primary-text: "#C42F5C"
  primary-tint: "#FDEEF2"
  primary-tint-line: "#F4A3BA"
  # Matcha: taste fit, open now, success, progress, leaves
  matcha: "#7CCB4A"
  matcha-lip: "#66A73D"
  matcha-text: "#2E7D1E"
  matcha-tint: "#EEF8E6"
  # Butter: rewards, rating, Rewind
  butter: "#FFC83D"
  butter-lip: "#E0A800"
  butter-text: "#A87A00"
  butter-tint: "#FFF6DB"
  # Sky: selection, location, info, links
  sky: "#39B8F2"
  sky-lip: "#2F97C6"
  sky-text: "#156A94"
  sky-tint: "#DDF4FF"
  sky-tint-line: "#84D8FF"
  # Tangerine: time, streak-like moments
  tangerine: "#FF9A3D"
  tangerine-lip: "#D17E32"
  tangerine-text: "#C26F22"
  tangerine-tint: "#FFF1E3"
  # Grape: challenges, limited moments, avatars
  grape: "#7C4DDB"
  grape-lip: "#5F37B5"
  grape-tint: "#F1EAFD"
  # Error: never strawberry, always with an icon
  error: "#D93A2F"
  error-lip: "#A82519"
  error-tint: "#FDE8E6"
typography:
  display:
    fontFamily: Nunito
    fontSize: 40px
    fontWeight: 900
  title:
    fontFamily: Nunito
    fontSize: 28px
    fontWeight: 900
  headline:
    fontFamily: Nunito
    fontSize: 22px
    fontWeight: 900
  section:
    fontFamily: Nunito
    fontSize: 20px
    fontWeight: 900
  button:
    fontFamily: Nunito
    fontSize: 19px
    fontWeight: 900
  title-sm:
    fontFamily: Nunito
    fontSize: 17px
    fontWeight: 900
  body-strong:
    fontFamily: Nunito
    fontSize: 17px
    fontWeight: 800
  body:
    fontFamily: Nunito
    fontSize: 16px
    fontWeight: 700
    lineHeight: 1.4
  label:
    fontFamily: Nunito
    fontSize: 15px
    fontWeight: 800
  label-sm:
    fontFamily: Nunito
    fontSize: 14px
    fontWeight: 800
  caption:
    fontFamily: Nunito
    fontSize: 13px
    fontWeight: 700
  kicker:
    fontFamily: Nunito
    fontSize: 12px
    fontWeight: 900
    letterSpacing: 0.12em
rounded:
  sm: 12px
  md: 16px
  lg: 20px
  xl: 24px
  sheet: 28px
  full: 9999px
spacing:
  base: 4px
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 20px
  2xl: 24px
  3xl: 32px
  4xl: 40px
  margin: 24px
  lip: 4px
  line: 2px
components:
  PrimaryButton:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-color}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    height: 56px
  PrimaryButton/Disabled:
    backgroundColor: "{colors.line}"
    textColor: "{colors.disabled}"
  SecondaryButton:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.sky}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    height: 56px
  SecondaryButton/Pressed:
    backgroundColor: "{colors.subtle}"
  SecondaryButton/Disabled:
    backgroundColor: "{colors.subtle}"
    textColor: "{colors.disabled}"
  DestructiveButton:
    backgroundColor: "{colors.error}"
    textColor: "{colors.on-color}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    height: 56px
  TextButton:
    backgroundColor: "{colors.bg}"
    textColor: "{colors.text-2}"
    typography: "{typography.title-sm}"
    height: 48px
  TextButton/Destructive:
    backgroundColor: "{colors.bg}"
    textColor: "{colors.error}"
    typography: "{typography.title-sm}"
    height: 48px
  SwipeActionButton/Like:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-color}"
    rounded: "{rounded.full}"
    size: 72px
  SwipeActionButton/Save:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.sky}"
    rounded: "{rounded.full}"
    size: 64px
  SwipeActionButton/Skip:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.disabled}"
    rounded: "{rounded.full}"
    size: 64px
  SwipeActionButton/Rewind:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.butter}"
    rounded: "{rounded.full}"
    size: 48px
  ChipButton/Default:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text}"
    typography: "{typography.label}"
    rounded: "{rounded.full}"
    padding: 16px
    height: 40px
  ChipButton/Selected:
    backgroundColor: "{colors.sky-tint}"
    textColor: "{colors.sky-text}"
  ChipButton/Disabled:
    backgroundColor: "{colors.subtle}"
    textColor: "{colors.disabled}"
  OptionRow/Default:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text}"
    typography: "{typography.body-strong}"
    rounded: "{rounded.md}"
    padding: 16px
    height: 60px
  OptionRow/Selected:
    backgroundColor: "{colors.sky-tint}"
    textColor: "{colors.sky-text}"
  LabeledTextField/Default:
    backgroundColor: "{colors.subtle}"
    textColor: "{colors.text}"
    typography: "{typography.body-strong}"
    rounded: "{rounded.md}"
    padding: 16px
    height: 56px
  LabeledTextField/Focused:
    backgroundColor: "{colors.surface}"
  SearchField:
    backgroundColor: "{colors.subtle}"
    textColor: "{colors.text-3}"
    typography: "{typography.body-strong}"
    rounded: "{rounded.md}"
    padding: 16px
    height: 52px
  TextEditorField:
    backgroundColor: "{colors.subtle}"
    textColor: "{colors.text}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: 16px
  ToggleSwitch/On:
    backgroundColor: "{colors.matcha}"
    rounded: "{rounded.full}"
    width: 52px
    height: 32px
  ToggleSwitch/Off:
    backgroundColor: "{colors.line}"
    rounded: "{rounded.full}"
    width: 52px
    height: 32px
  MainTabBar:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.full}"
    padding: 5px
    height: 64px
  Sheet:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.sheet}"
  ConfirmationDialog:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text}"
    rounded: "{rounded.sheet}"
    padding: 24px
  TopBar:
    textColor: "{colors.text}"
    typography: "{typography.title-sm}"
    height: 56px
  GlassPill:
    backgroundColor: "#1414146B"
    textColor: "{colors.on-color}"
    typography: "{typography.label-sm}"
    rounded: "{rounded.full}"
  RestaurantCard:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text}"
    rounded: "{rounded.lg}"
    padding: 14px
  SettingsRow:
    textColor: "{colors.text}"
    typography: "{typography.body-strong}"
    height: 56px
  PointsPill:
    textColor: "{colors.matcha-text}"
    typography: "{typography.button}"
  TasteChip:
    backgroundColor: "{colors.primary-tint}"
    textColor: "{colors.primary-text}"
    typography: "{typography.label-sm}"
    rounded: "{rounded.full}"
    height: 36px
  Avatar:
    backgroundColor: "{colors.grape-tint}"
    textColor: "{colors.grape}"
    rounded: "{rounded.full}"
    size: 72px
  OfflineBanner:
    backgroundColor: "{colors.butter-tint}"
    textColor: "{colors.text}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    padding: 16px
  InlineNotice:
    backgroundColor: "{colors.error-tint}"
    textColor: "{colors.text}"
    typography: "{typography.label-sm}"
    rounded: "{rounded.md}"
    padding: 16px
  Toast:
    backgroundColor: "{colors.text}"
    textColor: "{colors.bg}"
    typography: "{typography.body-strong}"
    rounded: "{rounded.md}"
    padding: 16px
---

# Matcha v2 — Design System

## Overview

Matcha turns "where should we eat?" into a game you play with your thumb:
**Swipe. Eat. Repeat.** Right to like, left to skip, up to save. The audience
is curious foodies on their phones, often in the exact moment of deciding.

The look is **Duolingo-level craft with Matcha's own parts**: a white ground,
soft-grey text, bold rounded type, and colour used only where it means
something. Controls are chunky and tactile. They sit on a 4 pt lip in their own
darker shade and drop into it when pressed. Food photography does the
persuading; the UI around it stays quiet.

Personality: playful delight that still earns trust. Warm, confident,
food-loving, a little addictive, never gimmicky. Anti-references are the
utilitarian delivery-catalogue feel (restaurants as inventory) and cute
overload (a mascot on every screen).

Matcha-only signatures carry the gamification. Reuse them instead of
inventing new progress, currency or badge styles:

- **Taste ring** (`TasteRing/Large`, `/Small`): how well a place fits you.
- **Leaves** (`PointsPill`, `EarnLeavesNote`): the currency, earned for
  reviews, check-ins and booking with friends.
- **Tea cups** (`CupProgress`, `MonthlyGoalCard`): monthly progress, one cup
  per new place.
- **Lisbon passport** (`BadgeItem/Earned`, `/Locked`): neighbourhood stamps.
  Collect the city.
- **Mascot**, a matcha bowl with a leaf (`Mascot/*`, `SpotIllustration/*`).
  It appears only at moments: welcome, match, success, empty and error.

Platform: iOS first (SwiftUI, iOS 26, 390 pt reference frame). Android adapts
later. Every component name is the SwiftUI view that implements it, with the
state after the slash (`PrimaryButton/Pressed`).

## Colors

The palette has one neutral ramp and six colour families. Each family has four
roles, and you pick the role, never a raw hex:

- **Face** (`primary`, `matcha`…): fills for pressable things and icons.
- **Lip** (`-lip`): the darker 4 pt ledge under a pressable face.
- **Text** (`-text`): the shade that passes contrast for words on white or tint.
- **Tint** (`-tint`, `-tint-line`): selected and soft surfaces.

| Family | Role in the product |
|---|---|
| **Strawberry** (`primary`) | Primary actions, Like, selected tab. One primary button per screen. |
| **Matcha** (`matcha`) | Taste fit, open now, success, progress, leaves. |
| **Butter** (`butter`) | Rewards, ratings, Rewind. |
| **Sky** (`sky`) | Selection (chips, options), location, info, links, focus. |
| **Tangerine** (`tangerine`) | Time and streak-like moments. |
| **Grape** (`grape`) | Challenges, limited moments, avatars. |
| **Error** (`error`) | Errors and destructive actions. Never strawberry, always paired with an icon. |

Neutrals: `bg` and `surface` are white, `subtle` is for inputs and pressed
fills, `line` is the 2 pt container stroke, `disabled` is for inert labels and
icons, and `text` / `text-2` / `text-3` set the text hierarchy. `focus` is the
3 pt focus ring.

**Contrast rules**

- White text only on Strawberry (≥ 19 pt bold, 3.9 : 1) and Grape.
- Butter, Matcha and Sky faces carry `on-light` text, never white.
- `butter-text` and `tangerine-text` are for ≥ 19 pt bold numbers only (3.8 : 1).
- In light mode, every other text pair is ≥ 4.5 : 1. Lines are decorative
  (1.3–1.5 : 1).

**Themes.** The front matter holds light mode at standard contrast. The app
also ships dark mode and Increase Contrast, which follow the system settings.

| Token | Light | Light · IC | Dark | Dark · IC |
|---|---|---|---|---|
| `bg` | #FFFFFF | #FFFFFF | #12161A | #12161A |
| `surface` | #FFFFFF | #FFFFFF | #1B2126 | #1B2126 |
| `subtle` | #F7F7F7 | #F7F7F7 | #232A30 | #232A30 |
| `line` | #E5E5E5 | #9E9E9E | #2E363D | #6B7680 |
| `disabled` | #AFAFAF | #8A8A8A | #4A535B | #7C868F |
| `text` | #3C3C3C | #1F1F1F | #F1F3F5 | #FFFFFF |
| `text-2` | #6B6B6B | #4A4A4A | #A9B2BA | #D3D9DE |
| `text-3` | #767676 | #595959 | #8A949C | #B8C1C8 |
| `focus` | #1F8FD6 | #0B5F99 | #7FD1FA | #BDE8FF |
| `primary` | #E8406E | #C42F5C | #E8406E | #E8406E |
| `primary-lip` | #BE345A | #8F1F40 | #9E2A4A | #9E2A4A |
| `primary-text` | #C42F5C | #9E2048 | #FF7FA2 | #FFB3C7 |
| `primary-tint` | #FDEEF2 | #FDEEF2 | #3A1A24 | #3A1A24 |
| `primary-tint-line` | #F4A3BA | #D9577D | #7A2E45 | #B24A6A |
| `matcha-lip` | #66A73D | #66A73D | #4F8A2C | #4F8A2C |
| `matcha-text` | #2E7D1E | #1F5C13 | #9BDB6E | #BDEB9C |
| `matcha-tint` | #EEF8E6 | #EEF8E6 | #1E2E17 | #1E2E17 |
| `butter` | #FFC83D | #FFC83D | #F2B92E | #F2B92E |
| `butter-lip` | #E0A800 | #E0A800 | #B88600 | #B88600 |
| `butter-text` | #A87A00 | #6E5000 | #FFD66B | #FFE4A1 |
| `butter-tint` | #FFF6DB | #FFF6DB | #33290F | #33290F |
| `sky-lip` | #2F97C6 | #2F97C6 | #227AA3 | #227AA3 |
| `sky-text` | #156A94 | #0D4F70 | #7FD1FA | #B5E6FD |
| `sky-tint` | #DDF4FF | #DDF4FF | #10304A | #10304A |
| `sky-tint-line` | #84D8FF | #2F97C6 | #1F5F86 | #4FA3D1 |
| `tangerine` | #FF9A3D | #FF9A3D | #F28C2E | #F28C2E |
| `tangerine-lip` | #D17E32 | #D17E32 | #B0651F | #B0651F |
| `tangerine-text` | #C26F22 | #8A4A0F | #FFB677 | #FFD0A6 |
| `tangerine-tint` | #FFF1E3 | #FFF1E3 | #3A2612 | #3A2612 |
| `grape` | #7C4DDB | #5E35B8 | #7C4DDB | #7C4DDB |
| `grape-lip` | #5F37B5 | #5F37B5 | #4E2C99 | #4E2C99 |
| `grape-tint` | #F1EAFD | #F1EAFD | #2A1F45 | #2A1F45 |
| `error` | #D93A2F | #A82519 | #FF7B72 | #FFADA6 |
| `error-lip` | #A82519 | #A82519 | #B3362C | #B3362C |
| `error-tint` | #FDE8E6 | #FDE8E6 | #3D1A17 | #3D1A17 |

`on-color` (#FFFFFF), `on-light` (#3C3C3C), `matcha` (#7CCB4A) and `sky`
(#39B8F2) are the same in every theme. Increase Contrast raises lines to
3 : 1+, darkens every text token, and moves the primary face to #C42F5C
(white at 5.4 : 1). The dark values are a first pass and still need a contrast
audit on real photos.

## Typography

**Nunito only, always bold.** The range is big, the styles are few. Rounded
terminals match the chunky controls, and heavy weights keep text legible over
photos. Titles always sit top-left.

- **Display** (40/900): full-screen moments only, such as "It's a Matcha!"
  and "+50".
- **Title** (28/900): tab-root screen titles (`ScreenHeader`).
- **Headline** (22/900): sheet titles, empty-state and dialog titles, card
  headlines.
- **Section** (20/900): `SectionHeader` titles such as "Popular dishes" and
  "Lisbon passport".
- **Button** (19/900): every 56 pt button label, and the leaves count in
  `PointsPill`.
- **Title small** (17/900): top bar titles and list-row names.
- **Body strong** (17/800): option and settings labels, field values.
- **Body** (16/700, 1.4 line height): paragraphs and descriptions. Keep to
  two or three lines.
- **Label** (15/800) and **Label small** (14/800): chips, meta rows, pills,
  notices.
- **Caption** (13/700): secondary meta such as "1 of 2 done".
- **Kicker** (12/900, uppercase, +0.12em): section kickers such as "OCTOBER"
  and "ACCOUNT".

Sizes are the design values at the default Dynamic Type size. In SwiftUI,
map them to text styles so they scale. Names wrap to two lines and then
truncate, buttons grow in height, and tab labels stay.

## Layout

The layout is **mobile-first and single-column** on a 390 pt reference frame,
with a 24 pt screen margin, so content runs 342 pt wide. Spacing sits on a
**4 pt base**: 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40.

- Gaps between sections are 16–24. Padding inside controls is 12–16.
- One dominant idea per screen. Primary actions live in the bottom third, in
  a `Bottom` area pinned above the home indicator.
- Discover is full-bleed: the restaurant photo fills the screen under the
  status bar and top bar, with the swipe bar and the floating tab bar on top.
  The top bar pins the area to the left and cups and leaves to the right, each
  on a glass pill, so a longer area name never moves it. The card's text and
  swipe stamps stay clear of the bars, with 12 pt between the swipe bar and
  the tab bar. The deck follows the user's location ("Near me") until they
  pick a neighbourhood.
- Restaurant detail pins `ReserveBar` to the bottom edge.
- Grids are built from rows. Saved uses two 165 pt columns with a 12 pt gap.
  A saved card always reserves two lines for the name, so cards in a row
  keep their photos level, and its caption is `cuisine · neighbourhood`.
  The filter chips are the cuisines of the places actually saved.
- Touch targets are at least 44 × 44 pt.
- Four tabs: Home, Saved, Rewards, Profile. Everything else is pushed,
  presented as a sheet (medium and large detents), or shown as a full-screen
  moment.

## Elevation & Depth

Matcha is **flat with a tactile lip, not shadowed**.

- **Pressable things** (buttons, chips, option rows, swipe actions, tab bar)
  sit on a hard 4 pt lip in their own darker shade (`-lip`, or `line` for
  white controls), with zero blur. Pressed means the lip is gone and the
  face drops 4 pt (90 ms). Disabled means no lip, a `line` or `subtle` face,
  and a `disabled` label.
- **Containers** (cards, fields, the tab bar) use a 2 pt `line` stroke. Never
  a black outline, never a blurry drop shadow.
- **Floating:** `MainTabBar` is the only thing that floats, with a 16 pt
  background blur.
- **On photos:** controls use dark frosted glass (`GlassPill`, about 42 %
  black, 20 pt blur, 1 pt white inner stroke at 14 %) or plain white discs
  (`IconButton/OnPhoto`).
- **Overlays:** sheets and dialogs sit over a dimmed scrim, and the next card
  always waits underneath the current one.
- **Focus:** a 3 pt `focus` ring, offset 4 pt, wraps the control.

## Shapes

The shape language is **rounded and chunky**. Radii are 12 · 16 · 20 · 24 ·
pill.

- `md` 16: buttons, text fields, search, option rows, banners, toasts.
- `lg` 20: restaurant cards, `TasteMatchSummary`, photos in saved cards.
- `xl` 24: large content cards (`MonthlyGoalCard`).
- `sheet` 28: the top corners of sheets, and dialogs.
- `full`: chips, toggles, pills, swipe actions, avatars, the tab bar,
  passport stamps.
- `sm` 12 and 14: small photo thumbnails and icon tiles.

## Components

Components live in the .pen file under 03 · Components, grouped by family.
Change the master and every screen updates. Override text and icons; never
detach. Each name is the SwiftUI view.

### Actions

- **`PrimaryButton`**: strawberry, 56 pt high, full width, white 19/900
  label. Use one per screen. States: Pressed, Focused, Disabled.
- **`SecondaryButton`**: white with a `line` stroke and lip, and a sky label.
- **`DestructiveButton`**: error face with an `error-lip` lip. Used only
  inside `ConfirmationDialog`.
- **`TextButton`** (`/Destructive`): 48 pt, label only. Use it for "Not now"
  and "Cancel booking".
- **`SignInWithAppleButton`**: a `text`-coloured face with a `bg` label,
  following Apple's guidelines.
- **`IconButton`**: plain 44 pt. **`IconButton/OnPhoto`** is a white 44 pt
  disc for use over the hero photo.
- **`SwipeActionBar`**: Rewind 48 (butter) · Skip 64 (grey) · Save 64 (sky) ·
  Like 72 (strawberry, the biggest). It's the same component on every
  Discover screen. **`ReserveBar`** pins "Book a table" on Restaurant detail.

### Inputs and selection

- **`LabeledTextField`**: a 15/800 label above a 56 pt `subtle` field.
  Focused turns the field white with a 2 pt sky stroke. Error uses an `error`
  stroke plus an icon-led message. There are also Filled and Disabled states.
- **`SearchField`**, **`TextEditorField`**, **`Stepper`** (44 pt round ± with
  a 22/900 value), **`StarRating`** (44 pt stars, butter fill, `line` for
  empty), and **`AddPhotoButton`**.
- **`ChipButton`**: 40 pt pill. Selected means `sky-tint` with a
  `sky-tint-line` stroke and lip, and a `sky-text` label. Sky is the colour
  of selection everywhere.
- **`OptionRow`**: 60 pt rows with a coloured icon, used for onboarding
  taste questions. Selection works the same way as chips.
- **`ToggleSwitch`** (52 × 32, matcha when on), **`ToggleRow`** (label plus
  switch), **`AreaRow`** (`/Selected` adds a sky check),
  **`CurrentLocationRow`**, and **`OrDivider`**.

### Navigation

- **`StatusBar`** and **`TopBar`** (back · 17/900 title · trailing action),
  plus **`TopBar/Close`**.
- **`DiscoverTopBar`** pairs a glass `AreaPill` with stats over the photo.
  `/Light` is the version on white.
- **`OnboardingTopBar`** is a close button plus **`StepIndicator`** (thin
  segments, one per step, no shine).
- **`ScreenHeader`** is a 28/900 title with an optional `PointsPill`.
- **`MainTabBar`** is a floating white capsule. The selected tab gets a
  strawberry-tint pill and a filled icon; idle tabs use outline icons.
- **`Sheet`** (`SheetHeader` with grabber, title and action · Body slot ·
  optional Bottom bar).

### Content

- **`FeaturedRestaurantCard`**: the full-screen photo card on Home. Thin
  photo segments run under the top bar (no counter); the name
  sits at the foot over dark-glass pills for cuisine, price, rating and open
  now. No distance: the deck is already about where you are.
  - Swipe states are real gestures. `/Like` tilts right with LIKE top-left,
    `/Skip` tilts left with SKIP top-right, and `/Save` lifts with SAVE
    centred.
  - `FeaturedRestaurantCardSkeleton` mirrors the card's layout exactly.
- **`RestaurantCard`**: a 64 pt photo with name and subtitle, inside a
  20-radius card with a 2 pt line. Use it for match, check-in and booking
  summaries.
- **`RestaurantRow`**: a search-result row with a `TasteRing/Small`.
- **`SavedRestaurantCard`**, **`DishCard`**, **`SettingsRow`**,
  **`RewardTaskCard`**, **`MatchReasonRow`**, **`MetaLabel`** (rating,
  distance, `/OpenNow`), **`SectionHeader`**, **`StatColumn`**,
  **`Avatar`**, **`TasteChip`**, **`BadgePill`**, **`GlassPill`**,
  **`PointsPill`**, and **`EarnLeavesNote`**.
- Signatures: **`TasteRing`**, **`TasteMatchSummary`**, **`CupProgress`**,
  **`MonthlyGoalCard`**, and **`BadgeItem`**.

### Feedback

- **`OfflineBanner`** (butter tint), **`InlineNotice`** (error tint), and
  **`Toast`** (an inverted `text` face with a butter action, for "Saved for
  later · Undo" over 4 s).
- **`EmptyStateView`** is a spot illustration with a 22/900 title and a body
  line. **`ConfirmationDialog`** is a centred, 28-radius dialog with a
  `SpotIllustration`.
- Skeletons copy the exact layout of the real content: `RestaurantRowSkeleton`,
  `SavedRestaurantCardSkeleton`, `FeaturedRestaurantCardSkeleton`. Never use
  spinners on content screens; `LoadingDots` is for Launch only.

## Iconography & Illustration

- **Icons are Phosphor.** Outline means inactive; fill means active or
  meaningful. Sizes are 16 · 18 · 24 · 28. Icon colour follows meaning,
  never decoration: the heart is strawberry, the leaf matcha, the star
  butter, the pin sky, the clock tangerine. Use no emoji in the UI.
- **The mascot** is a matcha bowl with a leaf. It has a model sheet
  (`Mascot/Base`) and eight expressions: Cheer, Excited, Calm, Wink, Love,
  Dance, Cozy and Sad.
- **`SpotIllustration/*`** stage the mascot for Welcome, Notifications,
  Location, Match, WhyMatch, Booked, CheckIn, Empty, SavedEmpty, Error and
  Goodbye. Every moving part is its own named layer (Disc, Shadow, Mascot,
  then FX), so they can be rigged in SwiftUI, Rive or Lottie as they are.
  Never hand-draw new mascot art.
- **Photography** is real food and real places, full-bleed and appetising.
  It does the persuading.

## Motion & Haptics

Motion clarifies; it doesn't decorate. With Reduce Motion on, every transform
becomes a 200 ms cross-fade.

- **Swipe:**
  - A swipe commits past 35 % of the width or at a flick over 800 pt/s;
    otherwise the card snaps back.
  - The card tilts up to 12° and flies out (0.25 s) while the next card,
    already drawn underneath, scales 0.95 → 1. It then simply is the top
    card: it never slides or fades in. The swipe buttons fly the card out
    the same way.
  - The like heart fades in from 15 % drag, with a light haptic on commit.
  - Save flies up and shows the undo toast. Rewind returns the last card from
    the side it left.
- **Press:** the face drops 4 pt and the lip collapses in 90 ms. On release it
  springs back.
- **Detail:** the photo morphs into the hero over 0.35 s.
- **It's a Matcha:**
  - It triggers on a like with fit ≥ 90 % and enough history, at most once
    per session or every 20 swipes.
  - The mascot pops in 0.4 s, and the ring fills 0 → 93 % over 0.6 s.
  - A success haptic plays. Sound is off by default.
- **Rewards:** numbers count up over 0.6 s, the leaf pops, and a cup fills.
- **Spot illustrations** follow the per-spot keyframe specs in
  05 · Flows & interactions.
- **Sheets, pushes and full-screen moments** use the system transitions
  (`.sheet`, `NavigationStack`, `.fullScreenCover` for It's a Matcha,
  Booked and Leaves earned). Don't restyle them.
- **Dialogs** (Delete account): scrim fades in, the card scales
  0.9 → 1 with a fade (spring 0.3 s, no bounce).
- **Wrong code:** the code field shakes x 0 → −10 → 10 → −6 → 6 → 0 over
  0.4 s (`keyframeAnimator`) with an error haptic.
- **Pop** (mascot, badges): spring 0.4 s, bounce 0.3.
- Tokens live in `design/prototype/motion-tokens.js`, written as SwiftUI
  `.spring(duration:bounce:)`. The HTML prototype plays them with the same
  physics. See the `pencil-prototype` skill.

## Do's and Don'ts

- Do use one `PrimaryButton` per screen. Strawberry marks the single most
  important action.
- Do let colour mark one thing. Never colour a whole screen or use colour as
  decoration.
- Do use `-text` shades for coloured words and faces for fills. Never set
  body text in a face colour.
- Do put white text only on Strawberry (≥ 19 pt bold) and Grape. Use
  `on-light` on Butter, Matcha and Sky.
- Do pair every error with an icon, and keep error red distinct from
  strawberry.
- Do give pressable things a lip and containers a 2 pt line. Don't use
  blurry drop shadows or black outlines.
- Do use the signatures (taste ring, leaves, cups, passport) for progress,
  currency and badges. Don't invent new styles for them.
- Do mirror real layouts in skeletons. Don't put spinners on content screens.
- Do keep the mascot for moments: welcome, match, success, empty and error.
  Don't put it on every screen.
- Do keep copy short, warm and food-loving: "Book a table", "Swipe. Eat.
  Repeat." Use no emoji in the UI.
- Do meet WCAG AA: 4.5 : 1 for text, 44 pt targets, a visible focus ring,
  Dynamic Type and VoiceOver. Read the card as one element, such as "Forno da
  Graça, pizza, 93 % your taste".
- Don't use raw hex in app UI. Reference tokens; in SwiftUI, use asset-catalog
  colours.
- Don't ship from the v1 archive or the Duolingo reference file.
