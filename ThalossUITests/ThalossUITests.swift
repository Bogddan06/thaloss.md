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
  func testRussianAndGermanLanguageSelectionPersists() {
    let app = XCUIApplication()
    app.launchArguments = ["-thaloss.language", "ru"]
    app.launch()
    XCTAssertTrue(app.buttons["tab.settings"].waitForExistence(timeout: 10))
    XCTAssertTrue(app.buttons["tab.settings"].label.contains("Настройки"))
    app.buttons["tab.settings"].tap()
    XCTAssertTrue(app.staticTexts["Язык приложения"].exists)
    XCTAssertFalse(app.staticTexts["DEMO"].exists)
    capture("06-settings-russian")
    app.buttons["languagePicker"].tap()
    app.buttons["Deutsch"].tap()
    XCTAssertTrue(app.staticTexts["App-Sprache"].waitForExistence(timeout: 5))
    capture("07-settings-german")
    app.terminate()
    app.launchArguments = []
    app.launch()
    XCTAssertTrue(app.buttons["tab.settings"].waitForExistence(timeout: 10))
    XCTAssertTrue(app.buttons["tab.settings"].label.contains("Einstellungen"))
    app.buttons["tab.settings"].tap()
    XCTAssertTrue(app.staticTexts["App-Sprache"].exists)
  }
  private func capture(_ name: String) {
    let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}
