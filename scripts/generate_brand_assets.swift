import AppKit
import ImageIO
import UniformTypeIdentifiers

// Vector geometry matching Brand/thaloss-symbol.svg. Run from the repository root:
// swift scripts/generate_brand_assets.swift
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let assets = root.appendingPathComponent("Thaloss/Assets.xcassets")
let deep = CGColor(red: 15 / 255, green: 46 / 255, blue: 39 / 255, alpha: 1)
let sand = CGColor(red: 244 / 255, green: 240 / 255, blue: 230 / 255, alpha: 1)
let ink = CGColor(red: 11 / 255, green: 31 / 255, blue: 26 / 255, alpha: 1)

func render(width: Int, height: Int, icon: Bool, to url: URL) throws {
  let alpha = icon ? CGImageAlphaInfo.noneSkipLast : .premultipliedLast
  let context = CGContext(
    data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: alpha.rawValue)!
  if icon {
    context.setFillColor(deep)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
  } else {
    context.clear(CGRect(x: 0, y: 0, width: width, height: height))
    context.translateBy(x: -248, y: -236)
  }
  context.setFillColor(icon ? sand : ink)
  let t = CGMutablePath()
  t.addRect(CGRect(x: 248, y: 670, width: 528, height: 118))
  t.addRect(CGRect(x: 453, y: 236, width: 118, height: 434))
  context.addPath(t)
  context.fillPath()
  let destination = CGImageDestinationCreateWithURL(
    url as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(destination, context.makeImage()!, nil)
  guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
}
let symbol = assets.appendingPathComponent("ThalossMark.imageset")
try FileManager.default.createDirectory(at: symbol, withIntermediateDirectories: true)
try render(
  width: 528, height: 552, icon: false, to: symbol.appendingPathComponent("ThalossMark.png"))
try render(
  width: 1024, height: 1024, icon: true,
  to: assets.appendingPathComponent("AppIcon.appiconset/AppIcon.png"))
let metadata = """
  {"images":[{"filename":"ThalossMark.png","idiom":"universal"}],"info":{"author":"xcode","version":1}}
  """
try Data(metadata.utf8).write(to: symbol.appendingPathComponent("Contents.json"))
print("Generated centered T symbol and 1024 × 1024 app icon.")
