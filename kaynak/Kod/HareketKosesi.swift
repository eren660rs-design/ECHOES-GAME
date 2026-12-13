// Ana menüdeki köşe: hareketleri tuşlarıyla birlikte sırayla canlandırır. Tıklama, ← → / A D ya da hareketin kendi tuşuyla gezilir.
import SpriteKit

final class HareketKosesi: SKNode {
    struct Hareket { let ad: String, tuslar: [String], aciklama: String, kod: UInt16 }
    static let liste = [Hareket(ad: "YÜRÜ", tuslar: ["A", "D"], aciklama: "Sola ve sağa koş", kod: 999),
        Hareket(ad: "ZIPLA", tuslar: ["SPACE"], aciklama: "Basılı tutarsan daha yükseğe", kod: 999),
        Hareket(ad: "HIZLI VURUŞ", tuslar: ["J"], aciklama: "Basılı tut, kombo yap", kod: 38),
        Hareket(ad: "AĞIR VURUŞ", tuslar: ["K"], aciklama: "Yavaş ama çok güçlü", kod: 40),
        Hareket(ad: "KILIÇ FIRLAT", tuslar: ["L"], aciklama: "Gider, vurur, eline döner", kod: 37),
        Hareket(ad: "ATIL", tuslar: ["M"], aciklama: "Atılırken hasar almazsın", kod: 46),
        Hareket(ad: "UZAĞA ATIL", tuslar: ["SPACE", "M"], aciklama: "İkisine birlikte bas", kod: 999),
        Hareket(ad: "BLOK", tuslar: ["S"], aciklama: "Tam vuruş anında: karşı atak", kod: 999),
        Hareket(ad: "ECHO PULSE", tuslar: ["E"], aciklama: "Sersemletir, kapıları açar", kod: 14)]
    static let en = 350.0, boy = 300.0
    let sahne = SKNode(), tusD = SKNode(), ad = yazi("", 25), acik = yazi("", 17, NSColor(white: 0.78, alpha: 1)), kahraman = SKSpriteNode()
    var noktalar: [SKSpriteNode] = [], no = 0
    let zemin = -42.0, olcek = 0.56

    override init() { super.init()
        let w = HareketKosesi.en, h = HareketKosesi.boy
        let p = SKShapeNode(rectOf: CGSize(width: w, height: h), cornerRadius: 6); p.fillColor = NSColor(red: 0.02, green: 0.05, blue: 0.08, alpha: 0.84); p.strokeColor = turkuaz.withAlphaComponent(0.55); p.lineWidth = 1.5; addChild(p)
        let b = yazi("HAREKETLER", 19, turkuaz); b.position.y = h/2-22; b.zPosition = 1; addChild(b)
        let c = SKSpriteNode(color: turkuaz.withAlphaComponent(0.35), size: CGSize(width: w-60, height: 2)); c.position.y = zemin-1; c.zPosition = 1; addChild(c)
        let kirp = SKCropNode(); kirp.maskNode = SKSpriteNode(color: .white, size: CGSize(width: w-6, height: 180)); kirp.maskNode!.position.y = 20; kirp.zPosition = 2; kirp.addChild(sahne); addChild(kirp)
        tusD.position.y = -70; tusD.zPosition = 3; addChild(tusD); ad.verticalAlignmentMode = .baseline; acik.verticalAlignmentMode = .baseline; ad.position.y = -79; ad.zPosition = 3; addChild(ad); acik.position.y = -109; acik.zPosition = 3; addChild(acik)
        for i in HareketKosesi.liste.indices { let n = SKSpriteNode(color: .white, size: CGSize(width: 16, height: 4)); n.position = CGPoint(x: (Double(i)-Double(HareketKosesi.liste.count-1)/2)*23, y: -h/2+17); n.zPosition = 3; addChild(n); noktalar.append(n) }
        goster(0) }
    required init?(coder: NSCoder) { fatalError() }

    func tikla(_ p: CGPoint) -> Bool { guard abs(p.x-position.x) < HareketKosesi.en/2, abs(p.y-position.y) < HareketKosesi.boy/2 else { return false }; goster(no+(p.x < position.x-HareketKosesi.en/4 ? -1 : 1)); return true }
    func tus(_ k: UInt16) { switch k { case 123, 0: goster(no-1); case 124, 2: goster(no+1); default: if let i = HareketKosesi.liste.firstIndex(where: { $0.kod == k }) { goster(i) } } }

    func goster(_ i: Int) {
        let n = HareketKosesi.liste.count; no = (i+n)%n; let m = HareketKosesi.liste[no]
        for (j, d) in noktalar.enumerated() { d.color = j == no ? turkuaz : NSColor(white: 0.35, alpha: 1) }
        // tuşlar ve ad yan yana ortalanır
        tusD.removeAllChildren(); var x = 0.0
        for (j, t) in m.tuslar.enumerated() {
            if j > 0 && m.tuslar[0] == "SPACE" { let a = yazi("+", 22); a.position.x = x+6; tusD.addChild(a); x += 18 }
            let k = SKSpriteNode(texture: t == "SPACE" ? doku("k_space") : nil); if t == "SPACE" { k.setScale(34/k.size.height) } else { k.color = NSColor(red: 0.16, green: 0.26, blue: 0.33, alpha: 1); k.size = CGSize(width: 34, height: 34); let l = yazi(t, 21); l.zPosition = 1; k.addChild(l) }
            k.position.x = x+k.size.width/2; tusD.addChild(k); x += k.size.width+6 }
        ad.text = m.ad; acik.text = m.aciklama; let top = x+8+ad.frame.width; tusD.position.x = -top/2; ad.position.x = -top/2+x+8+ad.frame.width/2
        oynat(); removeAction(forKey: "tur"); run(.sequence([.wait(forDuration: 3.4), .run { [weak self] in guard let s = self else { return }; s.goster(s.no+1) }]), withKey: "tur") }

