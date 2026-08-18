# App shell and navigation — plan

Planning only. No code in this PR; the structure is settled first.

## Where we are

Every file under `app/` is a route (expo-router), and `_layout.tsx` is one flat Stack
with no groups. Consequences:

- `app/account_new.tsx` is a near-copy of `account.tsx` — so `/account_new` is a live
  route nothing links to. The only difference between the two files is a wrapper
  `View` around `<BottomNavigation>`.
- The session check (`getSession` + `onAuthStateChange` + `<Redirect href="/auth">`)
  is copy-pasted into 5 route files.
- `BottomNavigation` is hand-mounted in 3 files and is **not** on the home feed at all.
- Tabs navigate with `router.push`, so the stack grows without bound —
  home → map → home → map leaves 4 entries and Android back walks tab history.
- `isActive` uses `pathname.includes(route)`, so `/account_new` lights the account tab.

Missing screens: onboarding (4) and Saved/Tried. Both exist as SwiftUI reference in
`frontend/Matcha/` (`OnboardingView.swift`, `SavedEatsView.swift`), alongside
`RewardsView.swift`, which has no counterpart in the Expo plan.

## Target

```
app/
  _layout.tsx              session check + redirect, once
  (auth)/
    sign-in.tsx
  (onboarding)/
    _layout.tsx            stack
    value.tsx  how.tsx  preferences.tsx  location.tsx
  (tabs)/
    _layout.tsx            Tabs — mounts the nav for every tab
    index.tsx              feed
    map.tsx
    saved.tsx
    profile.tsx
  (modal)/
    _layout.tsx
    restaurant/[id].tsx
```

A `Tabs` navigator replaces `BottomNavigation` + `router.push`: tab state stops living
in the URL string and the back stack stops growing.

## Tasks

1. Delete `app/account_new.tsx`.
2. Move the session check into `app/_layout.tsx`; strip it from the 5 screens.
3. Add `(tabs)` with a real `Tabs` layout — Feed, Map, Saved, Profile.
4. Move `index`, `map`, `account` under `(tabs)`; retire `BottomNavigation`.
5. Add `(auth)`; move `auth.tsx` in.
6. Add `(onboarding)` with the 4 screens, entered once after sign-up.
7. Add Saved/Tried as a tab (list only — data comes with its own ticket).
8. Clean-up: dead `backButtonContainer` / `backButtonText` styles, unused `router`
   imports.

## Open questions

- **Rewards** — in the Swift prototype, not in the Phase 1 plan. Cut, or a fifth tab?
- **`frontend/Matcha/`** — keep as design reference or remove once the screens land?
- **Onboarding entry** — flag on the user profile, or local-only? Affects the backend.
- **Saved/Tried** — one tab with a segmented control, or two?
