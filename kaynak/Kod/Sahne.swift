import SpriteKit

final class Sahne: SKScene {
    let o: Oyun, dunya = SKNode(), kamera = SKCameraNode(), bot: Bot?
    var g = Girdi(), basili = Set<UInt16>(), birikim = 0.0, onceki = 0.0, saat = 0.0
    let kahraman = SKSpriteNode(); var parcalar: [(Double, Double, SKNode)] = []
    var dugum: [ObjectIdentifier: SKSpriteNode] = [:], bar: [ObjectIdentifier: SKSpriteNode] = [:], mermiD: [SKSpriteNode] = [], kalpD: [SKSpriteNode] = [], hareketD: [SKSpriteNode] = [], kapiD: [SKNode] = [], buharD: [SKSpriteNode] = [], cekirdek: [SKSpriteNode] = [], ipucu: [(Double, Double, SKNode)] = [], tozlar: [(SKSpriteNode, Double, Double, Double)] = []
    let perde = SKSpriteNode(); var arka: [SKNode] = [], arkaNo = [-1]
    let canD = SKSpriteNode(), enerjiD = SKSpriteNode(), kizil = SKSpriteNode(color: NSColor(red: 0.8, green: 0.05, blue: 0.05, alpha: 1), size: CGSize(width: 1300, height: 740)), soz = yazi("", 24), sozZemin = SKSpriteNode(color: NSColor(white: 0, alpha: 0.6), size: CGSize(width: 10, height: 46)), duyuru = yazi("", 44, turkuaz), bossCan = SKSpriteNode(color: turuncu, size: CGSize(width: 560, height: 12)), bossHud = SKNode()
    var secim: Menu?, duraklat = SKNode(), durdu = false, sarsinti = 0.0, camX: Double, camY = 0.0, gCan = 1.0, gEn = 1.0, bitti = false
    let kilicD = SKSpriteNode(); var izSaat = 0.0
    let isinD = SKSpriteNode(), alanD = SKSpriteNode()
    var canDoku = SKTexture(), enDoku = SKTexture(), isik = SKTexture()

    let bolumNo: Int
    var tuzakD: [SKSpriteNode] = [], yildirimD: [SKSpriteNode] = [], isinHavuz: [SKSpriteNode] = [], nisanD: [SKSpriteNode] = []; let delikD = SKSpriteNode()
    init(kayit: Int, bolum: Int = 0, bot: Bot? = nil) { bolumNo = max(0, min(Bolum.hepsi.count-1, bolum)); let b = Bolum.hepsi[bolumNo]; o = Oyun(b, kayit: max(0, min(b.kayitlar.count-1, kayit))); self.bot = bot; camX = o.x+200; super.init(size: CGSize(width: 1280, height: 720)); scaleMode = .aspectFit }
    required init?(coder: NSCoder) { fatalError() }

