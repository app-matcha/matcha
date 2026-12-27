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

    private func note(_ name: String) {
        sleep(1)
        let pins = app.buttons.matching(NSPredicate(format: "label == 'Zhanglala' OR label == 'Mitsu'")).count
        print("NOTE \(name) list=\(app.buttons["Show list"].exists) map=\(app.buttons["Show map"].exists) pins=\(pins) "
            + "seeAll=\(app.buttons["See all"].firstMatch.exists)")
        fflush(stdout)
    }

    func test1Drags() {
        launch()
        note("resting")
        drag(130, 418, 130, 200)
        note("handle drag up, default speed")
        drag(130, 156, 130, 400)
        note("handle drag down")
        shot("40-after-handle-drags")
        drag(130, 418, 130, 300, fast: true)
        note("handle flick up")
        drag(130, 156, 130, 260, fast: true)
        note("handle flick down")
        drag(130, 580, 130, 480, fast: true)
        note("card flick up")
        press("Show map")
        note("handle tap down")
        press("Show list")
        note("handle tap up")
        shot("41-raised-by-tap")
        drag(130, 600, 130, 400)
        shot("42-list-scrolled")
        press("Show map")
        drag(340, 580, 60, 580)
        shot("43-sideways")
        app.searchFields.firstMatch.tap()
        note("search open")
        press("Close")
        note("search closed")
        app.windows.firstMatch.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 130, dy: 580)).tap()
        sleep(3)
        shot("44-card-opens")
    }

    func test2Results() {
        launch()
        app.searchFields.firstMatch.tap()
        app.searchFields.firstMatch.typeText("japanese\n")
        sleep(5)
        shot("50-results")
        app.buttons["Clear text"].firstMatch.tap()
        sleep(3)
        shot("51-field-cleared")
    }
}
