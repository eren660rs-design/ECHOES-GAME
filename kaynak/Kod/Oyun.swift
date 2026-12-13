// ECHOES oyun mantığı. Çizimden bağımsızdır; saniyede 60 sabit adımla ilerler. y ekseni yukarı doğru artar.
import Foundation

struct Kutu { var x, y, w, h: Double   // x,y = sol alt
    var sag: Double { x+w }; var ust: Double { y+h }; var ortaX: Double { x+w/2 }
    func kesisir(_ o: Kutu) -> Bool { x < o.sag && sag > o.x && y < o.ust && ust > o.y } }

struct Girdi { var sol = false, sag = false, ziplaBasili = false
    var blok = false, saldirBasili = false            // basılı tutulanlar
    var zipla = false, atil = false, saldir = false, echo = false, agir = false, firlat = false } // bu adımda basıldı

enum Olay { case savur(Double, Double, Bool), vurus(Double, Double), patlama(Double, Double, Double), dalga(Double, Double)
    case zipla, inis, atilma, hasar, olum, kayit, kapi, atis, sarsinti, can, yetersiz, boss, kazandi, dustu, soz(String)
    case blok(Double, Double), parry(Double, Double), donusum(Double, Double), alan(Double, Double)
    case firlat(Double, Double), yakala, kayma(Double, Double), yildirim(Double, Double), delik(Double, Double) }
enum Sonuc { case yok, hasar, blok, parry }

enum Tur: String { case robot = "e_robot", drone = "e_drone", agir = "e_heavy", s1 = "e_l1", s2 = "e_l2", s3 = "e_l3", s4 = "e_l4", boss = "e_boss"
    case kristal = "q_kr_", nisanci = "q_ni_", tesla = "q_te_", paladin = "q_pa_", parazit = "q_pz_", golge = "q_go_", valkyrie = "q_va_", omega = "q_om_" }

struct Ozellik { let can, hiz, hasar, menzil, hazirlik, w, h, itme: Double }
let ozellikler: [Tur: Ozellik] = [
    .robot: .init(can: 44,  hiz: 95,  hasar: 10, menzil: 95,  hazirlik: 0.50, w: 50,  h: 118, itme: 1.0),
    .s1:    .init(can: 60,  hiz: 115, hasar: 12, menzil: 100, hazirlik: 0.45, w: 50,  h: 125, itme: 0.9),
    .s2:    .init(can: 88,  hiz: 150, hasar: 14, menzil: 115, hazirlik: 0.40, w: 56,  h: 130, itme: 0.7),
    .s3:    .init(can: 132, hiz: 165, hasar: 18, menzil: 130, hazirlik: 0.42, w: 64,  h: 155, itme: 0.5),
    .s4:    .init(can: 220, hiz: 175, hasar: 22, menzil: 145, hazirlik: 0.45, w: 76,  h: 185, itme: 0.25),
    .agir:  .init(can: 176, hiz: 70,  hasar: 24, menzil: 135, hazirlik: 0.75, w: 90,  h: 185, itme: 0.15),
    .drone: .init(can: 30,  hiz: 130, hasar: 9,  menzil: 460, hazirlik: 0.45, w: 80,  h: 50,  itme: 1.0),
    .boss:  .init(can: 1600, hiz: 100,  hasar: 20, menzil: 260, hazirlik: 0.85, w: 130, h: 270, itme: 0.0),
    // bölüm 2: kayıp şehir
    .kristal: .init(can: 70,  hiz: 190, hasar: 13, menzil: 105, hazirlik: 0.40, w: 100, h: 85,  itme: 0.8),
    .nisanci: .init(can: 55,  hiz: 95,  hasar: 16, menzil: 640, hazirlik: 1.00, w: 50,  h: 130, itme: 0.9),
    .tesla:   .init(can: 75,  hiz: 120, hasar: 14, menzil: 270, hazirlik: 0.70, w: 110, h: 80,  itme: 0.7),
    .valkyrie: .init(can: 2000, hiz: 145, hasar: 20, menzil: 260, hazirlik: 0.8, w: 120, h: 250, itme: 0.0),
    // bölüm 3: son yankı
    .paladin: .init(can: 230, hiz: 95,  hasar: 24, menzil: 165, hazirlik: 0.70, w: 80,  h: 170, itme: 0.15),
    .parazit: .init(can: 70,  hiz: 150, hasar: 16, menzil: 560, hazirlik: 0.70, w: 120, h: 65,  itme: 0.8),
    .golge:   .init(can: 110, hiz: 200, hasar: 17, menzil: 125, hazirlik: 0.38, w: 56,  h: 130, itme: 0.6),
    .omega:   .init(can: 2250, hiz: 145, hasar: 22, menzil: 260, hazirlik: 0.75, w: 130, h: 270, itme: 0.0)]

enum Durum { case giris, kalkan, devriye, hazirlan, vur, dinlen, sersem, oldu }
enum Hamle { case yakin, saplama, ates, sicra, don          // yürüyen düşmanlar
    case ezme, kure, hucum                                  // boss 1: dev zırh
    case supurme, kol                                       // boss 2: zırhsız gövde
    case nisan, simsek, demet, isinla                       // bölüm 2-3 düşmanları
    case yildirim, kasirga, karadelik                       // Valkyrie-X, Oblivion-Omega
    case isin, alan, yagmur }                               // boss 3: enerji formu

final class Dusman {
    let tur: Tur, oz: Ozellik, evX: Double, evY: Double, cagrilmis: Bool
    var x, y: Double, vx = 0.0, vy = 0.0, yon = -1.0, can: Double, durum = Durum.devriye, sure = 0.0, adim = 0.0, parla = 0.0
    var farkinda = false, vurdu = false, hamle = Hamle.yakin, hamleNo = 0, cagirdi = false, hedefX = 0.0, hedefY = 0.0, darbe = 0, mola = 0.0, bagisik = 0.0, seri = 0
    init(_ t: Tur, _ x: Double, _ y: Double, cagrilmis: Bool = false) { tur = t; oz = ozellikler[t]!; evX = x; evY = y; self.x = x; self.y = y; can = oz.can; self.cagrilmis = cagrilmis }
    var bicim: Int { !bossMu ? 0 : can > oz.can*0.5 ? 1 : can > oz.can*0.2 ? 2 : 3 }
    var boyut: (Double, Double) { (oz.w, oz.h) }
    var kutu: Kutu { let (w, h) = boyut; return Kutu(x: x-w/2, y: y, w: w, h: h) }
    var canli: Bool { durum != .oldu }
    var bossMu: Bool { tur == .boss || tur == .valkyrie || tur == .omega }
    var ucan: Bool { tur == .drone || tur == .tesla || tur == .parazit }
    var agirMi: Bool { tur == .agir || tur == .paladin } // yere vurup dalga çıkaranlar
    func sifirla() { x = evX; y = evY; vx = 0; vy = 0; yon = -1; can = oz.can; durum = .devriye; sure = 0; farkinda = false; vurdu = false; darbe = 0; hamleNo = 0; cagirdi = false; parla = 0; mola = 0; bagisik = 0; seri = 0 }
}
final class Hareketli { let x0, x1, y, w, hiz: Double; var x: Double, dx = 0.0, yon = 1.0
    init(_ a: Double, _ b: Double, _ y: Double, _ w: Double, _ h: Double) { x0 = a; x1 = b; self.y = y; self.w = w; hiz = h; x = a } }
