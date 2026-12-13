// Sesler dosyadan okunmaz, açılışta küçük dalga biçimleri olarak üretilir (toplam < 1 MB).
import AVFoundation

final class Ses {
    static let ortak = Ses()
    private var c: [String: AVAudioPlayer] = [:], ortam: AVAudioPlayer?
    var acik: Bool { didSet { UserDefaults.standard.set(acik, forKey: "ses"); ortamGuncelle() } }
    var sessiz = false // yalnızca --demo
    private var ortamIstenen = false
    private init() {
        acik = UserDefaults.standard.object(forKey: "ses") as? Bool ?? true
        func gur() -> Double { Double.random(in: -1...1) }
        func sin2(_ f: Double, _ t: Double) -> Double { sin(2 * .pi*f*t) }
        var lp = 0.0
        ekle("savur", 0.18) { t, u in lp += (gur()-lp)*(0.15+0.5*sin(.pi*u)); return lp*sin(.pi*u)*0.7 }
        ekle("vurus", 0.16) { t, u in (gur()*0.5+sin2(190-90*u, t)*0.7+sin2(1400, t)*0.15)*pow(1-u, 2.5) }
        ekle("patlama", 0.6) { t, u in lp += (gur()-lp)*(0.35*(1-u)+0.03); return (lp*1.5+sin2(75-35*u, t)*0.6)*pow(1-u, 1.8) }
        ekle("dalga", 0.7) { t, u in (sin2(300+500*u, t)*0.35+sin2(150+250*u, t)*0.4)*sin(.pi*pow(u, 0.4)) }
        ekle("zipla", 0.13) { t, u in sin2(220+260*u, t)*0.22*(1-u) }
        ekle("atilma", 0.22) { t, u in lp += (gur()-lp)*(0.5*(1-u)+0.05); return lp*0.7*(1-u) }
        ekle("hasar", 0.28) { t, u in (sin2(170-80*u, t) > 0 ? 0.35 : -0.35)*pow(1-u, 1.6) }
        ekle("kayit", 0.9) { t, u in (sin2(u < 0.25 ? 440 : u < 0.5 ? 554 : 659, t)*0.22+sin2(220, t)*0.1)*pow(1-u, 1.2) }
        ekle("kapi", 0.8) { t, u in lp += (gur()-lp)*0.06; return (lp*1.4+sin2(60+20*u, t)*0.35)*sin(.pi*u) }
        ekle("atis", 0.2) { t, u in sin2(900-650*u, t)*0.25*(1-u) }
        ekle("sarsinti", 0.45) { t, u in lp += (gur()-lp)*0.12; return (sin2(62-25*u, t)*0.9+lp*0.6)*pow(1-u, 2) }
        ekle("firlat", 0.4) { t, u in lp += (gur()-lp)*(0.2+0.3*abs(sin2(9, t))); return lp*(0.35+0.65*abs(sin2(9, t)))*sin(.pi*pow(u, 0.6))*0.8 }
        ekle("yakala", 0.14) { t, u in (sin2(1250, t)*0.2+sin2(1880, t)*0.12)*pow(1-u, 3) }
        ekle("can", 0.3) { t, u in sin2(u < 0.5 ? 660 : 880, t)*0.22*(1-u) }
        ekle("tik", 0.05) { t, u in sin2(700, t)*0.15*(1-u) }
        ekle("kazandi", 2.2) { t, u in let f = [262.0, 330, 392, 523]; return f.enumerated().reduce(0) { $0+(t > Double($1.0)*0.18 ? sin2($1.1, t)*0.13 : 0) }*pow(1-u, 0.8) }
        // 8 sn'lik döngü: tüm frekanslar tam sayıda tur atar, ek yeri duyulmaz
        ortam = uret(8, 11025) { t, u in (sin2(55, t)*0.35+sin2(55.25, t)*0.3+sin2(82.5, t)*0.14+sin2(110.125, t)*0.08)*(0.75+0.25*sin2(0.125, t)) }
        ortam?.numberOfLoops = -1; ortam?.volume = 0.22
    }
    private func ekle(_ ad: String, _ sn: Double, _ f: (Double, Double) -> Double) { let p = uret(sn, 22050, f); p?.volume = 0.55; p?.prepareToPlay(); c[ad] = p }
    private func uret(_ sn: Double, _ hz: Int, _ f: (Double, Double) -> Double) -> AVAudioPlayer? {
        let n = Int(sn*Double(hz)); var d = Data()
        func u32(_ v: Int) { withUnsafeBytes(of: UInt32(v).littleEndian) { d.append(contentsOf: $0) } }; func u16(_ v: Int) { withUnsafeBytes(of: UInt16(v).littleEndian) { d.append(contentsOf: $0) } }
        d.append("RIFF".data(using: .ascii)!); u32(36+n*2); d.append("WAVEfmt ".data(using: .ascii)!); u32(16); u16(1); u16(1); u32(hz); u32(hz*2); u16(2); u16(16); d.append("data".data(using: .ascii)!); u32(n*2)
        for i in 0..<n { let v = Int16(max(-1, min(1, f(Double(i)/Double(hz), Double(i)/Double(n))))*32000); withUnsafeBytes(of: v.littleEndian) { d.append(contentsOf: $0) } }
        return try? AVAudioPlayer(data: d)
    }
    func cal(_ ad: String) { guard acik, !sessiz, let p = c[ad] else { return }; p.currentTime = 0; p.play() }
    func ortamSesi(_ a: Bool) { ortamIstenen = a; ortamGuncelle() }
    private func ortamGuncelle() { if acik && !sessiz && ortamIstenen { ortam?.play() } else { ortam?.pause() } }
}
