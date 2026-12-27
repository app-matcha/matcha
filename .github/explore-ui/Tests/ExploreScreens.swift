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
        let labels = app.staticTexts.allElementsBoundByIndex.prefix(14).map(\.label).joined(separator: " | ")
        print("NOTE \(name) handle=\(handle?.label ?? "none") \(handle.map { "\($0.frame)" } ?? "") "
            + "field=\(app.searchFields.firstMatch.exists ? "\(app.searchFields.firstMatch.frame)" : "none") "
            + "value=\(app.searchFields.firstMatch.exists ? "\(app.searchFields.firstMatch.value ?? "")" : "") "
            + "keyboard=\(app.keyboards.firstMatch.exists) texts=\(labels)")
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

    func test1Sheet() {
        launch()
        shot("01-resting")
        drag(340, 580, 60, 580)
        shot("02-shelf-sideways")
        drag(200, 600, 200, 200)
        shot("03-raised")
        drag(200, 650, 200, 350)
        shot("04-raised-scrolled")
        press("Show map")
        shot("05-lowered-by-handle")
        drag(200, 600, 200, 560)
        shot("06-short-drag-stays")
        drag(200, 600, 200, 520, fast: true)
        shot("07-flicked-up")
        drag(200, 300, 200, 750)
        shot("08-pulled-down")
        press("Show list")
        shot("09-raised-by-handle")
        press("Show map")
        drag(200, 250, 120, 320)
        shot("10-map-panned")
    }

    func test2Search() {
        launch()
        app.searchFields.firstMatch.tap()
        shot("11-search-page")
        app.searchFields.firstMatch.typeText("sea")
        shot("12-suggestions")
        drag(200, 300, 200, 700)
        shot("13-suggestions-keyboard-lowered")
        press("Close")
        shot("14-search-closed")
        app.searchFields.firstMatch.tap()
        app.searchFields.firstMatch.typeText("seafood\n")
        sleep(2)
        shot("15-results")
        app.searchFields.firstMatch.tap()
        shot("16-results-field-tapped")
        press("Close")
        shot("17-results-cleared")
        app.searchFields.firstMatch.tap()
        app.searchFields.firstMatch.typeText("mitsu")
        sleep(1)
        let place = app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] 'Mitsu'")).firstMatch
        if place.waitForExistence(timeout: 3) { place.tap() } else { XCTFail("no Mitsu suggestion") }
        sleep(2)
        shot("18-place-from-search")
        app.navigationBars.buttons.firstMatch.tap()
        sleep(1)
        shot("19-back-to-search")
    }

    func test3Looks() {
        XCUIDevice.shared.appearance = .dark
        launch()
        drag(200, 600, 200, 200)
        shot("20-dark-raised")
        press("Show map")
        app.searchFields.firstMatch.tap()
        shot("21-dark-search")
        XCUIDevice.shared.appearance = .light
        launch(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"])
        shot("22-large-text")
        app.searchFields.firstMatch.tap()
        shot("23-large-text-search")
    }
}
