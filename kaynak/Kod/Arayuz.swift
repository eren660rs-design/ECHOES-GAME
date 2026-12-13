import SpriteKit

let yaziTipi = "AvenirNextCondensed-DemiBold"
var dokuBellek: [String: SKTexture] = [:]
func doku(_ ad: String) -> SKTexture {
    if let t = dokuBellek[ad] { return t }
    let y = Bundle.main.resourceURL!
    let u = [y.appendingPathComponent("\(ad).png"), y.appendingPathComponent("\(ad).jpg")].first { FileManager.default.fileExists(atPath: $0.path) }
    guard let u, let s = CGImageSourceCreateWithURL(u as CFURL, nil), let c = CGImageSourceCreateImageAtIndex(s, 0, nil) else { fatalError("Eksik görsel: \(ad)") }
    let t = SKTexture(cgImage: c); if ad.hasPrefix("q_") || ad.hasPrefix("c2_") || ad.hasPrefix("c3_") { t.usesMipmaps = true } // küçültülürken kırpışmasın
    dokuBellek[ad] = t; return t
}
func dokuBirak(_ on: String) { for k in dokuBellek.keys where k.hasPrefix(on) { dokuBellek[k] = nil } }
func yazi(_ m: String, _ b: CGFloat, _ r: NSColor = .white) -> SKLabelNode { let l = SKLabelNode(fontNamed: yaziTipi); l.text = m; l.fontSize = b; l.fontColor = r; l.verticalAlignmentMode = .center; return l }
let tusYazisi = "A D yürü    SPACE / W zıpla    J hızlı vuruş    K ağır vuruş    L kılıç fırlat    M atıl    SPACE + M uzağa atıl    S blok    E Echo Pulse"
let tusYazisi2 = "ESC duraklat     Diğer düzen:  ← → yürü    ↑ zıpla    Z vur    X atıl    C blok    V Echo    B fırlat     Fare:  sol tuş vur, sağ tuş blok"
let turkuaz = NSColor(red: 0.35, green: 0.95, blue: 0.92, alpha: 1), turuncu = NSColor(red: 1, green: 0.55, blue: 0.25, alpha: 1)
/// Dikey renk geçişi ya da çizimle küçük doku üretir.
func cizDoku(_ w: Int, _ h: Int, _ f: (CGContext) -> Void) -> SKTexture {
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    f(c); return SKTexture(cgImage: c.makeImage()!) }
func gecis(_ c: CGContext, _ a: NSColor, _ b: NSColor, _ p: CGPoint, _ q: CGPoint) {
    c.drawLinearGradient(CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: [a.cgColor, b.cgColor] as CFArray, locations: [0, 1])!, start: p, end: q, options: []) }

final class Dugme: SKNode {
    let zemin: SKSpriteNode, etiket: SKLabelNode, is_: () -> Void; var etkin = true { didSet { alpha = etkin ? 1 : 0.4 } }
    init(_ m: String, _ f: @escaping () -> Void) {
        zemin = SKSpriteNode(texture: doku("u_btn")); zemin.size = CGSize(width: 250, height: 62); etiket = yazi(m, 24); etiket.zPosition = 1; is_ = f; super.init(); addChild(zemin); addChild(etiket) }
    required init?(coder: NSCoder) { fatalError() }
    func secili(_ s: Bool) { zemin.texture = doku(s ? "u_btnH" : "u_btn"); zemin.size = CGSize(width: s ? 262 : 250, height: s ? 66 : 62); etiket.fontColor = s ? turkuaz : .white }
    var alan: CGRect { CGRect(x: position.x-125, y: position.y-31, width: 250, height: 62) }
}
/// Klavye ve fareyle gezilen dikey düğme listesi.
final class Menu: SKNode {
    var dugmeler: [Dugme] = [], sec = 0
    init(_ d: [Dugme], x: CGFloat, ust: CGFloat) { super.init(); dugmeler = d
        for (i, b) in d.enumerated() { b.position = CGPoint(x: x, y: ust-CGFloat(i)*72); addChild(b) }; sec = d.firstIndex { $0.etkin } ?? 0; boya() }
    required init?(coder: NSCoder) { fatalError() }
    func boya() { for (i, b) in dugmeler.enumerated() { b.secili(i == sec) } }
    func git(_ y: Int) { repeat { sec = (sec+y+dugmeler.count)%dugmeler.count } while !dugmeler[sec].etkin; boya(); Ses.ortak.cal("tik") }
    func bas() { Ses.ortak.cal("tik"); dugmeler[sec].is_() }
    func fare(_ p: CGPoint, tik: Bool) { for (i, b) in dugmeler.enumerated() where b.etkin && b.alan.contains(p) { if sec != i { sec = i; boya() }; if tik { bas() }; return } }
    func tus(_ k: UInt16) -> Bool { switch k { case 126, 13: git(-1); case 125, 1: git(1); case 36, 76, 49: bas(); default: return false }; return true }
}
func ayarDugmeleri(_ yenile: @escaping () -> Void, _ geri: @escaping () -> Void) -> [Dugme] {
    let d = UserDefaults.standard, kare = d.integer(forKey: "kare") == 30 ? 30 : 60, zor = d.bool(forKey: "zor")
    return [Dugme(zor ? "ZORLUK: NORMAL" : "ZORLUK: KOLAY") { d.set(!zor, forKey: "zor"); yenile() },
            Dugme("SES: \(Ses.ortak.acik ? "AÇIK" : "KAPALI")") { Ses.ortak.acik.toggle(); yenile() },
            Dugme(kare == 60 ? "GÖRÜNTÜ: 60 FPS" : "PİL TASARRUFU: 30 FPS") { d.set(kare == 60 ? 30 : 60, forKey: "kare"); yenile() },
            Dugme("TAM EKRAN") { NSApp.mainWindow?.toggleFullScreen(nil) }, Dugme("GERİ", geri)] }

