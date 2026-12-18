Matcha iOS app: Swift 6.2 and SwiftUI, targeting iOS 26.2 or later, with Supabase Auth. The backend lives in `../backend` (see its `AGENTS.md`). Follow Apple's Human Interface Guidelines and App Review Guidelines.

## Commands

- Build: `xcodebuild -project Matcha.xcodeproj -scheme Matcha -destination 'platform=iOS Simulator,name=iPhone 17' -skipPackagePluginValidation build -quiet`. Warnings are errors (`SWIFT_TREAT_WARNINGS_AS_ERRORS`), and the upcoming features `ExistentialAny` and `InternalImportsByDefault` are on, so write `any Protocol` and import what a file uses.
- Test: the same command with `test` instead of `build`; one suite with `-only-testing:MatchaTests/<Suite>`.
- Format: `swift format --in-place --recursive Matcha MatchaTests` (Xcode 16 or later ships it), then `swift format lint --strict --recursive Matcha MatchaTests` must pass. The style is in `.swift-format`.
- Lint: `swiftlint lint --strict --quiet <files>` must pass before every commit. Most opt-in rules are on; `.swiftlint.yml` says which are off and why. Xcode also runs SwiftLint through the SwiftLintPlugins build-tool plugin (pinned to 0.65.1), and CI runs `swiftlint analyze --strict` on the build log. Never add `swiftlint:disable`: fix the code instead.
- Simulator UI automation (tap, swipe, type, read the accessibility tree): the AXe CLI, following the `axe` skill. Prefer `--label`/`--id` selectors over coordinates.
- Sample states: a Debug build takes the launch argument `-sampleScenario <case>` (cases in `Matcha/Sample/SampleScenario.swift`), e.g. `xcrun simctl launch booted <bundle id> -sampleScenario homeEmpty`. Without it the app talks to the backend; a Debug build takes `-backendURL <url>` to pick another one.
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
- Size padding, stack spacing and corner radii with the tokens in `Matcha/Shared/CGFloat+Layout.swift` (`.space100`…`.space1200`, `.radius050`…`.radius600`, `.minimumTapTarget`, `.screenMargin`); SwiftLint rejects a number literal there.
- Colours live in `Assets.xcassets` and are used as `Color(.name)`; SwiftLint rejects `Color(red:…)`, `Color(white:…)` and `Color(hue:…)`.
- Show a short-lived message with the `.toast(item:)` or `.toast(isPresented:)` modifier (`Shared/Components/ToastModifier.swift`).
- A preview's callback that should do nothing passes `NoAction.run`, not an empty closure.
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

`.swiftlint.yml` rejects these, so build with the alternative from the start: `@unchecked Sendable`, `nonisolated(unsafe)` and `@preconcurrency` (make the type really safe instead), `foregroundColor` (use `foregroundStyle`), `cornerRadius()` (use `clipShape(.rect(cornerRadius:))`), `ObservableObject`, `DispatchQueue`, `onTapGesture` (use `Button` unless you need the tap location or count), `NavigationView`, `NavigationLink(destination:)`, `tabItem` (use `Tab`), the one-parameter `onChange`, `Task.sleep(nanoseconds:)`, `UIScreen.main`, `String(format:)` (use `format:` styles), `replacingOccurrences` (use `replacing`), `fontWeight(.bold)` (use `bold()`), `.system(size:)` (use Dynamic Type), `showsIndicators: false` (use `.scrollIndicators(.hidden)`), `ForEach(Array(x.enumerated()))` (drop the `Array`), UIKit colours, `UIGraphicsImageRenderer` (use `ImageRenderer`), force unwraps and `@Attribute(.unique)`. It warns on `AnyView` and `GeometryReader` (prefer `containerRelativeFrame()` or `visualEffect()`).

## SwiftData

The app doesn't use SwiftData yet. When it does, it syncs through CloudKit, so every model property has a default value or is optional, and every relationship is optional.

## Project structure

- Feature code goes in `Matcha/<Feature>/`. Code two features use goes in `Matcha/Shared/`, and the app entry point and tabs in `Matcha/App/`.
- One type per file.
- Services hold business logic and network calls; view models and views stay thin. Each service is a protocol (`RestaurantService`, `ListsService`, `ProfileService`, `InteractionsService`, `Authenticator`) with a `Live…` implementation that calls the backend through `APIClient` and the typed endpoints in `Matcha/Shared/Networking/API.swift`.
- `MatchaApp` builds every service once, in `AppServices.live(backendURL:defaults:)`, and hands them down; there are no singletons or global state, and no code checks whether it runs in a test or a preview.
- Writes to the backend (swipes, saves) go through `InteractionQueue`, which sends them one at a time and retries with backoff until the server accepts or rejects them.
- An error is either shown to the person or logged with `Logger`; never drop one with `try?` or an empty `catch`.
- Sample data and the `Sample…` services live in `Matcha/Sample/` and compile only in Debug (`#if DEBUG`), for previews and `-sampleScenario`; Release builds leave the sample JSON out.
- Auth goes through the `Authenticator` protocol (`Matcha/Shared/Services/Authenticator.swift`): `AuthService` talks to Supabase, and tests pass `MatchaTests/Support/FakeAuthenticator.swift`.
- Never commit secrets such as API keys.
- Comments follow the `code-comments` skill.

## Testing

- Unit-test view models and services with Swift Testing (not XCTest) in `MatchaTests/`.
- Test a live service against `MatchaTests/Support/StubServer.swift`, which answers its requests through a `URLProtocol`, and assert the exact error it throws. View model tests use `TestServices` (the sample services, with no delay).
- Write UI tests only when a unit test is not possible.

## Localization

Every user-facing string is in `Matcha/Localizable.xcstrings`, for every language the app ships. Follow the `localization` skill: collect each string with a comment giving its context, then translate it using that comment. When code or copy is removed or changed, remove or update its strings in the same change.
