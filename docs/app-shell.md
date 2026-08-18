# App shell and navigation — plan

**Final plan, for review.** Every question below is now answered. Once this is signed off the
code lands on this same PR.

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

**Four tabs, design.md's four: Home, My Taste, Rewards, Profile.** Saved and Tried are
one tab under the working name My Taste. Rewards goes in now rather than being retrofitted
— a tab added later moves every other tab's thumb target.

**Map is not a tab.** It is a route inside the home tab (`(tabs)/(home)/map.tsx`), so the
tab bar stays up and Map keeps its own back history instead of sharing the feed's.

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

Icons come from `@expo/vector-icons` (already installed): 24px, outlined inactive,
filled + Sunset Orange `#FF6B35` active, per design.md. Real assets drop in later as a
one-line swap per tab — the tab bar itself does not change.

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
| **TanStack Query** v5 | feed, My Taste list, profile, rewards — anything from FastAPI |
| **Zustand** v5 | onboarding progress, swipe deck position, filters |
| **Neither** | the auth session (above) |

On RN, TanStack Query needs `focusManager` wired to `AppState` and `onlineManager` to
netinfo by hand, or refetch-on-foreground and refetch-on-reconnect never fire. Skip
query persistence and Zustand `persist` for now; neither is offline-first yet.

## Sheets

Two different mechanisms, and we need both eventually.

**Drawers you navigate to** — `(modal)` holds them, and the point of the layout is that a
second drawer is a file and nothing else:

```tsx
// app/(modal)/_layout.tsx
<Stack screenOptions={{
  presentation: 'formSheet',
  sheetGrabberVisible: true,
  sheetCornerRadius: 20,
  sheetAllowedDetents: [0.85, 1],
  headerShown: false,
}} />
```

Every screen in the group inherits that. A new drawer is one file under `(modal)/`
exporting its content — no container `View`, no `justifyContent: 'flex-end'`, no radius,
no fake grabber, because the sheet chrome is the *presentation*, not the screen. A drawer
that wants a different height overrides one option (`sheetAllowedDetents`) on its own
`Stack.Screen` and touches nothing else.

This is the modularity argument against what is there now: the current sheet is ~40 lines
of container styles inside the screen, so drawer number two means copying them, and drawer
number three means they have drifted. It is also native and actually draggable, where the
present grabber is decorative, and it costs no new dependency.

**A peek panel docked over the map** (Apple Maps) is the other mechanism — not a route,
because it must coexist with the map. That needs `@gorhom/bottom-sheet`, which pulls in
`react-native-reanimated` (not installed), or TrueSheet, which does not. Out of scope
until the map is real; it does not affect the layout above.

## Design system

`StyleSheet.create` stays. What moves out of it is the **values**, not the styles — a
component keeps its own local sheet and stops holding literals.

`src/constants/index.ts` today has an Expo-template `Colors` (`#007AFF`, light/dark) and
none of design.md's palette. It is replaced by:

```
src/theme/
  colors.ts    the design.md palette, exact hexes
  spacing.ts   4/8/12/16/24 scale, radii, the card shadow
  type.ts      the type scale as ready-made text styles
  index.ts     barrel
```

```tsx
const styles = StyleSheet.create({
  card: { borderRadius: radius.lg, backgroundColor: colors.softGray, ...shadow.card },
  title: { ...type.h3, color: colors.nearBlack },
})
```

`StyleSheet.create` takes plain objects, so this needs no library and no new dependency —
nativewind/tamagui/unistyles would all mean giving up the pattern rather than centralising
it. The one real limit: a sheet is built once at module load, so anything that must change
at runtime (a theme switch) cannot live in it. Not a constraint today — there is one theme.

Fonts are the other half, and they are the part that is actually missing: design.md
specifies Poppins for headings and Inter for body, and neither is loaded, so every screen
is currently on the system font. `@expo-google-fonts/poppins` + `@expo-google-fonts/inter`
with `useFonts` in the root layout, held behind the same `preventAutoHideAsync()` splash
the session check already needs — one gate, not two.

**Screens already written are not restyled.** They move as they are; the theme is what new
code is built on and what old code is migrated to later, one screen at a time. Doing both
in one pass would bury the navigation change in a diff nobody can read.

## Target

```
app/
  _layout.tsx              AuthProvider + Stack.Protected
  (auth)/sign-in.tsx
  (onboarding)/            local-only progress; resumable later if we want it
    _layout.tsx
    value.tsx  how.tsx  preferences.tsx  location.tsx
  (tabs)/
    _layout.tsx            <Tabs> — Home, My Taste, Rewards, Profile
    (home)/_layout.tsx     index.tsx      swipe feed
                           map.tsx        pushed inside the tab, not a tab
    (taste)/_layout.tsx    index.tsx      "My Taste" — saved + tried, one tab
    (rewards)/_layout.tsx  index.tsx
    (profile)/_layout.tsx  index.tsx
  (modal)/
    _layout.tsx            formSheet defaults for every drawer
    restaurant/[id].tsx
```

New screens get a placeholder and nothing else — literally `This is X page`. Where a
screen already has content it is moved as it is, not tidied.

## Tasks

1. Delete `app/account_new.tsx`
2. `AuthProvider` context; `Stack.Protected` in the root layout; strip the check from
   the 5 screens
3. `(tabs)` group, `<Tabs>` navigator, one Stack per tab, `TabTrigger` icons from
   `@expo/vector-icons`; retire `BottomNavigation`
4. Move `index` and `account` into their tabs as they are; `map` into `(home)` as a
   pushed route — dropping only the `BottomNavigation` import each file no longer needs
5. `(auth)` group; move `auth.tsx` in
6. `(onboarding)` — 4 placeholder screens
7. `(taste)` and `(rewards)` — placeholder screens
8. `(modal)/_layout.tsx` carries the `formSheet` defaults; `restaurant/[id]` drops its
   hand-rolled sheet container and keeps its content
9. Install `@tanstack/react-query` + `zustand`; wire `focusManager` / `onlineManager`
10. `src/theme/` — palette, spacing, type scale; replace the template `Colors`; load
    Poppins + Inter in the root layout
11. Clean-up: dead `backButtonContainer` / `backButtonText` styles, unused `router` imports

`frontend/Matcha/` stays as reference only, not a source of truth.

## Settled

- Map is a route in the home tab, not a tab — design.md's four tabs stand.
- Rewards ships now, as a placeholder tab.
- Tab icons: `@expo/vector-icons` for now.
- Saved + Tried are one tab, "My Taste".
- Onboarding progress is local-only.
