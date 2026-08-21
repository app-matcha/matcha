# App shell and navigation

The decisions that shape `frontend/app/`. Not a plan — the plan is in PR #206 and is done.

## Routes

```
app/
  _layout.tsx              AuthProvider + QueryClientProvider + Stack.Protected
  (auth)/sign-in.tsx
  (onboarding)/            value · how · preferences · location
  (tabs)/
    _layout.tsx            <Tabs> — Home, My Taste, Rewards, Profile
    (home)/                index.tsx  swipe feed
                           map.tsx    pushed inside the tab, not a tab
    (taste)/               saved + tried, one tab
    (rewards)/
    (profile)/
  (modal)/
    _layout.tsx            formSheet defaults for every drawer
    restaurant/[id].tsx
```

**Four tabs, design.md's four.** Saved and Tried are one tab under the working name My
Taste. Rewards shipped as a placeholder rather than being retrofitted — a tab added later
moves every other tab's thumb target.

**Each tab owns a Stack.** A detail screen inside a tab's directory keeps the tab bar up
and keeps that tab's own history; a screen above `(tabs)` hides the bar, which is right for
a modal and wrong for a detail you browse. That is why **Map is a route in the home tab,
not a fifth tab**, and it is what replaced `BottomNavigation` + `router.push` — tab state
stopped living in the URL string and the back stack stopped growing.

**Tabs are `expo-router/unstable-native-tabs`** — a real `UITabBarController` on iOS and a
Material 3 bar on Android, so the bar is the platform's rather than a drawing of one. It is
still marked alpha, and its constraints are all things we can live with: Android caps at 5
tabs (we have 4), every tab renders eagerly with no lazy option, and adding or removing a tab
at runtime remounts the navigator. It has no real web implementation, so web keeps the JS
`<Tabs>` in `_layout.web.tsx` — expo-router picks that up by filename.

**Icons are the platform's own**, not components: SF Symbols on iOS
(`house`/`house.fill`), Material Symbols on Android. `@expo/vector-icons` would put a drawn
image back inside a native tab bar, which is the thing native tabs exist to stop; it stays on
web, where the bar is ours to draw. Only `tintColor` and the label family are set — unselected
colour, height, blur and the iOS 26 glass are the system's, and overriding them is how a
native bar starts looking non-native again.

## Auth

`Stack.Protected` (SDK 53+) in the root layout, held behind `preventAutoHideAsync()` until
the session resolves. `router.replace()` after sign-in — `navigate()` ignores
`initialRouteName`.

One `AuthProvider` calls `getSession()` once and subscribes to `onAuthStateChange`.
**supabase-js stays the source of truth** — it already persists and refreshes the session in
AsyncStorage, so a copy in a store is a second source that can disagree after a background
refresh.

## State

Not either/or. They solve different problems:

| | |
|---|---|
| **TanStack Query** v5 | feed, My Taste list, profile, rewards — anything from FastAPI |
| **Zustand** v5 | onboarding progress, swipe deck position, filters |
| **Neither** | the auth session (above) |

On RN, TanStack Query's `focusManager` must be wired to `AppState` by hand or
refetch-on-foreground never fires. `onlineManager` needs netinfo and is **not wired** —
refetch-on-reconnect does not fire yet. Query persistence and Zustand `persist` are both
skipped; neither is offline-first.

## Sheets

**Drawers you navigate to** live in `(modal)`, and `(modal)/_layout.tsx` carries the sheet
options (`formSheet`, grabber, radius, detents). Every screen in the group inherits them, so
a second drawer is one file exporting its content — no container `View`, no
`justifyContent: 'flex-end'`, no radius, no fake grabber, because the sheet chrome is the
*presentation*, not the screen. A drawer wanting a different height overrides
`sheetAllowedDetents` on its own `Stack.Screen` and touches nothing else. Native, actually
draggable, no new dependency. `presentation: 'formSheet'` is native-only; on web
react-native-screens falls back to a card.

**A peek panel docked over the map** (Apple Maps) is a different mechanism — not a route,
because it has to coexist with the map. That needs `@gorhom/bottom-sheet` (pulls in
reanimated) or TrueSheet. Out of scope until the map is real.

## Design system

`StyleSheet.create` stays. What moved out of it is the **values**, not the styles — a
component keeps its own local sheet and stops holding literals.

```
src/theme/
  colors.ts    the design.md palette, exact hexes
  spacing.ts   4/8/12/16/24 scale, radii, the card shadow
  type.ts      the type scale as ready-made text styles
```

```tsx
const styles = StyleSheet.create({
  card: { borderRadius: radius.lg, backgroundColor: colors.softGray, ...shadow.card },
  title: { ...type.h3, color: colors.nearBlack },
})
```

`StyleSheet.create` takes plain objects, so this needs no library —
nativewind/tamagui/unistyles would mean giving up the pattern rather than centralising it.
The one real limit: a sheet is built once at module load, so anything that must change at
runtime (a theme switch) cannot live in it. There is one theme.

**Weight comes from the family, never from `fontWeight`.** Each face loads under its own
family name (`Poppins_600SemiBold`, `Inter_400Regular`, …), so setting both makes Android
synthesise a weight it already has. Fonts load with `useFonts` behind the same splash gate
the session check uses — one gate, not two.

**Screens written before this are not restyled.** They moved as they were; the theme is what
new code is built on and what old code migrates to later, one screen at a time.
