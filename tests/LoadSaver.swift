import AppKit
import ScreenSaver
let app=NSApplication.shared
let bundle=Bundle(path:CommandLine.arguments[1])!
try bundle.loadAndReturnError()
guard let cls=bundle.principalClass as? ScreenSaverView.Type else {fatalError("Missing ScreenSaverView principal class")}
for size in [NSSize(width:320,height:200),NSSize(width:1920,height:1080)] {
 guard let view=cls.init(frame:NSRect(origin:.zero,size:size),isPreview:true) else {fatalError("Cannot initialize screensaver")}
 view.startAnimation();view.layoutSubtreeIfNeeded();view.animateOneFrame();view.stopAnimation()
 assert(view.hasConfigureSheet);assert(view.configureSheet != nil)
}
print("PASS: actual .saver bundle loads; preview/full-size initialization and configuration sheet")