final class AnaMenu: SKScene {
    var secim: Menu?; let kose = HareketKosesi()
    override func didMove(to view: SKView) {
        anchorPoint = CGPoint(x: 0.5, y: 0.5); backgroundColor = .black; view.preferredFramesPerSecond = 30; Ses.ortak.ortamSesi(true)
        let a = SKSpriteNode(texture: doku("menu")); a.setScale(1280/a.size.width*1.02); a.position.y = 0; addChild(a)
        let g = SKSpriteNode(texture: cizDoku(256, 2) { gecis($0, NSColor(red: 0.02, green: 0.04, blue: 0.07, alpha: 0), NSColor(red: 0.02, green: 0.04, blue: 0.07, alpha: 0.93), CGPoint(x: 60, y: 0), CGPoint(x: 190, y: 0)) }); g.size = CGSize(width: 1280, height: 720); g.zPosition = 1; addChild(g)
        let l = SKSpriteNode(texture: doku("u_logo")); l.setScale(520/l.size.width); l.position = CGPoint(x: 350, y: 225); l.zPosition = 2; addChild(l)
        let bn = max(0, min(Bolum.hepsi.count-1, UserDefaults.standard.integer(forKey: "bolum"))), s = yazi("BÖLÜM \(bn+1): \(Bolum.hepsi[bn].ad)", 20, turkuaz); s.position = CGPoint(x: 350, y: 150); s.zPosition = 2; addChild(s)
        for (i, m) in [tusYazisi, tusYazisi2].enumerated() { let t = yazi(m, i == 0 ? 19 : 15, i == 0 ? .white : NSColor(white: 0.7, alpha: 1)); t.position = CGPoint(x: 0, y: -308-i*25); t.zPosition = 2; addChild(t) }
        let az = SKSpriteNode(color: NSColor(white: 0, alpha: 0.6), size: CGSize(width: 1280, height: 70)); az.position.y = -325; az.zPosition = 1.5; addChild(az)
        kose.position = CGPoint(x: -447, y: 192); kose.zPosition = 3; addChild(kose)
        ana()
    }
    func koy(_ d: [Dugme]) { secim?.removeFromParent(); let m = Menu(d, x: 350, ust: d.count > 4 ? 95 : 80); m.zPosition = 3; addChild(m); secim = m }
    func ana() {
        let k = UserDefaults.standard.integer(forKey: "kayit"), b = UserDefaults.standard.integer(forKey: "bolum"), dv = Dugme("DEVAM ET") { [weak self] in self?.basla(k, b) }; dv.etkin = k > 0 || b > 0
        koy([dv, Dugme("BAŞLA") { [weak self] in self?.yeni(0) }, Dugme("BÖLÜMLER") { [weak self] in self?.bolumler() }, Dugme("AYARLAR") { [weak self] in self?.ayar(0) }, Dugme("ÇIKIŞ") { NSApp.terminate(nil) }]) }
    func ayar(_ s: Int) { koy(ayarDugmeleri({ [weak self] in self?.ayar(self?.secim?.sec ?? 0) }, { [weak self] in self?.ana() })); secim?.sec = s; secim?.boya() }
    func yeni(_ b: Int) { UserDefaults.standard.set(0, forKey: "kayit"); UserDefaults.standard.set(b, forKey: "bolum"); basla(0, b) }
    func bolumler() { koy(Bolum.hepsi.enumerated().map { i, b in Dugme("\(b.no). \(b.ad)") { [weak self] in self?.yeni(i) } }+[Dugme("GERİ") { [weak self] in self?.ana() }]) }
    func basla(_ k: Int, _ b: Int) { guard let v = view else { return }; dokuBirak("menu"); dokuBirak("u_logo"); v.presentScene(Sahne(kayit: k, bolum: b), transition: .fade(with: .black, duration: 0.6)) }
    override func keyDown(with e: NSEvent) { if secim?.tus(e.keyCode) != true { kose.tus(e.keyCode) } }
    override func mouseMoved(with e: NSEvent) { secim?.fare(e.location(in: self), tik: false) }
    override func mouseDown(with e: NSEvent) { let p = e.location(in: self); if !kose.tikla(p) { secim?.fare(p, tik: true) } }
}
