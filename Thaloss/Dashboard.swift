import SwiftUI

struct DashboardScreen: View {
  @EnvironmentObject var store: DemoStore
  @State private var showActivity = false
  private var vessel: Vessel { store.selected }
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 22) {
        VStack(alignment: .leading, spacing: 10) {
          Eyebrow(text: store.t("Monitorizare inteligentă", "Intelligent monitoring"))
          Text(store.t("Grijă pentru apă.\nÎn timp real.", "Care for water.\nIn real time.")).font(
            Brand.display(33)
          ).tracking(-1.2).lineSpacing(-2)
        }.padding(.top, 24)
        vesselHero
        HStack(spacing: 9) {
          MetricTile(
            symbol: "battery.75percent", value: "\(vessel.battery)", unit: "%",
            label: store.t("Baterie", "Battery"))
          MetricTile(
            symbol: "speedometer", value: String(format: "%.1f", vessel.speed), unit: "km/h",
            label: store.t("Viteză", "Speed"))
          MetricTile(
            symbol: "drop", value: vessel.status == .offline ? "—" : "7.8", unit: "mg/L",
            label: store.t("Oxigen", "Oxygen"))
        }
        SectionHeading(
          title: store.t("Starea dispozitivului", "Device status"), detail: "#\(vessel.id)")
        Surface(padding: 0) {
          VStack(spacing: 0) {
            TelemetryRow(
              symbol: "location", title: store.t("Locație curentă", "Current location"),
              value: "Ghidighici",
              detail: String(format: "%.5f° N · %.5f° E", vessel.latitude, vessel.longitude))
            TelemetryRow(
              symbol: "waveform.path.ecg", title: store.t("Stare dispozitiv", "Device state"),
              value: vessel.status.title(store),
              detail: store.t(
                "Date simulate pentru demonstrație.", "Simulated data for this demo."),
              color: vessel.status.color)
            TelemetryRow(
              symbol: "arrow.triangle.2.circlepath",
              title: store.t("Status de utilizare", "Usage status"),
              value: vessel.status == .active
                ? store.t("În lucru", "Working") : vessel.status.title(store),
              detail: store.t(
                "Ciclu demonstrativ de bioremediere și monitorizare.",
                "Demonstration bioremediation and monitoring cycle."))
            TelemetryRow(
              symbol: "clock", title: store.t("Ultima activitate", "Last activity"),
              value: vessel.lastActivity.formatted(date: .omitted, time: .shortened),
              detail: vessel.lastActivity.formatted(date: .abbreviated, time: .standard))
            TelemetryRow(
              symbol: "battery.75percent", title: store.t("Nivel baterie", "Battery level"),
              value: "\(vessel.battery)%",
              detail: store.t(
                "Valoare demo. Alimentare solară + baterie.", "Demo value. Solar power + battery."))
            TelemetryRow(
              symbol: vessel.status == .offline ? "wifi.slash" : "wifi",
              title: store.t("Conexiune", "Connection"),
              value: vessel.status == .offline
                ? "Offline" : store.t("Online · demo", "Online · demo"),
              detail: store.t(
                "Telemetria este simulată local, fără hardware conectat.",
                "Telemetry is simulated locally; no hardware is connected."))
            TelemetryRow(
              symbol: "speedometer", title: store.t("Viteză curentă", "Current speed"),
              value: String(format: "%.1f km/h", vessel.speed),
              detail: store.t(
                "Viteza se modifică în scenariul demo când dispozitivul este activ.",
                "Speed changes in the demo while the vessel is active."))
            TelemetryRow(
              symbol: "checkmark.shield", title: store.t("Stare sistem", "System health"),
              value: vessel.status == .offline
                ? store.t("Indisponibil", "Unavailable") : store.t("Funcțional", "Operational"),
              detail: vessel.status == .offline
                ? store.t("Fără date recente de la dispozitiv.", "No recent device data.")
                : store.t(
                  "GPS · propulsie · senzori · bioreactor: toate sistemele funcționale în demo.",
                  "GPS · propulsion · sensors · bioreactor: all systems operational in demo."))
            HStack {
              rowIcon("slider.horizontal.3")
              Text(store.t("Mod de operare", "Operating mode")).font(Brand.body(12))
              Spacer(minLength: 4)
              Menu {
                ForEach(OperationMode.allCases, id: \.self) { mode in
                  Button(mode.title(store)) { store.setMode(mode, for: vessel.id) }
                    .accessibilityIdentifier("mode.\(mode.rawValue)")
                }
              } label: {
                HStack(spacing: 6) {
                  Text(vessel.mode.title(store))
                  Image(systemName: "chevron.down").font(.system(size: 8))
                }
                .font(Brand.body(12, weight: .medium)).foregroundStyle(Brand.forest).padding(
                  .vertical, 10)
              }.disabled(vessel.status == .offline).accessibilityIdentifier("modePicker")
            }.padding(.horizontal, 15).padding(.vertical, 7)
          }
        }
        PrimaryButton(
          title: store.t("Vezi jurnalul de activitate", "View activity log"),
          symbol: "clock.arrow.circlepath"
        ) { showActivity = true }
        Text(
          store.t(
            "DATE DEMONSTRATIVE · FĂRĂ HARDWARE CONECTAT", "SIMULATED DATA · NO HARDWARE CONNECTED")
        ).font(Brand.mono(8)).tracking(1).foregroundStyle(Brand.muted).frame(maxWidth: .infinity)
          .padding(.bottom, 20)
      }.padding(.horizontal, 22)
    }.scrollIndicators(.hidden)
      .sheet(isPresented: $showActivity) { ActivitySheet() }
  }
  private var vesselHero: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(alignment: .top) {
        VStack(alignment: .leading, spacing: 5) {
          Text(store.t("DISPOZITIV SELECTAT", "SELECTED VESSEL")).font(Brand.mono(8)).tracking(1.6)
            .foregroundStyle(Brand.pale)
          Menu {
            ForEach(store.devices) { v in Button("\(v.name) · #\(v.id)") { store.select(v.id) } }
          } label: {
            HStack(spacing: 8) {
              Text(vessel.name).font(Brand.display(23))
              Image(systemName: "chevron.down").font(.system(size: 10))
            }.foregroundStyle(Brand.paper)
          }
          .accessibilityIdentifier("devicePicker")
        }
        Spacer(minLength: 6)
        StatusPill(status: vessel.status, light: true)
      }
      ZStack {
        Ellipse().stroke(Brand.pale.opacity(0.12), lineWidth: 1).frame(width: 240, height: 90)
          .rotationEffect(.degrees(-16))
        Ellipse().stroke(Brand.pale.opacity(0.09), style: StrokeStyle(lineWidth: 1, dash: [3, 5]))
          .frame(width: 300, height: 125).rotationEffect(.degrees(-16))
        Image("Catamaran").resizable().scaledToFit().frame(height: 138).shadow(
          color: .black.opacity(0.25), radius: 14, y: 14)
      }.frame(maxWidth: .infinity).frame(height: 154)
      HStack(spacing: 6) {
        Image(systemName: "location.fill").font(.system(size: 9))
        Text(store.t("Lacul Ghidighici", "Ghidighici Lake")).font(Brand.body(11))
        Spacer()
        Text("#\(vessel.id)").font(Brand.mono(10))
      }.foregroundStyle(Brand.pale)
      Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1).padding(.vertical, 14)
      HStack(spacing: 12) {
        Button {
          store.togglePause(vessel.id)
        } label: {
          HStack(spacing: 7) {
            Image(systemName: vessel.status == .active ? "pause.fill" : "play.fill").font(
              .system(size: 10))
            Text(vessel.status == .active ? store.t("Pauză", "Pause") : store.t("Reia", "Resume"))
              .font(Brand.body(12, weight: .semibold))
          }.frame(maxWidth: .infinity).padding(.vertical, 12).background(Brand.amber, in: Capsule())
            .foregroundStyle(Brand.ink)
        }.disabled(vessel.status == .offline).opacity(vessel.status == .offline ? 0.4 : 1)
          .accessibilityIdentifier("pauseResume")
        Button {
          store.tab = .map
        } label: {
          HStack(spacing: 7) {
            Text(store.t("Vezi pe hartă", "View on map"))
            Image(systemName: "arrow.up.right").font(.system(size: 10))
          }
          .font(Brand.body(12)).frame(maxWidth: .infinity).padding(.vertical, 12).overlay(
            Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1)
          ).foregroundStyle(Brand.paper)
        }.accessibilityIdentifier("viewOnMap")
      }
    }.padding(20).background(
      LinearGradient(
        colors: [Brand.forest, Brand.deep], startPoint: .topLeading, endPoint: .bottomTrailing),
      in: RoundedRectangle(cornerRadius: 22))
  }
}
func rowIcon(_ symbol: String) -> some View {
  Image(systemName: symbol).font(.system(size: 15)).foregroundStyle(Brand.forest).frame(
    width: 30, height: 32)
}
struct TelemetryRow: View {
  var symbol: String
  var title: String
  var value: String
  var detail: String
  var color: Color = Brand.forest
  @State private var expanded = false
  var body: some View {
    VStack(spacing: 0) {
      Button {
        withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
      } label: {
        HStack(spacing: 10) {
          rowIcon(symbol)
          Text(title).font(Brand.body(12)).foregroundStyle(Brand.ink)
          Spacer(minLength: 4)
          Text(value).font(Brand.body(11, weight: .medium)).foregroundStyle(color).lineLimit(1)
            .minimumScaleFactor(0.8)
          Image(systemName: "chevron.down").font(.system(size: 8)).rotationEffect(
            .degrees(expanded ? 180 : 0)
          ).foregroundStyle(Brand.muted)
        }.padding(.horizontal, 15).padding(.vertical, 10).contentShape(Rectangle())
      }.buttonStyle(.plain).accessibilityValue(expanded ? detail : value)
      if expanded {
        Text(detail).font(Brand.body(12)).foregroundStyle(Brand.muted).frame(
          maxWidth: .infinity, alignment: .leading
        ).padding(.horizontal, 22).padding(.bottom, 15)
      }
      Rectangle().fill(Brand.line).frame(height: 0.5).padding(.leading, 55)
    }
  }
}
struct FleetScreen: View {
  @EnvironmentObject var store: DemoStore
  @State private var query = ""
  @State private var filter: DeviceStatus?
  private var filtered: [Vessel] {
    store.devices.filter {
      (filter == nil || $0.status == filter)
        && (query.isEmpty
          || "\($0.name) \($0.id) Ghidighici".localizedCaseInsensitiveContains(query))
    }
  }
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 22) {
        VStack(alignment: .leading, spacing: 10) {
          Eyebrow(text: store.t("Un ecosistem conectat", "A connected ecosystem"))
          Text(store.t("Flota ta.", "Your fleet.")).font(Brand.display(34)).tracking(-1)
          Text(
            store.t("Fiecare dispozitiv. O singură perspectivă.", "Every vessel. One clear view.")
          ).font(Brand.body(13)).foregroundStyle(Brand.muted)
        }.padding(.top, 24)
        HStack(spacing: 9) {
          MetricTile(
            symbol: "sailboat", value: "\(store.devices.count)",
            label: store.t("Dispozitive", "Vessels"))
          MetricTile(
            symbol: "waveform.path", value: "\(store.activeCount)",
            label: store.t("Active", "Active"))
          MetricTile(
            symbol: "battery.75percent", value: "\(store.averageBattery)", unit: "%",
            label: store.t("Medie online", "Online average"))
        }
        SearchField(query: $query, prompt: store.t("Caută nume sau ID…", "Search name or ID…"))
        StatusFilters(selection: $filter)
        ForEach(filtered) { vessel in
          Button {
            store.select(vessel.id, openOverview: true)
          } label: {
            VesselCard(vessel: vessel)
          }
          .buttonStyle(.plain).accessibilityIdentifier("vessel.\(vessel.id)")
        }
        if filtered.isEmpty { ContentUnavailableView.search(text: query) }
        Text(
          store.t(
            "Poziții și telemetrie simulate pentru demo.",
            "Positions and telemetry are simulated for this demo.")
        ).font(Brand.body(11)).foregroundStyle(Brand.muted).padding(.bottom, 24)
      }.padding(.horizontal, 22)
    }.scrollIndicators(.hidden)
  }
}
struct VesselCard: View {
  @EnvironmentObject var store: DemoStore
  var vessel: Vessel
  var body: some View {
    Surface {
      VStack(alignment: .leading, spacing: 15) {
        HStack {
          Image(systemName: "sailboat").font(.system(size: 22)).frame(width: 46, height: 46)
            .foregroundStyle(Brand.forest).background(
              Brand.sand, in: RoundedRectangle(cornerRadius: 13))
          VStack(alignment: .leading, spacing: 4) {
            Text(vessel.name).font(Brand.display(18))
            Text("#\(vessel.id) · Ghidighici").font(Brand.mono(10)).foregroundStyle(Brand.muted)
          }
          Spacer(minLength: 2)
          Image(systemName: "arrow.up.right").font(.system(size: 13)).foregroundStyle(Brand.forest)
        }
        HStack {
          StatusPill(status: vessel.status)
          Spacer()
          Label("\(vessel.battery)%", systemImage: "battery.75percent").font(Brand.mono(10))
            .foregroundStyle(Brand.muted)
          Text(String(format: "%.1f km/h", vessel.speed)).font(Brand.mono(10)).foregroundStyle(
            Brand.muted)
        }
      }
    }
  }
}
struct SearchField: View {
  @Binding var query: String
  var prompt: String
  var body: some View {
    HStack(spacing: 10) {
      Image(systemName: "magnifyingglass").foregroundStyle(Brand.muted)
      TextField(prompt, text: $query).font(Brand.body(13)).textInputAutocapitalization(.never)
        .autocorrectionDisabled().accessibilityIdentifier("searchField")
      if !query.isEmpty {
        Button {
          query = ""
        } label: {
          Image(systemName: "xmark.circle.fill").foregroundStyle(Brand.muted)
        }.accessibilityLabel("Clear search")
      }
    }.padding(14).background(Brand.paper, in: RoundedRectangle(cornerRadius: 13)).overlay(
      RoundedRectangle(cornerRadius: 13).strokeBorder(Brand.line, lineWidth: 1))
  }
}
struct StatusFilters: View {
  @EnvironmentObject var store: DemoStore
  @Binding var selection: DeviceStatus?
  var body: some View {
    ScrollView(.horizontal) {
      HStack(spacing: 7) {
        chip(store.t("Toate", "All"), status: nil)
        ForEach(DeviceStatus.allCases, id: \.self) { chip($0.title(store), status: $0) }
      }
    }.scrollIndicators(.hidden)
  }
  private func chip(_ text: String, status: DeviceStatus?) -> some View {
    Button {
      selection = status
    } label: {
      Text(text).font(Brand.body(11, weight: .medium)).padding(.horizontal, 13).padding(
        .vertical, 9
      )
      .background(selection == status ? Brand.forest : Brand.paper, in: Capsule())
      .foregroundStyle(selection == status ? Brand.paper : Brand.muted)
      .overlay(Capsule().strokeBorder(selection == status ? Color.clear : Brand.line, lineWidth: 1))
    }.accessibilityIdentifier("filter.\(status?.rawValue ?? "all")")
  }
}
struct ActivitySheet: View {
  @EnvironmentObject var store: DemoStore
  @Environment(\.dismiss) var dismiss
  var body: some View {
    NavigationStack {
      List {
        Section {
          Text(
            store.t("Jurnal local al scenariului demonstrativ.", "Local log of the demo scenario.")
          ).font(Brand.body(13)).foregroundStyle(Brand.muted)
        }
        ForEach(store.logs) { entry in
          VStack(alignment: .leading, spacing: 7) {
            Text(store.t(entry.ro, entry.en)).font(Brand.body(14))
            Text("#\(entry.deviceID) · \(entry.date.formatted(date: .omitted, time: .shortened))")
              .font(Brand.mono(11)).foregroundStyle(Brand.muted)
          }.padding(.vertical, 6)
        }
      }.scrollContentBackground(.hidden).background(Brand.sand).navigationTitle(
        store.t("Activitate", "Activity")
      )
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button(store.t("Gata", "Done")) { dismiss() }
        }
      }
    }.presentationDragIndicator(.visible)
  }
}
