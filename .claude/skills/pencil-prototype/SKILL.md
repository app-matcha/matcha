---
name: pencil-prototype
description: Turn Pencil (pen.dev) screens into a clickable, animated prototype (page transitions, sheets, layer animations, Reduce Motion) and hand the motion off to SwiftUI with matching springs. Use when asked to prototype a flow, add transitions or animations between Pencil screens, make a design clickable, show a flow on the canvas, or translate prototype motion into SwiftUI.
---

# Pencil → prototype → SwiftUI

Pencil has no prototyping. The `.pen` schema has no links, interactions,
transitions or Smart Animate. So the prototype lives next to the design:

```
matcha.pen ──Export html-css──▶ design/prototype/screens/<screen>.html
                                      │
flows/app.js   one graph of every screen state: hotspots, transitions, layer animations
flows/walks.js scripted walkthroughs that check.html taps through
motion-tokens.js springs written the SwiftUI way
                                      │
runtime.js + Motion ──▶ serve.py → http://127.0.0.1:4173 ──▶ browser node on the canvas
                                      │
                         SwiftUI uses the same tokens
```

Everything is in `design/prototype/` (gitignored, like `matcha.pen`). The app
is **one graph**. Each key flow on the canvas (05 · Flows & interactions →
Key flows A–F) and each guest sign-in gate is a *start* in `app.starts`, so
tab bars and shared screens work everywhere. The prototype is shown live in
**05 · Flows & interactions → Prototypes**.

## What Pencil can and can't do (verified 2026-10)

| Pencil has | Use it for |
|---|---|
| `Export(ids, "html-css", path, {includeHtmlScaffold:false, includeLayerIds:true})` | Prototype screens. You get inline styles, `data-pencil-name` and `data-pencil-id` on every layer, icons as inline SVG and Google Fonts. Variables are resolved to hex. |
| `Export(ids, "html-tailwind", path)` | The same with Tailwind classes via the Play CDN. Use it only for web handoff. |
| `Export(ids, "png" \| "webp" \| "pdf", dir)` | Static images (2x by default) for docs and reviews. |
| `browser` nodes (`url`, `width`, `height`) | Showing the running prototype on the canvas. You can drive it with the `browser` tool and `nodeId`. |
| Shaders with `@time` / `@mouse` | Animating pixels inside one node, such as shimmer or glass. They can't move between screens. |
| `script` nodes | Static generated layers. No time, no events. |

What Pencil doesn't have: prototype links, transitions, timelines, keyframes
or interactive component states. Specs for those stay as docs on the canvas
(the Interactions table, keyframe strips) and as `motion-tokens.js`.

## Workflow

### 1. Get the screens ready in Pencil

- Use one Pencil frame per *state*, not per page. For a sheet over Home,
  compose the sheet, scrim and Home in one frame (like `v2 · Account prompt ·
  first save`).
- **Layer names are the API.** Hotspots and animations find layers by
  `data-pencil-name`. Give tappable things a name that says what they do,
  and rename instances when their label changes. Don't leave generic names
  like `Primary` or `Secondary`; rename them to `Continue`, `Book a table`,
  `Keep swiping`. If a name repeats in a screen, the innermost match under
  the tap wins. Use `#id` for anything ambiguous.
- Layers that animate on their own (Sheet, Scrim, Dialog, Amount) need their
  own named node.

### 2. Export

Export every screen under **04 · Screens**, named after the screen (minus
`v2 · `, slugified). Run this through `execute`:

```js
const slug = s => s.replace("v2 · ", "").toLowerCase().replace(/[’']/g, "").replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "")
Get("kGDeK", (n, c) => {
  if (n.type === "frame" && (n.name || "").startsWith("v2 · ")) {
    Export([n.id], "html-css", `/Users/dibba/matcha/matcha/design/prototype/screens/${slug(n.name)}.html`,
      { includeHtmlScaffold: false, includeLayerIds: true })
    c.skipChildren()
  }
})
```

After a design change, re-export, then run `check.html`. The HTML files are
build output, so never hand-edit them. If you rename a screen, rename its key
in `app.js` too.

### 3. Add it to the graph

Add screens to `flows/app.js`. A key is the export's file name. Add `file` to
reuse an export as another state.

```js
"home-guest": {
  file: "account-prompt-first-save", hide: ["Scrim", "Sheet"],   // same export, different state
  links: { Save: { to: "prompt-save", via: "overlay" }, ...guestTabs },
},
"prompt-save": {
  file: "account-prompt-first-save",
  enter: sheetIn,                                                 // layer animations on appear, reversed on back
  links: { "Not now": "back", Scrim: "back", "Continue with email": { to: "save-email", via: "push" } },
},
launch: { after: { ms: 1400, ...root("welcome") } },            // timed, like Figma's "after delay"
```

| `via` | Plays | SwiftUI |
|---|---|---|
| `push` | The new screen slides in from the right and the old one shifts left by 30%. `back` reverses it. | `NavigationStack` (system) |
| `overlay` | The screen goes on top instantly, then its `enter` layers animate. `back` reverses them. Use it only when the screen's base matches the one below. | `.sheet` / `.alert` / custom overlay |
| `cover` | The whole screen slides up. `back` slides it down. | `.fullScreenCover` |
| `replace` | Instant swap in the same slot, so `back` still reverses the original transition. Only `keyframes` effects replay. | State change in `withAnimation` |
| `fade` | Cross-fade, then `enter` plays. Use it when the base changes under a sheet. | `.transition(.opacity)` |

- Links take `reset: true` to clear the stack (signing in, finishing a
  booking, switching tabs). `root(to, via)` is shorthand for that.
