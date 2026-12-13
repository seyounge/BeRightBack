import AppKit
import AVFoundation
import ScreenSaver
@main
struct Preview {
 static func main() {
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    let window = NSWindow(contentRect:NSRect(x:0,y:0,width:1100,height:720),styleMask:[.titled,.closable,.miniaturizable,.resizable],backing:.buffered,defer:false)
    window.title = "Be Right Back — 미리보기 (⌃⌘F 전체 화면)"
    let view = BRBScreenSaverView(frame:window.contentView!.bounds,isPreview:false)!
    view.autoresizingMask = [.width,.height]; window.contentView = view
    window.collectionBehavior = [.fullScreenPrimary]
    window.center();window.makeKeyAndOrderFront(nil);app.activate(ignoringOtherApps:true);view.startAnimation()
    let timer = Timer.scheduledTimer(withTimeInterval:0.05,repeats:true){_ in view.animateOneFrame()}
    let menu = NSMenu();let item = NSMenuItem();menu.addItem(item);let sub=NSMenu();sub.addItem(withTitle:"Be Right Back 종료",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q");item.submenu=sub;app.mainMenu=menu
    NotificationCenter.default.addObserver(forName:NSWindow.willCloseNotification,object:window,queue:.main){_ in timer.invalidate();view.stopAnimation();app.terminate(nil)}
    if CommandLine.arguments.contains("--smoke-test") {
      for _ in 0..<20 {view.stopAnimation();view.startAnimation();view.setFrameSize(NSSize(width:800,height:600));view.layoutSubtreeIfNeeded()}
      RunLoop.current.run(until:Date(timeIntervalSinceNow:3))
      guard view.playbackOK else {fatalError("Video playback did not become ready")}
      try! view.capturePreview(to: "build/preview.png")
      let d=view.diagnostic
      guard d["labels"]==2 && d["videoLayers"]==1 else {fatalError("Unexpected view accumulation: \(d)")}
      print("PASS: 20 start/stop/resize cycles; \(d)")
      view.stopAnimation();return
    }
    app.run()
 }
}
