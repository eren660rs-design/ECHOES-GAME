import SpriteKit

final class Gorunum: SKView { override var acceptsFirstResponder: Bool { true }
    /// Çizim çözünürlüğünü en fazla 1920 piksel genişlikle sınırlar: kaynak çizimler zaten bu netlikte, ekran tamponları küçülür.
    func sinirla() { guard let p = window?.backingScaleFactor, bounds.width > 0 else { return }; let o = min(p, 1920/bounds.width); func gez(_ l: CALayer) { if abs(l.contentsScale-o) > 0.01 { l.contentsScale = o }; if let m = l as? CAMetalLayer { let b = CGSize(width: (l.bounds.width*o).rounded(), height: (l.bounds.height*o).rounded()); if m.drawableSize != b { m.drawableSize = b }; if CommandLine.arguments.contains("--demo") { print("cizim", m.drawableSize) } }; l.sublayers?.forEach(gez) }; if let l = layer { gez(l) } }
    override func layout() { super.layout(); sinirla() }
    override func viewDidChangeBackingProperties() { super.viewDidChangeBackingProperties(); sinirla() }
    override func updateTrackingAreas() { super.updateTrackingAreas(); trackingAreas.forEach(removeTrackingArea); addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .activeInKeyWindow], owner: self)) }
    override func mouseMoved(with e: NSEvent) { scene?.mouseMoved(with: e) } }

final class Uygulama: NSObject, NSApplicationDelegate {
    var pencere: NSWindow!, v: Gorunum!
    func applicationDidFinishLaunching(_ n: Notification) {
        let a = CommandLine.arguments
        pencere = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1280, height: 720), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        pencere.title = "ECHOES"; pencere.contentAspectRatio = NSSize(width: 16, height: 9); pencere.contentMinSize = NSSize(width: 800, height: 450); pencere.collectionBehavior = .fullScreenPrimary; pencere.backgroundColor = .black; pencere.center()
        v = Gorunum(frame: pencere.contentLayoutRect); v.ignoresSiblingOrder = true; v.preferredFramesPerSecond = 60; pencere.contentView = v
        let m = NSMenu(), i = NSMenuItem(), s = NSMenu(); m.addItem(i); i.submenu = s; s.addItem(withTitle: "Tam Ekran", action: #selector(NSWindow.toggleFullScreen(_:)), keyEquivalent: "f").keyEquivalentModifierMask = [.command, .control]; s.addItem(withTitle: "ECHOES'ten Çık", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"); NSApp.mainMenu = m
        if let d = a.firstIndex(of: "--demo") { // --demo <klasör> [kayıt] [saniye] [bölüm]: bot oynar, 4 saniyede bir kare kaydeder
            let kayit = a.count > d+2 ? Int(a[d+2]) ?? 0 : 0, sc = Sahne(kayit: kayit, bolum: a.count > d+4 ? (Int(a[d+4]) ?? 1)-1 : 0, bot: Bot()); sc.bot?.blokcu = true; Ses.ortak.sessiz = true; v.presentScene(sc); var k = 0
            if a[d+1] != "-" { Timer.scheduledTimer(withTimeInterval: a.count > d+3 ? Double(a[d+3]) ?? 4 : 4, repeats: true) { [unowned self] _ in autoreleasepool { guard let sc = v.scene, let c = v.texture(from: sc)?.cgImage() else { return }
                try? NSBitmapImageRep(cgImage: c).representation(using: .jpeg, properties: [.compressionFactor: 0.8])?.write(to: URL(fileURLWithPath: "\(a[d+1])/\(String(format: "%02d", k)).jpg")); k += 1 } } }
        } else { let sc = AnaMenu(size: CGSize(width: 1280, height: 720)); sc.scaleMode = .aspectFit; v.presentScene(sc) }
        if let t = a.firstIndex(of: "--tustest") { TusTesti(pencere, v, a[t+1]).basla() }
        pencere.makeKeyAndOrderFront(nil); v.sinirla(); DispatchQueue.main.asyncAfter(deadline: .now()+1) { [unowned self] in v.sinirla() }; pencere.makeFirstResponder(v); NSApp.activate(ignoringOtherApps: true)
    }
    // arka planda hiçbir şey çizilmez, hesaplanmaz
    func applicationDidResignActive(_ n: Notification) { guard !CommandLine.arguments.contains(where: { $0 == "--demo" || $0 == "--tustest" }) else { return }; if let s = v.scene as? Sahne, !s.durdu { s.dur() }; Ses.ortak.ortamSesi(false); v.isPaused = true }
    func applicationDidBecomeActive(_ n: Notification) { v?.isPaused = false; if let s = v?.scene as? Sahne { s.onceki = 0; if !s.durdu { Ses.ortak.ortamSesi(true) } } else { Ses.ortak.ortamSesi(true) } }
    func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { true }
}
let app = NSApplication.shared; app.setActivationPolicy(.regular); let u = Uygulama(); app.delegate = u; app.run()
