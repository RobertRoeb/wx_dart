import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  // wxDart Native draws its own windows with wxWidgets; the Flutter window
  // only hosts the Dart code and must stay hidden. wxDart Flutter draws into
  // this window. The port is recognised by the bridge library in the bundle
  // (remove it, e.g. with `flutter clean`, when switching back to Flutter).
  static let usesWxDartNative: Bool = FileManager.default.fileExists(
    atPath: (Bundle.main.privateFrameworksPath ?? "") + "/libwxdart.dylib")

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }

  override public func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) {
    super.order(place, relativeTo: otherWin)
    if MainFlutterWindow.usesWxDartNative {
      self.setIsVisible(false)
    }
  }
}
