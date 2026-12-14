Matcha iOS app: Swift 6.2 and SwiftUI, targeting iOS 26.2 or later, with Supabase Auth. The backend lives in `../backend` (see its `AGENTS.md`). Follow Apple's Human Interface Guidelines and App Review Guidelines.

## Commands

- Build: `xcodebuild -project Matcha.xcodeproj -scheme Matcha -destination 'platform=iOS Simulator,name=iPhone 17' build -quiet`
- Test: the same command with `test` instead of `build`; one suite with `-only-testing:MatchaTests/<Suite>`.
- Lint: `swiftlint lint --strict --quiet <files>` must pass before every commit.
- Simulator UI automation (tap, swipe, type, read the accessibility tree): the AXe CLI, following the `axe` skill. Prefer `--label`/`--id` selectors over coordinates.
- Sample states: a Debug build takes the launch argument `-sampleScenario <case>` (cases in `Matcha/Shared/Services/SampleScenario.swift`), e.g. `xcrun simctl launch booted <bundle id> -sampleScenario homeEmpty`.
- The XcodeBuildMCP server (`.mcp.json`, pinned) can also build, run, test and screenshot on the simulator. The commands above work without it.
- Designs are in the Matcha Sketch workspace: read them through the `sketch` MCP server (`.mcp.json`), which needs the Sketch Mac app running with its MCP server turned on.
- `Matcha/` and `MatchaTests/` are synced folders: a new file there needs no `project.pbxproj` edit.

## How to work

- State your assumptions before coding. If a request has two readings, or something is unclear, ask instead of picking one.
- Turn the task into a check you can run (a failing test, a build, a screen on the simulator) and finish when it passes.
- Touch only what the task needs and match the surrounding style. Mention unrelated problems; don't fix them in the same change.
- Write the least code that works: no speculative options, abstractions or "for later" scaffolding.
- Do not introduce third-party frameworks without asking first. Avoid UIKit unless requested.

## Swift

- Mark every `@Observable` class `@MainActor`. Assume strict Swift concurrency.
- Prefer modern Foundation API, e.g. `URL.documentsDirectory` and `appending(path:)`.
- Prefer static member lookup, e.g. `.circle` over `Circle()` and `.borderedProminent` over `BorderedProminentButtonStyle()`.
- Filter text from user input with `localizedStandardContains()`, not `contains()`.
- Avoid force unwraps and `try!` unless the failure is unrecoverable.

## SwiftUI

- Split views into new `View` structs, not computed properties.
- Put view logic in an `@Observable` view model so it can be tested.
- Navigate with `NavigationStack` and `navigationDestination(for:)`.
- A button with an image always has text too: `Button("Add", systemImage: "plus", action: add)`.
- Use `fontWeight()` only with a good reason.
- Avoid hard-coded padding and stack spacing unless requested.
- A full-width action uses `.buttonStyle(.matchaPrimary)` (strawberry) or `.buttonStyle(.matchaSecondary)`. A `Button(role: .destructive)` turns the primary face red.
- Never disable a button because input is missing or invalid (an empty name, a short code, a malformed email). Keep it enabled; on tap, validate and show the error inline. Disable only when the action can't run: locked, unavailable (a fully booked slot, nothing to rewind) or already in progress.
- A one-off large button puts its background inside the label, so the whole area is tappable:

```swift
// ❌ Only the text is tappable
Button("Sign Out", action: onSignOut)
    .frame(maxWidth: .infinity, minHeight: 56)
    .background(.v2Primary)

// ✅ The whole background is tappable
Button {
    onSignOut()
} label: {
    Text("Sign Out")
        .font(.headline)
        .foregroundStyle(.v2On)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(.v2Primary)
        .clipShape(.rect(cornerRadius: 20))
}
```

### Enforced by SwiftLint

`.swiftlint.yml` rejects these, so build with the alternative from the start: `foregroundColor` (use `foregroundStyle`), `cornerRadius()` (use `clipShape(.rect(cornerRadius:))`), `ObservableObject`, `DispatchQueue`, `onTapGesture` (use `Button` unless you need the tap location or count), `NavigationView`, `NavigationLink(destination:)`, `tabItem` (use `Tab`), the one-parameter `onChange`, `Task.sleep(nanoseconds:)`, `UIScreen.main`, `String(format:)` (use `format:` styles), `replacingOccurrences` (use `replacing`), `fontWeight(.bold)` (use `bold()`), `.system(size:)` (use Dynamic Type), `showsIndicators: false` (use `.scrollIndicators(.hidden)`), `ForEach(Array(x.enumerated()))` (drop the `Array`), UIKit colours, `UIGraphicsImageRenderer` (use `ImageRenderer`), force unwraps and `@Attribute(.unique)`. It warns on `AnyView` and `GeometryReader` (prefer `containerRelativeFrame()` or `visualEffect()`).

## SwiftData

The app doesn't use SwiftData yet. When it does, it syncs through CloudKit, so every model property has a default value or is optional, and every relationship is optional.

## Project structure

- Feature code goes in `Matcha/<Feature>/`. Code two features use goes in `Matcha/Shared/`, and the app entry point and tabs in `Matcha/App/`.
- One type per file.
- Services hold business logic and network calls; view models and views stay thin.
- Auth goes through the `Authenticator` protocol (`Matcha/Shared/Services/Authenticator.swift`): `AuthService` talks to Supabase, and tests pass `MatchaTests/FakeAuthenticator.swift`.
- Restaurants, bookings, rewards, visits and the profile are simulated from `Matcha/Shared/Services/SampleData.swift` until the backend serves them; `SampleScenario` picks which state they show.
- Never commit secrets such as API keys.
- Comments follow the `code-comments` skill.

## Testing

The default is no test. You show that a change works by running it (a build, a screen on the simulator) and saying what you ran.

When to write a test:
- The logic can't be checked by reading it, because several inputs or ordered steps interact. Examples: the swipe, undo and rewind deck, opening hours across midnight, the guest-to-account auth retry.
- A validator guards untrusted input and would fail silently. Examples: the email check, the six-digit code filter.
- External data is parsed with fallbacks. Examples: API responses decoded with defaults, Supabase error codes, the answer iOS gives to a permission request.
- You're fixing a bug a test can reach. The test checks the rule the bug broke and fails before the fix.

When not to write one:
- Narrow one-off edge cases.
- Checks on copy or markup, including localized strings.
- Tests where a mock is the main thing being checked: `SampleData`, `SampleScenario` and `FakeAuthenticator` behaviour, or a service that only returns sample values.
- Duplicates of an existing test.
- Screen render tests.
- Checks the type checker already covers, such as default values and one-line assignments.

How to write one:
- Use Swift Testing (not XCTest) in `MatchaTests/`, in the file for the type it covers. Write UI tests only when a unit test is not possible.
- Write the smallest test that fails if the logic breaks.
- Name the line the test protects and check that breaking it makes the test fail. If the test still passes with its line broken, rewrite it or delete it. A task cancelled before it starts, for example, never reaches the code after its first `await`.
- Keep tests isolated: pass a fresh `UserDefaults(suiteName:)`, `usesBackend: false` and fakes. Never touch `UserDefaults.standard`, `LocationService.shared` or a service's static state.

Flaky tests: never skip them, retry them, add a sleep or raise the timeout. Find the root cause. If you can't, delete the test and write down why in the commit and in Linear.

## Localization

Every user-facing string is in `Matcha/Localizable.xcstrings`, for every language the app ships. Follow the `localization` skill: collect each string with a comment giving its context, then translate it using that comment. When code or copy is removed or changed, remove or update its strings in the same change.