    // ---- canlandırma
    func poz(_ t: String) -> SKAction { .run { [unowned self] in let d = doku(t); kahraman.texture = d; kahraman.xScale = 1; kahraman.yScale = 1; kahraman.size = d.size(); kahraman.anchorPoint = CGPoint(x: 0.5, y: t.hasPrefix("k_") ? 0.1525 : 0.058); kahraman.setScale(olcek) } }
    func kareler(_ t: [String], _ sn: Double) -> SKAction { .sequence(t.flatMap { [poz($0), .wait(forDuration: sn)] }) }
    func efekt(_ on: String, _ n: Int, _ x: Double, _ y: Double, _ o: Double, _ sn: Double) -> SKAction { .run { [unowned self] in let s = SKSpriteNode(texture: doku(on+"0")); s.setScale(o); s.position = CGPoint(x: kahraman.position.x+x, y: zemin+y); s.zPosition = 2
        s.run(.sequence([.animate(with: (0..<n).map { doku("\(on)\($0)") }, timePerFrame: sn), .removeFromParent()])); sahne.addChild(s) } }
    func iz(_ n: Int, _ sn: Double) -> SKAction { .repeat(.sequence([.run { [unowned self] in let z = kahraman.copy() as! SKSpriteNode; z.removeAllActions(); z.color = turkuaz; z.colorBlendFactor = 0.8; z.alpha = 0.5; z.zPosition = 0; z.run(.sequence([.fadeOut(withDuration: 0.3), .removeFromParent()])); sahne.addChild(z) }, .wait(forDuration: sn)]), count: n) }
    func kilic() -> SKAction { .run { [unowned self] in let s = SKSpriteNode(texture: doku("x_firlat1")); s.size = CGSize(width: 120, height: 64); s.anchorPoint = CGPoint(x: 0.603, y: 0.517); s.position = CGPoint(x: kahraman.position.x+35, y: zemin+60); s.zPosition = 2; sahne.addChild(s)
        s.run(.repeatForever(.animate(with: (1...3).map { doku("x_firlat\($0)") }, timePerFrame: 0.045)))
        let git = SKAction.moveBy(x: 195, y: 0, duration: 0.45), don = SKAction.moveBy(x: -195, y: 0, duration: 0.4); git.timingMode = .easeOut; don.timingMode = .easeIn
        s.run(.sequence([git, .run { s.xScale = -abs(s.xScale) }, don, .removeFromParent()])) } }
    func oynat() {
        sahne.removeAllChildren(); kahraman.removeAllActions(); sahne.addChild(kahraman); kahraman.zPosition = 1
        let dur = kareler(["h_idle0", "h_idle1", "h_idle2"], 0.16); var bas = 0.0; let a: SKAction
        switch no {
        case 0: a = kareler((0..<6).map { "h_run\($0)" }, 0.1)
        case 1: let c = SKAction.moveBy(x: 0, y: 62, duration: 0.3), i = SKAction.moveBy(x: 0, y: -62, duration: 0.28); c.timingMode = .easeOut; i.timingMode = .easeIn
            a = .sequence([dur, kareler(["h_jump0"], 0.09), poz("h_jump1"), c, poz("h_jump2"), i, kareler(["h_jump0"], 0.1)])
        case 2: bas = -20; a = .sequence([kareler((0..<5).map { "h_atk\($0)" }, 0.07), kareler((0..<5).map { "h_atk\($0)" }, 0.07), dur])
        case 3: bas = -20; a = .sequence([kareler(["h_atk0"], 0.26), kareler(["h_atk1"], 0.08), efekt("x_slash", 5, 45, 45, 0.75, 0.05), kareler(["h_atk2", "h_atk3", "h_atk4"], 0.13), dur])
        case 4: bas = -105; a = .sequence([dur, kareler(["h_atk0", "h_atk1"], 0.07), kilic(), kareler(["k_e3"], 0.86), dur])
        case 5: bas = -55; a = .sequence([dur, poz("h_jump3"), .moveBy(x: 110, y: 0, duration: 0.18), kareler(["h_jump0"], 0.12), dur, .fadeOut(withDuration: 0.1), .moveTo(x: -55, duration: 0), .fadeIn(withDuration: 0.1)])
        case 6: bas = -125; a = .sequence([dur, poz("h_jump3"), .group([.sequence([.moveBy(x: 75, y: 20, duration: 0.14), .moveBy(x: 125, y: 0, duration: 0.2), .moveBy(x: 45, y: -20, duration: 0.1)]), iz(12, 0.035)]), kareler(["h_jump0"], 0.12), dur, .fadeOut(withDuration: 0.1), .moveTo(x: -125, duration: 0), .fadeIn(withDuration: 0.1)])
        case 7: a = .sequence([dur, kareler(["k_b0"], 0.07), kareler(["k_b1"], 0.4), efekt("x_hit", 4, 40, 48, 0.6, 0.05), kareler(["k_b2"], 0.25), kareler(["k_b1"], 0.25)])
        default: a = .sequence([dur, kareler(["k_e0"], 0.14), efekt("x_pulse", 5, 0, 45, 0.95, 0.08), kareler(["k_e1", "k_e2", "k_e2"], 0.13), kareler(["k_e3"], 0.2)]) }
        kahraman.position = CGPoint(x: bas, y: zemin); kahraman.alpha = 1; kahraman.run(.repeatForever(a)) }
}
