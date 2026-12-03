import Charts
import SwiftUI
import UniformTypeIdentifiers

struct CultureReading: Identifiable {
  var id: Int { day }
  var day: Int
  var biomass: Double
  var oxygen: Double
  static let week: [CultureReading] = [
    .init(day: 1, biomass: 1.12, oxygen: 6.4), .init(day: 2, biomass: 1.21, oxygen: 6.6),
    .init(day: 3, biomass: 1.29, oxygen: 7.0), .init(day: 4, biomass: 1.25, oxygen: 6.8),
    .init(day: 5, biomass: 1.42, oxygen: 7.3), .init(day: 6, biomass: 1.53, oxygen: 7.6),
    .init(day: 7, biomass: 1.64, oxygen: 7.8),
  ]
}
struct CSVReport: FileDocument {
  static var readableContentTypes: [UTType] { [.commaSeparatedText] }
  var text: String
  init(text: String) { self.text = text }
  init(configuration: ReadConfiguration) throws {
    text = String(decoding: configuration.file.regularFileContents ?? Data(), as: UTF8.self)
  }
  func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
    FileWrapper(regularFileWithContents: Data(text.utf8))
  }
  static func make(vessel: Vessel, days: Int) -> String {
    let rows = CultureReading.week.suffix(days)
    return "data_source,device_id,day,biomass_g_L,oxygen_mg_L\n"
      + rows.map {
        String(format: "SIMULATED_DEMO,%@,%d,%.2f,%.1f", vessel.id, $0.day, $0.biomass, $0.oxygen)
      }.joined(separator: "\n") + "\n"
  }
}
struct ReportsScreen: View {
  @EnvironmentObject var store: DemoStore
  @State private var period = 7
  @State private var metric = "biomass"
  @State private var exporting = false
  @State private var exportError: String?
  private var readings: [CultureReading] { Array(CultureReading.week.suffix(period)) }
  private var growth: String {
    guard let first = readings.first, let last = readings.last else { return "—" }
    let start = metric == "biomass" ? first.biomass : first.oxygen
    let end = metric == "biomass" ? last.biomass : last.oxygen
    return String(format: "+%.1f%%", (end / start - 1) * 100)
  }
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 22) {
        VStack(alignment: .leading, spacing: 10) {
          Eyebrow(text: store.t("Știință în fiecare picătură", "Science in every drop"))
          Text(store.t("Un ecosistem viu.", "A living ecosystem.")).font(Brand.display(32))
            .tracking(-1)
          Text(store.t("Evoluția culturii din bioreactor.", "Your bioreactor culture, over time."))
            .font(Brand.body(13)).foregroundStyle(Brand.muted)
        }.padding(.top, 24)
        Surface {
          HStack(alignment: .top, spacing: 13) {
            Image(systemName: "leaf").font(.system(size: 25)).foregroundStyle(Brand.forest).frame(
              width: 44, height: 44
            ).background(Brand.sand2, in: Circle())
            VStack(alignment: .leading, spacing: 6) {
              Text(store.t("Consorțiu de microalge", "Microalgae consortium")).font(
                Brand.display(20))
              Text("BR-01 / \(store.selected.name)").font(Brand.mono(10)).foregroundStyle(
                Brand.muted)
              Text(
                store.t(
                  "Cultură demonstrativă. Specia va fi confirmată la conectarea bioreactorului.",
                  "Demonstration culture. Species will be confirmed when the bioreactor is connected."
                )
              ).font(Brand.body(11)).foregroundStyle(Brand.muted).lineSpacing(3)
            }
          }
        }
        HStack(spacing: 10) {
          MetricTile(
            symbol: "leaf", value: "1.64", unit: "g/L", label: store.t("Biomasă", "Biomass"))
          MetricTile(
            symbol: "drop", value: "7.8", unit: "mg/L",
            label: store.t("Oxigen dizolvat", "Dissolved oxygen"))
        }
        HStack {
          SectionHeading(title: store.t("Evoluția culturii", "Culture growth"))
          Spacer()
          Picker(store.t("Perioadă", "Period"), selection: $period) {
            Text(store.t("3 zile", "3 days")).tag(3)
            Text(store.t("7 zile", "7 days")).tag(7)
          }.pickerStyle(.menu).font(Brand.body(12)).accessibilityIdentifier("reportPeriod")
        }
        Surface {
          VStack(alignment: .leading, spacing: 16) {
            Picker(store.t("Indicator", "Metric"), selection: $metric) {
              Text(store.t("Biomasă", "Biomass")).tag("biomass")
              Text(store.t("Oxigen", "Oxygen")).tag("oxygen")
            }.pickerStyle(.segmented).accessibilityIdentifier("reportMetric")
            HStack(alignment: .firstTextBaseline, spacing: 5) {
              Text(metric == "biomass" ? "1.64" : "7.8").font(Brand.display(36))
              Text(metric == "biomass" ? "g/L" : "mg/L").font(Brand.mono(11)).foregroundStyle(
                Brand.muted)
              Spacer()
              Label(growth, systemImage: "arrow.up.right").font(Brand.mono(10)).foregroundStyle(
                Brand.forest)
            }
            Chart(readings) { item in
              AreaMark(
                x: .value("Day", item.day),
                yStart: .value("Baseline", metric == "biomass" ? 1.0 : 6.0),
                yEnd: .value("Reading", metric == "biomass" ? item.biomass : item.oxygen)
              )
              .foregroundStyle(
                LinearGradient(
                  colors: [Brand.algae.opacity(0.3), Brand.algae.opacity(0.01)], startPoint: .top,
                  endPoint: .bottom)
              ).interpolationMethod(.catmullRom)
              LineMark(
                x: .value("Day", item.day),
                y: .value("Reading", metric == "biomass" ? item.biomass : item.oxygen)
              )
              .foregroundStyle(Brand.forest).lineStyle(StrokeStyle(lineWidth: 2.5))
              .interpolationMethod(.catmullRom)
              PointMark(
                x: .value("Day", item.day),
                y: .value("Reading", metric == "biomass" ? item.biomass : item.oxygen)
              ).foregroundStyle(Brand.forest).symbolSize(24)
            }.chartYScale(domain: metric == "biomass" ? 1.0...1.8 : 6.0...8.2)
              .chartXAxis {
                AxisMarks(values: readings.map(\.day)) { value in
                  AxisValueLabel {
                    if let day = value.as(Int.self) { Text("\(day)").font(Brand.mono(9)) }
                  }
                }
              }.chartYAxis {
                AxisMarks(position: .leading) { _ in
                  AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 3])).foregroundStyle(
                    Brand.line)
                  AxisValueLabel().font(Brand.mono(8))
                }
              }
              .frame(height: 160).accessibilityLabel(
                store.t(
                  "Grafic cu date simulate pentru ultimele \(period) zile",
                  "Chart with simulated data for the last \(period) days"))
            Text(store.t("ZIUA CULTURII · DATE SIMULATE", "CULTURE DAY · SIMULATED DATA")).font(
              Brand.mono(8)
            ).tracking(1.3).foregroundStyle(Brand.muted)
          }
        }
        SectionHeading(title: store.t("Parametrii bioreactorului", "Bioreactor parameters"))
        Surface(padding: 0) {
          VStack(spacing: 0) {
            TelemetryRow(
              symbol: "thermometer.medium",
              title: store.t("Temperatura culturii", "Culture temperature"), value: "22.4 °C",
              detail: store.t(
                "Valoare demonstrativă a senzorului de temperatură.",
                "Demonstration temperature sensor reading."))
            TelemetryRow(
              symbol: "drop.halffull", title: "pH", value: "7.2",
              detail: store.t(
                "Valoare demonstrativă. Pragurile depind de specia cultivată.",
                "Demo value. Thresholds depend on the cultured species."))
            TelemetryRow(
              symbol: "sun.max", title: store.t("Lumină", "Light"), value: "480 µmol",
              detail: store.t(
                "Flux fotosintetic demonstrativ: µmol/m²/s.",
                "Demo photosynthetic photon flux: µmol/m²/s."))
            TelemetryRow(
              symbol: "arrow.trianglehead.2.clockwise.rotate.90",
              title: store.t("Circulație", "Circulation"), value: "12 L/min",
              detail: store.t(
                "Debit demonstrativ al pompei de recirculare.", "Demo recirculation pump flow rate."
              ))
          }
        }
        PrimaryButton(
          title: store.t("Exportă raportul CSV", "Export CSV report"), symbol: "square.and.arrow.up"
        ) { exporting = true }.accessibilityIdentifier("exportReport")
        Text(
          store.t(
            "Toate valorile sunt ilustrative. Rapoartele nu reprezintă măsurători dintr-un bioreactor real.",
            "All values are illustrative. These reports are not measurements from a real bioreactor."
          )
        ).font(Brand.body(11)).foregroundStyle(Brand.muted).lineSpacing(4).padding(.bottom, 24)
      }.padding(.horizontal, 22)
    }.scrollIndicators(.hidden)
      .fileExporter(
        isPresented: $exporting,
        document: CSVReport(text: CSVReport.make(vessel: store.selected, days: period)),
        contentType: .commaSeparatedText, defaultFilename: "thaloss-demo-\(store.selected.id)"
      ) { result in
        if case .failure(let error) = result { exportError = error.localizedDescription }
      }
      .alert(
        store.t("Export nereușit", "Export failed"),
        isPresented: Binding(get: { exportError != nil }, set: { if !$0 { exportError = nil } })
      ) {
        Button("OK") { exportError = nil }
      } message: {
        Text(exportError ?? "")
      }
  }
}
