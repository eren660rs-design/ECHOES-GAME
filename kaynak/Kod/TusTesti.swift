// --tustest <klasör>: pencereye gerçek klavye/fare olayları yollayıp menü ve kontrolleri sınar. Oyuncunun kaydını geri yükler.
import SpriteKit

final class TusTesti {
    let p: NSWindow, v: SKView, yol: String; let eski = UserDefaults.standard.integer(forKey: "kayit"), eskiB = UserDefaults.standard.integer(forKey: "bolum")
    init(_ p: NSWindow, _ v: SKView, _ y: String) { self.p = p; self.v = v; yol = y; Ses.ortak.sessiz = true }
    func tus(_ k: UInt16, _ asagi: Bool) { p.sendEvent(NSEvent.keyEvent(with: asagi ? .keyDown : .keyUp, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: p.windowNumber, context: nil, characters: " ", charactersIgnoringModifiers: " ", isARepeat: false, keyCode: k)!) }
    func fare(_ t: NSEvent.EventType, _ x: Double, _ y: Double) { p.sendEvent(NSEvent.mouseEvent(with: t, location: CGPoint(x: x, y: y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: p.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!) }
    var sira: [(Double, () -> Void)] = []
    func sonra(_ s: Double, _ f: @escaping () -> Void) { sira.append((s, f)) }
    func yurut() { guard !sira.isEmpty else { return }; let (s, f) = sira.removeFirst(); DispatchQueue.main.asyncAfter(deadline: .now()+s) { f(); self.yurut() } } // her adım öncekinin bitişinden sayılır
    func cek(_ ad: String) { if let s = v.scene, let c = v.texture(from: s)?.cgImage() { try? NSBitmapImageRep(cgImage: c).representation(using: .jpeg, properties: [:])?.write(to: URL(fileURLWithPath: "\(yol)/\(ad).jpg")) } }
    func de(_ k: Bool, _ m: String) { print((k ? "  ✓ " : "  ✗ ")+m); fflush(stdout) }
    var o: Oyun? { (v.scene as? Sahne)?.o }
    func basla() {
        UserDefaults.standard.set(0, forKey: "kayit"); UserDefaults.standard.set(0, forKey: "bolum")
        sonra(1.5) { (self.v.scene as? AnaMenu)?.ana() }
        for i in 0..<9 { sonra(0.3) { (self.v.scene as? AnaMenu)?.kose.goster(i) }; sonra([4, 6].contains(i) ? 0.85 : 0.72) { self.de((self.v.scene as? AnaMenu)?.kose.no == i, "köşe: \(HareketKosesi.liste[i].ad)"); self.cek("0hareket\(i)") } }
        sonra(0.2) { self.tus(40, true); self.tus(40, false) }
        sonra(0.1) { self.de((self.v.scene as? AnaMenu)?.kose.no == 3, "menüde K, ağır vuruşu gösterdi"); self.tus(124, true); self.tus(124, false) }
        sonra(0.1) { self.de((self.v.scene as? AnaMenu)?.kose.no == 4, "menüde → sonraki harekete geçti"); self.fare(.leftMouseDown, 250, 552); self.fare(.leftMouseUp, 250, 552) }
        sonra(0.1) { self.de((self.v.scene as? AnaMenu)?.kose.no == 5, "köşeye tıklamak ilerletti") }
        sonra(0.3) { self.cek("1menu"); self.tus(125, true); self.tus(125, false); self.tus(125, true); self.tus(125, false); self.tus(36, true) }
        sonra(0.5) { self.cek("2ayar"); self.de((self.v.scene as? AnaMenu)?.secim?.dugmeler.count == 5, "ayarlar Enter ile açıldı"); for _ in 0..<4 { self.tus(125, true) }; self.tus(36, true) }
        sonra(0.3) { self.fare(.leftMouseDown, 990, 383); self.fare(.leftMouseUp, 990, 383) } // "BAŞLA" düğmesi
        sonra(1.6) { self.de(self.o != nil, "BAŞLA fareyle tıklandı, oyun açıldı"); self.tus(2, true) }
        var x0 = 0.0
        sonra(0.5) { x0 = self.o?.x ?? 0; self.de(x0 > 200, "D yürüttü (x=\(Int(x0)))"); self.tus(49, true) }
        sonra(0.2) { self.de((self.o?.y ?? 0) > 200, "SPACE zıplattı"); self.tus(49, false); self.tus(2, false) }
        sonra(0.9) { self.tus(1, true) }
        sonra(0.15) { self.de((self.o?.blokta ?? -1) >= 0, "S blok açtı"); self.cek("3blok"); self.tus(1, false) }
        sonra(0.2) { self.tus(38, true); self.tus(38, false) }
        sonra(0.08) { self.de((self.o?.saldiri ?? -1) >= 0, "J vurdu") }
        sonra(0.7) { self.tus(40, true); self.tus(40, false) }
        sonra(0.2) { self.de(self.o?.agirMi == true, "K ağır vurdu"); self.cek("3agir") }
        sonra(0.7) { self.tus(37, true); self.tus(37, false) }
        sonra(0.35) { self.de(self.o?.kilic != nil, "L kılıcı fırlattı"); self.cek("3firlat") }
        sonra(1.2) { self.de(self.o?.kilic == nil, "kılıç geri döndü") }
        sonra(0.6) { self.tus(46, true); self.tus(46, false) }
        sonra(0.08) { self.de((self.o?.atilma ?? 0) > 0, "M atıldı") }
        sonra(1.0) { self.o?.x = 300; x0 = 300; self.tus(49, true); self.tus(46, true) }
        sonra(0.12) { self.de(self.o?.uzak == true && (self.o?.atilma ?? 0) > 0, "SPACE + M uzağa attı"); self.cek("3uzak") }
        sonra(0.6) { self.de((self.o?.x ?? 0)-x0 > 280, "uzağa gitti (\(Int((self.o?.x ?? 0)-x0)))"); self.tus(49, false); self.tus(46, false) }
        sonra(0.8) { self.tus(14, true); self.tus(14, false) }
        sonra(0.12) { self.de((self.o?.enerji ?? 100) < 80, "E Echo Pulse yaptı"); self.cek("4echo") }
        sonra(0.6) { self.fare(.rightMouseDown, 600, 300) }
        sonra(0.1) { self.de((self.o?.blokta ?? -1) >= 0, "sağ tık blok açtı"); self.fare(.rightMouseUp, 600, 300); self.tus(53, true) }
        sonra(0.4) { self.de((self.v.scene as? Sahne)?.durdu == true, "ESC duraklattı"); self.cek("5duraklat"); self.tus(36, true) }
        sonra(0.3) { self.de((self.v.scene as? Sahne)?.durdu == false, "DEVAM ET çalıştı"); self.v.presentScene(AnaMenu(size: CGSize(width: 1280, height: 720))) }
        sonra(0.5) { (self.v.scene as? AnaMenu)?.bolumler() }
        sonra(0.3) { self.cek("7bolumler"); self.tus(125, true); self.tus(36, true) }
        sonra(1.2) { self.de(self.o?.b.no == 2, "BÖLÜMLER menüsünden 2. bölüm açıldı"); self.o?.bitti = true; (self.v.scene as? Sahne)?.sonEkran() }
        sonra(0.4) { self.cek("8son"); self.tus(36, true) }
        sonra(1.4) { self.de(self.o?.b.no == 3, "SONRAKİ BÖLÜM 3. bölüme geçti") }
        for (i, h) in [(1, Hamle.kasirga), (2, .karadelik), (2, .isin)] { // boss hamleleri ekranda
            sonra(0.3) { let s = Sahne(kayit: 8, bolum: i); self.v.presentScene(s); s.o.x = s.o.b.arena.0+110 }
            sonra(3.2) { if let o = self.o, let b = o.boss { o.can = 100; o.x = b.x-430; o.dokunulmaz = 0; b.can = b.oz.can*0.4; b.durum = .hazirlan; b.hamle = h; b.sure = 0.3; b.hedefX = o.x; b.hedefY = o.y+40 } }
            sonra(0.75) { self.cek("9\(h)") } }
        sonra(0.2) { UserDefaults.standard.set(self.eski, forKey: "kayit"); UserDefaults.standard.set(self.eskiB, forKey: "bolum"); NSApp.terminate(nil) }
        yurut()
    }
}
