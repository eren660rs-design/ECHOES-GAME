import Foundation
var hata = 0
func dogru(_ k: Bool, _ ad: String) { print((k ? "  ✓ " : "  ✗ ")+ad); if !k { hata += 1 } }
func kur(_ x: Double, _ y: Double = 150) -> Oyun { let o = Oyun(.uyanis); o.dusmanlar = []; o.x = x; o.y = y; for _ in 0..<5 { o.adim(Girdi()) }; return o }
func ilerle(_ o: Oyun, _ n: Int, _ g: Girdi = Girdi()) { var g = g; for _ in 0..<n { o.adim(g); g.zipla = false; g.atil = false; g.saldir = false; g.echo = false; g.agir = false; g.firlat = false } }

do { let o = kur(300); dogru(o.yerde && o.y == 150, "oyuncu zeminde durur"); ilerle(o, 60, Girdi(sag: true)); dogru(o.x > 580 && o.x < 640, "koşar (~330 birim/sn): \(Int(o.x-300))")
     var m = 0.0; o.adim(Girdi(ziplaBasili: true, zipla: true)); for _ in 0..<60 { o.adim(Girdi(ziplaBasili: true)); m = max(m, o.y) }; dogru(m-150 > 130, "zıplama yüksekliği \(Int(m-150))") }
do { let o = kur(880); ilerle(o, 60, Girdi(sag: true)); dogru(o.x <= 928.01, "duvardan geçmez (x=\(Int(o.x)))") }
do { let o = kur(1650); ilerle(o, 25, Girdi(sag: true)); ilerle(o, 70); dogru(o.can == 82 && o.x < 1700, "uçuruma düşünce can gider, güvenli yere döner") }
do { let o = kur(300); let d = Dusman(.robot, 380, 150); o.dusmanlar = [d]; o.yon = 1; ilerle(o, 16, Girdi(saldir: true)); dogru(d.can == 22, "kılıç 22 hasar verir, tek savuruşta bir kez")
     ilerle(o, 30); ilerle(o, 25, Girdi(saldir: true)); dogru(!d.canli, "ikinci vuruş robotu yok eder") }
do { let o = kur(300); let d = Dusman(.s2, 450, 150); o.dusmanlar = [d]; o.adim(Girdi(echo: true)); dogru(d.durum == .sersem && o.enerji <= 70, "Echo Pulse sersemletir, 30 enerji harcar")
     o.enerji = 10; ilerle(o, 10); o.adim(Girdi(echo: true)); dogru(o.enerji > 9, "enerji yetmezse çalışmaz") }
do { let o = kur(300); o.adim(Girdi(atil: true)); o.hasarAl(50, 1); dogru(o.can == 100, "atılırken hasar almaz") }
do { let o = kur(4560, 200); ilerle(o, 60, Girdi(sag: true)); dogru(o.x < 4681, "kapalı kapı durdurur"); o.x = 4560; o.adim(Girdi(echo: true)); ilerle(o, 90, Girdi(sag: true)); dogru(o.x > 4760, "terminal Echo ile kapıyı açar") }
do { let o = kur(300); o.hasarAl(200, 0); ilerle(o, 150); dogru(o.can == 100 && o.x == 160, "ölünce kayıt noktasında dirilir") }
do { let o = Oyun(.uyanis, kayit: 7); for _ in 0..<5 { o.adim(Girdi()) }; dogru(o.x == 12480 && o.kapilar[0].acik && !o.kapilar[2].acik, "kayıttan devam: önceki kapılar açık") }
do { func sahne(_ sure: Int) -> (Oyun, Dusman) { let o = kur(300); let d = Dusman(.robot, 370, 150); o.dusmanlar = [d]; o.enerji = 50; for _ in 0..<sure { o.adim(Girdi(blok: true)) }; return (o, d) }
     let (o, _) = sahne(30); dogru(o.hasarAl(20, -1) == .blok && o.can == 100 && o.enerji < 50 && o.yon == 1, "blok hasarı keser, enerji harcar, saldırgana döner")
     let (p, d) = sahne(5); dogru(p.hasarAl(20, -1, d) == .parry && d.durum == .sersem, "zamanında blok = parry, düşman sersemler"); ilerle(p, 45); dogru(!d.canli && p.can == 100, "karşı atak kendiliğinden vurur (62)")
     let q = kur(300); let e = Dusman(.s1, 560, 150); q.dusmanlar = [e]; e.durum = .sersem; e.sure = 9; q.mermiler = [Mermi(x: 360, y: 205, vx: -390, vy: 0, hasar: 10, omur: 2, tur: 1)]; for _ in 0..<60 { q.adim(Girdi(blok: true)) }; dogru(e.can == 26 && q.can == 100, "parry mermiyi geri savurur")
     let w = kur(300); w.adim(Girdi(saldir: true)); ilerle(w, 3); ilerle(w, 2, Girdi(blok: true, saldir: true)); dogru(w.blokta >= 0 && w.saldiri < 0, "blok, süren saldırıyı keser")
     let z = kur(300); z.zorluk = 0.6; z.hasarAl(20, 0); dogru(z.can == 88, "kolay modda hasar azalır")
     let u = Oyun(.uyanis, kayit: 7); u.x = 13100; u.y = 150; let bo = u.boss!; for _ in 0..<130 { u.adim(Girdi()); u.dokunulmaz = 1 }; dogru(u.bossBasladi && bo.y == 150 && bo.durum != .giris, "boss tavandan iner")
     bo.durum = .kalkan; bo.sure = 1; let c0 = bo.can; u.yarala(bo, 50, 0); dogru(c0-bo.can == 10, "boss kalkanı hasarı azaltır"); u.x = bo.x-100; u.enerji = 100; u.dalga(); dogru(bo.durum == .sersem, "Echo Pulse kalkanı kırar")
     let n = kur(300); let a = Dusman(.s4, 240, 150); a.durum = .sersem; a.sure = 9; n.dusmanlar = [a]; n.yon = 1; ilerle(n, 20, Girdi(saldir: true)); dogru(a.can < 220, "saldırı arkadaki yakın düşmana döner")
     let k = kur(300); let b = Dusman(.s4, 390, 150); b.durum = .sersem; b.sure = 9; k.dusmanlar = [b]; for _ in 0..<70 { k.adim(Girdi(saldirBasili: true)) }; dogru(b.can <= 142, "tuşu basılı tutmak kombo yapar") }
