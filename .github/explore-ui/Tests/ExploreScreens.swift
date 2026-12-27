// Temporary: walks through Explore for claude/project-thread-3x9td6 and photographs each state.
import XCTest

final class ExploreScreens: XCTestCase {
    private let app = XCUIApplication(bundleIdentifier: "com.joaodibba.matcha12")

    override func setUp() { continueAfterFailure = true }

    private func launch(_ extra: [String] = []) {
        app.launchArguments = ["-sampleScenario", "normal", "-hasCompletedOnboarding", "YES"] + extra
        app.launch()
        app.tabBars.buttons["Explore"].tap()
        _ = app.buttons["Show list"].waitForExistence(timeout: 20)
        sleep(5)
    }

    private func shot(_ name: String) {
        sleep(1)
        let url = URL(fileURLWithPath: "/tmp/explore-shots/\(name).png")
        do { try XCUIScreen.main.screenshot().pngRepresentation.write(to: url) } catch { print("NOTE \(name) \(error)") }
        let handle = ["Show list", "Show map"].map { app.buttons[$0] }.first { $0.exists }
        print("NOTE \(name) handle=\(handle?.label ?? "none") \(handle.map { "\($0.frame)" } ?? "") "
            + "field=\(app.searchFields.firstMatch.exists ? "\(app.searchFields.firstMatch.frame)" : "none") "
            + "value=\(app.searchFields.firstMatch.exists ? "\(app.searchFields.firstMatch.value ?? "")" : "") "
            + "keyboard=\(app.keyboards.firstMatch.exists)")
        fflush(stdout)
    }

    private func drag(_ fromX: Double, _ fromY: Double, _ toX: Double, _ toY: Double, fast: Bool = false) {
        let origin = app.windows.firstMatch.coordinate(withNormalizedOffset: .zero)
        origin.withOffset(CGVector(dx: fromX, dy: fromY)).press(
            forDuration: 0.02,
            thenDragTo: origin.withOffset(CGVector(dx: toX, dy: toY)),
            withVelocity: fast ? .fast : .default,
            thenHoldForDuration: fast ? 0 : 0.1
        )
    }

    private func press(_ label: String) {
        let button = app.buttons[label].firstMatch
        if button.waitForExistence(timeout: 5) { button.tap() } else { XCTFail("no button \(label)") }
    }

    func test1Search() {
        launch()
        app.searchFields.firstMatch.tap()
        app.searchFields.firstMatch.typeText("mitsu")
        sleep(4)
        let matches = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] 'Mitsu'"))
        for match in matches.allElementsBoundByIndex.prefix(6) {
            print("NOTE match \(match.elementType.rawValue) \(match.label) \(match.frame) \(match.isHittable)")
        }
        app.windows.firstMatch.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 130, dy: 215)).tap()
        sleep(5)
        shot("18-place-from-search")
        app.windows.firstMatch.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 38, dy: 90)).tap()
        sleep(4)
        shot("19-back-to-search")
    }

    func test2Sheet() {
        launch()
        drag(130, 580, 130, 300)
        shot("30-raised-from-a-card")
        drag(130, 250, 130, 700)
        shot("31-pulled-down-from-top")
        drag(130, 600, 130, 570)
        shot("32-short-drag")
        drag(340, 580, 60, 580)
        shot("33-sideways")
        drag(130, 420, 130, 250, fast: true)
        shot("34-raised-by-handle-drag")
        drag(130, 156, 130, 500)
        shot("35-lowered-by-handle-drag")
        app.windows.firstMatch.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 130, dy: 580)).tap()
        sleep(4)
        shot("36-card-opens")
    }

    func test3Looks() {
        launch(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"])
        shot("22-large-text")
        app.searchFields.firstMatch.tap()
        shot("23-large-text-search")
    }
}