struct Mermi { var x, y, vx, vy, hasar, omur: Double; var dalga = false, tur = 0, dost = false } // dalga: yerden ilerleyen şok; tur: görünüm; dost: geri savrulmuş
/// Oyuncunun fırlattığı, ona geri dönen kılıç.
final class Kilic { var x, y, vx, vy: Double, t = 0.0, donus = false, vurulan = Set<ObjectIdentifier>()
    init(_ x: Double, _ y: Double, _ vx: Double, _ vy: Double) { self.x = x; self.y = y; self.vx = vx; self.vy = vy }
    func don() { if !donus { donus = true; vurulan.removeAll() } } }
struct Yildirim { let x: Double; var t: Double } // t < 0: bekler, 0-0.75 uyarı, sonra çarpar
struct KaraDelik { let x, y: Double; var t = 0.0 }
struct Kalp { var x, y, vy: Double }
struct Kapi { let x, zemin: Double; let terminalX, terminalY: Double; var acik = false; var aralik = 0.0
    var kutu: Kutu { Kutu(x: x-40, y: zemin, w: 80, h: 700) } }
struct Buhar { let x, y, kayma: Double }

final class Oyun {
    static let dt = 1.0/60, yercekimi = 2100.0
    let b: Bolum
    // oyuncu
    var x, y: Double, vx = 0.0, vy = 0.0, yon = 1.0, can = 100.0, enerji = 100.0
    var yerde = false, coyote = 0.0, tampon = 0.0, atilma = 0.0, atilmaBekle = 0.0, havaAtilma = true
    var saldiri = -1.0, kombo = 0, komboSure = 0.0, sirada = false, vurulan = Set<ObjectIdentifier>()
    var blokta = -1.0, karsi = -1.0, karsiVurdu = false, dalgaAnim = -1.0, blokParla = 0.0, zorluk = 1.0
    var agirMi = false, siradaAgir = false, uzak = false, atilmaT = 0.0, firlatma = -1.0, firlatTampon = 0.0, kilic: Kilic?
    var dokunulmaz = 0.0, sersem = 0.0, kosu = 0.0, inis = 0.0, olu = -1.0, guvenliX: Double, guvenliY: Double
    // dünya
    var dusmanlar: [Dusman], hareketliler: [Hareketli], mermiler: [Mermi] = [], yildirimlar: [Yildirim] = [], karaDelik: KaraDelik?, kalpler: [Kalp] = [], kapilar: [Kapi]
    var kayit = 0, zaman = 0.0, donma = 0.0, bossBasladi = false, bitti = false, soylenen = Set<Int>(), olaylar: [Olay] = []
    var rasgele: UInt64 = 88172645463325252
    let agirSuresi = 0.56, saldiriSuresi = 0.34, karsiSuresi = 0.46, parrySuresi = 0.22, dalgaBedeli = 30.0, dalgaYaricap = 330.0

    init(_ b: Bolum, kayit: Int = 0) {
        self.b = b; let k = b.kayitlar[kayit]
        x = k.0; y = k.1; guvenliX = k.0; guvenliY = k.1; self.kayit = kayit
        dusmanlar = b.dusmanlar.map { Dusman($0.0, $0.1, $0.2) }.filter { $0.evX > k.0 }
        hareketliler = b.hareketliler.map { Hareketli($0.0, $0.1, $0.2, $0.3, $0.4) }
        kapilar = b.kapilar
        for i in kapilar.indices where kapilar[i].x < k.0 { kapilar[i].acik = true; kapilar[i].aralik = 1 }
        for (i, s) in b.sozler.enumerated() where s.0 < k.0 - 60 { soylenen.insert(i) }
    }
    var kutu: Kutu { Kutu(x: x-22, y: y, w: 44, h: 112) }
    var boss: Dusman? { dusmanlar.first { $0.bossMu } }
    func r() -> Double { rasgele ^= rasgele << 13; rasgele ^= rasgele >> 7; rasgele ^= rasgele << 17; return Double(rasgele % 10000)/10000 }

    // ---- çarpışma
    func engeller() -> [Kutu] { // yatayda da durduran katılar
        var e = b.zeminler.filter { $0.sag > x-900 && $0.x < x+1400 }
        for k in kapilar where !k.acik { e.append(k.kutu) }
        if bossBasladi && !bitti { e.append(Kutu(x: b.arena.0-60, y: 0, w: 60, h: 900)) }
        e.append(Kutu(x: -100, y: -500, w: 100, h: 2000)); e.append(Kutu(x: b.son, y: -500, w: 100, h: 2000))
        return e
    }
    func zeminVar(_ px: Double, _ py: Double) -> Bool { b.zeminler.contains { px > $0.x && px < $0.sag && abs($0.ust-py) < 6 } }
    func yatay(_ k: Kutu, _ dx: Double, _ e: [Kutu]) -> Double {
        var d = dx; for s in e where k.y < s.ust-1 && k.ust > s.y {
            if dx > 0 && k.sag <= s.x+0.01 && k.sag+d > s.x { d = max(0, s.x-k.sag) }
            if dx < 0 && k.x >= s.sag-0.01 && k.x+d < s.sag { d = min(0, s.sag-k.x) } }
        return d }
    /// Düşeyde hareket; yere bastıysa (yeni y, üstünde durulan hareketli)
    func dusey(_ k: Kutu, _ dy: Double, _ e: [Kutu]) -> (Double, Bool, Hareketli?) {
        var hedef = k.y+dy, bas = false; var uz: Hareketli?
        if dy > 0 { for s in e where k.x < s.sag && k.sag > s.x && k.ust <= s.y+0.01 && k.ust+dy > s.y { hedef = min(hedef, s.y-k.h) }; return (hedef, false, nil) }
        for s in e where k.x < s.sag && k.sag > s.x && k.y >= s.ust-0.01 && hedef <= s.ust { hedef = max(hedef, s.ust); bas = true }
        for s in b.raflar where k.x < s.sag && k.sag > s.x && k.y >= s.ust-0.01 && hedef <= s.ust { hedef = s.ust; bas = true }
        for m in hareketliler where k.x < m.x+m.w && k.sag > m.x && k.y >= m.y-0.01 && hedef <= m.y { hedef = m.y; bas = true; uz = m }
        return (hedef, bas, uz) }

