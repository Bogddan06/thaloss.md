import Combine
import CoreLocation
import SwiftUI

enum DeviceStatus: String, Codable, CaseIterable {
  case active, paused, offline
  var color: Color { self == .active ? Brand.forest : self == .paused ? Brand.amber : Brand.muted }
  var symbol: String {
    self == .active ? "arrow.up.right" : self == .paused ? "pause.fill" : "wifi.slash"
  }
  @MainActor func title(_ s: DemoStore) -> String {
    switch self {
    case .active: return s.t("Activ", "Active")
    case .paused: return s.t("În popas", "Paused")
    case .offline: return s.t("Deconectat", "Offline")
    }
  }
}
enum OperationMode: String, Codable, CaseIterable {
  case automatic, manual, standby
  var romanianTitle: String {
    switch self {
    case .automatic: return "Automat"
    case .manual: return "Manual"
    case .standby: return "Repaus"
    }
  }
  @MainActor func title(_ s: DemoStore) -> String {
    switch self {
    case .automatic: return s.t("Automat", "Automatic")
    case .manual: return s.t("Manual", "Manual")
    case .standby: return s.t("Repaus", "Standby")
    }
  }
}
struct Vessel: Identifiable, Codable, Equatable {
  let id: String
  var name: String
  var status: DeviceStatus
  var mode: OperationMode
  var battery: Int
  var latitude: Double
  var longitude: Double
  var speed: Double
  var lastActivity: Date
  var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }
  var route: [CLLocationCoordinate2D] {
    [
      .init(latitude: latitude - 0.002, longitude: longitude - 0.0016),
      .init(latitude: latitude - 0.0014, longitude: longitude + 0.0007),
      .init(latitude: latitude - 0.0007, longitude: longitude - 0.0008), coordinate,
    ]
  }
  static let samples = [
    Vessel(
      id: "A123", name: "Thaloss One", status: .active, mode: .automatic, battery: 78,
      latitude: 47.1012, longitude: 28.7119, speed: 1.8, lastActivity: Date()),
    Vessel(
      id: "B456", name: "Thaloss Two", status: .paused, mode: .standby, battery: 64,
      latitude: 47.0965, longitude: 28.7205, speed: 0, lastActivity: Date().addingTimeInterval(-720)
    ),
    Vessel(
      id: "C789", name: "Thaloss Three", status: .offline, mode: .standby, battery: 31,
      latitude: 47.1075, longitude: 28.7069, speed: 0,
      lastActivity: Date().addingTimeInterval(-7200)),
  ]
}
struct LogEntry: Identifiable {
  let id = UUID()
  let date: Date
  let deviceID: String
  let ro: String
  let en: String
}
enum AppTab: String, CaseIterable {
  case overview, devices, map, reports, settings
  var symbol: String {
    switch self {
    case .overview: return "square.grid.2x2"
    case .devices: return "sailboat"
    case .map: return "map"
    case .reports: return "chart.xyaxis.line"
    case .settings: return "slider.horizontal.3"
    }
  }
  @MainActor func title(_ s: DemoStore) -> String {
    switch self {
    case .overview: return s.t("Acasă", "Home")
    case .devices: return s.t("Flotă", "Fleet")
    case .map: return s.t("Hartă", "Map")
    case .reports: return s.t("Rapoarte", "Reports")
    case .settings: return s.t("Setări", "Settings")
    }
  }
}
@MainActor final class DemoStore: ObservableObject {
  @Published var devices: [Vessel] = []
  @Published var selectedID = "A123"
  @Published var tab: AppTab = .overview
  @Published var language: String { didSet { defaults.set(language, forKey: "thaloss.language") } }
  @Published var simulationRunning = true
  @Published var updatedAt = Date()
  @Published var logs: [LogEntry] = []
  private let defaults: UserDefaults
  private var tickCount = 0
  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    language = defaults.string(forKey: "thaloss.language") ?? "ro"
    if let data = defaults.data(forKey: "thaloss.fleet.v1"),
      let saved = try? JSONDecoder().decode([Vessel].self, from: data), !saved.isEmpty
    {
      devices = saved
    } else {
      devices = Vessel.samples
    }
    logs = [
      LogEntry(
        date: Date(), deviceID: "A123", ro: "Monitorizare bioreactor pornită",
        en: "Bioreactor monitoring started"),
      LogEntry(
        date: Date().addingTimeInterval(-720), deviceID: "B456", ro: "Dispozitiv în popas",
        en: "Vessel paused"),
    ]
  }
  var selected: Vessel { devices.first { $0.id == selectedID } ?? devices[0] }
  func t(_ ro: String, _ en: String) -> String {
    AppTranslations.text(romanian: ro, english: en, language: language)
  }
  var activeCount: Int { devices.filter { $0.status == .active }.count }
  var averageBattery: Int {
    let connected = devices.filter { $0.status != .offline }
    return connected.isEmpty ? 0 : connected.map(\.battery).reduce(0, +) / connected.count
  }
  func select(_ id: String, openOverview: Bool = false) {
    selectedID = id
    if openOverview { tab = .overview }
  }
  func persist() {
    if let data = try? JSONEncoder().encode(devices) {
      defaults.set(data, forKey: "thaloss.fleet.v1")
    }
  }
  func rename(_ id: String, to name: String) {
    let cleaned = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(32))
    guard !cleaned.isEmpty, let i = devices.firstIndex(where: { $0.id == id }) else { return }
    devices[i].name = cleaned
    persist()
  }
  func setMode(_ mode: OperationMode, for id: String) {
    guard let i = devices.firstIndex(where: { $0.id == id }), devices[i].status != .offline else {
      return
    }
    devices[i].mode = mode
    devices[i].status = mode == .standby ? .paused : .active
    devices[i].speed = mode == .standby ? 0 : 1.8
    devices[i].lastActivity = Date()
    logs.insert(
      .init(
        date: Date(), deviceID: id, ro: "Mod de operare schimbat: \(mode.romanianTitle)",
        en: "Operating mode changed: \(mode.rawValue)"), at: 0)
    persist()
  }
  func togglePause(_ id: String) {
    guard let v = devices.first(where: { $0.id == id }), v.status != .offline else { return }
    setMode(v.status == .active ? .standby : .automatic, for: id)
  }
  func tick() {
    guard simulationRunning else { return }
    tickCount += 1
    updatedAt = Date()
    for i in devices.indices where devices[i].status == .active {
      let phase = Double(tickCount) / 12
      let base = Vessel.samples.first { $0.id == devices[i].id } ?? devices[i]
      devices[i].latitude = base.latitude + sin(phase) * 0.00035
      devices[i].longitude = base.longitude + (cos(phase) - 1) * 0.0004
      devices[i].speed = 1.8 + sin(phase) * 0.2
      devices[i].lastActivity = Date()
    }
  }
  func reset() {
    devices = Vessel.samples
    selectedID = "A123"
    tickCount = 0
    simulationRunning = true
    logs = [
      .init(date: Date(), deviceID: "A123", ro: "Date locale resetate", en: "Local data reset")
    ]
    persist()
  }
}