do { // yeni hareketler
    let o = kur(300); let d = Dusman(.s4, 600, 150); d.durum = .sersem; d.sure = 99; o.dusmanlar = [d]; ilerle(o, 20, Girdi(firlat: true)); dogru(o.kilic != nil, "L kılıcı fırlatır")
    ilerle(o, 12); let c1 = d.can; ilerle(o, 70); dogru(c1 == 192 && d.can == 174 && o.kilic == nil, "kılıç giderken 28, dönerken 18 vurur ve ele döner (\(c1), \(d.can))")
    let h = kur(300); let e = Dusman(.drone, 560, 330); e.durum = .sersem; e.sure = 99; h.dusmanlar = [e]; ilerle(h, 60, Girdi(firlat: true)); dogru(!e.canli || e.can < 30, "kılıç havadaki drone'a yönelir")
    let j = kur(300); ilerle(j, 15, Girdi(firlat: true)); j.adim(Girdi(saldir: true)); let geri = j.kilic?.donus == true; var vurdu = false; for _ in 0..<45 { j.adim(Girdi()); if j.saldiri >= 0 { vurdu = j.kilic == nil } }; dogru(geri && vurdu, "kılıç uzaktayken J: geri çağırır, sonra vurur")
    let k = kur(300); let f = Dusman(.s4, 420, 150); f.durum = .sersem; f.sure = 99; k.dusmanlar = [f]; ilerle(k, 40, Girdi(agir: true)); dogru(f.can == 174, "K ağır vuruş 46 hasar verir")
    func yol(_ g: Girdi) -> Double { let o = kur(300); ilerle(o, 45, g); return o.x-300 }
    let kisa = yol(Girdi(atil: true)), uzun = yol(Girdi(ziplaBasili: true, zipla: true, atil: true)); dogru(uzun > kisa*1.6, "SPACE+M, M'den uzağa gider (\(Int(kisa)) / \(Int(uzun)))")
    let t = kur(300); t.adim(Girdi(atil: true)); ilerle(t, 2); ilerle(t, 42, Girdi(ziplaBasili: true, zipla: true)); dogru(t.x-300 > kisa*1.6, "önce M sonra SPACE de uzağa atar") }
for (no, b) in Bolum.hepsi.enumerated() {
    for (i, k) in b.kayitlar.enumerated() { let o = Oyun(b); o.dusmanlar = []; o.x = k.0; o.y = k.1; for _ in 0..<5 { o.adim(Girdi()) }; if !(o.yerde && o.y == k.1) { dogru(false, "bölüm \(no+1) kayıt \(i) zeminde") } }
    for d in b.dusmanlar where ![Tur.drone, .tesla, .parazit].contains(d.0) { if !b.zeminler.contains(where: { d.1 > $0.x && d.1 < $0.sag && $0.ust == d.2 }) { dogru(false, "bölüm \(no+1) düşman zeminde: \(d)") } }
    for k in b.kapilar { if !(b.zeminler+b.raflar).contains(where: { k.terminalX > $0.x && k.terminalX < $0.sag && $0.ust == k.terminalY }) { dogru(false, "bölüm \(no+1) terminal yerde: \(k.terminalX)") } } }
