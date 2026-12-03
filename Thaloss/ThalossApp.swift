import GoogleMaps
import SwiftUI
import UIKit

enum MapsConfiguration {
  static var key: String {
    guard let key = Bundle.main.object(forInfoDictionaryKey: "GoogleMapsAPIKey") as? String,
      key.hasPrefix("AIza"), key.count > 30
    else { return "" }
    return key
  }
  static let available: Bool = {
    guard !key.isEmpty else { return false }
    return GMSServices.provideAPIKey(key)
  }()
}
@main struct ThalossApp: App {
  @StateObject private var store = DemoStore()
  init() {
    _ = MapsConfiguration.available
    let appearance = UINavigationBarAppearance()
    appearance.configureWithOpaqueBackground()
    appearance.backgroundColor = UIColor(Brand.sand)
    appearance.titleTextAttributes = [.foregroundColor: UIColor(Brand.ink)]
    UINavigationBar.appearance().standardAppearance = appearance
    UINavigationBar.appearance().scrollEdgeAppearance = appearance
  }
  var body: some Scene {
    WindowGroup {
      AppRoot().environmentObject(store).tint(Brand.forest)
        .preferredColorScheme(.light)
        .environment(\.locale, Locale(identifier: store.language))
        .task {
          while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { break }
            store.tick()
          }
        }
    }
  }
}
struct AppRoot: View {
  @EnvironmentObject var store: DemoStore
  var body: some View {
    VStack(spacing: 0) {
      HStack(spacing: 10) {
        Image("ThalossMark").resizable().renderingMode(.template).scaledToFit().frame(
          width: 24, height: 26)
        Text("thaloss.md").font(Brand.display(18, weight: .semibold))
        Spacer()
      }.foregroundStyle(Brand.ink).padding(.horizontal, 24).padding(.top, 18).padding(.bottom, 14)
        .background(Brand.sand)
      Rectangle().fill(Brand.line).frame(height: 0.7)
      Group {
        switch store.tab {
        case .overview: DashboardScreen()
        case .devices: FleetScreen()
        case .map: MapScreen()
        case .reports: ReportsScreen()
        case .settings: SettingsScreen()
        }
      }.frame(maxWidth: .infinity, maxHeight: .infinity)
      HStack(spacing: 0) {
        ForEach(AppTab.allCases, id: \.self) { tab in
          Button {
            store.tab = tab
          } label: {
            VStack(spacing: 5) {
              Image(
                systemName: store.tab == tab && tab == .overview
                  ? "square.grid.2x2.fill" : tab.symbol
              )
              .font(.system(size: 19, weight: store.tab == tab ? .semibold : .regular)).frame(
                height: 23)
              Text(tab.title(store)).font(
                Brand.body(9, weight: store.tab == tab ? .semibold : .regular))
            }.frame(maxWidth: .infinity).padding(.top, 12).padding(.bottom, 8)
              .foregroundStyle(store.tab == tab ? Brand.forest : Brand.muted.opacity(0.75))
              .overlay(alignment: .top) {
                if store.tab == tab { Capsule().fill(Brand.amber).frame(width: 18, height: 2) }
              }
          }.buttonStyle(.plain).accessibilityIdentifier("tab.\(tab.rawValue)")
        }
      }.background(Brand.paper).overlay(alignment: .top) {
        Rectangle().fill(Brand.line).frame(height: 0.7)
      }
    }.background(Brand.sand.ignoresSafeArea())
      .font(Brand.body()).foregroundStyle(Brand.ink)
  }
}
