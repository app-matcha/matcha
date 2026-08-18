# App shell and navigation — plan

We iterate on this doc until it is buildable, then the code lands on this same PR.

## Where we are

`app/_layout.tsx` is one flat Stack with no route groups, and every file under `app/`
is a route. Consequences:

- `app/account_new.tsx` is a near-copy of `account.tsx`, so `/account_new` is a live
  route nothing links to. Only difference: a wrapper `View` around `<BottomNavigation>`.
- The session check (`getSession` + `onAuthStateChange` + `<Redirect href="/auth">`) is
  copy-pasted into 5 route files.
- `BottomNavigation` is hand-mounted in 3 files and is **not** on the home feed at all.
- Tabs navigate with `router.push`, so the stack grows without bound — home → map →
  home → map leaves 4 entries and Android back walks tab history.
- `isActive` uses `pathname.includes(route)`, so `/account_new` lights the account tab.
- `(modal)/restaurant/[id].tsx` is already a hand-rolled bottom sheet — flex-end,
  20px top radius, a drag-indicator bar, 80–95% height — but the grabber is decorative;
  the only drag is the route's swipe-to-dismiss.
- `MapScreen.tsx` has `react-native-maps` commented out and renders 5 mock restaurants.

## Navigation

**Each tab owns a Stack.** A detail screen inside a tab's directory keeps the tab bar
up and keeps that tab's own history, which is what `UITabBarController` does natively;
a screen above `(tabs)` hides the bar, which is right for a modal and wrong for a
detail you browse. This is what replaces `BottomNavigation` + `router.push` — tab state
stops living in the URL string and the back stack stops growing.

Use the JS `<Tabs>` from expo-router. `expo-router/unstable-native-tabs` (real
`UITabBarController` / Material 3) is still **alpha** in SDK 57, caps Android at 5 tabs,
eager-renders every tab and needs a `_layout.web.tsx` fallback. Revisit when it ships.

Active state is the navigator's job, not ours. For custom-styled tabs the pattern is
`TabTrigger` from `expo-router/ui`, which passes `isFocused` to its children; hide the
default `TabList`. `useSegments()` is for guard logic, not tab highlighting.

## Auth

`Stack.Protected` (SDK 53+) in the root layout, which supersedes `<Redirect>`:

```tsx
<Stack.Protected guard={!session}><Stack.Screen name="(auth)" /></Stack.Protected>
<Stack.Protected guard={!!session}><Stack.Screen name="(tabs)" /></Stack.Protected>
```

Hold the splash with `preventAutoHideAsync()` until the session resolves. Use
`router.replace()` after sign-in — `navigate()` ignores `initialRouteName`.

One `AuthProvider` context calls `getSession()` once and subscribes to
`onAuthStateChange`. **supabase-js stays the source of truth** — it already persists and
refreshes the session in AsyncStorage, so a copy in a store is a second source that can
disagree after a background refresh.

## State

Not either/or — they solve different problems, so the line is drawn deliberately:

| | |
|---|---|
| **TanStack Query** v5 | feed, My Taste list, profile — anything from FastAPI |
| **Zustand** v5 | onboarding progress, swipe deck position, filters |
| **Neither** | the auth session (above) |

On RN, TanStack Query needs `focusManager` wired to `AppState` and `onlineManager` to
netinfo by hand, or refetch-on-foreground and refetch-on-reconnect never fire. Skip
query persistence and Zustand `persist` for now; neither is offline-first yet.

## Sheets

Two different mechanisms, and we need both eventually:

- **Restaurant detail** — a route you navigate to. `presentation: 'formSheet'` with
  `sheetAllowedDetents` and `sheetGrabberVisible` is native and draggable, and replaces
  the hand-rolled sheet with no new dependency.
- **A peek panel docked over the map** (Apple Maps) is not a route — it must coexist
  with the map. That needs `@gorhom/bottom-sheet`, which pulls in `react-native-reanimated`
  (not installed), or TrueSheet, which does not. Out of scope until the map is real.

## Target

```
app/
  _layout.tsx              AuthProvider + Stack.Protected
  (auth)/sign-in.tsx
  (onboarding)/            local-only progress; resumable later if we want it
    _layout.tsx
    value.tsx  how.tsx  preferences.tsx  location.tsx
  (tabs)/
    _layout.tsx            <Tabs>
    (home)/_layout.tsx     index.tsx      swipe feed
    (map)/_layout.tsx      index.tsx
    (taste)/_layout.tsx    index.tsx      "My Taste" — saved + tried, one tab
    (profile)/_layout.tsx  index.tsx
  (modal)/
    _layout.tsx
    restaurant/[id].tsx    formSheet
```

New screens get a placeholder and nothing else — literally `This is X page`. Where a
screen already has content it is moved as it is, not tidied.

## Tasks

1. Delete `app/account_new.tsx`
2. `AuthProvider` context; `Stack.Protected` in the root layout; strip the check from
   the 5 screens
3. `(tabs)` group, `<Tabs>` navigator, one Stack per tab; retire `BottomNavigation`
4. Move `index`, `map`, `account` into their tabs as they are
5. `(auth)` group; move `auth.tsx` in
6. `(onboarding)` — 4 placeholder screens
7. `(taste)` — placeholder screen
8. `(modal)/restaurant/[id]` → `formSheet` presentation, drop the hand-rolled sheet
9. Install `@tanstack/react-query` + `zustand`; wire `focusManager` / `onlineManager`
10. Clean-up: dead `backButtonContainer` / `backButtonText` styles, unused `router` imports

Rewards is out of scope for now — it can be a tab or a feature once the structure is
there. `frontend/Matcha/` stays as reference only, not a source of truth.

## Open

- `design.md` says the bottom nav is Home, Saved, Rewards, Profile — **no Map tab**. The
  code has Map and no Saved. Is Map a tab, or a mode of the feed?
- Tab icons: `design.md` wants 24px outlined/filled, Sunset Orange when active.
  `@expo/vector-icons` is installed — use it, or wait for real assets?