    override func didMove(to view: SKView) {
        backgroundColor = NSColor(red: 0.03, green: 0.05, blue: 0.07, alpha: 1); kareHizi(); Ses.ortak.ortamSesi(true)
        camera = kamera; addChild(kamera); addChild(dunya)
        isik = cizDoku(64, 64) { c in let r = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: [NSColor(white: 1, alpha: 1).cgColor, NSColor(white: 1, alpha: 0).cgColor] as CFArray, locations: [0, 1])!; c.drawRadialGradient(r, startCenter: CGPoint(x: 32, y: 32), startRadius: 0, endCenter: CGPoint(x: 32, y: 32), endRadius: 32, options: []) }
        o.zorluk = bot != nil || UserDefaults.standard.bool(forKey: "zor") ? 1 : 0.6
        onYukle(); kur(); hud(); cizim(0)
    }
    func kareHizi() { view?.preferredFramesPerSecond = UserDefaults.standard.integer(forKey: "kare") == 30 ? 30 : 60 }
    func sp(_ t: String, _ x: Double, _ y: Double, _ z: CGFloat, olcek: CGFloat = 1, alt: Bool = true) -> SKSpriteNode { let s = SKSpriteNode(texture: doku(t)); s.setScale(olcek); s.anchorPoint = CGPoint(x: 0.5, y: alt ? 0 : 0.5); s.position = CGPoint(x: x, y: y); s.zPosition = z; return s }

    /// Bölümün kendi parçası varsa onu, yoksa ilk bölümünkini verir.
    func yer(_ ad: String) -> String { o.b.on+ad }
    // ---- dünyayı kur. Durağan parçalar 800 birimlik gruplarda tutulur; ekranda olmayan grup ağaçtan çıkarılır.
    func kur() {
        let b = o.b; var grup: [Int: SKNode] = [:]
        func koy(_ n: SKNode, _ x: Double) { let k = Int(floor(x/800)); if grup[k] == nil { grup[k] = SKNode() }; grup[k]!.addChild(n) }
        let koyu = NSColor(red: 0.03, green: 0.05, blue: 0.08, alpha: 1)
        for (zi, z) in b.zeminler.enumerated() {
            let n = max(2, Int((z.w/122).rounded())), w = z.w/Double(n)
            for i in 0..<n { let sol = i == 0 && !b.zeminler.contains { abs($0.sag-z.x) < 1 && $0.ust >= z.ust }, sag = i == n-1 && !b.zeminler.contains { abs($0.x-z.sag) < 1 && $0.ust >= z.ust }
                // bölüm 2: platformun tamamı ya asfalt ya beton olur
                let asfalt = b.no == 2 && zi%2 == 0, uc = sol || sag, ad = b.no == 2 ? (uc ? (asfalt ? "t_floorL" : "t_floorR") : asfalt ? "t_floorC" : i%2 == 0 ? "t_floorA" : "t_floorB") : sol ? "t_floorL" : sag ? "t_floorR" : b.no == 1 ? "t_floorA" : ["t_floorA", "t_floorB", "t_floorC"][(i*5+Int(z.x/100))%3]
                let t = SKSpriteNode(texture: doku(yer(ad))); t.size = CGSize(width: w+1, height: 82); t.anchorPoint = CGPoint(x: 0.5, y: 1); if !uc && i%2 == 1 || b.no == 2 && (asfalt ? sag : sol) { t.xScale = -t.xScale }; t.position = CGPoint(x: z.x+Double(i)*w+w/2, y: z.ust+16); t.zPosition = 4; koy(t, z.x+Double(i)*w)
                for s in 0..<3 { let d = SKSpriteNode(texture: doku(yer(b.no == 2 || (i*7+s*3)%5 < 3 ? "t_wall1" : "t_wall0"))); d.size = CGSize(width: w+1, height: 122); d.anchorPoint = CGPoint(x: 0, y: 1); d.position = CGPoint(x: z.x+Double(i)*w, y: z.ust-64-Double(s)*121); d.zPosition = 3; d.color = koyu; d.colorBlendFactor = 0.62+CGFloat(s)*0.16; koy(d, z.x+Double(i)*w) } } }
        for r in b.raflar where b.no > 1 { let t = SKSpriteNode(texture: doku(yer("t_hang"))); t.setScale(250/t.size.width); t.anchorPoint = CGPoint(x: 0.5, y: 1); t.position = CGPoint(x: r.ortaX, y: r.ust+20); t.zPosition = 3.5; koy(t, r.x) }
        for r in b.raflar where b.no == 1 { let t = SKSpriteNode(texture: doku("t_hang")); t.size = CGSize(width: 250, height: 227); t.anchorPoint = CGPoint(x: 0.5, y: 0); t.position = CGPoint(x: r.ortaX, y: r.ust-47); t.zPosition = 3.5; koy(t, r.x) }
        for d in b.dekor { let tavan = d.0.contains("cable"); let s = sp(d.0, d.1, d.2, tavan ? 2.5 : 2, olcek: d.3, alt: !tavan)
            if tavan { s.anchorPoint = CGPoint(x: 0.5, y: 1); s.position.y = d.2+60 } else { s.color = koyu; s.colorBlendFactor = d.0 == "p_red" || d.0 == "p_amber" ? 0 : b.no == 1 ? 0.35 : 0.25 }
            koy(s, d.1)
            if d.0 == "p_red" || d.0 == "p_amber" { let i = SKSpriteNode(texture: isik); i.size = CGSize(width: 260, height: 260); i.color = d.0 == "p_red" ? .red : .orange; i.colorBlendFactor = 1; i.alpha = 0.22; i.blendMode = .add; i.position = CGPoint(x: d.1, y: d.2+60); i.zPosition = 2.1; koy(i, d.1) } }
        // arenanın arkasında uyuyan dev zırh
        if b.no == 1 { let dev = sp("e_boss", b.arena.0+740, 118, -1, olcek: 0.72); dev.color = koyu; dev.colorBlendFactor = 0.6; koy(dev, b.arena.0+740) }
        for k in b.kapilar { koy(sp(yer("p_term"), k.terminalX, k.terminalY-6, 4.5, olcek: b.no == 1 ? 0.52 : 0.62), k.terminalX)
            let n = SKNode(); n.position = CGPoint(x: k.x, y: k.zemin-6); n.zPosition = 4.6; n.addChild(sp(yer("p_door"), 0, 0, 0, olcek: b.no == 1 ? 1 : 1.05)); dunya.addChild(n); kapiD.append(n) }
        for (i, k) in b.kayitlar.enumerated() { let c = sp(yer("p_core"), k.0, k.1-8, 4.5, olcek: b.no == 1 ? 0.5 : 0.6); c.name = "\(i)"; dunya.addChild(c); cekirdek.append(c) }
        for s in b.buharlar { if b.no == 1 { koy(sp("p_vent", s.x, s.y-14, 4.6, olcek: 0.5), s.x) } else { let t = sp(yer("p_vent"), s.x, s.y-16, 4.6, olcek: b.no == 2 ? 0.55 : 0.62); dunya.addChild(t); tuzakD.append(t) }
            let d = SKSpriteNode(texture: cizDoku(32, 64) { c in for i in 0..<16 { let a = CGFloat(i)/16; c.setFillColor(NSColor(white: 1, alpha: 0.1*(1-a)).cgColor); c.fillEllipse(in: CGRect(x: 8-a*8, y: a*48, width: 16+a*16, height: 16)) } }); d.size = CGSize(width: 90, height: 190); d.anchorPoint = CGPoint(x: 0.5, y: 0); d.position = CGPoint(x: s.x, y: s.y+8); d.zPosition = 7; dunya.addChild(d); buharD.append(d) }
        for m in o.hareketliler { let d = SKSpriteNode(texture: doku(yer("t_float"))); d.size = CGSize(width: m.w+14, height: b.no == 1 ? 135 : (m.w+14)*d.size.height/d.size.width); d.anchorPoint = CGPoint(x: 0.5, y: 1); d.zPosition = 4; dunya.addChild(d); hareketD.append(d) }
        for k in b.kalpler { o.kalpler.append(Kalp(x: k.0, y: k.1, vy: 0)) }
        for t in b.ipuclari { let n = SKNode(); var x = 0.0; let cs = t.2.map { a -> SKNode in
                if a.hasPrefix("k_") { let s = SKSpriteNode(texture: doku(a)); s.setScale(0.75); s.anchorPoint = CGPoint(x: 0, y: 0.5); s.position.x = x; x += s.size.width+8; return s }
                let k = SKNode(); k.position.x = x; let c = SKSpriteNode(color: NSColor(red: 0.16, green: 0.24, blue: 0.3, alpha: 0.95), size: CGSize(width: 40, height: 40)); c.anchorPoint = CGPoint(x: 0, y: 0.5); let l = yazi(a, 22); l.position = CGPoint(x: 20, y: 0); l.zPosition = 1; k.addChild(c); k.addChild(l); x += 48; return k }
            let i = SKNode(); cs.forEach { i.addChild($0) }; i.position.x = -x/2+4; n.addChild(i); let l = yazi(t.3, 19, turkuaz); l.position.y = 36; n.addChild(l); n.position = CGPoint(x: t.0, y: t.1+215); n.zPosition = 9; dunya.addChild(n); ipucu.append((t.0, t.1, n)) }
        parcalar = grup.map { (Double($0.key)*800-150, Double($0.key)*800+1000, $0.value) }
        kahraman.zPosition = 6; kahraman.texture = doku("h_idle0"); kahraman.size = kahraman.texture!.size(); kahraman.setScale(0.62); kahraman.anchorPoint = CGPoint(x: 0.5, y: 0.058); dunya.addChild(kahraman)
        for i in 0..<14 { let t = SKSpriteNode(texture: isik); t.size = CGSize(width: 7, height: 7); t.zPosition = 8; t.blendMode = .add; t.color = i%3 == 0 ? .orange : turkuaz; t.colorBlendFactor = 1; t.alpha = 0.4; kamera.addChild(t); tozlar.append((t, o.r()*1400, o.r()*720, 8+o.r()*22)) }
        kilicD.texture = doku("x_firlat1"); kilicD.size = CGSize(width: 175, height: 93); kilicD.anchorPoint = CGPoint(x: 0.603, y: 0.517); kilicD.zPosition = 9; kilicD.isHidden = true; dunya.addChild(kilicD)
        isinD.anchorPoint = CGPoint(x: 0, y: 0.5); isinD.zPosition = 9; isinD.isHidden = true; dunya.addChild(isinD)
        alanD.texture = cizDoku(128, 128) { c in c.setFillColor(NSColor(red: 0.8, green: 0.2, blue: 1, alpha: 0.5).cgColor); c.fillEllipse(in: CGRect(x: 2, y: 2, width: 124, height: 124)); c.setStrokeColor(NSColor(red: 1, green: 0.7, blue: 1, alpha: 1).cgColor); c.setLineWidth(3); c.strokeEllipse(in: CGRect(x: 3, y: 3, width: 122, height: 122)) }; alanD.size = CGSize(width: 570, height: 570); alanD.zPosition = 4.9; alanD.isHidden = true; dunya.addChild(alanD)
        // altta sis
        let s = SKSpriteNode(texture: cizDoku(2, 64) { gecis($0, NSColor(red: 0.04, green: 0.08, blue: 0.11, alpha: 0.92), NSColor(red: 0.1, green: 0.2, blue: 0.24, alpha: 0), .zero, CGPoint(x: 0, y: 64)) }); s.size = CGSize(width: 1300, height: 190); s.position = CGPoint(x: 0, y: -275); s.zPosition = 7.5; kamera.addChild(s)
    }
    func hud() {
        let k = SKNode(); k.zPosition = 50; kamera.addChild(k)
        func cubuk(_ ad: String, _ y: CGFloat, _ d: SKSpriteNode, _ bas: CGFloat) { let c = SKSpriteNode(texture: doku(ad)); c.setScale(0.8); c.anchorPoint = CGPoint(x: 0, y: 0.5); c.position = CGPoint(x: -548, y: y); k.addChild(c); d.anchorPoint = CGPoint(x: 0, y: 0.5); d.position = CGPoint(x: -548+bas, y: y); d.zPosition = 1; k.addChild(d) }
        canDoku = cizDoku(540, 40) { c in for i in 0..<10 { let x = CGFloat(i)*54; c.saveGState(); c.move(to: CGPoint(x: x+2, y: 0)); c.addLine(to: CGPoint(x: x+14, y: 40)); c.addLine(to: CGPoint(x: x+52, y: 40)); c.addLine(to: CGPoint(x: x+40, y: 0)); c.clip(); gecis(c, NSColor(red: 0.75, green: 0.2, blue: 0.12, alpha: 1), NSColor(red: 1, green: 0.62, blue: 0.36, alpha: 1), .zero, CGPoint(x: 0, y: 40)); c.restoreGState() } }
        enDoku = cizDoku(540, 40) { gecis($0, NSColor(red: 0.1, green: 0.5, blue: 0.62, alpha: 1), NSColor(red: 0.45, green: 1, blue: 0.93, alpha: 1), .zero, CGPoint(x: 540, y: 40)) }
        cubuk("u_hp", 318, canD, 66); cubuk("u_ep", 260, enerjiD, 64)
        let f = SKSpriteNode(texture: doku("u_face")); f.position = CGPoint(x: -592, y: 290); f.size = CGSize(width: 76, height: 76); k.addChild(f)
        kizil.alpha = 0; kizil.zPosition = 40; kamera.addChild(kizil)
        sozZemin.position.y = -300; sozZemin.alpha = 0; sozZemin.zPosition = 55; soz.zPosition = 1; sozZemin.addChild(soz); kamera.addChild(sozZemin)
        duyuru.position.y = 110; duyuru.alpha = 0; duyuru.zPosition = 56; kamera.addChild(duyuru)
        delikD.texture = doku("m_karadelik"); delikD.zPosition = 9; delikD.isHidden = true; dunya.addChild(delikD)
        let bz = SKSpriteNode(color: NSColor(white: 0, alpha: 0.7), size: CGSize(width: 568, height: 20)), bl = yazi(o.b.bossAdi, 20, turuncu); bl.position.y = 26; bossCan.anchorPoint = CGPoint(x: 0, y: 0.5); bossCan.position.x = -280; bossCan.zPosition = 1; bossHud.addChild(bz); bossHud.addChild(bl); bossHud.addChild(bossCan); bossHud.position = CGPoint(x: 160, y: 300); bossHud.zPosition = 50; bossHud.isHidden = true; kamera.addChild(bossHud)
        if o.kayit == 0 { bildir("BÖLÜM \(o.b.no): \(o.b.ad)") }
    }
    func bildir(_ m: String) { duyuru.removeAllActions(); duyuru.text = m; duyuru.run(.sequence([.fadeAlpha(to: 1, duration: 0.4), .wait(forDuration: 1.6), .fadeOut(withDuration: 0.7)])) }
    func bildirKisa(_ m: String) { duyuru.removeAllActions(); duyuru.text = m; duyuru.alpha = 1; duyuru.run(.sequence([.wait(forDuration: 0.35), .fadeOut(withDuration: 0.3)])) }
    func konus(_ m: String) { soz.text = m; sozZemin.size.width = soz.frame.width+50; sozZemin.removeAllActions(); sozZemin.run(.sequence([.fadeAlpha(to: 1, duration: 0.25), .wait(forDuration: 3.6), .fadeOut(withDuration: 0.5)])) }
    func efekt(_ on: String, _ n: Int, _ x: Double, _ y: Double, _ olcek: CGFloat, _ sn: Double = 0.055, ayna: Bool = false, renk: NSColor? = nil) {
        let s = SKSpriteNode(texture: doku(on+"0")); s.setScale(olcek); if ayna { s.xScale = -olcek }; s.position = CGPoint(x: x, y: y); s.zPosition = 10; if let r = renk { s.color = r; s.colorBlendFactor = 0.75 }
        s.run(.sequence([.animate(with: (0..<n).map { doku("\(on)\($0)") }, timePerFrame: sn), .removeFromParent()])); dunya.addChild(s) }

    func isle(_ e: Olay) {
        let s = Ses.ortak
        switch e {
        case .savur(_, _, let son): s.cal("savur"); if son { efekt("x_slash", 5, o.x+o.yon*70, o.y+70, 1.15, 0.04, ayna: o.yon < 0) }
        case .vurus(let x, let y): s.cal("vurus"); efekt("x_hit", 4, x, y, 0.9, 0.04)
        case .patlama(let x, let y, let b): s.cal("patlama"); sarsinti = max(sarsinti, 5*b); efekt("x_boom", 5, x, y, (b > 2 ? 1.1 : 0.7)*b, 0.07)
        case .dalga(let x, let y): s.cal("dalga"); efekt("x_pulse", 5, x, y, 2.0, 0.07); if abs(x-o.x) < 1 { efekt("x_itme", 5, x+o.yon*130, y, 1.05, 0.07, ayna: o.yon < 0) }; sarsinti = max(sarsinti, 3)
        case .firlat: s.cal("firlat"); case .yakala: s.cal("yakala"); if o.kilic == nil && o.olu < 0 { efekt("x_firlat", 1, o.x, o.y+66, 0.3, 0.05) }
        case .zipla: s.cal("zipla"); case .inis: break; case .atilma: s.cal("atilma")
        case .hasar: s.cal("hasar"); sarsinti = 9; kizil.removeAllActions(); kizil.alpha = 0.3; kizil.run(.fadeOut(withDuration: 0.35))
        case .olum: kizil.removeAllActions(); kizil.alpha = 0.5; kizil.run(.fadeOut(withDuration: 1.8)); bildir("YANKI KESİLDİ")
        case .kayit: s.cal("kayit"); if bot == nil { UserDefaults.standard.set(o.kayit, forKey: "kayit"); UserDefaults.standard.set(bolumNo, forKey: "bolum") }; bildir("KAYDEDİLDİ"); efekt("x_pulse", 5, o.x, o.y+60, 1.2, 0.08)
        case .kapi: s.cal("kapi"); konus("Kapı açıldı."); case .atis: s.cal("atis"); case .sarsinti: s.cal("sarsinti"); sarsinti = 13
        case .can: s.cal("can"); case .yetersiz: s.cal("tik"); konus("Echo enerjisi yetersiz. Vurdukça dolar."); case .boss: bildir(o.b.bossDuyuru)
        case .kayma(let x, let y): s.cal("atilma"); efekt("x_boom", 5, x, y, 0.9, 0.05, renk: NSColor(red: 0.55, green: 0.2, blue: 0.9, alpha: 1))
        case .yildirim(let x, let y): s.cal("patlama"); sarsinti = max(sarsinti, 8); let z = SKSpriteNode(texture: doku("m_yildirim")); z.anchorPoint = CGPoint(x: 0.45, y: 0.06); z.position = CGPoint(x: x, y: y-6); z.size = CGSize(width: 250, height: 250); z.zPosition = 9; z.run(.sequence([.wait(forDuration: 0.16), .fadeOut(withDuration: 0.2), .removeFromParent()])); dunya.addChild(z)
            let k = SKSpriteNode(color: NSColor(red: 0.8, green: 0.75, blue: 1, alpha: 1), size: CGSize(width: 12, height: 700)); k.anchorPoint = CGPoint(x: 0.5, y: 0); k.position = CGPoint(x: x, y: y+200); k.zPosition = 8.9; k.blendMode = .add; k.run(.sequence([.fadeOut(withDuration: 0.25), .removeFromParent()])); dunya.addChild(k)
        case .delik(let x, let y): s.cal("dalga"); efekt("x_pulse", 5, x, y, 1.2, 0.06, renk: NSColor(red: 0.55, green: 0.2, blue: 0.9, alpha: 1)); konus("Kara delik! Echo Pulse ile söndür ya da uzağa atıl.")
        case .dustu: camX = o.x+150; case .soz(let m): konus(m)
        case .blok(let x, let y): s.cal("vurus"); efekt("x_hit", 4, x, y, 0.6, 0.035); sarsinti = max(sarsinti, 4)
        case .parry(let x, let y): s.cal("kayit"); efekt("x_hit", 4, x, y, 1.3, 0.05); sarsinti = max(sarsinti, 7); bildirKisa("PARRY!")
        case .donusum(let x, let y): s.cal("patlama"); efekt("x_boom", 5, x, y, 3.2, 0.1); sarsinti = 20
        case .alan(let x, let y): s.cal("patlama"); efekt("x_pulse", 5, x, y, 2.6, 0.06, renk: NSColor(red: 0.8, green: 0.35, blue: 1, alpha: 1))
        case .kazandi: s.cal("kazandi"); bitti = true; if bot == nil { UserDefaults.standard.set(0, forKey: "kayit"); UserDefaults.standard.set((bolumNo+1)%Bolum.hepsi.count, forKey: "bolum") }; run(.wait(forDuration: 4)) { [weak self] in self?.sonEkran() } }
    }

    override func update(_ t: TimeInterval) {
        let d = onceki == 0 ? 0 : min(0.1, t-onceki); onceki = t; if durdu { return }
        birikim += d; saat += d; var n = 0
        while birikim >= Oyun.dt && n < 6 { if let b = bot { g = b.karar(o) }; o.adim(g); g.zipla = false; g.atil = false; g.saldir = false; g.echo = false; g.agir = false; g.firlat = false; o.olaylar.forEach(isle); birikim -= Oyun.dt; n += 1 }
        if n == 6 { birikim = 0 }
        cizim(d)
    }

    // ---- her karede mantık durumunu ekrana yansıt
    func cizim(_ d: Double) {
        // kamera
        let hx = o.bossBasladi && !bitti ? (o.b.arena.0+o.b.arena.1)/2 : o.x+o.yon*110, hy = max(0, min(260, o.y-230)), y = d == 0 ? 1 : 1-exp(-d*4.5)
        camX += (hx-camX)*y; camX = max(640, min(o.b.son-640, camX)); camY += (hy-camY)*y; sarsinti *= exp(-d*9)
        let kx = (camX*1.5).rounded()/1.5+(sarsinti > 0.3 ? sin(saat*71)*sarsinti : 0), ky = 360+(camY*1.5).rounded()/1.5+(sarsinti > 0.3 ? cos(saat*57)*sarsinti : 0); kamera.position = CGPoint(x: kx, y: ky)
        for p in parcalar { let g = kx+700 > p.0 && kx-700 < p.1; if g && p.2.parent == nil { dunya.addChild(p.2) } else if !g && p.2.parent != nil { p.2.removeFromParent() } }
        arkaPlan(d)
        // kahraman
        let ad: String
        if o.olu >= 0 { ad = "k_d\(min(4, 1+Int(o.olu/0.22)))" } else if o.karsi >= 0 { ad = "k_p\(o.karsi < 0.09 ? 0 : o.karsi < 0.17 ? 1 : o.karsi < 0.32 ? 2 : 3)" } else if o.sersem > 0 { ad = "k_d0" }
        else if o.blokParla > 0 { ad = "k_b2" } else if o.blokta >= 0 { ad = o.blokta < 0.05 ? "k_b0" : "k_b1" } else if o.dalgaAnim >= 0 && o.yerde { ad = "k_e\(o.dalgaAnim < 0.07 ? 0 : o.dalgaAnim < 0.16 ? 1 : 2)" } else if o.atilma > 0 { ad = "h_jump3" } else if o.saldiri >= 0 { ad = "h_atk\(min(4, Int(o.saldiri/(o.agirMi ? o.agirSuresi : o.saldiriSuresi)*5)))" }
        else if o.firlatma >= 0 { ad = o.firlatma < 0.07 ? "h_atk0" : o.firlatma < 0.1 ? "h_atk1" : "k_e3" }
        else if !o.yerde { ad = o.vy > 0 || o.kilic != nil ? "h_jump1" : "h_jump2" } else if o.inis > 0 && abs(o.vx) < 60 { ad = "h_jump0" } else if abs(o.vx) > 40 { let r = Int(o.kosu/46)%6; ad = o.kilic != nil ? "h_bosrun\(r == 0 ? 1 : r)" : "h_run\(r)" } else { ad = o.kilic != nil ? "k_e3" : "h_idle\(Int(saat*4)%4)" }
        let yeni = ad.hasPrefix("k_"), kt = doku(ad); if kahraman.texture !== kt { kahraman.texture = kt; kahraman.xScale = 1; kahraman.yScale = 1; kahraman.size = kt.size(); kahraman.anchorPoint = CGPoint(x: 0.5, y: yeni ? 0.1525 : 0.058) }
        kahraman.position = CGPoint(x: o.x, y: o.y); kahraman.xScale = o.yon*0.62; kahraman.yScale = ad.hasPrefix("h_idle") ? 0.62+0.004*sin(saat*3) : 0.62
        kahraman.alpha = o.olu >= 0 ? max(0, min(1, (2-o.olu)*2.5)) : o.dokunulmaz > 0 && o.karsi < 0 && o.blokta < 0 && o.sersem <= 0 && Int(saat*18)%2 == 0 ? 0.45 : 1
        if o.atilma > 0 && o.uzak && saat > izSaat { izSaat = saat+0.035 // uzağa atılırken arkada yankı kalır
            let z = SKSpriteNode(texture: kahraman.texture); z.size = kt.size(); z.anchorPoint = kahraman.anchorPoint; z.position = kahraman.position; z.xScale = kahraman.xScale; z.yScale = kahraman.yScale; z.zPosition = 5.9; z.color = turkuaz; z.colorBlendFactor = 0.8; z.alpha = 0.5; z.run(.sequence([.fadeOut(withDuration: 0.3), .removeFromParent()])); dunya.addChild(z) }
        kilicCiz()
        // düşmanlar
        var gor = Set<ObjectIdentifier>()
        for q in o.dusmanlar where abs(q.x-kx) < 900 && (q.canli || q.sure < (q.tur == .s4 ? 0.7 : 2.2) || q.bossMu) && (q.bossMu == false || o.bossBasladi || o.bitti) { let k = ObjectIdentifier(q); gor.insert(k); dusmanCiz(q, k) }
        for (k, s) in dugum where !gor.contains(k) { s.removeFromParent(); bar[k]?.removeFromParent(); dugum[k] = nil; bar[k] = nil }
        bossIsareti(); firtinaCiz()
        // mermiler, kalpler
        havuz(&mermiD, o.mermiler.count) { let s = SKSpriteNode(texture: self.isik); s.blendMode = .add; s.colorBlendFactor = 1; s.zPosition = 9; return s }
        for (i, m) in o.mermiler.enumerated() { let s = mermiD[i]; s.alpha = 1; s.anchorPoint = CGPoint(x: 0.5, y: 0.5)
            if m.tur >= 4 { mermiCiz(s, m); continue }
            let ozel = m.tur > 0 && !m.dalga; s.texture = ozel ? doku("m_\(m.tur)") : isik; s.blendMode = ozel ? .alpha : .add; s.color = m.dost ? turuncu : m.dalga ? .orange : turkuaz; s.colorBlendFactor = ozel ? (m.dost ? 0.5 : 0) : 1; s.size = m.dalga ? CGSize(width: 74, height: 92) : m.tur == 1 ? CGSize(width: 62, height: 40) : m.tur == 2 ? CGSize(width: 70, height: 76) : m.tur == 3 ? CGSize(width: 74, height: 76) : CGSize(width: 40, height: 40); s.zRotation = ozel ? atan2(m.vy, m.vx)+(m.tur == 3 ? 0.85 : 0) : 0; s.position = CGPoint(x: m.x, y: m.y+(m.dalga ? 18 : 0)) }
        havuz(&kalpD, o.kalpler.count) { self.sp("u_heart", 0, 0, 7) }
        for (i, k) in o.kalpler.enumerated() { kalpD[i].position = CGPoint(x: k.x, y: k.y+6+sin(saat*4)*4) }
        for (i, m) in o.hareketliler.enumerated() { hareketD[i].position = CGPoint(x: m.x+m.w/2, y: m.y+22) }
        for (i, k) in o.kapilar.enumerated() { kapiD[i].position.y = k.zemin-6+k.aralik*k.aralik*250; kapiD[i].alpha = 1-max(0, k.aralik-0.6)*2.5; kapiD[i].isHidden = k.aralik >= 1 || abs(k.x-kx) > 900 }
        for (i, c) in cekirdek.enumerated() { c.isHidden = abs(c.position.x-kx) > 800; c.colorBlendFactor = i <= o.kayit ? 0 : 0.6; c.color = .black }
        for (i, b) in o.b.buharlar.enumerated() { let a = Oyun.buharAcik(b, o.zaman); if o.b.no > 1 { let t = tuzakD[i]; t.color = .black; t.colorBlendFactor = a == 0 ? 0.72 : a < 1 ? 0.5-0.4*abs(sin(saat*18)) : 0; buharD[i].color = o.b.no == 2 ? NSColor(red: 0.45, green: 0.5, blue: 1, alpha: 1) : NSColor(red: 1, green: 0.25, blue: 0.2, alpha: 1); buharD[i].colorBlendFactor = 1; buharD[i].blendMode = .add }; buharD[i].isHidden = a == 0 || abs(b.x-kx) > 750; buharD[i].alpha = a < 1 ? a*0.5 : 0.85; buharD[i].yScale = (a < 1 ? 0.35 : 0.9+0.12*sin(saat*31))*buharD[i].xScale }
        for i in ipucu { let u = abs(i.0-o.x); i.2.alpha = u < 330 && abs(o.y-i.1) < 260 ? min(1, (330-u)/90) : 0; i.2.isHidden = i.2.alpha == 0 }
        for t in tozlar { let u = (t.2+saat*t.3).truncatingRemainder(dividingBy: 720); let px = (t.1-camX*0.5+sin(saat*0.6+t.1)*26).truncatingRemainder(dividingBy: 1400); t.0.position = CGPoint(x: (px < 0 ? px+1400 : px)-700, y: u-360) }
        // göstergeler
        gCan += (o.can/100-gCan)*min(1, d*12); gEn += (o.enerji/100-gEn)*min(1, d*12)
        cubuk(canD, canDoku, gCan, 206); cubuk(enerjiD, enDoku, gEn, 206); canD.alpha = o.can < 30 ? 0.65+0.35*sin(saat*9) : 1; enerjiD.alpha = o.enerji < o.dalgaBedeli ? 0.5 : 1
        bossHud.isHidden = !o.bossBasladi; if let b = o.boss { bossCan.size.width = 560*max(0, b.can/b.oz.can) }
    }
    func cubuk(_ s: SKSpriteNode, _ t: SKTexture, _ v: Double, _ w: Double) { let q = max(0.001, min(1, (v*200).rounded()/200)); if s.userData?["q"] as? Double == q { return }; s.userData = ["q": q]; s.texture = SKTexture(rect: CGRect(x: 0, y: 0, width: q, height: 1), in: t); s.size = CGSize(width: w*q, height: 14) }
    func havuz(_ a: inout [SKSpriteNode], _ n: Int, _ f: () -> SKSpriteNode) { while a.count < n { let s = f(); dunya.addChild(s); a.append(s) }; for (i, s) in a.enumerated() { s.isHidden = i >= n } }

    func kilicCiz() {
        kilicD.isHidden = o.kilic == nil
        if let k = o.kilic { kilicD.texture = doku(k.t < 0.06 ? "x_firlat0" : "x_firlat\(1+Int(k.t/0.045)%3)"); kilicD.position = CGPoint(x: k.x, y: k.y); kilicD.xScale = abs(kilicD.xScale)*(k.vx >= 0 ? 1 : -1); kilicD.zRotation = atan(k.vy/max(60, abs(k.vx)))*(k.vx >= 0 ? 1 : -1)*0.6 }
    }
    func dusmanCiz(_ q: Dusman, _ k: ObjectIdentifier) {
        let boy: Double = [.robot: 138, .s1: 146, .s2: 150, .s3: 180, .s4: 222, .agir: 205, .drone: 84, .boss: 305, .kristal: 132, .nisanci: 152, .tesla: 120, .paladin: 205, .parazit: 122, .golge: 158, .valkyrie: 290, .omega: 315][q.tur]!
        let s: SKSpriteNode
        if let v = dugum[k] { s = v } else { s = sp(saldiriKaresi(q) ?? q.tur.rawValue, 0, 0, q.bossMu ? 5 : 5.5); s.setScale(boy/s.size.height); s.userData = ["o": boy/s.texture!.size().height]; dunya.addChild(s); dugum[k] = s }
        // saldırı kareleri varsa tek çizim yerine onlar kullanılır
        let kare = saldiriKaresi(q), dt = doku(kare ?? q.tur.rawValue)
        if s.texture !== dt { s.texture = dt; s.xScale = 1; s.yScale = 1; s.size = dt.size(); s.warpGeometry = nil
            // yeni karelerde 1 çizim birimi = 1.0559*0.85 piksel; gövde boyu eski çizimle eşitlenir
            let yeniKare = kare?.hasPrefix("d_") == true; let gov: Double = q.tur == .s1 ? 203 : q.tur == .s2 ? 205 : q.tur == .s3 ? 208 : kare?.hasPrefix("n_") == true ? 236 : 205, hb: Double = q.bossMu ? 305 : boy
            var olc = hb/(gov*1.0559*0.85), ay = 10.0/245
            if yeniKare { let g: [Tur: Double] = [.robot: 207, .s1: 207, .s2: 228, .s3: 225, .agir: 260, .drone: 193]; olc = boy/(g[q.tur]!*0.797); ay = q.tur != .drone ? 22.0/342 : kare!.hasPrefix("d_d_o") ? 50.0/290 : 50.0/280 }
            else if kare?.hasPrefix("q_") == true { let g: [Tur: Double] = [.kristal: 210, .nisanci: 230, .tesla: 195, .paladin: 238, .parazit: 190, .golge: 218, .valkyrie: 150, .omega: 170], buyuk = kare!.hasSuffix("_b")
                olc = buyuk ? boy/(740*0.797) : q.bossMu ? boy/(g[q.tur]!*1.328) : boy/(g[q.tur]!*0.797); ay = buyuk ? 22.0/882 : q.bossMu ? 22.0/212 : 22.0/342 }
            else if kare == nil { olc = boy/Double(dt.size().height); ay = 0 } else if kare!.hasPrefix("n_") { ay = 10.0/278 }
            s.userData = ["o": olc]; s.anchorPoint = CGPoint(x: 0.5, y: ay) }
        let ol = s.userData!["o"] as! Double; var don = 0.0, kay = 0.0, sx = 1.0, sy = 1.0
        let ilerle = q.durum == .hazirlan ? min(1, 1-q.sure/q.oz.hazirlik) : 0
        if q.ucan { don = -q.vx/(q.tur == .parazit ? 2200 : 1100); if q.durum == .sersem { don = sin(saat*22)*0.15 } }
        else if q.bossMu { sy = 1+0.008*sin(saat*3); if q.durum == .sersem { don = 0 } }
        else if kare != nil { if q.durum == .hazirlan { don = 0.05*ilerle }; if q.canli && abs(q.vx) < 20 { sy = 1+0.01*sin(saat*2.8+q.evX) }; if q.durum == .sersem { don = sin(saat*26)*0.02 } }
        else { // tek çizimden yürüyüş: bacaklar ızgara bükmesiyle sırayla ileri-geri gider
            let yuru = min(1, abs(q.vx)/50), f = q.adim/(q.oz.h*0.2), a = sin(f)*0.085*yuru, n = 0.012*sin(saat*2.6+q.evX)
            var h: [SIMD2<Float>] = []
            for r in 0...4 { for c in 0...2 { let yk = Double(r)/4, bac = max(0, 1-yk*2), x = Double(c)/2; h.append(SIMD2(Float(x+(c == 0 ? a : c == 2 ? -a : 0)*bac), Float(yk+(c == 0 ? max(0, a) : c == 2 ? max(0, -a) : 0)*bac*0.6+(r > 1 ? n*yk : 0)))) } }
            s.warpGeometry = SKWarpGeometryGrid(columns: 2, rows: 4, sourcePositions: Sahne.kaynak, destinationPositions: h)
            don = sin(f)*0.02*yuru
            switch q.durum { case .hazirlan: don += 0.1*ilerle; sy = 1-0.05*ilerle; sx = 1+0.03*ilerle
            case .vur: don -= q.bossMu ? (q.hamle == .hucum ? 0.13 : kare != nil ? 0 : 0.05) : 0.22; kay = q.bossMu ? 0 : 16; case .sersem: don += sin(saat*26)*0.03; default: break } }
        s.position = CGPoint(x: q.x+kay*q.yon, y: q.y-(q.ucan ? 12 : kare != nil ? 2 : 5)+suzul(q)); s.zRotation = don*q.yon; s.xScale = ol*q.yon*sx; s.yScale = ol*sy
        if q.parla > 0 { s.color = .white; s.colorBlendFactor = 0.75 } else if q.durum == .sersem { s.color = turkuaz; s.colorBlendFactor = 0.45 } else if q.durum == .hazirlan { s.color = .red; s.colorBlendFactor = 0.5*ilerle } else { s.colorBlendFactor = 0 }
        s.alpha = q.canli && q.tur == .golge && q.hamle == .isinla && q.durum == .hazirlan ? max(0.08, q.sure/0.5) : q.canli || q.bossMu ? 1 : q.tur == .s4 ? max(0, 1-q.sure*1.5) : max(0, min(1, (2.2-q.sure)*2)); if !q.canli && q.tur == .s4 { s.zRotation = min(1.4, q.sure*3)*q.yon }
        if q.durum == .vur && q.sure > 0.2-0.02 && q.tur != .agir && q.bossMu == false && !q.ucan && kare == nil && s.action(forKey: "iz") == nil { s.run(.wait(forDuration: 0.4), withKey: "iz"); efekt("x_slash", 5, q.x+q.yon*70, q.y+q.oz.h*0.5, 0.9, 0.04, ayna: q.yon < 0, renk: q.tur == .robot || q.tur == .s4 || q.tur == .s1 ? NSColor(red: 0.7, green: 0.4, blue: 1, alpha: 1) : .red) }
        if q.bossMu == false && q.can < q.oz.can && q.canli {
            let b = bar[k] ?? { let z = SKSpriteNode(color: NSColor(white: 0, alpha: 0.65), size: CGSize(width: 64, height: 7)); z.zPosition = 9; let i = SKSpriteNode(color: turuncu, size: CGSize(width: 60, height: 4)); i.anchorPoint = CGPoint(x: 0, y: 0.5); i.position.x = -30; i.zPosition = 1; z.addChild(i); dunya.addChild(z); bar[k] = z; return z }()
            b.position = CGPoint(x: q.x, y: q.y+boy+10); (b.children[0] as! SKSpriteNode).size.width = 60*q.can/q.oz.can }
        else { bar[k]?.removeFromParent(); bar[k] = nil }
    }
    func saldiriKaresi(_ q: Dusman) -> String? {
        let h = q.durum == .hazirlan, v = q.durum == .vur
        if q.tur.rawValue.hasPrefix("q_") { return bolumKaresi(q) }
        if let y = yeniKare(q) { return y }
        switch q.tur {
        case .s1: return h ? (q.hamle == .ates ? "a_s1_2" : "a_s1_0") : v ? (q.hamle == .ates ? "a_s1_1" : nil) : q.durum == .dinlen && q.sure > 0.35 ? "a_s1_2" : nil
        case .s2: return v ? (q.hamle == .saplama ? "a_s2_2" : "a_s2_1") : nil
        case .s3: return h ? (q.hamle == .ates ? nil : "a_s3_0") : v ? (q.hamle == .sicra ? "a_s3_1" : q.hamle == .don ? "a_s3_3" : q.hamle == .ates ? "a_s3_4" : "a_s3_2") : nil
        case .boss: let f2 = q.bicim > 1
            switch q.durum {
            case .giris: return q.sure > 1.35 ? "n_giris0" : q.sure > 0.6 ? "n_giris1" : "n_bekle"
            case .kalkan: return "n_kalkan"
            case .sersem: return q.sure > 1.0 ? "n_hasar" : "n_diz"
            case .oldu: return q.sure < 0.9 ? "n_patla" : "n_yenik"
            case .hazirlan: switch q.hamle { case .hucum: return "n_bekle"; case .kol: return "n_son"; case .ezme: return "a_f_0"; case .supurme: return "n_hazir"; case .yagmur: return "a_g_0"; default: return "n_sarj" }
            case .vur: switch q.hamle { case .ezme: return q.sure > 0.2 ? "a_f_1" : "n_ezme"; case .supurme: return "n_supur"; case .kol: return q.sure > 0.26 ? "n_kol" : "a_f_3"; case .hucum: return "n_kos"; case .isin: return "n_isin"; case .alan: return q.sure > 0.2 ? "n_alan" : "a_g_2"; case .yagmur: return "n_yagmur"; default: return "a_g_3" }
            case .dinlen: return q.bicim == 3 ? "a_g_4" : f2 ? "a_g_3" : q.hamle == .supurme ? "n_son" : "a_f_4"
            case .devriye: return q.bicim == 3 ? "n_ofke" : abs(q.vx) > 30 && Int(q.adim/55)%2 == 0 ? "n_yuru" : f2 ? "a_g_3" : "n_bekle" }
        default: return nil } }
    /// Kanatlı / havada duran bosslar hafifçe süzülür.
    func suzul(_ q: Dusman) -> Double { guard q.canli, q.tur == .valkyrie || q.tur == .omega, q.durum == .devriye || q.durum == .hazirlan || q.durum == .dinlen else { return 0 }; return (q.tur == .omega || q.bicim > 1 ? 16 : 3)+sin(saat*2.2)*(q.tur == .omega || q.bicim > 1 ? 8 : 2) }
    func mermiCiz(_ s: SKSpriteNode, _ m: Mermi) {
        s.color = m.dost ? turuncu : m.tur == 4 ? NSColor(red: 1, green: 0.25, blue: 0.3, alpha: 1) : NSColor(red: 0.8, green: 0.35, blue: 1, alpha: 1); s.position = CGPoint(x: m.x, y: m.y); s.zRotation = atan2(m.vy, m.vx); s.texture = isik; s.blendMode = .add; s.colorBlendFactor = 1
        if m.tur == 6 { s.texture = doku("m_kasirga"); s.blendMode = .alpha; s.colorBlendFactor = 0; s.anchorPoint = CGPoint(x: 0.5, y: 0.05); s.zRotation = sin(saat*9)*0.06; s.size = CGSize(width: 118*(1+0.14*sin(saat*16)), height: 150) }
        else { s.size = m.tur == 4 ? CGSize(width: 130, height: 20) : CGSize(width: 70, height: 30) } }
    /// Nişan çizgileri, düşman ışınları, yıldırım uyarıları ve kara delik.
    func firtinaCiz() {
        let nisan = o.dusmanlar.filter { $0.canli && $0.durum == .hazirlan && ($0.hamle == .nisan && $0.tur == .nisanci || $0.tur == .parazit) && abs($0.x-o.x) < 1000 }
        havuz(&nisanD, nisan.count) { let s = SKSpriteNode(color: .red, size: CGSize(width: 10, height: 2)); s.anchorPoint = CGPoint(x: 0, y: 0.5); s.zPosition = 9; return s }
        for (i, q) in nisan.enumerated() { let s = nisanD[i], p = q.tur == .parazit, ox = q.x+q.yon*(p ? 45 : 105), oy = q.y+(p ? 35 : 88), kilit = q.sure < 0.28
            s.position = CGPoint(x: ox, y: oy); s.zRotation = p ? (q.yon > 0 ? 0 : .pi) : atan2(q.hedefY-oy, q.hedefX-ox); s.size = CGSize(width: p ? 620 : 900, height: kilit ? 4 : 2); s.color = p ? turkuaz : .red; s.alpha = kilit ? 0.95 : 0.4 }
        let isin = o.dusmanlar.filter { $0.canli && $0.durum == .vur && ($0.tur == .tesla || $0.tur == .parazit) }
        havuz(&isinHavuz, isin.count) { let s = SKSpriteNode(texture: doku("m_simsek")); s.anchorPoint = CGPoint(x: 0, y: 0.5); s.zPosition = 9; return s }
        for (i, q) in isin.enumerated() { let s = isinHavuz[i], t = q.tur == .tesla; s.texture = doku(t ? "m_simsek" : "m_demet"); s.size = CGSize(width: t ? 300 : 640, height: t ? 190 : 110+sin(saat*50)*10); s.xScale = abs(s.xScale)*q.yon; if t { s.yScale = abs(s.yScale)*(Int(saat*22)%2 == 0 ? 1 : -1) } else { s.yScale = abs(s.yScale) }
            s.alpha = min(1, q.sure*7); s.position = CGPoint(x: q.x+q.yon*(t ? 25 : 42), y: q.y+35) }
        let y = o.yildirimlar.filter { $0.t > 0 && $0.t < 0.75 }
        havuz(&yildirimD, y.count) { let s = SKSpriteNode(color: NSColor(red: 0.7, green: 0.5, blue: 1, alpha: 1), size: CGSize(width: 100, height: 760)); s.anchorPoint = CGPoint(x: 0.5, y: 0); s.blendMode = .add; s.zPosition = 4.8; return s }
        for (i, q) in y.enumerated() { yildirimD[i].position = CGPoint(x: q.x, y: o.b.arenaZemin); yildirimD[i].alpha = 0.1+0.35*q.t/0.75*abs(sin(saat*16)) }
        delikD.isHidden = o.karaDelik == nil; if let k = o.karaDelik { let b = min(1, k.t*3)*min(1, (2.6-k.t)*4); delikD.position = CGPoint(x: k.x, y: k.y); delikD.size = CGSize(width: 215*b, height: 215*b); delikD.zRotation = -k.t*5 } }
    /// Bölüm 2-3 düşmanları ve boss'ları.
    func bolumKaresi(_ q: Dusman) -> String {
        let on = q.tur.rawValue, h = q.durum == .hazirlan, v = q.durum == .vur, a = Int(q.adim/44)%2
        if !q.bossMu {
            if !q.canli { return on+"o0" }
            switch q.tur {
            case .kristal: return on+(v || (h && q.sure < 0.08) ? "v0" : q.durum == .devriye && abs(q.vx) > 60 && a == 1 ? "v0" : "w0")
            case .nisanci: return on+(h || v ? "v0" : abs(q.vx) > 12 && a == 1 ? "w1" : "w0")
            case .tesla: return on+(v || (h && Int(saat*16)%2 == 0) ? "v0" : "w0")
            case .parazit: return on+(v ? "v0" : h || abs(q.vx) > 60 ? "w1" : "w0")
            case .golge: return on+(v || q.durum == .dinlen && q.sure > 0.55 ? "v0" : q.durum == .devriye && abs(q.vx) > 60 ? "w1" : "w0")
            default: return on+(v || q.durum == .dinlen && q.sure > 0.75 ? "v0" : abs(q.vx) > 12 && a == 1 ? "w1" : "w0") } }
        let va = q.tur == .valkyrie
        switch q.durum {
        case .giris: return on+(q.sure > 1.35 ? "m2" : "b")
        case .oldu: return on+(q.sure < 0.5 ? "d1" : q.sure < 1.1 ? "d2" : q.sure < 1.8 ? "d3" : "d4")
        case .sersem: return on+(q.sure > 0.9 ? "d1" : "d2")
        case .vur: switch q.hamle {
            case .ezme: return on+(va ? "a4" : "a3"); case .supurme: return on+"a2"; case .hucum: return on+(va ? "a3" : "m2")
            case .yildirim where va: return on+"s1"; default: return on+"b" } // uzak saldırılarda net, büyük çizim
        case .hazirlan: if q.sure < 0.22 { return on+(q.hamle == .supurme || q.hamle == .ezme || q.hamle == .hucum ? "a1" : va && q.hamle == .yildirim ? "s1" : "b") }; return on+(q.hamle == .isinla ? "m3" : "b")
        default: return on+"b" } }
    /// Hareket sayfalarındaki kareler: w yürüme, v saldırı, o ölme. Sayfası olmayan düşmanda nil.
    func yeniKare(_ q: Dusman) -> String? {
        guard let on = [Tur.robot: "d_r_", .s1: "d_r_", .s2: "d_a_", .s3: "d_c_", .agir: "d_h_", .drone: "d_d_"][q.tur] else { return nil }
        let ilk = q.sure > 0.1, adimBoy: Double = q.tur == .s3 ? 48 : q.tur == .robot || q.tur == .s1 ? 30 : 34, a = Int(q.adim/adimBoy)
        switch q.durum {
        case .oldu: return on+"o\(min(4, Int(q.sure/0.15)))"
        case .sersem: return on+(q.tur == .drone ? "w0" : q.tur == .agir ? "o0" : "o1")
        case .hazirlan:
            if q.tur == .drone { return on+(q.sure > q.oz.hazirlik*0.45 ? "v0" : "v1") }
            if q.hamle == .ates && q.tur == .s1 { return nil }
            if q.tur == .agir { return on+(q.sure > q.oz.hazirlik*0.5 ? "v0" : "v1") }
            return on+(q.hamle == .yakin && q.sure < 0.1 && q.tur != .s3 ? "v1" : "v0")
        case .vur:
            switch q.hamle { case .ates: return q.tur == .s1 ? nil : on+"v2"; case .saplama, .sicra: return on+"v1"; case .don: return on+"v3"; default: return on+(ilk || q.tur == .agir || q.tur == .s3 ? "v2" : "v3") }
        case .dinlen:
            if q.tur == .agir { return on+(q.sure > 0.8 ? "v2" : q.sure > 0.6 ? "v3" : "v4") }
            if q.sure > 0.6 { return on+(q.hamle == .ates ? "v4" : "v3") }; if q.sure > 0.4 || abs(q.vx) < 20 { return on+"v4" }
        default: break }
        if q.tur == .drone { // ateşten hemen sonra geri tepme, sonra hıza göre uçuş
            if q.farkinda && q.sure > 1.5 { return on+(q.sure > 1.97 ? "v2" : q.sure > 1.82 ? "v3" : "v4") }
            if abs(q.vx) > 75 { return on+(q.vx*q.yon > 0 ? "w3" : "w2") }; return on+["w0", "w1", "w4", "w1"][Int(q.adim*7)%4] }
        if abs(q.vx) < 12 { return on+(q.tur == .agir ? "w4" : "w0") }
        switch q.tur { case .robot, .s1: return on+["w0", "w1", "w3", "w1"][a%4] // w2'de kılıç çizilmemiş
        case .s3: return on+(q.farkinda ? ["w0", "w3", "w4", "w3"][a%4] : ["w1", "w2"][a%2]) // gezerken dört ayak, kovalarken ayakta
        default: return on+"w\(a%5)" } }
    /// Boss ışını (önce ince nişan çizgisi) ve alan patlaması uyarısı.
    func bossIsareti() {
        guard let q = o.boss, q.canli, q.bicim > 1, q.durum == .hazirlan || q.durum == .vur else { isinD.isHidden = true; alanD.isHidden = true; return }
        let v = q.durum == .vur; isinD.isHidden = q.hamle != .isin; alanD.isHidden = q.hamle != .alan || v
        if q.hamle == .isin { let ox = q.x+q.yon*30, oy = q.y+170, a = atan2(q.hedefY-oy, q.hedefX-ox); isinD.position = CGPoint(x: ox, y: oy); isinD.zRotation = a
            isinD.texture = v ? doku("m_isin") : nil; isinD.color = .red; isinD.colorBlendFactor = v ? 0 : 1; isinD.alpha = v ? min(1, q.sure*6) : 0.5; isinD.size = CGSize(width: 1500, height: v ? 120+sin(saat*50)*10 : 3) }
        if q.hamle == .alan { alanD.position = CGPoint(x: q.x, y: q.y+150); alanD.alpha = 0.12+0.3*(1-q.sure/0.95) } }
    static let kaynak: [SIMD2<Float>] = (0...4).flatMap { r in (0...2).map { SIMD2(Float($0)/2, Float(r)/4) } }

    // ---- arka plan: bölge değişince yumuşak geçiş, uzaktaki bölgenin dokusu bellekten bırakılır
    /// Bölge değişince arka plan kısa bir kararmayla değişir; iki manzara üst üste binmez. Resimler bölüm başında yüklenir.
    func arkaPlan(_ d: Double) {
        let no = o.b.bolgeler.lastIndex { camX >= $0.0 } ?? 0
        if arka.isEmpty {
            perde.color = NSColor(red: 0.02, green: 0.035, blue: 0.05, alpha: 1); perde.size = CGSize(width: 1300, height: 740); perde.alpha = 0; perde.zPosition = -8.9; kamera.addChild(perde)
            let n = SKNode(); n.zPosition = -10; kamera.addChild(n); arka = [n]
            for _ in 0..<3 { let s = SKSpriteNode(); s.color = .black; n.addChild(s) }
            arkaNo[0] = no; arkaDoku(no) }
        else if arkaNo[0] != no { arkaNo[0] = no
            perde.removeAllActions(); perde.run(.sequence([.fadeAlpha(to: 1, duration: 0.3), .run { [weak self] in guard let s = self else { return }; s.arkaDoku(s.arkaNo[0]) }, .fadeAlpha(to: 0, duration: 0.45)])) }
        let w = 1850.0, px = 1/1.5, k = camX*0.28/w, ilk = floor(k), y = (-camY*0.12/px).rounded()*px
        for (j, n) in arka[0].children.enumerated() { let c = n as! SKSpriteNode, i = ilk+Double(j)-1; c.position = CGPoint(x: (((i-k)*w+w*0.25)/px).rounded()*px, y: y); c.xScale = abs(c.xScale)*(Int(i)%2 == 0 ? 1 : -1) }
    }
    func arkaDoku(_ no: Int) { let t = doku(o.b.bolgeler[no].1), ic = SKTexture(rect: CGRect(x: 0.004, y: 0.01, width: 0.992, height: 0.98), in: t) // kenar pikselleri dışarıda: ek yerinde çizgi çıkmaz
        for n in arka[0].children { let c = n as! SKSpriteNode, yon: CGFloat = c.xScale < 0 ? -1 : 1; c.texture = ic; c.xScale = 1; c.size = CGSize(width: 1851, height: 780); c.xScale *= yon; c.colorBlendFactor = o.b.no == 1 ? 0.22 : 0.26 } }
    /// Bölümde kullanılacak arka plan ve düşman kareleri önceden belleğe alınır; oyun sırasında takılma olmaz.
    func onYukle() {
        let on = Set(o.dusmanlar.map { $0.tur.rawValue }.filter { $0.hasPrefix("q_") }), hepsi = ((try? FileManager.default.contentsOfDirectory(atPath: Bundle.main.resourceURL!.path)) ?? []).map { ($0 as NSString).deletingPathExtension }
        let adlar = Set(o.b.bolgeler.map { $0.1 }+hepsi.filter { a in on.contains { a.hasPrefix($0) } })
        for k in dokuBellek.keys where (k.hasPrefix("q_") || k.hasPrefix("c2_") || k.hasPrefix("c3_") || k.hasPrefix("bg") || k.contains("_bg")) && !adlar.contains(k) && (o.b.on.isEmpty || !k.hasPrefix(o.b.on)) { dokuBellek[k] = nil } // önceki bölümden kalanlar
        SKTexture.preload(adlar.map { doku($0) }) {} }

    // ---- duraklatma ve bitiş
    func duraklatMenusu(_ d: [Dugme], _ baslik: String) {
        durdu = true; basili.removeAll(); solFare = false; sagFare = false; g = Girdi(); view?.preferredFramesPerSecond = 30; duraklat.removeFromParent(); duraklat = SKNode(); duraklat.zPosition = 90
        duraklat.addChild(SKSpriteNode(color: NSColor(red: 0.01, green: 0.03, blue: 0.05, alpha: 0.78), size: CGSize(width: 1300, height: 740)))
        let b = yazi(baslik, 44, turkuaz); b.position.y = 190; b.zPosition = 1; duraklat.addChild(b)
        for (i, m) in [tusYazisi, tusYazisi2].enumerated() { let t = yazi(m, i == 0 ? 20 : 16, i == 0 ? .white : NSColor(white: 0.7, alpha: 1)); t.position.y = -290-CGFloat(i)*28; t.zPosition = 1; duraklat.addChild(t) }
        let m = Menu(d, x: 0, ust: d.count > 4 ? 110 : 90); m.zPosition = 2; duraklat.addChild(m); secim = m; kamera.addChild(duraklat) }
    func dur() { guard !bitti, bot == nil else { return }; Ses.ortak.ortamSesi(false)
        duraklatMenusu([Dugme("DEVAM ET") { [weak self] in self?.devam() }, Dugme("KAYITTAN BAŞLA") { [weak self] in guard let s = self else { return }; s.view?.presentScene(Sahne(kayit: s.o.kayit, bolum: s.bolumNo), transition: .fade(with: .black, duration: 0.4)) }, Dugme("AYARLAR") { [weak self] in self?.ayar(0) }, Dugme("ANA MENÜYE DÖN") { [weak self] in self?.anaMenu() }], "DURAKLATILDI") }
    func ayar(_ s: Int) { duraklatMenusu(ayarDugmeleri({ [weak self] in self?.ayar(self?.secim?.sec ?? 0) }, { [weak self] in self?.dur() }), "AYARLAR"); secim?.sec = s; secim?.boya() }
    func devam() { durdu = false; o.zorluk = UserDefaults.standard.bool(forKey: "zor") ? 1 : 0.6; secim = nil; duraklat.removeFromParent(); kareHizi(); Ses.ortak.ortamSesi(true) }
    func anaMenu() { let m = AnaMenu(size: size); m.scaleMode = .aspectFit; view?.presentScene(m, transition: .fade(with: .black, duration: 0.5)) }
    func gec(_ n: Int) { view?.presentScene(Sahne(kayit: 0, bolum: n), transition: .fade(with: .black, duration: 0.7)) }
    func sonEkran() { let son = bolumNo == Bolum.hepsi.count-1
        duraklatMenusu((son ? [] : [Dugme("SONRAKİ BÖLÜM") { [weak self] in guard let s = self else { return }; s.gec(s.bolumNo+1) }])+[Dugme("TEKRAR OYNA") { [weak self] in guard let s = self else { return }; s.gec(s.bolumNo) }, Dugme("ANA MENÜYE DÖN") { [weak self] in self?.anaMenu() }], son ? "OYUN TAMAMLANDI" : "BÖLÜM TAMAMLANDI"); let s = Int(o.zaman), l = yazi(String(format: "Süre %d:%02d", s/60, s%60), 24); l.position.y = 148; l.zPosition = 1; duraklat.addChild(l) }

    // ---- klavye (tuş kodları fiziksel konumdur). WASD + J K L M S E ya da ok tuşları + Z X C V B; fare de olur
    override func keyDown(with e: NSEvent) {
        if let m = secim { if e.keyCode == 53 && !bitti { devam() } else if !e.isARepeat { _ = m.tus(e.keyCode) }; return }
        if e.isARepeat { return }; basili.insert(e.keyCode)
        switch e.keyCode { case 49, 13, 126: g.zipla = true; case 6, 38: g.saldir = true; case 40: g.agir = true; case 37, 11: g.firlat = true; case 7, 46: g.atil = true; case 9, 14: g.echo = true; case 53, 35: dur(); return; default: break }; tazele() }
    override func keyUp(with e: NSEvent) { basili.remove(e.keyCode); tazele() }
    override func flagsChanged(with e: NSEvent) { if (e.keyCode == 56 || e.keyCode == 60) && e.modifierFlags.contains(.shift) && secim == nil { g.atil = true } }
    func tazele() { g.sol = basili.contains(0) || basili.contains(123); g.sag = basili.contains(2) || basili.contains(124); g.ziplaBasili = !basili.isDisjoint(with: [49, 13, 126]); g.blok = sagFare || !basili.isDisjoint(with: [8, 1]); g.saldirBasili = solFare || !basili.isDisjoint(with: [6, 38]) }
    var solFare = false, sagFare = false
    override func mouseUp(with e: NSEvent) { solFare = false; tazele() }
    override func rightMouseDown(with e: NSEvent) { if secim == nil { sagFare = true; tazele() } }
    override func rightMouseUp(with e: NSEvent) { sagFare = false; tazele() }
    override func mouseMoved(with e: NSEvent) { secim?.fare(e.location(in: kamera), tik: false) }
    override func mouseDown(with e: NSEvent) { if let m = secim { m.fare(e.location(in: kamera), tik: true) } else { solFare = true; g.saldir = true; tazele() } }
}
