import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController.init()
    var windowFrame = self.frame
    windowFrame.size = NSSize(width: 450, height: 200)
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.center()
    
    self.styleMask.insert(.fullSizeContentView)
    self.titlebarAppearsTransparent = true
    self.titleVisibility = .hidden

    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(
      name: "com.example.macColorPicker/picker",
      binaryMessenger: flutterViewController.engine.binaryMessenger)

    channel.setMethodCallHandler { (call, result) in
      if call.method == "pickColor" {
        if #available(macOS 10.15, *) {
          let sampler = NSColorSampler()
          sampler.show { selectedColor in
            if let color = selectedColor {
              if let rgbColor = color.usingColorSpace(.sRGB) {
                let r = Int(rgbColor.redComponent * 255)
                let g = Int(rgbColor.greenComponent * 255)
                let b = Int(rgbColor.blueComponent * 255)
                let a = Int(rgbColor.alphaComponent * 255)
                let colorInt = (a << 24) | (r << 16) | (g << 8) | b
                result(colorInt)
              } else {
                result(FlutterError(code: "COLOR_CONVERSION_FAILED", message: "Failed to convert color", details: nil))
              }
            } else {
              result(nil) // User cancelled
            }
          }
        } else {
          result(FlutterError(code: "UNSUPPORTED_VERSION", message: "macOS 10.15 or later required", details: nil))
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
  }
}
