---
name: localization
description: Adds, changes or removes user-facing strings in the Matcha iOS app's String Catalog (Matcha/Localizable.xcstrings), with translator context for every entry, across every language the app ships. Use when a change adds or edits UI copy, touches a Text, Button, Label or other LocalizedStringKey, a String(localized:), an accessibility label, edits Localizable.xcstrings, adds a language, or removes code whose strings must go too.
---

# Localization

## Setup

- **Catalog**: `Matcha/Localizable.xcstrings` (Xcode String Catalog, JSON). Source language `en`.
- **Shipped languages**: whatever has `localizations` in the catalog. Check before translating:
  `python3 -c "import json;d=json.load(open('Matcha/Localizable.xcstrings'));print(sorted({l for s in d['strings'].values() for l in s.get('localizations',{})}))"`
  Today that is English only; the steps below still collect context so a new language can be added cleanly.
- Xcode extracts strings into the catalog on build. The key is the English source text.

## Writing localizable strings

- SwiftUI literals are already localized: `Text("Save")`, `Button("Save", action: save)`, `Label("Saved", systemImage: "heart")`, `.navigationTitle("Saved")`, `.accessibilityLabel("Close")`.
- A string built outside a view uses `String(localized: "Saved eats", comment: "Saved tab title")`. A view model or service that hands copy to a view returns `LocalizedStringResource` or `String(localized:)`, never a raw `String` literal the view passes to `Text(verbatim:)`.
- Interpolate, don't concatenate: `Text("\(count) eats saved")`, so translators see the whole sentence and plurals can vary. Add plural variants in the catalog when the count matters.
- Strings that must never be translated (brand name, debug output) use `Text(verbatim:)`.
- Format numbers, dates and currency with `format:` (`Text(price, format: .currency(code: "EUR"))`), never by hand.

## The two steps (from AGENTS.md)

1. **Collect with context.** For every new or changed string, write a `comment:` that says where it shows and what it means: the screen, the control, what a placeholder holds, the length limit if any. `Text("Skip", comment: "Onboarding: button that skips the tutorial")`. The comment lands in the catalog and is the translator's only context. An existing entry whose meaning changed gets its comment updated.
2. **Translate with that context.** For each shipped language other than `en`, add the translation in `Localizable.xcstrings` using the entry's comment to choose meaning and tone; mark it `translated`. Keep placeholders (`%@`, `%lld`) and their order valid for the language.

## Removing or changing copy

- When code that used a string is deleted or its text changes, the old key goes stale. Remove stale entries (Xcode marks them `"extractionState" : "stale"`) from the catalog in the same change.
- Changing the English text changes the key: the old translations do not carry over. Move them to the new key when the meaning is the same, and retranslate when it is not.

## Adding a language

Add it in the project's Localizations (Project › Info), then translate every entry in `Localizable.xcstrings` using its comment, and check the app on the simulator in that language (`xcrun simctl spawn booted defaults write -g AppleLanguages '("<code>")'`, then relaunch). For a right-to-left language, check the layout mirrors correctly.

## Check before shipping

- No user-facing literal reaches the screen through `Text(verbatim:)` or a raw `String`.
- Every new entry has a comment; no stale entries remain.
- Every shipped language has a translation for every new or changed entry.
