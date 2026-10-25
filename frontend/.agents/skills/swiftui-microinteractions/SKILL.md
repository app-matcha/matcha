---
name: swiftui-microinteractions
description: Builds and fixes Matcha's micro-interactions in SwiftUI - press feedback, springs, entrances, transitions, drag gestures with thresholds, haptics timed to animation phases, SF Symbol effects, count-ups and Liquid Glass morphs - following design.md's Motion & Haptics spec. Use when adding or changing any animation, gesture feel or haptic in the app, or when an animation looks wrong.
---

# Micro-interactions

Adapted from [swiftui-microinteractions](https://github.com/iAmVishal16/swiftui-microinteractions) (MIT, see `LICENSE`) for this repo. For the API surface itself, see the `swiftui-animation` skill. CLAUDE.md wins over anything here.

## Matcha's motion rules

`design.md` → **Motion & Haptics** is the spec. Read it before animating anything. The short version:

- **Motion clarifies; it doesn't decorate.** Animate a state change the user caused or needs to notice, and nothing else. No idle loops on real screens.
- **Reduce Motion:** every transform (offset, scale, rotation, tilt) becomes a 200 ms cross-fade. Read `@Environment(\.accessibilityReduceMotion)` and branch, as `SwipeDeck.swift` does.
- **Press:** the face drops by the lip height (4 pt) and the lip collapses in 90 ms `.easeOut`, springing back on release. This is already built. Reuse `.matchaPrimary`, `SecondaryButtonStyle` or `ChipButton`, and copy their `Face` pattern for a new pressable surface. Never scale-on-press with a gesture.
- **Colours come from the `v2*` asset tokens**, never `Color(red:green:blue:)`, `.white.opacity()` or `Color(white:)`. Fonts come from `Font+Matcha.swift`, never `.system(size:)`.
- **Haptics are `.sensoryFeedback(_:trigger:)`**, never `UIImpactFeedbackGenerator`.
- Specific numbers in `design.md` (spring 0.35 s / bounce 0.15, 35 % commit, 800 pt/s flick, 0.6 s count-up) are used verbatim.

## Springs

Use the duration/bounce API: `.spring(duration:bounce:)`, or `.smooth`, `.snappy`, `.bouncy`. Don't use `response:dampingFraction:` in new code.

| Feel | Value |
|---|---|
| Matcha default (card settle, next card) | `.spring(duration: 0.35, bounce: 0.15)` |
| Snappy UI pop | `.snappy` |
| Celebratory pop (mascot, leaf) | `.bouncy` or `.spring(duration: 0.4, bounce: 0.35)` |
| Slow morph (photo → hero) | `.spring(duration: 0.35, bounce: 0)` or `.smooth` |
| Finger-tracking during a drag | `.interactiveSpring` |
| Loader or anything that loops | `.linear(duration:)`. A looping spring jitters |

Bounce comes from the spring, not the transition: `bounce` around 0.3 overshoots, and 0 settles flat.

## Sequencing

- **Multi-step choreography:** `phaseAnimator` or `keyframeAnimator`, not chained delays.
- **One-off steps in an action:** `withAnimation(_:completionCriteria:_:completion:)` or `try await Task.sleep(for:)` inside a `Task`. Never `DispatchQueue`, never `Task.sleep(nanoseconds:)`.
- **Loops (showcase, polling):** a `.task { while !Task.isCancelled { … } }`. It cancels when the view goes away; a `Timer` leaks.

## Entrance and stagger

```swift
@State private var hasAppeared = false

ForEach(items.enumerated(), id: \.element.id) { index, item in
    ItemRow(item: item)
        .opacity(hasAppeared ? 1 : 0)
        .offset(y: hasAppeared || reduceMotion ? 0 : 16)
        .animation(.spring(duration: 0.5, bounce: 0.15).delay(Double(index) * 0.05), value: hasAppeared)
}
.onAppear { hasAppeared = true }
```

- **Never initialise the flag to its destination.** `hasAppeared = true` at init renders the end state with no transition, and a screenshot will falsely show "it works".
- `@State` inside a `.sheet` resets on every presentation, so the entrance replays each time it opens.
- Identify rows by `id`, never `indices`. Index identity rebuilds views on reorder and breaks animations mid-flight.

## Transitions

- `.transition(.scale)` only animates *to* 1.0. For anything the built-ins can't express (entering oversized, wider than tall), write a `ViewModifier` and use `.modifier(active:identity:)`. The surrounding `withAnimation` spring supplies the bounce.
- Use `.asymmetric(insertion:removal:)` when an item enters and leaves differently (save flies up, undo toast drops in).
- **A card leaving a stack is its own overlay.** If the exiting card stays in the same `ForEach` while the index shifts every other card's depth, the two animations fight and stutter. Move it out of the loop with its own state.

## Drag gestures

- **Commit on distance or velocity.** Use `value.predictedEndTranslation` (or `value.velocity`) as well as `translation`, so a short fast flick commits and a long slow drag that comes back doesn't. Matcha's thresholds are 35 % width or 800 pt/s.
- Normalise drag progress by the item's size, not a magic constant, so siblings respond continuously as the finger moves.
- Clamp derived values (rotation, scale, opacity) to a floor and ceiling so far-off items don't flip or invert.
- `.simultaneousGesture` on a row inside a `ScrollView` or `List`, so scrolling still works.
- Avoid `GeometryReader` for sizes: use `onGeometryChange(for:of:action:)`, `containerRelativeFrame` or `visualEffect`.

## Haptics

```swift
.sensoryFeedback(.impact(weight: .light), trigger: commitCount)
.sensoryFeedback(.selection, trigger: rating)
.sensoryFeedback(.success, trigger: hasAppeared)
.sensoryFeedback(trigger: phase) { _, new in new == .settled ? .impact : nil }
```

- **One haptic per meaningful event:** commit, threshold crossed, discrete step, success. None for ambient or looping animations.
- **Gate and re-arm threshold haptics.** Set a flag when the drag crosses the line and clear it when it retreats, so every fresh crossing buzzes once instead of once ever, or every frame.
- **`TimelineView` or frame-driven animation:** don't trigger on the clock, because the body runs 60 times a second. Reduce time to a small `Equatable` phase enum and trigger on that.
- One-shot overscroll or boundary haptic: fire on the first frame past the edge and reset when the next drag begins.

## Numbers and text

- **Count-ups:** `.contentTransition(.numericText(value:))` with `.animation(_, value:)`, formatted with a `format:` style. Never `String(format:)`.
- Keep a currency sign or unit in a separate static `Text`. Only the digits get the transition, or the symbol glitches mid-roll.
- `.contentTransition` fires on an identity change. Key `.id()` to the item's id, not the displayed string, or two items with the same text skip the cross-fade.

## SF Symbol effects

- **Discrete** (fires on a value change): `.symbolEffect(.bounce, value:)`, `.wiggle` for errors.
- **Indefinite** (while a state holds): `.symbolEffect(.pulse | .breathe | .rotate | .variableColor, isActive:)`.
- **Swap:** `.contentTransition(.symbolEffect(.replace))` inside `withAnimation`.
- **`.drawOn` (iOS 26):** `isActive: true` means *hidden*. Name the state `isSymbolHidden`, start it `true` and flip it to `false` to draw. It only plays on a change while visible, never on appear. Use outline symbols (`checkmark`, `heart`). Filled ones have no stroke path and just pop. Never stack `.drawOn` and `.drawOff` on one image.

## Liquid Glass (iOS 26)

- Use real `.glassEffect(.regular)` (`.interactive()` for a control), and `.tint(.v2…)` for a coloured state. Don't fake it with material. Glass only reads over busy content such as a photo, not a flat background.
- **`GlassEffectContainer(spacing:)` is a fusion threshold, not padding.** Elements closer than that blob together even at rest, so keep layout spacing above it.
- No live glass on something being dragged or moving fast: it re-samples and visibly pulses. Use a static `v2` fill there.
- Don't add `.clipShape` on top of `.glassEffect(in:)`, which already clips. Scale the whole container, not a single glass element with an edge anchor, which distorts the edge.

## Performance traps

- Heavy per-item math (trig, `pow`) goes in a plain function that returns a small struct, not inside the `ViewBuilder`. Big ViewBuilder expressions make type-checking blow up and time out Previews.
- No `.random()` inside `Canvas` or a `ViewBuilder`: it changes every frame. Precompute the values, or use a seeded generator and reseed on events.
- Blur a whole `ZStack` once, not each child. `.blur(radius:opaque: true)` on full-bleed images.
- Cross-fade images by toggling the opacity of views that stay in the tree, not by swapping the `Image`.
- A fixed-height `ZStack` holding a tall child: render it only when shown and add `.clipped()`. `opacity(0)` still lays it out.

## Verifying motion

A screenshot proves layout, not motion.

- Record the change with XcodeBuildMCP `record_sim_video`, or capture a **mid-transition** frame, and drive the trigger with AXe (`--label`/`--id`).
- Check once with Reduce Motion on (Settings → Accessibility → Motion on the simulator) to confirm the transform becomes a cross-fade.
- Add a `#Preview` that loops the interaction with `.task` so it can be tuned without navigating the app.
- Any new user-facing string (toast, accessibility label for an animated control) goes in `Localizable.xcstrings` per the `localization` skill.
