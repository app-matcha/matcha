---
name: code-comments
description: Applies this repo's rules for code comments and `///` documentation comments in Swift and SwiftUI code - when a comment earns its place, the NOTE/FIXME marker vocabulary, and stripping dev-time narration before a commit. Use when adding, reviewing or removing code comments or doc comments, auditing a diff for comment noise, or when asked about TODO/FIXME/NOTE markers.
---

# Code comments

## Repo rules

- **Default is no comment.** A comment explains _why_, never _what_. New code earns one only when it captures something the code, the types and the names cannot show. Don't add doc comments to existing code for coverage.
- **The bar:** "Without this comment, would a competent reader make a wrong change?" (reintroduce a bug, break a hidden contract, delete something load-bearing). Being true or interesting is not enough. If it clears the bar, write it in one or two timeless lines; a comment that needs a paragraph belongs in the PR description.
- **Never committed:** exploratory notes (`// trying X`), progress markers (`// next: handle nil`), narration of what the next line does, commented-out code, and rationale for visual or UX choices (that lives in the PR and git history).
- **Before every commit:** list the comments you added with `git diff -U0 | grep -E '^\+\s*//'` (`git diff -U0 origin/develop` for a whole branch), remove every dev-time comment that narrates rather than explains, and convert a surviving investigation note to `// NOTE:` or `// FIXME:` with context a stranger would understand.
- Rename before you comment. A comment that explains a bad name should be a better name.
- Update or delete a comment in the same change as the code it describes. A stale comment is worse than none.
- Leave Xcode's file header (`//  File.swift`, `//  Matcha`) as it is.

## Markers

| Marker      | Use                                                                                                                  |
| ----------- | -------------------------------------------------------------------------------------------------------------------- |
| `// NOTE:`  | The default. A non-obvious fact or decision a reader must know.                                                      |
| `// FIXME:` | A known defect left in on purpose. SwiftLint's `todo` rule warns on it, and `--strict` fails, so it needs `// swiftlint:disable:next todo` with a reason. Rare. |

Don't write `// TODO:` (same `todo` rule; track planned work in an issue), and don't introduce `HACK`, `SECURITY` or `PERF` tags. `// MARK: -` is fine for grouping a long type.

## Rewriting a dev-time comment

Keep the conclusion, drop the journey. (The examples in this skill are illustrative, not real repo symbols.)

```swift
// Dev-time: the journey
// tried resetting the deck in onAppear but it reshuffled after every sheet

// Persistent: the decision a future reader needs
// NOTE: reset in task(id:), not onAppear; onAppear fires again when a sheet dismisses
```

```swift
// Dev-time: a reminder to yourself
// not sure this handles a closed restaurant

// Either fix it and delete the comment, or, if it ships as a known defect:
// swiftlint:disable:next todo
// FIXME: a closed restaurant still shows in the deck until the next refresh
```

## Doc comments

Use `///` on a type or member only when it says something the signature cannot: a unit, an allowed range, a side effect, a thrown error condition, an actor or threading contract. Never restate the name and types.

```swift
/// Returns after the server confirms the save, not when the request is sent;
/// a retry can resend the same request.
func save(_ eat: Eat) async throws -> Eat
```

Document a closed set of values on the enum itself, not on every case:

```swift
/// `redeemed` and `expired` are terminal: a reward in either is never shown again.
enum RewardStatus: String, Codable {
    case available, redeemed, expired
}
```

Skip member-by-member doc comments on properties whose names already say it. Explain a magic number where it is defined.
