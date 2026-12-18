# Matcha for iOS

The native SwiftUI version of Matcha, the swipe-to-decide restaurant app. It runs
on iOS 26.2 and later, built with Swift 6 and SwiftUI, and signs people in with
Supabase Auth.

## Prerequisites

- **Xcode 26** with an iOS 26 simulator
- **SwiftLint**: `brew install swiftlint` for the command line. Xcode runs it on every build
  through the [SwiftLintPlugins](https://github.com/SimplyDanny/SwiftLintPlugins) build-tool
  plugin, pinned to 0.65.1; trust the plugin when Xcode asks, or pass
  `-skipPackagePluginValidation` to `xcodebuild`. Every commit needs `--strict` to pass.
- **swift-format** comes with Xcode 16 and later, as `swift format`. The style is in
  [`.swift-format`](.swift-format).
- **AXe** (optional, for simulator automation): `brew install cameroncooke/axe/axe`
- **[Sketch](https://www.sketch.com)** (optional), to open the designs in the Matcha workspace
  and give agents the `sketch` MCP server

## Running

Open `Matcha.xcodeproj` and run the `Matcha` scheme, or from this folder:

```bash
xcodebuild -project Matcha.xcodeproj -scheme Matcha \
  -destination 'platform=iOS Simulator,name=iPhone 17' -skipPackagePluginValidation build -quiet
```

The app talks to the backend in `Constants.backendURL`. A Debug build can point at another
one with the launch argument `-backendURL <url>`, or run on sample data with
`-sampleScenario <case>` (see `Matcha/Sample/SampleScenario.swift`). The scheme's test action
passes `-sampleScenario normal`, so the app the tests launch in never reaches the network.

## Checks

```bash
# unit tests (Swift Testing)
xcodebuild -project Matcha.xcodeproj -scheme Matcha \
  -destination 'platform=iOS Simulator,name=iPhone 17' -skipPackagePluginValidation test -quiet

swift format --in-place --recursive Matcha MatchaTests      # format
swift format lint --strict --recursive Matcha MatchaTests   # what CI checks
swiftlint lint --strict --quiet
```

Warnings fail the build. CI runs all three on every pull request that changes `frontend/`, via
[`.github/workflows/ios.yaml`](../.github/workflows/ios.yaml). Run them before you push, so a
failure doesn't cost a CI round. The iPhone build job also runs `swiftlint analyze --strict` on
its build log, for the rules that need the compiler, such as unused imports and declarations.

On a pull request, CI runs the unit tests as a Mac Catalyst app, because a cold simulator takes
4 to 5 minutes to boot, and compiles the app for the iPhone in a second job. So the code has to
compile for Mac Catalyst too: wrap an iPhone-only API in `#if !targetEnvironment(macCatalyst)`.
The tests run on a simulator after each merge to `develop`.

## Project layout

| Path                        | What it is                                       |
| --------------------------- | ------------------------------------------------ |
| `Matcha/App/`               | Entry point and tabs                             |
| `Matcha/<Feature>/`         | One folder per feature: `Account`, `Badges`, `Explore`, `Home`, `Onboarding`, `Profile`, `Restaurant`, `Saved` |
| `Matcha/Shared/`            | Views, models and services used by more than one feature; `Networking/` holds the API client, endpoints and response types |
| `Matcha/Sample/`            | Sample data and services, compiled only in Debug |
| `Matcha/Assets.xcassets`    | Colours, images and the app icon |
| `Matcha/Localizable.xcstrings` | Every user-facing string, with translator comments |
| `MatchaTests/`              | Unit tests for view models and services; `Support/` has the stub server and fakes |

`Matcha/` and `MatchaTests/` are synced folders: Xcode picks up a new file
without a `project.pbxproj` change.

## Conventions

The code rules live in [`AGENTS.md`](AGENTS.md): one type per file, logic in
`@Observable` view models, Dynamic Type, localized copy and the rest.
[`.swiftlint.yml`](.swiftlint.yml) enforces the ones a pattern can catch, such
as `foregroundStyle` over `foregroundColor`, no `DispatchQueue`, spacing and radius
tokens instead of number literals, and no `@unchecked Sendable`.

## Working with coding agents

[`AGENTS.md`](AGENTS.md) is the single instruction file. Claude Code reads it
through the `CLAUDE.md` symlink, and Codex and Cursor read it directly.

| Path                  | What it is                                                     |
| --------------------- | -------------------------------------------------------------- |
| `.agents/skills/`     | Skills, shared by every agent (`.claude/skills` links here)    |
| `.claude/agents/`     | Subagent roles: architect, builder, reviewers, skeptic, qa, …  |
| `.claude/workflows/`  | The multi-agent runs behind `/implement`, `/fix`, `/refactor` and `/review` |
| `.claude/hooks/`      | A guard that blocks reading `.env` files and skipping git hooks |
| `.codex/`             | Codex agents (pointing at `.claude/agents/`), hooks and MCP config |
| `.mcp.json`           | MCP servers: XcodeBuildMCP (pinned) for the simulator, `sketch` for the designs |

Start a workflow with its slash command: `/implement`, `/fix`, `/refactor` or
`/review`. They don't trigger on their own, because each one runs several
agents. The rule skills (`code-comments`, `localization`, `pr-description`,
`axe`, `supabase`) load when a task needs them.

Each project skill has test prompts in `evals/`. When you change a skill, run
them with the `skill-creator` skill.