do { // yeni düşmanlar: her biri duran oyuncuya hasar verebilmeli
    for (t, dx, dy) in [(Tur.kristal, 250.0, 0.0), (.nisanci, 420, 0), (.tesla, 200, 80), (.paladin, 150, 0), (.parazit, 320, 30), (.golge, 300, 0)] {
        let o = kur(500); let d = Dusman(t, 500+dx, 150+dy); o.dusmanlar = [d]; var n = 0; while o.can == 100 && n < 900 { o.adim(Girdi()); n += 1 }; dogru(o.can < 100, "\(t) saldırır (\(n/60) sn)") }
    let o = kur(500); let d = Dusman(.nisanci, 900, 150); o.dusmanlar = [d]; for _ in 0..<400 where d.can == 55 { let yakin = o.mermiler.contains { abs($0.x-o.x) < 70 && !$0.dost }; o.adim(Girdi(blok: yakin)) }; dogru(d.can < 55 && o.can == 100, "parry nişancının mermisini geri yollar")
    let k = kur(500); k.karaDelik = KaraDelik(x: 700, y: 205); ilerle(k, 60); dogru(k.x > 520, "kara delik çeker"); k.enerji = 100; k.adim(Girdi(echo: true)); dogru(k.karaDelik == nil, "Echo kara deliği söndürür")
    let y = kur(500); y.yildirimlar = [Yildirim(x: 500, t: 0)]; ilerle(y, 40); let c = y.can; ilerle(y, 10); dogru(c == 100 && y.can < 100, "yıldırım uyarıdan sonra çarpar") }

for no in [1, 2] { // her boss hamlesi: yerinde duran oyuncuya değer, hata vermez
    let b = Bolum.hepsi[no]; func hazir() -> (Oyun, Dusman) { let o = Oyun(b, kayit: b.kayitlar.count-1); o.x = b.arena.0+150; o.y = b.arenaZemin; let d = o.boss!; for _ in 0..<125 { o.adim(Girdi()); o.dokunulmaz = 1 }; return (o, d) }
    let (_, d0) = hazir(); var tum = Set<Hamle>(); for c in [1.0, 0.4, 0.1] { d0.can = d0.oz.can*c; Oyun(b).bossHamleleri(d0).forEach { tum.insert($0) } }
    for h in tum { let (o, d) = hazir(); o.x = d.x-200; o.dokunulmaz = 0; o.can = 100; d.durum = .hazirlan; d.hamle = h; d.sure = 0.3; d.hedefX = o.x; d.hedefY = o.y+40; var n = 0; while o.can == 100 && n < 130 { o.adim(Girdi()); n += 1 }; dogru(o.can < 100, "\(d.tur) \(h) isabet eder") } }
print("Bot bölümleri oynuyor...")
for (no, b) in Bolum.hepsi.enumerated() { for (ad, blokcu, zorluk) in [("kaçan, normal", false, 1.0), ("kaçan, kolay", false, 0.6), ("blok yapan, normal", true, 1.0), ("blok yapan, kolay", true, 0.6)] {
    let o = Oyun(b), bot = Bot(); o.zorluk = zorluk; bot.blokcu = blokcu; var olum = 0, n = 0, parry = 0, blok = 0, bicim = Set<Int>(), yer: [Int] = [], bossSure = 0, hamle = Set<Hamle>()
    while !o.bitti && n < 60*60*15 { o.adim(bot.karar(o)); n += 1; if o.bossBasladi { bossSure += 1 }; if o.bossBasladi, let b = o.boss, b.canli { bicim.insert(b.bicim); if b.durum == .vur { hamle.insert(b.hamle) } }
        for e in o.olaylar { switch e { case .olum: olum += 1; yer.append(Int(o.x)); case .parry: parry += 1; case .blok: blok += 1; default: break } } }
    dogru(o.bitti && bicim == [1, 2, 3], "B\(no+1) \(ad): \(n/60) sn, \(olum) ölüm \(yer.prefix(8)), \(blok) blok, \(parry) parry, x=\(Int(o.x)), boss=\(Int(o.boss?.can ?? 0)), \(hamle.count) hamle, dövüş \(bossSure/60) sn") } }
exit(hata == 0 ? 0 : 1)
