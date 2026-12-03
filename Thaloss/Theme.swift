import SwiftUI

enum Brand {
  static let ink = Color(hex: 0x0B1F1A)
  static let deep = Color(hex: 0x0F2E27)
  static let forest = Color(hex: 0x1E4A3D)
  static let algae = Color(hex: 0x5FA987)
  static let pale = Color(hex: 0x9FCBB2)
  static let sand = Color(hex: 0xF4F0E6)
  static let sand2 = Color(hex: 0xECE5D3)
  static let paper = Color(hex: 0xFBFAF6)
  static let amber = Color(hex: 0xC9974F)
  static let muted = Color(hex: 0x5C6A64)
  static let line = ink.opacity(0.12)
  static func display(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
    .custom("SpaceGrotesk-Light", size: size, relativeTo: .title).weight(weight)
  }
  static func body(_ size: CGFloat = 14, weight: Font.Weight = .regular) -> Font {
    .custom("Inter-Regular", size: size, relativeTo: .body).weight(weight)
  }
  static func mono(_ size: CGFloat = 10) -> Font {
    .custom("IBMPlexMono-Regular", size: size, relativeTo: .caption)
  }
}
extension Color {
  init(hex: UInt32) {
    self.init(
      red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255,
      blue: Double(hex & 255) / 255)
  }
}
struct Eyebrow: View {
  var text: String
  var light = false
  var body: some View {
    HStack(spacing: 8) {
      Rectangle().fill(Brand.amber).frame(width: 18, height: 1)
      Text(text.uppercased()).font(Brand.mono(10)).tracking(1.7)
    }.foregroundStyle(light ? Brand.pale : Brand.forest)
  }
}
struct DemoBadge: View {
  var body: some View {
    HStack(spacing: 5) {
      Circle().fill(Brand.amber).frame(width: 5, height: 5)
      Text("DEMO").font(Brand.mono(9)).tracking(1.3)
    }
    .padding(.horizontal, 10).padding(.vertical, 7)
    .background(Brand.sand2, in: Capsule()).foregroundStyle(Brand.forest)
    .accessibilityLabel("Demo: simulated data")
  }
}
struct StatusPill: View {
  @EnvironmentObject var store: DemoStore
  let status: DeviceStatus
  var light = false
  var body: some View {
    HStack(spacing: 5) {
      Circle().fill(status == .active && light ? Brand.pale : status.color).frame(
        width: 5, height: 5)
      Text(status.title(store)).font(Brand.body(11, weight: .medium))
    }.foregroundStyle(light ? Brand.paper : status.color)
      .padding(.horizontal, 9).padding(.vertical, 6)
      .background(light ? Color.white.opacity(0.08) : status.color.opacity(0.08), in: Capsule())
  }
}
struct Surface<Content: View>: View {
  var padding: CGFloat = 18
  @ViewBuilder var content: Content
  var body: some View {
    content.padding(padding).background(Brand.paper, in: RoundedRectangle(cornerRadius: 18))
      .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Brand.line, lineWidth: 0.7))
  }
}
struct SectionHeading: View {
  let title: String
  var detail: String? = nil
  var body: some View {
    HStack(alignment: .firstTextBaseline) {
      Text(title).font(Brand.display(20)).foregroundStyle(Brand.ink)
      Spacer()
      if let detail { Text(detail).font(Brand.mono(10)).foregroundStyle(Brand.muted) }
    }
  }
}
struct RoundButton: View {
  var symbol: String
  var label: String
  var action: () -> Void
  var body: some View {
    Button(action: action) {
      Image(systemName: symbol).font(.system(size: 17, weight: .medium)).frame(
        width: 44, height: 44
      )
      .background(Brand.paper, in: Circle()).overlay(
        Circle().strokeBorder(Brand.line, lineWidth: 1))
    }.foregroundStyle(Brand.forest).accessibilityLabel(label)
  }
}
struct PrimaryButton: View {
  var title: String
  var symbol = "arrow.up.right"
  var action: () -> Void
  var body: some View {
    Button(action: action) {
      HStack {
        Text(title).font(Brand.body(13, weight: .semibold))
        Spacer()
        Image(systemName: symbol).font(.system(size: 13, weight: .semibold))
          .frame(width: 29, height: 29).background(Brand.amber, in: Circle()).foregroundStyle(
            Brand.ink)
      }.padding(.leading, 17).padding(.trailing, 7).padding(.vertical, 7)
        .background(Brand.forest, in: Capsule()).foregroundStyle(Brand.paper)
    }.buttonStyle(.plain)
  }
}
struct MetricTile: View {
  var symbol: String
  var value: String
  var unit = ""
  var label: String
  var body: some View {
    Surface(padding: 15) {
      VStack(alignment: .leading, spacing: 11) {
        Image(systemName: symbol).font(.system(size: 17)).foregroundStyle(Brand.forest)
        HStack(alignment: .firstTextBaseline, spacing: 3) {
          Text(value).font(Brand.display(27))
          Text(unit).font(Brand.mono(10)).foregroundStyle(Brand.muted)
        }.foregroundStyle(Brand.ink).lineLimit(1).minimumScaleFactor(0.7)
        Text(label).font(Brand.body(11)).foregroundStyle(Brand.muted)
      }.frame(maxWidth: .infinity, alignment: .leading)
    }
  }
}