    // ---- ana adım
    func adim(_ g: Girdi) {
        olaylar.removeAll(keepingCapacity: true)
        let dt = Oyun.dt
        if donma > 0 { donma -= dt; if g.zipla { tampon = 0.12 }; if g.saldir { sirada = true }; if g.agir { siradaAgir = true }; if g.firlat { firlatTampon = 0.15 }; return }
        zaman += dt
        for m in hareketliler { let o = m.x; m.x += m.yon*m.hiz*dt; if m.x > m.x1 { m.x = m.x1; m.yon = -1 }; if m.x < m.x0 { m.x = m.x0; m.yon = 1 }; m.dx = m.x-o }
        for i in kapilar.indices where kapilar[i].acik && kapilar[i].aralik < 1 { kapilar[i].aralik = min(1, kapilar[i].aralik+dt*1.4) }
        let e = engeller()
        oyuncu(g, e); dusmanAdim(e); mermiAdim(e); kilicAdim(e); firtina(e); dunya()
    }
    func oyuncu(_ g: Girdi, _ e: [Kutu]) {
        let dt = Oyun.dt
        if olu >= 0 { olu += dt; vy -= Oyun.yercekimi*dt; let (ny, bas, _) = dusey(kutu, vy*dt, e); y = ny; if bas { vy = 0 }; if olu > 2.0 { dirilt() }; return }
        dokunulmaz -= dt; sersem -= dt; atilmaBekle -= dt; tampon -= dt; coyote -= dt; inis -= dt; komboSure -= dt; blokParla -= dt; firlatTampon -= dt
        if dalgaAnim >= 0 { dalgaAnim += dt; if dalgaAnim > 0.42 { dalgaAnim = -1 } }
        enerji = min(100, enerji + 5*dt)
        if g.zipla { tampon = 0.16 }; if g.firlat { firlatTampon = 0.15 }
        if karsi >= 0 { karsiAtak(dt, e); return }
        // blok: basılı tut. İlk anda denk gelirse parry olur.
        if g.blok && sersem <= 0 && atilma <= 0 { saldiri = -1; sirada = false; blokta = blokta < 0 ? 0 : blokta+dt } else { blokta = -1 }
        let ist = sersem > 0 ? 0 : (g.sag ? 1.0 : 0)-(g.sol ? 1.0 : 0)
        // atılma
        if g.atil && atilmaBekle <= 0 && sersem <= 0 && (yerde || havaAtilma) {
            if ist != 0 { yon = ist }; uzak = g.ziplaBasili || g.zipla || tampon > 0; atilma = uzak ? 0.48 : 0.2; atilmaT = 0; atilmaBekle = uzak ? 0.95 : 0.55
            saldiri = -1; sirada = false; siradaAgir = false; firlatma = -1; if uzak { tampon = 0 }; if !yerde || uzak { havaAtilma = false }; olaylar.append(.atilma) }
        else if atilma > 0 && !uzak && g.zipla && atilmaT < 0.12 { uzak = true; atilma += 0.28; atilmaBekle = 0.95; tampon = 0; havaAtilma = false } // önce M, hemen ardından SPACE de olur
        if atilma > 0 { atilma -= dt; atilmaT += dt; vx = yon*(uzak ? 960 : 820); vy = uzak && atilmaT < 0.14 ? 250 : 0; if atilma <= 0 && uzak { vx = yon*420 } }
        else {
            let hedef = ist*(blokta >= 0 || dalgaAnim >= 0 || firlatma >= 0 && yerde ? 70 : saldiri >= 0 && yerde ? 130 : 330)
            if sersem <= 0 { let iv = (yerde ? 3200.0 : 2100)*dt; vx += max(-iv, min(iv, hedef-vx)) } else { vx *= 0.93 }
            if ist != 0 && saldiri < 0 && blokta < 0 { yon = ist }
            vy -= Oyun.yercekimi*dt * (vy > 0 && !g.ziplaBasili && sersem <= 0 ? 1.9 : 1); vy = max(vy, -1100)
        }
        if tampon > 0 && coyote > 0 && sersem <= 0 { vy = 790; tampon = 0; coyote = 0; yerde = false; atilma = 0; olaylar.append(.zipla) }
        // saldırı
        if !g.blok && (g.saldir || (g.saldirBasili && saldiri < 0 && kilic == nil)) { sirada = true } // basılı tutmak da kombo yapar
        if !g.blok && g.agir { siradaAgir = true }
        if sirada || siradaAgir { kilic?.don() } // kılıç uzaktaysa önce geri çağrılır, yakalanınca vurulur
        if (sirada || siradaAgir) && saldiri < 0 && firlatma < 0 && kilic == nil && atilma <= 0 && sersem <= 0 { agirMi = siradaAgir; siradaAgir = false; sirada = false; saldiri = 0; kombo = komboSure > 0 ? (kombo+1)%3 : 0; vurulan.removeAll(); if ist != 0 { yon = ist }; nisan(); blokta = -1; dalgaAnim = -1; if yerde { vx = yon*260 } }
        if saldiri >= 0 {
            let once = saldiri, bas = agirMi ? 0.2 : 0.10, uz = agirMi ? 195.0 : 155; saldiri += dt
            if once < bas && saldiri >= bas { olaylar.append(.savur(x+yon*75, y+62, kombo == 2 || agirMi)) }
            if saldiri >= bas && saldiri < bas+0.14 {
                let a = Kutu(x: yon > 0 ? x-15 : x+15-uz, y: y-15, w: uz, h: agirMi ? 175 : 155)
                for d in dusmanlar where d.canli && !vurulan.contains(ObjectIdentifier(d)) && d.kutu.kesisir(a) {
                    vurulan.insert(ObjectIdentifier(d)); yarala(d, agirMi ? 46 : kombo == 2 ? 34 : 22, yon*(agirMi ? 1.7 : 1)); enerji = min(100, enerji+8) }
                mermiler.removeAll { m in let v = !m.dalga && !m.dost && m.x > a.x && m.x < a.sag && m.y > a.y && m.y < a.ust; if v { olaylar.append(.vurus(m.x, m.y)) }; return v }
            }
            if saldiri >= (agirMi ? agirSuresi : saldiriSuresi) { saldiri = -1; komboSure = 0.35; agirMi = false }
        }
        // kılıç fırlatma: havadayken yeniden basmak geri çağırır
        if firlatTampon > 0 { if let k = kilic { if k.t > 0.12 { k.don(); firlatTampon = 0 } }
            else if firlatma < 0 && saldiri < 0 && sersem <= 0 && atilma <= 0 && !g.blok { firlatTampon = 0; firlatma = 0; if ist != 0 { yon = ist }; dalgaAnim = -1 } }
        if firlatma >= 0 { let once = firlatma; firlatma += dt; if once < 0.1 && firlatma >= 0.1 { kilicFirlat() }; if firlatma > 0.3 { firlatma = -1 } }
        // Echo Pulse
        if g.echo && sersem <= 0 { if enerji >= dalgaBedeli { enerji -= dalgaBedeli; dalga() } else { olaylar.append(.yetersiz) } }
        // hareket
        x += yatay(kutu, vx*dt, e)
        let hizY = vy, (ny, bas, uz) = dusey(kutu, vy*dt, e)
        if vy > 0 && ny < y+vy*dt-0.01 { vy = 0 }
        y = ny
        if bas { if !yerde && hizY < -500 { inis = 0.12; olaylar.append(.inis) }; yerde = true; vy = 0; coyote = 0.13; havaAtilma = true
            if let m = uz { x += m.dx } else if zeminVar(x-30, y) && zeminVar(x+30, y) { guvenliX = x; guvenliY = y } }
        else { yerde = false }
        if yerde && abs(vx) > 30 { kosu += abs(vx)*dt }
        if y < -160 { olaylar.append(.dustu); x = guvenliX; y = guvenliY+2; vx = 0; vy = 0; dokunulmaz = 0; hasarAl(18, 0); dokunulmaz = 1.2 }
    }
    /// Önde, menzildeki en yakın düşmana doğru hafifçe yönelir; yoksa düz gider.
    func kilicFirlat() {
        let ox = x+yon*50, oy = y+74, v = 1050.0; var vy = 0.0
        if let d = dusmanlar.filter({ $0.canli && ($0.x-ox)*yon > 0 && abs($0.x-ox) < 560 && abs($0.y+$0.oz.h*0.5-oy) < 330 }).min(by: { abs($0.x-x) < abs($1.x-x) }) {
            let hy = d.y+min(d.oz.h*0.5, 110); vy = max(-0.75, min(0.75, (hy-oy)/max(60, abs(d.x-ox))))*v }
        kilic = Kilic(ox, oy, yon*v, vy); olaylar.append(.firlat(ox, oy)) }
    /// Havadaki kılıcın hareketi, isabeti ve geri dönüşü.
    func kilicAdim(_ e: [Kutu]) {
        let dt = Oyun.dt
        func duvar(_ k: Kilic) -> Bool { e.contains { k.x > $0.x && k.x < $0.sag && k.y > $0.y && k.y < $0.ust } }
        func ucus(_ k: Kilic, _ hx: Double, _ hy: Double, _ sure: Double, _ v: Double) { k.t += dt
            if !k.donus { if k.t > sure { k.vx *= 0.82; k.vy *= 0.82; if k.t > sure+0.14 { k.don() } }
                k.x += k.vx*dt; k.y += k.vy*dt; if duvar(k) { k.x -= k.vx*dt; k.y -= k.vy*dt; olaylar.append(.vurus(k.x, k.y)); k.don() } }
            else { let ux = hx-k.x, uy = hy-k.y, l = max(1, hypot(ux, uy)), h = min(v, l/dt); k.vx = ux/l*h; k.vy = uy/l*h; k.x += k.vx*dt; k.y += k.vy*dt } }
        if let k = kilic {
            ucus(k, x, y+66, 0.4, 1250); let a = Kutu(x: k.x-42, y: k.y-32, w: 84, h: 64)
            for d in dusmanlar where d.canli && !k.vurulan.contains(ObjectIdentifier(d)) && d.kutu.kesisir(a) { k.vurulan.insert(ObjectIdentifier(d)); yarala(d, k.donus ? 18 : 28, k.vx > 0 ? 1 : -1); enerji = min(100, enerji+5) }
            mermiler.removeAll { m in let v = !m.dalga && !m.dost && m.x > a.x && m.x < a.sag && m.y > a.y && m.y < a.ust; if v { olaylar.append(.vurus(m.x, m.y)) }; return v }
            if olu >= 0 { kilic = nil } else if k.donus && hypot(k.x-x, k.y-y-66) < 40 { kilic = nil; olaylar.append(.yakala) }
        }
    }
    /// Önümüzde kimse yokken arkada yakın düşman varsa ona döner.
    func nisan() { let ya = dusmanlar.filter { $0.canli && abs($0.x-x) < 170+$0.boyut.0/2 && $0.y < y+170 && $0.y+$0.boyut.1 > y-20 }
        if !ya.contains(where: { ($0.x-x)*yon > -12 }), let d = ya.min(by: { abs($0.x-x) < abs($1.x-x) }) { yon = d.x > x ? 1 : -1 } }
    /// Parry sonrası kendiliğinden gelen karşı atak; bu sırada hasar alınmaz.
    func karsiAtak(_ dt: Double, _ e: [Kutu]) {
        karsi += dt; vx *= 0.85; dokunulmaz = max(dokunulmaz, 0.1)
        if !karsiVurdu && karsi > 0.17 { karsiVurdu = true; olaylar.append(.savur(x, y, false)); vx = yon*300
            let a = Kutu(x: yon > 0 ? x-30 : x-175, y: y-20, w: 205, h: 190); for d in dusmanlar where d.canli && d.kutu.kesisir(a) { yarala(d, 62, yon) } }
        if karsi > karsiSuresi { karsi = -1; komboSure = 0.35; dokunulmaz = 0.35 }
        x += yatay(kutu, vx*dt, e); vy -= Oyun.yercekimi*dt; let (ny, bas, _) = dusey(kutu, vy*dt, e); y = ny; if bas { vy = 0; yerde = true } }
    func dalga() {
        dalgaAnim = 0; saldiri = -1; blokta = -1
        olaylar.append(.dalga(x, y+55))
        for d in dusmanlar where d.canli && abs(d.x-x) < dalgaYaricap && abs(d.y-y) < 300 {
            if d.bossMu { if (d.durum == .hazirlan || d.durum == .kalkan) && d.bagisik <= 0 { d.bagisik = 8;  d.durum = .sersem; d.sure = 1.2; d.vurdu = true } ; yarala(d, 12, 0) }
            else { yarala(d, 6, d.x > x ? 1 : -1); if d.canli { d.durum = .sersem; d.sure = 2.4 } } }
        mermiler.removeAll { hypot($0.x-x, $0.y-y-55) < dalgaYaricap }
        if let k = karaDelik, hypot(k.x-x, k.y-y-55) < dalgaYaricap+60 { karaDelik = nil; olaylar.append(.patlama(k.x, k.y, 1)) } // Echo kara deliği söndürür
        for i in kapilar.indices where !kapilar[i].acik && abs(kapilar[i].terminalX-x) < 230 && abs(kapilar[i].terminalY-y) < 130 { kapilar[i].acik = true; olaylar.append(.kapi) }
    }
    func yarala(_ d: Dusman, _ m: Double, _ itme: Double) {
        if d.durum == .giris { return }
        var m = m
        if d.durum == .kalkan { m *= 0.2; olaylar.append(.blok(d.x+d.yon*60, d.y+170)) }
        else if d.bossMu && (d.durum == .devriye || d.durum == .dinlen) { d.darbe += 1; if d.darbe >= (d.bicim == 1 ? 5 : 4) { d.darbe = 0; d.durum = .kalkan; d.sure = 1.1; d.yon = x > d.x ? 1 : -1 } }
        let b0 = d.bicim; d.can -= m; if d.can > 0 && d.bicim != b0 { donusum(d) }; d.parla = 0.12; d.farkinda = true; donma = 0.045; d.vx = itme*260*d.oz.itme
        olaylar.append(.vurus(d.x-itme*d.oz.w*0.2, d.bossMu ? min(d.y+190, y+80) : d.y+d.oz.h*0.6))
        if d.can <= 0 { d.durum = .oldu; d.sure = 0
            olaylar.append(.patlama(d.x, d.y+d.oz.h*0.5, d.bossMu ? 3.2 : d.oz.h/120))
            if d.bossMu { bitti = true; mermiler.removeAll(); yildirimlar.removeAll(); karaDelik = nil; for q in dusmanlar where q !== d && q.canli { q.durum = .oldu; q.sure = 0; olaylar.append(.patlama(q.x, q.y+20, 1)) }; olaylar.append(.kazandi) }
            else if r() < (can < 45 ? 0.75 : 0.35) { kalpler.append(Kalp(x: d.x, y: d.y+40, vy: 260)) } }
        else if d.oz.itme > 0.6 && d.durum == .hazirlan { d.durum = .dinlen; d.sure = 0.35 } // hafif düşmanın saldırısı bölünür
    }
    func donusum(_ d: Dusman) {
        d.durum = .sersem; d.sure = 1.0; d.hamleNo = 0; d.bagisik = 4; kalpler.append(Kalp(x: max(b.arena.0+80, min(b.arena.1-80, d.x-d.yon*240)), y: d.y+120, vy: 200)); d.vurdu = true; mermiler.removeAll(); yildirimlar.removeAll(); karaDelik = nil; olaylar.append(.donusum(d.x, d.y+170))
        olaylar.append(.soz(d.bicim == 2 ? b.bossSozleri.1 : b.bossSozleri.2))
        if d.bicim == 2 { let (a0, a1) = b.arena; for q in (d.tur == .boss ? [a0+200, a1-200] : [x > (a0+a1)/2 ? a0+200 : a1-200]) { let n = Dusman(d.tur == .boss ? .drone : d.tur == .valkyrie ? .tesla : .parazit, q, d.y+330, cagrilmis: true); n.farkinda = true; dusmanlar.append(n) } } }
    @discardableResult func hasarAl(_ m0: Double, _ itme: Double, _ kim: Dusman? = nil) -> Sonuc {
        guard dokunulmaz <= 0, atilma <= 0, olu < 0, !bitti else { return .yok }
        var m = m0*(bossBasladi ? max(zorluk, 0.9)*[0.92, 1.1, 1.0][b.no-1] : zorluk) // boss dövüşü kolay modda da hissedilir
        if blokta >= 0 && itme != 0 { // savunma: saldırgana döner
            yon = itme > 0 ? -1 : 1
            if blokta < parrySuresi { dokunulmaz = 0.5; enerji = min(100, enerji+18); donma = 0.09; olaylar.append(.parry(x+yon*45, y+85)); blokParla = 0.2
                if let k = kim { if k.bossMu == false { k.durum = .sersem; k.sure = 1.7; k.vurdu = true }; if abs(k.x-x) < 200+k.boyut.0/2 { karsi = 0; karsiVurdu = false; blokta = -1; kilic = nil } }
                return .parry }
            if enerji >= 9 { enerji -= 9; dokunulmaz = 0.28; vx = itme*170; blokParla = 0.22; olaylar.append(.blok(x+yon*50, y+75)); return .blok }
            m *= 0.5 } // enerji bittiyse kalkan yarısını tutar
        blokta = -1; karsi = -1; dalgaAnim = -1; firlatma = -1; siradaAgir = false
        can -= m; dokunulmaz = 0.9; saldiri = -1; sirada = false; donma = 0.05; olaylar.append(.hasar)
        if itme != 0 { sersem = 0.22; vx = itme*330; vy = 260; yerde = false }
        if can <= 0 { can = 0; olu = 0; vx = 0; olaylar.append(.olum) }
        return .hasar
    }
    func dirilt() {
        let k = b.kayitlar[kayit]; x = k.0; y = k.1; vx = 0; vy = 0; can = 100; enerji = 100; olu = -1; dokunulmaz = 1.2; sersem = 0; saldiri = -1; karsi = -1; blokta = -1; guvenliX = x; guvenliY = y; yon = 1
        mermiler.removeAll(); kalpler.removeAll(); bossBasladi = false; kilic = nil; yildirimlar.removeAll(); karaDelik = nil; firlatma = -1; siradaAgir = false; atilma = 0
        dusmanlar.removeAll { $0.cagrilmis }
        for d in dusmanlar where d.evX > k.0 { d.sifirla() }
    }

