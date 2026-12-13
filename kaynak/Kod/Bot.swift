// Otomatik oyuncu: bölümün bitirilebilir olduğunu kanıtlamak ve performans ölçmek için (--demo). Normal oyunda çalışmaz.
import Foundation

final class Bot {
    var blokcu = false // true: kaçmak yerine blok/parry dener
    var bekle = 0, ziplaKal = 0, t = 0
    func karar(_ o: Oyun) -> Girdi {
        var g = Girdi(); t += 1; if o.olu >= 0 { return g }
        let x = o.x, y = o.y; bekle -= 1; ziplaKal -= 1; g.ziplaBasili = ziplaKal > 0
        func zipla() { if o.yerde { g.zipla = true; g.ziplaBasili = true; ziplaKal = 26 } }
        // kapalı kapının terminali
        if let k = o.kapilar.first(where: { !$0.acik && $0.x > x && $0.x-x < 800 }), !o.dusmanlar.contains(where: { $0.canli && $0.bossMu == false && abs($0.x-x) < 330 && abs($0.y-y) < ($0.ucan ? 200 : 110) }) {
            if abs(k.terminalX-x) < 200 && abs(k.terminalY-y) < 120 && o.yerde { if t % 20 == 0 { g.echo = true }; return g }
            if k.terminalY > y+60 { // raflardan tırman
                let r = o.b.raflar.filter { $0.ust > y+20 && $0.ust < y+150 && abs($0.ortaX-k.terminalX) < 420 }.min { $0.ust < $1.ust }
                if let r = r { let d = r.ortaX-x; if abs(d) > 70 { g.sag = d > 0; g.sol = d < 0 }; if abs(d) < 170 { zipla() }; return g } } }
        if blokcu { // savunmacı: mermiyi ve vuruşu bekleyip tam anında kalkan açar
            if o.karsi >= 0 { return g }
            if o.mermiler.contains(where: { !$0.dost && !$0.dalga && hypot($0.x-x, $0.y-y-55) < 70 }) { g.blok = true; return g }
            if let d = o.dusmanlar.first(where: { $0.canli && !$0.ucan && $0.durum == .hazirlan && abs($0.x-x) < 300 && abs($0.y-y) < 120 }), o.yerde, o.sersem <= 0 { if d.sure < 0.05 { g.blok = true }; return g } }
        // şok dalgası / mermi
        if o.mermiler.contains(where: { $0.dalga && abs($0.x-x) < 130 && ($0.x-x)*$0.vx < 0 && abs($0.y-y) < 60 }) { zipla() }
        if let k = o.karaDelik { if hypot(k.x-x, k.y-y-55) < 380 && o.enerji >= 30 && t % 8 == 0 { g.echo = true }; if abs(k.x-x) < 260 { g.sag = x > k.x; g.sol = !g.sag; if o.atilmaBekle <= 0 { g.atil = true }; return g } }
        if let q = o.yildirimlar.first(where: { abs($0.x-x) < 75 && $0.t > 0.2 }) { g.sag = x > q.x; g.sol = !g.sag; if q.t > 0.55 && o.atilmaBekle <= 0 { g.atil = true }; return g }
        let kavga = o.dusmanlar.filter { $0.canli && abs($0.x-x) < 340 && abs($0.y-y) < ($0.ucan ? 260 : 110) && ($0.bossMu == false || o.bossBasladi) }.min { abs($0.x-x) < abs($1.x-x) }
        if let d = kavga, !d.ucan || abs(d.y-y) < 230 {
            let u = abs(d.x-x)-(d.bossMu ? 90 : 0), tehdit = (d.durum == .hazirlan && d.sure < 0.15) || (d.durum == .vur && d.bossMu)
            g.sag = d.x > x; g.sol = !g.sag
            if blokcu && ((d.durum == .hazirlan && d.sure < 0.1) || d.durum == .vur) && !d.vurdu && u < 330 { g.blok = true; g.sag = false; g.sol = false; return g }
            if tehdit && u < 190 && o.atilmaBekle <= 0 { g.atil = true; return g }
            if d.durum == .hazirlan && u < 200 && o.enerji > 45 && d.oz.can > 80 && t % 10 == 0 { g.echo = true }
            if u > 190 && u < 480 && o.kilic == nil && !d.ucan && t % 45 == 0 { g.firlat = true }
            if u < 105 { g.sag = false; g.sol = false; if (d.x > x) != (o.yon > 0) { g.sag = d.x > x; g.sol = !g.sag }; if d.y > y+110 { zipla() }; if t % 7 == 0 { g.saldir = true }; return g }
            if d.ucan && d.y-y > 90 && u < 160 { zipla(); if t % 7 == 0 { g.saldir = true } }
            if o.b.zeminler.contains(where: { x > $0.x+60 && x < $0.sag-60 && d.x > $0.x && d.x < $0.sag }) { return g }
        }
        g.sag = true; g.sol = false
        if let s = o.b.buharlar.first(where: { $0.x > x && $0.x-x < 85 && abs($0.y-y) < 60 }), Oyun.buharAcik(s, o.zaman+0.25) > 0 { g.sag = false; return g }
        // uçurum: sıradaki zemine göre karar
        let ust: [Kutu] = o.b.zeminler + o.b.raflar + o.hareketliler.map { Kutu(x: $0.x, y: $0.y-24, w: $0.w, h: 24) }
        let buranin = ust.filter { x+22 > $0.x && x-22 < $0.sag && abs($0.ust-y) < 8 }
        if o.yerde, let kenar = buranin.map({ $0.sag }).max(), kenar-x < 45, !o.b.zeminler.contains(where: { kenar+30 > $0.x && kenar+30 < $0.sag && $0.ust < y+5 }) {
            if let h = ust.filter({ $0.x > kenar-30 && $0.sag > x+60 }).min(by: { $0.x < $1.x }) {
                let bosluk = h.x-x
                if h.ust < y+5 && bosluk < 60 { return g }
                if bosluk > 420 || (bosluk > 235 && h.w < 300 && h.y > 0 && h.ust-h.y < 30 && o.hareketliler.contains(where: { $0.x == h.x })) { g.sag = false; return g }
                if o.hareketliler.contains(where: { abs($0.x+$0.w-kenar) < 1 }) && bosluk > 235 { g.sag = false; return g }
                zipla() } }
        if !o.yerde && o.vy < 40 && o.vy > -200 { // havada: önümüz boşsa atıl
            if let h = ust.filter({ $0.sag > x+30 }).min(by: { $0.x < $1.x }), h.x-x > 95 { g.atil = true } }
        if o.yerde && abs(o.vx) < 20 && t % 12 == 0 { zipla() }
        return g
    }
}
