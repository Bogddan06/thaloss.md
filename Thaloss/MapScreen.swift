import GoogleMaps
import MapKit
import SwiftUI

struct MapScreen: View {
  @EnvironmentObject var store: DemoStore
  @State private var query = ""
  @State private var filter: DeviceStatus?
  @State private var satellite = false
  @State private var recenter = 0
  @State private var zoom: Float = 13
  @State private var camera: MapCameraPosition = .region(
    .init(
      center: .init(latitude: 47.101, longitude: 28.714),
      span: .init(latitudeDelta: 0.035, longitudeDelta: 0.035)))
  private var vessels: [Vessel] {
    store.devices.filter {
      (filter == nil || $0.status == filter)
        && (query.isEmpty
          || "\($0.name) \($0.id) Ghidighici".localizedCaseInsensitiveContains(query))
    }
  }
  var body: some View {
    VStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 12) {
        HStack(alignment: .firstTextBaseline) {
          Text(store.t("Pe aceeași hartă.", "On the same map.")).font(Brand.display(27)).tracking(
            -0.7)
          Spacer()
          Menu {
            Button(store.t("Hartă standard", "Standard map")) { satellite = false }
            Button(store.t("Satelit", "Satellite")) { satellite = true }
          } label: {
            Image(systemName: "square.3.layers.3d").frame(width: 36, height: 36)
          }.accessibilityLabel(store.t("Straturi hartă", "Map layers"))
        }
        SearchField(
          query: $query,
          prompt: store.t("Caută dispozitiv sau Ghidighici…", "Search vessel or Ghidighici…"))
        StatusFilters(selection: $filter)
      }.padding(.horizontal, 22).padding(.top, 20).padding(.bottom, 15)
      ZStack(alignment: .topTrailing) {
        if MapsConfiguration.available {
          GoogleVesselMap(
            vessels: vessels, selectedID: $store.selectedID, satellite: satellite, zoom: zoom,
            recenter: recenter)
        } else {
          appleMap
        }
        VStack(spacing: 9) {
          RoundButton(
            symbol: "location", label: store.t("Centrează dispozitivul", "Center on vessel")
          ) { centerSelected() }
          RoundButton(symbol: "plus", label: store.t("Mărește harta", "Zoom in")) {
            zoom = min(18, zoom + 1)
            centerSelected()
          }
          RoundButton(symbol: "minus", label: store.t("Micșorează harta", "Zoom out")) {
            zoom = max(10, zoom - 1)
            centerSelected()
          }
        }.padding(14)
        VStack(alignment: .leading) {
          Text("GHIDIGHICI / MD").font(Brand.mono(9)).tracking(1.3).padding(10).background(
            Brand.paper.opacity(0.94), in: Capsule())
          Spacer()
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14).allowsHitTesting(false)
      }.frame(maxHeight: .infinity).frame(minHeight: 180).clipped()
      VStack(alignment: .leading, spacing: 10) {
        HStack {
          Text("\(vessels.count) " + store.t("dispozitive pe hartă", "vessels on map")).font(
            Brand.body(12, weight: .semibold))
          Spacer()
          Text(MapsConfiguration.available ? "GOOGLE MAPS" : "APPLE MAPS · DEMO").font(
            Brand.mono(8)
          ).foregroundStyle(Brand.muted)
        }
        ScrollView(.horizontal) {
          HStack(spacing: 10) {
            ForEach(vessels) { v in
              Button {
                store.select(v.id)
                centerSelected()
              } label: {
                VStack(alignment: .leading, spacing: 9) {
                  HStack {
                    Text(v.name).font(Brand.display(17))
                    Spacer()
                    Image(systemName: "sailboat").foregroundStyle(v.status.color)
                  }
                  HStack {
                    StatusPill(status: v.status)
                    Spacer()
                    Text("#\(v.id)").font(Brand.mono(9)).foregroundStyle(Brand.muted)
                  }
                  HStack {
                    Label("\(v.battery)%", systemImage: "battery.75percent")
                    Spacer()
                    Text(String(format: "%.1f km/h", v.speed))
                  }.font(Brand.mono(9)).foregroundStyle(Brand.muted)
                }.padding(14).frame(width: 240).background(
                  Brand.paper, in: RoundedRectangle(cornerRadius: 14)
                )
                .overlay(
                  RoundedRectangle(cornerRadius: 14).strokeBorder(
                    store.selectedID == v.id ? Brand.forest : Brand.line,
                    lineWidth: store.selectedID == v.id ? 1.5 : 0.7))
              }.buttonStyle(.plain).accessibilityIdentifier("map.vessel.\(v.id)")
            }
            if vessels.isEmpty {
              Text(
                store.t("Niciun dispozitiv pentru acest filtru.", "No vessels match this filter.")
              ).font(Brand.body(13)).foregroundStyle(Brand.muted).padding(.vertical, 30)
            }
          }
        }.scrollIndicators(.hidden)
        if !MapsConfiguration.available {
          Text(
            store.t(
              "Google Maps este pregătit pentru conectarea unei chei API.",
              "Google Maps is ready for an API key.")
          ).font(Brand.body(9)).foregroundStyle(Brand.muted)
        }
      }.padding(.horizontal, 22).padding(.top, 14).padding(.bottom, 14).background(Brand.sand)
    }
  }
  private var appleMap: some View {
    Map(position: $camera) {
      ForEach(vessels) { v in
        Annotation(v.name, coordinate: v.coordinate, anchor: .bottom) {
          Button {
            store.select(v.id)
          } label: {
            VStack(spacing: 3) {
              Image(systemName: v.status.symbol).font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Brand.paper)
                .frame(width: 36, height: 36).background(v.status.color, in: Circle())
                .overlay(Circle().strokeBorder(Brand.paper, lineWidth: 3))
                .shadow(color: Brand.ink.opacity(0.25), radius: 5, y: 3)
              Circle().fill(v.status.color).frame(width: 5, height: 5)
            }
          }.accessibilityLabel("\(v.name), \(v.status.title(store))")
        }
        if v.status == .active {
          MapPolyline(coordinates: v.route).stroke(
            Brand.forest.opacity(0.7), style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
        }
      }
    }.mapStyle(
      satellite
        ? .imagery(elevation: .flat) : .standard(elevation: .flat, pointsOfInterest: .excludingAll))
  }
  private func centerSelected() {
    recenter += 1
    let span = 0.035 / pow(2, Double(zoom - 13))
    withAnimation(.easeInOut(duration: 0.4)) {
      camera = .region(
        .init(
          center: store.selected.coordinate, span: .init(latitudeDelta: span, longitudeDelta: span))
      )
    }
  }
}
struct GoogleVesselMap: UIViewRepresentable {
  var vessels: [Vessel]
  @Binding var selectedID: String
  var satellite: Bool
  var zoom: Float
  var recenter: Int
  func makeCoordinator() -> Coordinator { Coordinator(self) }
  func makeUIView(context: Context) -> GMSMapView {
    let options = GMSMapViewOptions()
    options.camera = GMSCameraPosition(latitude: 47.101, longitude: 28.714, zoom: zoom)
    let map = GMSMapView(options: options)
    map.delegate = context.coordinator
    map.settings.compassButton = false
    map.padding = UIEdgeInsets(top: 50, left: 0, bottom: 0, right: 0)
    return map
  }
  func updateUIView(_ map: GMSMapView, context: Context) {
    context.coordinator.parent = self
    map.mapType = satellite ? .satellite : .normal
    map.clear()
    for vessel in vessels {
      let marker = GMSMarker(position: vessel.coordinate)
      marker.title = vessel.name
      marker.snippet = "#\(vessel.id) · \(vessel.status.rawValue) · \(vessel.battery)%"
      marker.userData = vessel.id
      marker.icon = GMSMarker.markerImage(with: UIColor(vessel.status.color))
      marker.map = map
      if vessel.status == .active {
        let path = GMSMutablePath()
        vessel.route.forEach { path.add($0) }
        let line = GMSPolyline(path: path)
        line.strokeColor = UIColor(Brand.forest)
        line.strokeWidth = 2
        line.map = map
      }
    }
    if context.coordinator.lastRecenter != recenter,
      let v = vessels.first(where: { $0.id == selectedID })
    {
      map.animate(to: GMSCameraPosition(target: v.coordinate, zoom: zoom))
      context.coordinator.lastRecenter = recenter
    }
  }
  final class Coordinator: NSObject, GMSMapViewDelegate {
    var parent: GoogleVesselMap
    var lastRecenter = -1
    init(_ parent: GoogleVesselMap) { self.parent = parent }
    func mapView(_ mapView: GMSMapView, didTap marker: GMSMarker) -> Bool {
      if let id = marker.userData as? String { parent.selectedID = id }
      return false
    }
  }
}
