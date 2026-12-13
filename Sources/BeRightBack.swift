import AppKit
import ScreenSaver
import AVFoundation
import QuartzCore

@objc(BRBScreenSaverView)
public final class BRBScreenSaverView: ScreenSaverView {
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var videoLayer: AVPlayerLayer?
    private let heading = NSTextField(labelWithString: "Be right back.")
    private let subheading = NSTextField(labelWithString: "Check back soon.")
    private var started: TimeInterval = 0
    private var settingsWindow: NSWindow?
    private var textInput: NSTextField?
    private let defaults = ScreenSaverDefaults(forModuleWithName: "local.bestcomm.BeRightBack")!
    public override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        animationTimeInterval = 1.0 / 20
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
        defaults.register(defaults: ["subtitle": "Check back soon."])
        for label in [heading, subheading] {
            label.textColor = NSColor(white: 0.96, alpha: 1)
            label.alignment = .center
            label.isSelectable = false
            label.lineBreakMode = .byTruncatingTail
            addSubview(label)
        }
        let bundle = Bundle(for: BRBScreenSaverView.self)
        if let url = bundle.url(forResource: "apple-outline", withExtension: "mp4") ?? Bundle.main.url(forResource: "apple-outline", withExtension: "mp4") {
            let queue = AVQueuePlayer()
            queue.isMuted = true
            player = queue
            looper = AVPlayerLooper(player: queue, templateItem: AVPlayerItem(url: url))
            let video = AVPlayerLayer(player: queue)
            video.videoGravity = .resizeAspect
            layer?.insertSublayer(video, at: 0)
            videoLayer = video
        }
        refreshText()
    }
    required init?(coder: NSCoder) { super.init(coder: coder); return nil }
    private func refreshText() { subheading.stringValue = defaults.string(forKey: "subtitle") ?? "Check back soon."; needsLayout = true }
    public override func layout() {
        super.layout()
        let scale = min(bounds.width / 1100, bounds.height / 720)
        let t = started == 0 ? 0 : Date.timeIntervalSinceReferenceDate - started
        let driftX = isPreview ? 0 : sin(t / 61) * 9 * scale
        let driftY = isPreview ? 0 : sin(t / 79) * 7 * scale
        let cx = bounds.midX + driftX
        let bottom = bounds.midY - 196 * scale + driftY
        CATransaction.begin(); CATransaction.setDisableActions(true)
        videoLayer?.frame = NSRect(x: cx - 450 * scale, y: bottom + 130 * scale, width: 900 * scale, height: 280 * scale)
        CATransaction.commit()
        heading.font = .systemFont(ofSize: 54 * scale, weight: .medium)
        heading.frame = NSRect(x: cx - 480 * scale, y: bottom + 48 * scale, width: 960 * scale, height: 72 * scale)
        subheading.font = .systemFont(ofSize: 21 * scale, weight: .regular)
        subheading.frame = NSRect(x: cx - 480 * scale, y: bottom + 10 * scale, width: 960 * scale, height: 34 * scale)
    }
    public override func startAnimation() { super.startAnimation(); started = Date.timeIntervalSinceReferenceDate; refreshText(); player?.play() }
    public override func stopAnimation() { player?.pause(); super.stopAnimation() }
    public override func animateOneFrame() { needsLayout = true }
    public override func draw(_ dirtyRect: NSRect) { NSColor.black.setFill(); dirtyRect.fill() }
    public override var hasConfigureSheet: Bool { true }
    public override var configureSheet: NSWindow? {
        let window = NSWindow(contentRect: NSRect(x:0,y:0,width:430,height:180), styleMask:[.titled], backing:.buffered, defer:false)
        window.title = "Be Right Back 설정"
        let label = NSTextField(labelWithString:"아래에 표시할 문구 (비워 두면 숨김)")
        label.frame = NSRect(x:24,y:122,width:380,height:22)
        let input = NSTextField(string:defaults.string(forKey:"subtitle") ?? "Check back soon.")
        input.frame = NSRect(x:24,y:79,width:382,height:29)
        let save = NSButton(title:"저장",target:self,action:#selector(saveSettings))
        save.keyEquivalent = "\r"; save.frame = NSRect(x:313,y:20,width:90,height:30)
        let cancel = NSButton(title:"취소",target:self,action:#selector(cancelSettings))
        cancel.keyEquivalent = "\u{1b}"; cancel.frame = NSRect(x:215,y:20,width:90,height:30)
        [label,input,save,cancel].forEach {window.contentView?.addSubview($0)}
        settingsWindow = window; textInput = input
        return window
    }
    @objc private func saveSettings() { defaults.set(String((textInput?.stringValue ?? "").prefix(100)),forKey:"subtitle"); defaults.synchronize(); refreshText(); closeSettings() }
    @objc private func cancelSettings() { closeSettings() }
    private func closeSettings() { if let w=settingsWindow { w.sheetParent?.endSheet(w); w.orderOut(nil) }; settingsWindow=nil; textInput=nil }
    public func capturePreview(to path: String) throws {
        layoutSubtreeIfNeeded()
        guard let url = Bundle(for: BRBScreenSaverView.self).url(forResource:"apple-outline",withExtension:"mp4") ?? Bundle.main.url(forResource:"apple-outline",withExtension:"mp4") else {throw NSError(domain:"BRB",code:1)}
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url:url))
        generator.appliesPreferredTrackTransform = true
        let frame = try generator.copyCGImage(at:CMTime(seconds:3,preferredTimescale:600),actualTime:nil)
        let image = NSImage(size:bounds.size)
        image.lockFocus()
        NSColor.black.setFill();bounds.fill()
        if let area=videoLayer?.frame {
            let ratio=CGFloat(frame.width)/CGFloat(frame.height),h=area.height,w=h*ratio
            NSImage(cgImage:frame,size:.zero).draw(in:NSRect(x:area.midX-w/2,y:area.minY,width:w,height:h))
        }
        for label in [heading,subheading] {
            let para=NSMutableParagraphStyle();para.alignment = .center
            (label.stringValue as NSString).draw(in:label.frame,withAttributes:[.font:label.font!,.foregroundColor:label.textColor!,.paragraphStyle:para])
        }
        image.unlockFocus()
        let rep=NSBitmapImageRep(data:image.tiffRepresentation!)!
        try rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:path))
    }
    public var playbackOK: Bool { player?.currentItem?.status == .readyToPlay && (player?.currentTime().seconds ?? 0)>0 }
    // Used by the build smoke test to detect view/player accumulation.
    public var diagnostic: [String:Int] { ["labels":subviews.count,"videoLayers":layer?.sublayers?.filter {$0 is AVPlayerLayer}.count ?? 0,"playerItems":player?.items().count ?? 0] }
}
