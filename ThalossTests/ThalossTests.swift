import XCTest

@testable import Thaloss

@MainActor final class ThalossTests: XCTestCase {
  var store: DemoStore!
  var defaults: UserDefaults!
  override func setUp() {
    defaults = UserDefaults(suiteName: "thaloss-tests-\(UUID().uuidString)")!
    store = DemoStore(defaults: defaults)
  }
  func testPauseResumeAndOfflineProtection() {
    store.togglePause("A123")
    XCTAssertEqual(store.selected.status, .paused)
    XCTAssertEqual(store.selected.speed, 0)
    store.togglePause("A123")
    XCTAssertEqual(store.selected.status, .active)
    store.setMode(.manual, for: "C789")
    XCTAssertEqual(store.devices.first { $0.id == "C789" }?.status, .offline)
    XCTAssertEqual(store.activeCount, 1)
  }
  func testLanguageAndDeviceNamePersistAcrossLaunches() {
    store.language = "en"
    store.rename("A123", to: "  Lake Guardian  ")
    let relaunched = DemoStore(defaults: defaults)
    XCTAssertEqual(relaunched.language, "en")
    XCTAssertEqual(relaunched.selected.name, "Lake Guardian")
    store.rename("A123", to: "   ")
    XCTAssertEqual(store.selected.name, "Lake Guardian")
  }
  func testOnlyActiveVesselsMoveAndSimulationCanBeFrozen() {
    let original = store.devices
    store.tick()
    XCTAssertNotEqual(store.devices[0].latitude, original[0].latitude)
    XCTAssertEqual(store.devices[1].latitude, original[1].latitude)
    XCTAssertEqual(store.devices[2].latitude, original[2].latitude)
    store.simulationRunning = false
    let frozen = store.devices
    store.tick()
    XCTAssertEqual(frozen, store.devices)
  }
  func testReportUsesSelectedVesselAndMarksEveryRowAsDemo() {
    let csv = CSVReport.make(vessel: store.devices[1], days: 3)
    let rows = csv.split(separator: "\n")
    XCTAssertEqual(rows.count, 4)
    XCTAssertTrue(rows.dropFirst().allSatisfy { $0.hasPrefix("SIMULATED_DEMO,B456,") })
  }
}