- `after: { ms, to, via }` fires on its own (Launch, Loading, auto-reopen).
- `enter` steps take `from` (values that animate back to rest; `"100%"` on
  `x`/`y` means the layer's own size) or `keyframes`, plus a `token` and an
  optional `delay`.
- The helpers at the top of `app.js` cover the repeated pieces: `sheetIn`,
  `dialogIn`, `popIn(layer)`, `tabs()`, `guestTabs`, and
  `auth(prefix, success)` (the email → code → wrong-code chain).
- Add a start in `app.starts` for every new flow, and a walkthrough in
  `flows/walks.js` that taps through it.

### 4. Motion tokens

`motion-tokens.js` defines springs SwiftUI's way, `spring(duration, bounce)`,
and turns them into the exact physics SwiftUI uses:

```
stiffness = (2π / duration)²    damping = (1 − bounce) · 4π / duration    mass = 1
```

This was checked against SwiftUI's `Spring` on iOS 26. Values matched to
float precision for bounce 0, 0.15 and 0.3. Each token also stores the
`swift` line the app should use, and the prototype's caption shows it while
the transition plays.

When you add a token, also add it to **Motion & Haptics** in `design.md`.
Keep bounce ≥ 0.

### 5. Run and check

```bash
python3 /Users/dibba/matcha/matcha/design/prototype/serve.py   # no-cache server on 127.0.0.1:4173
```

- `http://127.0.0.1:4173/?start=<screen key>` opens the player. The toolbar
  has a picker with every start, Restart, Reduce Motion (it follows the OS
  setting by default and makes every transform a 200 ms cross-fade), and
  Show hotspots. Tapping a spot with no link flashes the hotspots, like in
  Figma.
- `http://127.0.0.1:4173/check.html` checks every screen, hotspot, hidden
  layer, animated layer and link target against the exports, then taps
  through every walkthrough in `walks.js` with real transitions. Both
  results must say OK. It takes about a minute. In Pencil's `browser` tool, a
  `cdp` call that waits longer than 30 s times out, so read
  `window.__check` once it's done instead of awaiting it.

### 6. Put it on the canvas

The `browser` node in **05 · Flows & interactions → Prototypes** points at
`http://127.0.0.1:4173/?start=…`. The server has to be running, or the node
is blank.

### 7. Hand off to SwiftUI

The prototype shows intent and timing. The app should use native APIs, not
recreate the web versions.

| Prototype | SwiftUI |
|---|---|
| `push` | `NavigationStack` / `navigationDestination`. Keep the system transition. The token only approximates it. |
| `overlay` + Sheet/Scrim | `.sheet` + `presentationDetents`. The system draws the scrim. |
| `overlay` + Dialog | `.confirmationDialog` / `.alert`, or a custom overlay using the `dialog` token |
| `cover` | `.fullScreenCover` |
| `replace` | Change state inside `withAnimation(token)`, then `.transition(...)` on the views that change. |
| `fade` | `.transition(.opacity)` / `.animation(.easeInOut(duration: 0.2))` |
| `reset` | Replace the `NavigationStack` path or switch the root view |
| `after` | `.task { try? await Task.sleep(...) }`, or a real loading state |
| `enter` with `from` | `.transition(.move(edge:))`, `.scale`, `.opacity`, or `matchedGeometryEffect` for shared elements |
| `enter` with `keyframes` | `keyframeAnimator` (iOS 17+) |
| `spring(d, b)` token | `.spring(duration: d, bounce: b)`. The values are the same, as written. |
| Reduce Motion | `@Environment(\.accessibilityReduceMotion)` → `.easeInOut(duration: 0.2)` cross-fade |

## Gotchas

- **Exporting a child exports its parent.** Exporting an absolutely
  positioned node (the Sheet inside a screen) gives you the whole screen.
  Export the composed screen and animate the layer inside it.
- **Overlay bases must match.** If the base under a sheet differs from the
  screen you came from (signed-in vs guest counters), it jumps. Reuse the
  export with `file` + `hide`, use `fade`, or fix the design.
- **Motion's `visualDuration` is not SwiftUI's `duration`.** Motion
  multiplies the period by 1.2, so the same number feels faster. Its
  `bounce` → damping-ratio mapping does match SwiftUI. Always use
  `spring()`, which passes physics values, never
  `{ visualDuration, bounce }`.
- **Negative bounce differs.** SwiftUI rescales stiffness for it, so avoid it.
- **Drag isn't in vanilla Motion**; it's in `motion/react` only. For the
  swipe deck, use pointer events plus `animate` with velocity, or prototype
  the gesture in SwiftUI. That's usually better for signature gestures.
- **Canvas browser nodes never advance WAAPI.** Motion's element animations
  (`animate(el, …)`) use the Web Animations API for opacity and springs, and
  they freeze inside a Pencil browser node; the sidebar browser is fine.
  `runtime.js` therefore drives everything through `play()`: Motion animates
  a 0 → 1 value with the token's spring or tween, and `play()` writes
  opacity and transform. Don't call `animate(el, …)` directly.
- **Use `serve.py`, not `python -m http.server`.** Pencil's browser caches
  modules and can't disable its cache, so stale `runtime.js` or `app.js`
  survive reloads otherwise. Screens also load with `fetch`, so `file://`
  won't work.
- **`TakeScreenshot` can't render browser nodes.** Use the `browser` tool's
  `return-screenshot` with `nodeId`.
- **Exported HTML has hex colours, not tokens.** It's a prototype, not a
  source for SwiftUI styles. Use `design.md` and the asset catalog.
- **Local image fills** (`./foo.png`) are relative to the export. Check them
  after exporting outside `design/`.
- Motion is loaded from `cdn.jsdelivr.net/npm/motion@14.2.0/+esm`, so the
  prototype needs a network connection. Pin the version when you upgrade.