    // ---- düşmanlar
    func dusmanAdim(_ e: [Kutu]) {
        let dt = Oyun.dt
        for d in dusmanlar {
            d.parla -= dt
            if !d.canli { d.sure += dt; if d.bossMu == false && d.sure < 2.2 { d.vy -= Oyun.yercekimi*(d.ucan ? 0.5 : 1)*dt; let (ny, bas, _) = dusey(d.kutu, d.vy*dt, e); d.y = ny; if bas { d.vy = 0 } }; continue }
            if abs(d.x-x) > 1100 && d.bossMu == false { continue } // uzaktakiler uyur
            if d.bossMu { bossAdim(d, e); continue }
            if d.ucan { droneAdim(d); continue }
            let dx = x-d.x, gorus = d.tur == .nisanci ? 700.0 : 430, yakin = abs(dx) < gorus && abs(y-d.y) < 190 && olu < 0
            if yakin { d.farkinda = true } else if abs(dx) > gorus+270 || abs(y-d.y) > 320 { d.farkinda = false }
            d.sure -= dt; var hedef = 0.0
            switch d.durum {
            case .devriye:
                if d.farkinda { if abs(dx) > 14 { d.yon = dx > 0 ? 1 : -1 }
                    if d.tur == .nisanci { // uzak durur, nişan alır
                        if d.mola > 0 { d.mola -= dt }; if abs(dx) < 230 { hedef = -d.yon*d.oz.hiz*1.3 }
                        if d.mola <= 0 && abs(dx) < d.oz.menzil && abs(y-d.y) < 260 && olu < 0 { d.hamle = .nisan; d.durum = .hazirlan; d.sure = d.oz.hazirlik; d.mola = 0.9; d.hedefX = x; d.hedefY = y+60 } }
                    else if abs(dx) < d.oz.menzil*0.85 && abs(y-d.y) < 130 && olu < 0 { d.durum = .hazirlan; d.sure = d.oz.hazirlik; d.hamle = d.tur == .s3 && r() < 0.4 ? .don : .yakin }
                    else { hedef = d.yon*d.oz.hiz*1.25
                        if olu < 0 && abs(y-d.y) < 120, let h = uzakHamle(d, abs(dx)) { d.hamle = h; d.durum = .hazirlan; d.sure = d.oz.hazirlik+0.12 } } }
                else { // devriye: yolun sonunda durup etrafa bakar, sonra döner
                    if d.mola > 0 { d.mola -= dt; if d.mola <= 0 { d.yon = -d.yon } }
                    else { if abs(d.x-d.evX) > 150 && (d.x-d.evX)*d.yon > 0 { d.mola = 0.9 } else { hedef = d.yon*d.oz.hiz*0.55 } } }
                if d.farkinda && d.tur != .nisanci { d.mola = 0 }
                if !zeminVar(d.x+d.yon*(d.oz.w/2+14), d.y) { hedef = 0; if !d.farkinda && d.mola <= 0 { d.mola = 0.9 } }
            case .hazirlan:
                if d.hamle == .nisan && d.sure > 0.28 { d.hedefX = x; d.hedefY = y+60; if abs(dx) > 14 { d.yon = dx > 0 ? 1 : -1 } } // son 0.28 sn nişan kilitli
                if d.sure <= 0 { d.durum = .vur; d.sure = 0.2; d.vurdu = false
                    switch d.hamle {
                    case .nisan: d.sure = 0.25; d.vurdu = true; let ox = d.x+d.yon*105, oy = d.y+88, l = max(1, hypot(d.hedefX-ox, d.hedefY-oy)); olaylar.append(.atis)
                        mermiler.append(Mermi(x: ox, y: oy, vx: (d.hedefX-ox)/l*1080, vy: (d.hedefY-oy)/l*1080, hasar: d.oz.hasar, omur: 1.2, tur: 4))
                    case .isinla: // oyuncunun arkasında belirir
                        let tx = x-yon*125; d.hamle = .yakin
                        if zeminVar(tx, y) && olu < 0 && !e.contains(where: { $0.kesisir(Kutu(x: tx-30, y: y+4, w: 60, h: 120)) }) { olaylar.append(.kayma(d.x, d.y+65)); d.x = tx; d.y = y; d.vx = 0; d.vy = 0; d.yon = x > tx ? 1 : -1; olaylar.append(.kayma(tx, y+65)); d.durum = .hazirlan; d.sure = 0.42 } else { d.durum = .devriye }
                    case .saplama: d.sure = 0.34; d.vx = d.yon*640
                    case .sicra: d.sure = 0.62; d.vy = 640; d.vx = max(-520, min(520, (zeminVar(x, d.y) ? x-d.x : 0)/0.6))
                    case .don: d.sure = 0.34
                    case .ates: d.sure = 0.35; let sp = d.tur == .s3 ? 1.0 : 0, kr = d.tur == .kristal; let ox = d.x+d.yon*62, oy = d.y+(sp > 0 ? 118 : 98), l = max(1, hypot(x-ox, y+60-oy))
                        mermiler.append(Mermi(x: ox, y: oy, vx: (x-ox)/l*390, vy: (y+60-oy)/l*390, hasar: d.oz.hasar*0.8, omur: 2.5, tur: kr ? 5 : sp > 0 ? 2 : 1)); olaylar.append(.atis); d.vurdu = true
                    default: if zeminVar(d.x+d.yon*(d.oz.w/2+60), d.y) { d.vx = d.yon*(d.agirMi ? 120 : 330) }
                        if d.agirMi { olaylar.append(.sarsinti); mermiler.append(Mermi(x: d.x+d.yon*90, y: d.y, vx: d.yon*330, vy: 0, hasar: 14, omur: 1.1, dalga: true)) } } }
            case .vur:
                var mz = d.oz.menzil; if d.hamle == .saplama { mz = 110; hedef = d.vx } else if d.hamle == .sicra { mz = 95; hedef = d.vx }
                let a = d.hamle == .don ? Kutu(x: d.x-mz, y: d.y+20, w: mz*2, h: d.oz.h*0.6) : Kutu(x: d.yon > 0 ? d.x-15 : d.x-mz, y: d.y, w: mz+15, h: d.oz.h*0.9)
                if !d.vurdu && a.kesisir(kutu) { let s = hasarAl(d.oz.hasar, x >= d.x ? 1 : -1, d); if s != .yok { d.vurdu = true }; if s == .parry { break } }
                if d.sure <= 0 { d.durum = .dinlen; d.sure = d.agirMi ? 1.0 : d.tur == .s4 ? 0.45 : 0.75 }
            case .dinlen: if d.oz.itme > 0.4 && d.sure < 0.4 { hedef = -d.yon*d.oz.hiz*0.7 }; if d.sure <= 0 { d.durum = .devriye } // vurduktan sonra geri adım
            case .sersem: if d.sure <= 0 { d.durum = .devriye }
            case .oldu, .giris, .kalkan: break }
            let iv = 1400*dt; d.vx += max(-iv, min(iv, hedef-d.vx))
            let k = d.kutu; var mx = yatay(k, d.vx*dt, e)
            if mx != 0 && !zeminVar(d.x+mx+(mx > 0 ? 1 : -1)*d.oz.w/2, d.y) && d.vy == 0 { mx = 0; d.vx = 0 }
            d.x += mx; d.adim += abs(mx)
            d.vy -= Oyun.yercekimi*dt; let (ny, bas, _) = dusey(d.kutu, d.vy*dt, e); d.y = ny; if bas { d.vy = 0 }
        }
        dusmanlar.removeAll { $0.durum == .oldu && $0.cagrilmis && $0.sure > 2.2 }
    }
    /// Aradaki mesafeye göre atılma, sıçrama ya da ateş seçer.
    func uzakHamle(_ d: Dusman, _ u: Double) -> Hamle? {
        switch d.tur { case .s1: return u > 190 && u < 400 && r() < 0.010 ? .ates : nil
        case .s2: return u > 130 && u < 270 && r() < 0.022 ? .saplama : nil
        case .kristal: return u > 130 && u < 300 ? (r() < 0.028 ? .saplama : nil) : u >= 300 && u < 430 && r() < 0.012 ? .ates : nil
        case .golge: return u > 170 && u < 430 && r() < 0.016 ? .isinla : nil
        case .paladin: return u > 170 && u < 300 && r() < 0.012 ? .saplama : nil
        case .s3: return u > 170 && u < 330 ? (r() < 0.018 ? .sicra : nil) : u >= 330 && u < 430 && r() < 0.014 ? .ates : nil
        default: return nil } }
    func droneAdim(_ d: Dusman) {
        let dt = Oyun.dt; d.sure -= dt; d.adim += dt
        let dx = x-d.x
        if abs(dx) < 560 && olu < 0 { d.farkinda = true } else if abs(dx) > 800 { d.farkinda = false }
        var hx = d.evX, hy = d.evY
        if d.farkinda { if d.durum == .devriye { d.yon = dx > 0 ? 1 : -1 }
            if d.tur == .tesla { hx = x-d.yon*165; hy = max(d.evY-330, y+75) } else if d.tur == .parazit { hx = x-d.yon*330; hy = max(d.evY-360, y+22) } else { hx = x-d.yon*250; hy = max(d.evY-60, y+165) } }
        switch d.durum {
        case .sersem: hy = d.y-14; hx = d.x; if d.sure <= 0 { d.durum = .devriye; d.sure = 0.8 }
        case .devriye: if d.farkinda && d.sure <= 0 && abs(dx) < d.oz.menzil && (d.tur == .drone || abs(d.y+35-y-56) < 70) { d.durum = .hazirlan; d.sure = d.oz.hazirlik }
        case .hazirlan where d.tur != .drone: hx = d.x; hy = d.y; if d.sure <= 0 { d.durum = .vur; d.sure = d.tur == .tesla ? 0.35 : 0.5; d.vurdu = false; olaylar.append(.atis) }
        case .vur: hx = d.x; hy = d.y; let uz = d.tur == .tesla ? 300.0 : 640, yb = d.tur == .tesla ? 62.0 : 30 // önündeki şimşek / ışın
            if !d.vurdu && kutu.kesisir(Kutu(x: d.yon > 0 ? d.x+20 : d.x-20-uz, y: d.y+35-yb, w: uz, h: yb*2)) && hasarAl(d.oz.hasar, d.yon, d) != .yok { d.vurdu = true }
            if d.sure <= 0 { d.durum = .devriye; d.sure = 1.7 }
        case .hazirlan: hx = d.x; if d.sure <= 0 { d.durum = .devriye; d.sure = 2.1
                let ox = d.x+d.yon*35, oy = d.y+8, ux = x-ox, uy = y+55-oy, l = max(1, hypot(ux, uy))
                mermiler.append(Mermi(x: ox, y: oy, vx: ux/l*330, vy: uy/l*330, hasar: d.oz.hasar, omur: 3)); olaylar.append(.atis) }
        default: if d.sure <= 0 { d.durum = .devriye; d.sure = 0.4 } }
        d.vx += (max(-d.oz.hiz, min(d.oz.hiz, (hx-d.x)*1.6))-d.vx)*4*dt
        d.x += d.vx*dt; d.y += (hy+sin(d.adim*2.6)*9-d.y)*1.8*dt
    }
    func bossAdim(_ d: Dusman, _ e: [Kutu]) {
        let dt = Oyun.dt, (a0, a1) = b.arena
        if !bossBasladi { if x > a0+70 && olu < 0 { bossBasladi = true; d.x = min(a1-250, x+430); d.y = d.evY+620; d.yon = -1; d.durum = .giris; d.sure = 1.9; olaylar.append(.boss); olaylar.append(.soz(b.bossSozleri.0)) }; return }
        let dx = x-d.x; d.sure -= dt; d.bagisik -= dt; var hedef = 0.0
        switch d.durum {
        case .giris: let h = max(0, d.sure-1.35)/0.55, o = d.y; d.y = d.evY+620*(1-(1-h)*(1-h)); if d.y <= d.evY+0.5 { d.y = d.evY; if o > d.evY+0.5 { olaylar.append(.sarsinti); olaylar.append(.patlama(d.x, d.y+20, 1.4)) } }
            if d.sure <= 0 { d.y = d.evY; d.durum = .devriye; d.sure = 0.5 }
        case .kalkan: d.yon = dx > 0 ? 1 : -1; if d.sure <= 0 { d.hamle = .supurme; d.durum = .hazirlan; d.vurdu = false; d.sure = 0.38 }
        case .devriye: // hedefe yürü, sonra hamle seç
            d.yon = dx > 0 ? 1 : -1; if abs(dx) > (d.bicim == 1 ? 150 : 250) { hedef = d.yon*d.oz.hiz*(d.bicim == 1 ? 1.4 : 1.1) }
            if d.sure <= 0 { let h = bossHamleleri(d)
                d.hamle = h[(d.hamleNo + (r() < 0.25 ? 1 : 0))%h.count]; d.hamleNo += 1; d.durum = .hazirlan; d.vurdu = false; d.sure = d.hamle == .alan || d.hamle == .isin ? [0.9, 0.8, 0.7][d.bicim-1] : d.hamle == .isinla ? 0.35 : [0.68, 0.6, 0.52][d.bicim-1]; d.hedefX = x; d.hedefY = y+40 }
        case .hazirlan:
            if d.hamle == .isin && d.sure > 0.35 { d.yon = dx > 0 ? 1 : -1; d.hedefX = x; d.hedefY = y+40 } // son 0.35 sn nişan kilitli
            if d.sure <= 0 { d.durum = .vur; d.vurdu = false
                switch d.hamle {
                case .ezme: d.sure = 0.35; olaylar.append(.sarsinti); for s in [-1.0, 1.0] { mermiler.append(Mermi(x: d.x+s*110, y: d.y, vx: s*430, vy: 0, hasar: 18, omur: 3, dalga: true)) }
                case .kure: d.sure = 0.3; olaylar.append(.atis); for i in 0..<5 { let ac = atan2(y+50-(d.y+170), x-d.x)+Double(i-2)*0.2; mermiler.append(Mermi(x: d.x, y: d.y+170, vx: cos(ac)*340, vy: sin(ac)*340, hasar: 12, omur: 4)) }
                case .yildirim: d.sure = 0.85; let n = d.bicim == 1 ? 3 : 5; for i in 0..<n { yildirimlar.append(Yildirim(x: max(a0+30, min(a1-30, x+Double(i-n/2)*165+(r()-0.5)*50)), t: -Double(i)*0.13)) }
                case .kasirga: d.sure = 0.5; d.yon = dx > 0 ? 1 : -1; olaylar.append(.atis); mermiler.append(Mermi(x: d.x+d.yon*120, y: d.y, vx: d.yon*300, vy: 0, hasar: 16, omur: 4.5, dalga: true, tur: 6))
                case .karadelik: d.sure = 0.5; d.yon = dx > 0 ? 1 : -1; let kx = max(a0+80, min(a1-80, d.x+d.yon*min(300, max(190, abs(dx)-120)))); karaDelik = KaraDelik(x: kx, y: d.y+85); olaylar.append(.delik(kx, d.y+85))
                case .isinla: olaylar.append(.kayma(d.x, d.y+150)); let yan = x > (a0+a1)/2 ? -1.0 : 1.0; d.x = max(a0+120, min(a1-120, x+yan*190)); d.vx = 0; d.yon = x > d.x ? 1 : -1; olaylar.append(.kayma(d.x, d.y+150)); d.hamle = .supurme; d.durum = .hazirlan; d.sure = 0.5; return
                case .hucum: d.sure = 0.75; d.yon = dx > 0 ? 1 : -1; olaylar.append(.sarsinti)
                case .supurme: d.sure = 0.4; d.yon = dx > 0 ? 1 : -1; d.vx = d.yon*420; olaylar.append(.savur(d.x, d.y, false))
                case .kol: d.sure = 0.4; d.yon = dx > 0 ? 1 : -1; olaylar.append(.sarsinti)
                case .isin: d.sure = 0.7; olaylar.append(.dalga(d.x+d.yon*30, d.y+170))
                case .alan: d.sure = 0.4; olaylar.append(.sarsinti); olaylar.append(.alan(d.x, d.y+150))
                case .yagmur: d.sure = 0.6; olaylar.append(.atis); for i in 0..<7 { mermiler.append(Mermi(x: max(a0+20, min(a1-20, x+Double(i-3)*105+(r()-0.5)*40)), y: d.y+640+Double((i*3)%7)*45, vx: 0, vy: -440, hasar: 14, omur: 4, tur: 3)) }
                default: break } }
        case .vur:
            var deger = false, hm = 20.0
            switch d.hamle {
            case .hucum: hedef = d.yon*560; d.vx = hedef; deger = d.kutu.kesisir(kutu); hm = 22
            case .ezme: deger = abs(dx) < 190 && y < d.y+140
            case .supurme: deger = dx*d.yon > -60 && abs(dx) < 270 && y < d.y+150
            case .kol: deger = dx*d.yon > 0 && abs(dx) < 330 && y < d.y+110; hm = 24
            case .isin: deger = isinMesafe(d) < 52 && d.sure < 0.65; hm = 22
            case .alan: deger = hypot(dx, y+56-(d.y+150)) < 285; hm = 24
            default: break }
            if deger && !d.vurdu && hasarAl(hm, dx > 0 ? 1 : -1, d) != .yok { d.vurdu = true }
            if d.sure <= 0 { if r() < [0.1, 0.25, 0.35][d.bicim-1]+Double(b.no-1)*0.03 && d.seri < 2 { d.seri += 1; d.durum = .devriye; d.sure = 0.12 } else { d.seri = 0; d.durum = .dinlen; d.sure = ([0.9, 0.75, 0.65][d.bicim-1]) } } // dinlenmeden ikinci, üçüncü hamle
        case .dinlen, .sersem: if d.sure <= 0 { d.durum = .devriye; d.sure = [0.4, 0.3, 0.2][d.bicim-1] }
        case .oldu: break }
        let iv = 1500*dt; d.vx += max(-iv, min(iv, hedef-d.vx))
        let n = max(a0+120, min(a1-120, d.x+d.vx*dt)); d.adim += abs(n-d.x); d.x = n
    }
    func bossHamleleri(_ d: Dusman) -> [Hamle] {
        switch (d.tur, d.bicim) {
        case (.valkyrie, 1): return [.supurme, .yildirim, .hucum, .ezme]
        case (.valkyrie, 2): return [.kasirga, .yildirim, .hucum, .supurme, .alan]
        case (.valkyrie, _): return [.yildirim, .kasirga, .hucum, .alan]
        case (.omega, 1): return [.supurme, .isinla, .ezme, .kure, .hucum]
        case (.omega, 2): return [.karadelik, .isin, .isinla, .alan, .yagmur]
        case (.omega, _): return [.isinla, .karadelik, .alan, .isin, .yildirim, .kure]
        case (_, 1): return [.ezme, .supurme, .hucum, .kol]
        default: return [.isin, .alan, .yagmur, .kure] } }
    /// Boss yıldırımları ve kara delik.
    func firtina(_ e: [Kutu]) {
        let dt = Oyun.dt
        for i in yildirimlar.indices { let o = yildirimlar[i].t; yildirimlar[i].t += dt; let q = yildirimlar[i]
            if o < 0.75 && q.t >= 0.75 { olaylar.append(.yildirim(q.x, b.arenaZemin)) }
            if q.t >= 0.75 && q.t < 0.93 && abs(q.x-x) < 52 { hasarAl(16, x >= q.x ? 1 : -1) } }
        yildirimlar.removeAll { $0.t > 0.95 }
        if var k = karaDelik { k.t += dt; karaDelik = k.t > 2.6 ? nil : k
            let ux = k.x-x; if k.t > 0.35 && olu < 0 && atilma <= 0 && abs(ux) < 620 { x += yatay(kutu, (ux > 0 ? 1 : -1)*min(abs(ux)/dt, 215)*dt, e) } // atılarak ya da koşarak kurtulunur
            if k.t > 0.35 && abs(ux) < 58 && abs(y+56-k.y) < 95 { hasarAl(15, ux > 0 ? -1 : 1) } }
    }
    /// Oyuncunun, çekirdekten nişan noktasına uzanan ışına uzaklığı.
    func isinMesafe(_ d: Dusman) -> Double { let ox = d.x+d.yon*30, oy = d.y+170, ux = d.hedefX-ox, uy = d.hedefY-oy, l = max(1, hypot(ux, uy)), px = x-ox, py = y+56-oy
        return (px*ux+py*uy) < 0 ? 999 : abs(px*uy-py*ux)/l }
    func mermiAdim(_ e: [Kutu]) {
        let dt = Oyun.dt, k = kutu; var kalan: [Mermi] = []
        for var m in mermiler {
            m.x += m.vx*dt; m.y += m.vy*dt; m.omur -= dt
            if m.omur <= 0 { continue }
            if m.dalga { if !zeminVar(m.x, m.y) || e.contains(where: { m.x > $0.x && m.x < $0.sag && m.y+8 > $0.y && m.y+8 < $0.ust }) { continue }
                if k.kesisir(m.tur == 6 ? Kutu(x: m.x-40, y: m.y, w: 80, h: 105) : Kutu(x: m.x-26, y: m.y, w: 52, h: 38)) { if hasarAl(m.hasar, m.vx > 0 ? 1 : -1) == .parry { continue } } }
            else { if e.contains(where: { m.x > $0.x && m.x < $0.sag && m.y > $0.y && m.y < $0.ust }) { olaylar.append(.vurus(m.x, m.y)); continue }
                if m.dost { if let d = dusmanlar.first(where: { $0.canli && $0.kutu.kesisir(Kutu(x: m.x-14, y: m.y-14, w: 28, h: 28)) }) { yarala(d, 34, m.vx > 0 ? 1 : -1); continue }; kalan.append(m); continue }
                if atilma <= 0 && olu < 0 && k.kesisir(Kutu(x: m.x-9, y: m.y-9, w: 18, h: 18)) {
                    switch hasarAl(m.hasar, abs(m.vx) < 1 ? yon*(-1) : m.vx > 0 ? 1 : -1) { // parry mermiyi sahibine geri savurur
                    case .parry: m.dost = true; m.omur = 2.5; let v = max(420, hypot(m.vx, m.vy)*1.5); let h = dusmanlar.filter { $0.canli && abs($0.x-x) < 700 }.min { abs($0.x-x) < abs($1.x-x) }
                        let ux = (h?.x ?? x+yon*300)-m.x, uy = h.map { $0.y+$0.boyut.1*0.5-m.y } ?? 0, l = max(1, hypot(ux, uy)); m.vx = ux/l*v; m.vy = uy/l*v; kalan.append(m)
                    case .yok: kalan.append(m)
                    case .blok: break
                    case .hasar: olaylar.append(.vurus(m.x, m.y)) }
                    continue } }
            kalan.append(m)
        }
        if !bitti { mermiler = kalan } else { mermiler.removeAll() }
    }
    static func buharAcik(_ s: Buhar, _ t: Double) -> Double { // 0 kapalı, 0-1 ısınıyor, 1 fışkırıyor
        let f = (t+s.kayma).truncatingRemainder(dividingBy: 3.2); return f < 1.5 ? 0 : f < 2.1 ? (f-1.5)/0.6*0.5 : 1 }
    func dunya() {
        let dt = Oyun.dt
        for s in b.buharlar where abs(s.x-x) < 60 && Oyun.buharAcik(s, zaman) == 1 && kutu.kesisir(Kutu(x: s.x-28, y: s.y, w: 56, h: b.no == 1 ? 150 : 115)) { hasarAl(12, x > s.x ? 1 : -1) }
        var kk: [Kalp] = []
        for var q in kalpler { q.vy -= 900*dt; let n = dusey(Kutu(x: q.x-10, y: q.y, w: 20, h: 20), q.vy*dt, []); q.y = n.0
            for z in b.zeminler where q.x > z.x && q.x < z.sag && q.y < z.ust && q.y > z.ust-60 { q.y = z.ust; q.vy = 0 }
            if n.1 { q.vy = 0 }
            if q.y < -200 { continue }
            if olu < 0 && can < 100 && kutu.kesisir(Kutu(x: q.x-22, y: q.y-5, w: 44, h: 50)) { can = min(100, can+22); olaylar.append(.can); continue }
            kk.append(q) }
        kalpler = kk
        for (i, k) in b.kayitlar.enumerated() where i > kayit && abs(k.0-x) < 70 && abs(k.1-y) < 120 && olu < 0 { kayit = i; can = 100; enerji = 100; olaylar.append(.kayit) }
        for (i, s) in b.sozler.enumerated() where x >= s.0 && !soylenen.contains(i) { soylenen.insert(i); olaylar.append(.soz(s.1)) }
    }
}
