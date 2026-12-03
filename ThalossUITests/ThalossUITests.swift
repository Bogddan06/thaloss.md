import XCTest

final class ThalossUITests: XCTestCase {
  func testDemoNavigationAndPauseResume() {
    let app = XCUIApplication()
    app.launchArguments = ["-thaloss.language", "ro"]
    app.launch()
    XCTAssertTrue(app.buttons["pauseResume"].waitForExistence(timeout: 10))
    capture("01-overview")
    app.buttons["pauseResume"].tap()
    XCTAssertTrue(app.buttons["pauseResume"].label.contains("Reia"))
    app.buttons["pauseResume"].tap()
    XCTAssertTrue(app.buttons["pauseResume"].label.contains("Pauză"))
    app.buttons["tab.devices"].tap()
    app.buttons["filter.paused"].tap()
    XCTAssertTrue(app.buttons["vessel.B456"].exists)
    XCTAssertFalse(app.buttons["vessel.A123"].exists)
    capture("02-fleet")
    app.buttons["tab.map"].tap()
    XCTAssertTrue(app.buttons["map.vessel.A123"].waitForExistence(timeout: 5))
    capture("03-map")
    app.buttons["tab.reports"].tap()
    XCTAssertTrue(app.segmentedControls["reportMetric"].waitForExistence(timeout: 5))
    capture("04-reports")
    app.buttons["tab.settings"].tap()
    XCTAssertTrue(app.switches["simulationToggle"].exists)
    capture("05-settings")
  }
  private func capture(_ name: String) {
    let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}
