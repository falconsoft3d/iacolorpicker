import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }
  
  override func applicationDidFinishLaunching(_ notification: Notification) {
    // Solicitar permisos de captura de pantalla
    if #available(macOS 10.15, *) {
      CGRequestScreenCaptureAccess()
    }
  }
}