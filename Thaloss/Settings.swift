import SwiftUI

struct SettingsScreen: View {
  @EnvironmentObject var store: DemoStore
  @State private var name = ""
  @State private var renaming = false
  @State private var showReset = false
  @State private var showAbout = false
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 23) {
        VStack(alignment: .leading, spacing: 10) {
          Eyebrow(text: store.t("Experiența ta Thaloss", "Your Thaloss experience"))
          Text(store.t("Totul, în echilibru.", "Everything in balance.")).font(Brand.display(31))
            .tracking(-1)
        }.padding(.top, 24)
        SectionHeading(title: store.t("Preferințe", "Preferences"))
        Surface(padding: 0) {
          VStack(spacing: 0) {
            HStack {
              rowIcon("globe")
              Text(store.t("Limba aplicației", "App language")).font(Brand.body(13))
              Spacer()
              Picker("Language", selection: $store.language) {
                Text("Română").tag("ro")
                Text("English").tag("en")
              }
              .pickerStyle(.menu).accessibilityIdentifier("languagePicker")
            }.padding(12)
            Divider().overlay(Brand.line).padding(.leading, 55)
            HStack {
              rowIcon("play.circle")
              VStack(alignment: .leading, spacing: 5) {
                Text(store.t("Simulare activă", "Run simulation")).font(Brand.body(13))
                Text(store.t("Actualizare la fiecare 3 secunde", "Updates every 3 seconds")).font(
                  Brand.body(10)
                ).foregroundStyle(Brand.muted)
              }
              Spacer()
              Toggle("", isOn: $store.simulationRunning).labelsHidden().tint(Brand.forest)
                .accessibilityLabel(store.t("Simulare activă", "Run simulation"))
                .accessibilityIdentifier("simulationToggle")
            }.padding(12)
          }
        }
        SectionHeading(title: store.t("Dispozitiv", "Device"), detail: "#\(store.selected.id)")
        Surface(padding: 0) {
          Button {
            name = store.selected.name
            renaming = true
          } label: {
            HStack(spacing: 10) {
              rowIcon("pencil")
              VStack(alignment: .leading, spacing: 4) {
                Text(store.t("Numele dispozitivului", "Device name")).font(Brand.body(12))
                Text(store.selected.name).font(Brand.body(11)).foregroundStyle(Brand.muted)
              }
              Spacer()
              Image(systemName: "chevron.right").font(.system(size: 10)).foregroundStyle(
                Brand.muted)
            }.padding(14).foregroundStyle(Brand.ink)
          }.buttonStyle(.plain).accessibilityIdentifier("renameDevice")
        }
        SectionHeading(title: store.t("Conexiuni", "Connections"))
        Surface {
          VStack(alignment: .leading, spacing: 14) {
            HStack {
              Label("Google Maps", systemImage: "map").font(Brand.body(13, weight: .medium))
              Spacer()
              Text(
                MapsConfiguration.available
                  ? store.t("Configurat", "Configured") : store.t("Cheie necesară", "Key required")
              ).font(Brand.mono(9)).foregroundStyle(Brand.muted)
            }
            Text(
              store.t(
                "Integrarea nativă Google Maps este inclusă. Până la configurarea cheii API, demo-ul afișează Apple Maps.",
                "Native Google Maps integration is included. Until the API key is configured, the demo displays Apple Maps."
              )
            ).font(Brand.body(11)).foregroundStyle(Brand.muted).lineSpacing(4)
            Rectangle().fill(Brand.line).frame(height: 0.5)
            HStack {
              Label(
                store.t("Telemetrie", "Telemetry"), systemImage: "antenna.radiowaves.left.and.right"
              ).font(Brand.body(13, weight: .medium))
              Spacer()
              Text(store.t("Local · demo", "Local · demo")).font(Brand.mono(9)).foregroundStyle(
                Brand.muted)
            }
          }
        }
        Surface(padding: 0) {
          Button {
            showAbout = true
          } label: {
            HStack {
              rowIcon("info.circle")
              Text(store.t("Despre thaloss.md", "About thaloss.md")).font(Brand.body(13))
              Spacer()
              Image(systemName: "arrow.up.right").font(.system(size: 12))
            }.padding(14).foregroundStyle(Brand.ink)
          }.buttonStyle(.plain)
        }
        Button {
          showReset = true
        } label: {
          Text(store.t("Resetează scenariul demo", "Reset demo scenario")).font(
            Brand.body(12, weight: .medium)
          ).foregroundStyle(Brand.forest).frame(maxWidth: .infinity).padding(15).overlay(
            Capsule().strokeBorder(Brand.line, lineWidth: 1))
        }.accessibilityIdentifier("resetDemo")
        VStack(spacing: 5) {
          Text("thaloss.md").font(Brand.display(19))
          Text("iOS DEMO / 1.0.0").font(Brand.mono(9)).tracking(1.2).foregroundStyle(Brand.muted)
          Text(store.t("Grijă pentru apa care ne hrănește.", "Care for the water that feeds us."))
            .font(Brand.body(11)).foregroundStyle(Brand.muted)
        }.frame(maxWidth: .infinity).padding(.top, 6).padding(.bottom, 26)
      }.padding(.horizontal, 22)
    }.scrollIndicators(.hidden)
      .alert(store.t("Numele dispozitivului", "Device name"), isPresented: $renaming) {
        TextField(store.t("Nume", "Name"), text: $name)
        Button(store.t("Salvează", "Save")) { store.rename(store.selectedID, to: name) }
        Button(store.t("Anulează", "Cancel"), role: .cancel) {}
      } message: {
        Text(store.t("Maximum 32 de caractere.", "Up to 32 characters."))
      }
      .confirmationDialog(
        store.t("Resetezi datele demonstrative?", "Reset the demo data?"), isPresented: $showReset,
        titleVisibility: .visible
      ) {
        Button(store.t("Resetează demo", "Reset demo")) { store.reset() }
        Button(store.t("Anulează", "Cancel"), role: .cancel) {}
      }
      .sheet(isPresented: $showAbout) { AboutSheet() }
  }
}
struct AboutSheet: View {
  @EnvironmentObject var store: DemoStore
  @Environment(\.dismiss) var dismiss
  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 24) {
          Image("BrandLogo").resizable().renderingMode(.template).scaledToFit().frame(width: 150)
            .foregroundStyle(Brand.forest)
          Text("thaloss.md").font(Brand.display(34))
          Text(
            store.t(
              "O perspectivă clară asupra flotei și a bioreactorului.",
              "A clear view of your fleet and bioreactor.")
          ).font(Brand.display(24))
          Text(
            store.t(
              "Aplicație iOS nativă, creată pentru demonstrarea monitorizării unui catamaran autonom de bioremediere. Interfața folosește logo-urile, modelul CAD, paleta și fonturile din proiectul Thaloss.",
              "A native iOS app demonstrating monitoring of an autonomous bioremediation catamaran. The interface uses the logos, CAD model, palette and fonts from the Thaloss project."
            )
          ).font(Brand.body(15)).lineSpacing(6)
          Text(
            store.t(
              "Toate dispozitivele, comenzile și rapoartele sunt simulate. Aplicația nu controlează echipamente reale.",
              "All devices, commands and reports are simulated. The app does not control real equipment."
            )
          ).font(Brand.body(13)).foregroundStyle(Brand.muted).lineSpacing(5)
          Text(
            "Space Grotesk · Inter · IBM Plex Mono\nSIL Open Font License 1.1\nGoogle Maps SDK for iOS"
          ).font(Brand.mono(10)).foregroundStyle(Brand.muted).lineSpacing(5)
        }.padding(25)
      }.background(Brand.sand).navigationTitle(store.t("Despre aplicație", "About the app"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .confirmationAction) {
            Button(store.t("Gata", "Done")) { dismiss() }
          }
        }
    }.presentationDragIndicator(.visible)
  }
}
