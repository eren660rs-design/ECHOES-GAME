// Gemini görsel sayfalarından oyun sprite'larını keser. Kullanım: VarlikHazirla <görsel klasörü> <çıktı klasörü>
import Foundation
import CoreGraphics
import CoreImage
import ImageIO
import UniformTypeIdentifiers

let inDir = CommandLine.arguments[1], outDir = CommandLine.arguments[2]
let K = 2720.0 / 2576.0   // koordinatlar 2576 genişliğe göre yazıldı

struct Img { var w: Int, h: Int, p: [Float] /* rgba 0-255, düz alfa */
    init(_ w: Int, _ h: Int) { self.w = w; self.h = h; p = [Float](repeating: 0, count: w*h*4) } }

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func load(_ id: String) -> Img {
    let g = "\(inDir)/Gemini_Generated_Image_\(id).jpeg", u = URL(fileURLWithPath: FileManager.default.fileExists(atPath: g) ? g : "\(inDir)/\(id).jpeg")
    let c = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(u as CFURL, nil)!, 0, nil)!
    var b = [UInt8](repeating: 0, count: c.width*c.height*4)
    let x = CGContext(data: &b, width: c.width, height: c.height, bitsPerComponent: 8, bytesPerRow: c.width*4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    x.draw(c, in: CGRect(x: 0, y: 0, width: c.width, height: c.height))
    var i = Img(c.width, c.height); for k in 0..<b.count { i.p[k] = Float(b[k]) }
    return i
}
func cg(_ i: Img) -> CGImage {
    var b = [UInt8](repeating: 0, count: i.w*i.h*4)
    for k in 0..<(i.w*i.h) { let a = min(255, max(0, i.p[k*4+3]))
        for c in 0..<3 { b[k*4+c] = UInt8(min(255, max(0, i.p[k*4+c]))*a/255) }; b[k*4+3] = UInt8(a) }
    let d = CGDataProvider(data: Data(b) as CFData)!
    return CGImage(width: i.w, height: i.h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: i.w*4, space: cs, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: d, decode: nil, shouldInterpolate: true, intent: .defaultIntent)!
}
func save(_ c: CGImage, _ name: String, _ scale: Double = 1, jpg: Bool = false) {
    let w = max(1, Int(Double(c.width)*scale)), h = max(1, Int(Double(c.height)*scale))
    let x = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: jpg ? CGImageAlphaInfo.noneSkipLast.rawValue : CGImageAlphaInfo.premultipliedLast.rawValue)!
    x.interpolationQuality = .high; x.draw(c, in: CGRect(x: 0, y: 0, width: w, height: h))
    let u = URL(fileURLWithPath: "\(outDir)/\(name).\(jpg ? "jpg" : "png")")
    let d = CGImageDestinationCreateWithURL(u as CFURL, (jpg ? UTType.jpeg : UTType.png).identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(d, x.makeImage()!, [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary); CGImageDestinationFinalize(d)
}
func crop(_ s: Img, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) -> Img {
    let a = max(0, Int(x0*K)), b = max(0, Int(y0*K)), c = min(s.w, Int(x1*K)), d = min(s.h, Int(y1*K))
    var o = Img(c-a, d-b)
    for y in 0..<o.h { for x in 0..<o.w*4 { o.p[y*o.w*4+x] = s.p[((y+b)*s.w+a)*4+x] } }
    return o
}
/// Arka planı ikinci derece yüzey olarak tahmin eder (mavi ızgaralı zemin).
func fitBG(_ i: Img, border: Bool = false) -> [Float] {
    func basis(_ x: Int, _ y: Int) -> [Double] { let u = Double(x)/Double(i.w)*2-1, v = Double(y)/Double(i.h)*2-1; return [1,u,v,u*u,u*v,v*v] }
    var coef = [[Double]](repeating: [0,0,0,0,0,0], count: 3)
    for pass in 0..<5 {
        var A = [[Double]](repeating: [Double](repeating: 0, count: 9), count: 6)
        for y in stride(from: 0, to: i.h, by: 3) { for x in stride(from: 0, to: i.w, by: 3) {
            if border && min(x, i.w-1-x) > 9 && min(y, i.h-1-y) > 9 { continue }
            let k = (y*i.w+x)*4, r = i.p[k], g = i.p[k+1], b = i.p[k+2]
            guard b-r > 14, g >= r, b < 125, b >= g else { continue }
            let f = basis(x, y)
            if pass > 0 { let e = (0..<3).map { c in abs(Double(i.p[k+c]) - zip(f, coef[c]).map(*).reduce(0,+)) }.max()!
                if e > [0.0, 30, 18, 12, 10][pass] { continue } }
            for a in 0..<6 { for b in 0..<6 { A[a][b] += f[a]*f[b] }; for c in 0..<3 { A[a][6+c] += f[a]*Double(i.p[k+c]) } }
        } }
        for d in 0..<6 { A[d][d] += 1e-3 }
        for c in 0..<6 { var pv = c; for r in c..<6 where abs(A[r][c]) > abs(A[pv][c]) { pv = r }; A.swapAt(c, pv)
            let q = A[c][c]; if abs(q) < 1e-12 { continue }
            for j in 0..<9 { A[c][j] /= q }
            for r in 0..<6 where r != c { let m = A[r][c]; for j in 0..<9 { A[r][j] -= m*A[c][j] } } }
        for c in 0..<3 { coef[c] = (0..<6).map { A[$0][6+c] } }
    }
    var out = [Float](repeating: 0, count: i.w*i.h*3)
    for y in 0..<i.h { for x in 0..<i.w { let f = basis(x, y); for c in 0..<3 { var s = 0.0; for j in 0..<6 { s += f[j]*coef[c][j] }; out[(y*i.w+x)*3+c] = Float(s) } } }
    return out
}
var griKoru = false // açıkken gri (renksiz) uzuvlar ışıma sayılmaz
/// Siyah konturlu çizimi zeminden ayırır; kılıç parıltısı gibi ışıkları yarı saydam bırakır.
func key(_ src: Img, pocket: Int = 90, minPart: Int = 250, glow: Bool = true, thin: Bool = false, border: Bool = false, tol: Float = 16, shadow: Float = -22, cut: [(Double,Double,Double,Double)] = []) -> Img {
    var i = src; let w = i.w, h = i.h, bg = fitBG(i, border: border), n = w*h
    for c in cut { for y in Int(c.1*K)..<min(h, Int(c.3*K)) { for x in Int(c.0*K)..<min(w, Int(c.2*K)) { for q in 0..<3 { i.p[(y*w+x)*4+q] = bg[(y*w+x)*3+q] } } } }
    func isBG(_ k: Int, _ t: Float) -> Bool {
        let r = i.p[k*4]-bg[k*3], g = i.p[k*4+1]-bg[k*3+1], b = i.p[k*4+2]-bg[k*3+2]
        let R = i.p[k*4], G = i.p[k*4+1], B = i.p[k*4+2]
        if max(abs(r), abs(g), abs(b)) < t && G > R+6 && B > R+10 { return true }
        if t < 10 { return false }
        // ızgara / zemin çizgisi: aynı mavi ton, biraz açık; gölge: aynı ton, koyu
        if r > -4, g > r+3, b > r+3, g < 75, b < 80, r < 60, abs(g-b) < 22 { return true }
        return r < 0 && B-R > 9 && B > 22 && G > R+3 && r > shadow
    }
    var lab = [Int32](repeating: 0, count: n) // 1: zemin
    var st = [Int]()
    func push(_ k: Int, _ t: Float) { if lab[k] == 0 && isBG(k, t) { lab[k] = 1; st.append(k) } }
    func flood(_ t: Float) { while let k = st.popLast() { let x = k%w, y = k/w
        if x > 0 { push(k-1,t) }; if x < w-1 { push(k+1,t) }; if y > 0 { push(k-w,t) }; if y < h-1 { push(k+w,t) } } }
    for x in 0..<w { push(x,tol); push((h-1)*w+x,tol) }; for y in 0..<h { push(y*w,tol); push(y*w+w-1,tol) }
    flood(tol)
    // bacak arası gibi kapalı boşluklar
    var seen = [Bool](repeating: false, count: n)
    for s in 0..<n where lab[s] == 0 && !seen[s] && isBG(s, 9) {
        var comp = [s], q = [s]; seen[s] = true
        while let k = q.popLast() { let x = k%w; for m in [x>0 ? k-1 : -1, x<w-1 ? k+1 : -1, k-w, k+w] where m >= 0 && m < n && lab[m]==0 && !seen[m] && isBG(m, 9) { seen[m] = true; comp.append(m); q.append(m) } }
        if comp.count > pocket { for k in comp { lab[k] = 1 } }
    }
    var al = [Float](repeating: 255, count: n)
    for k in 0..<n where lab[k] == 1 { al[k] = 0 }
    // ışıma
    if glow {
        var fr = (0..<n).filter { lab[$0] == 1 }, dep = 0
        while !fr.isEmpty && dep < 60 { var nx = [Int]()
            for k in fr { let x = k%w; for m in [x>0 ? k-1 : -1, x<w-1 ? k+1 : -1, k-w, k+w] where m >= 0 && m < n && lab[m] == 0 {
                let R = i.p[m*4], G = i.p[m*4+1], B = i.p[m*4+2]
                let d = [R-bg[m*3], G-bg[m*3+1], B-bg[m*3+2]], hi = d.max()!, lo = d.min()!
                if griKoru, max(R,G,B)-min(R,G,B) < 26, max(R,G,B) > 45 { continue }
                guard hi > 2, lo > -40, hi > -lo*(shadow < -50 ? 0.35 : 0.8), hi < 70 || max(R,G,B)-min(R,G,B) > 20 else { continue }
                if d[1] > d[0]+3, d[2] > d[0]+3, hi < (shadow < -50 ? 56 : 42) { lab[m] = 3; al[m] = 0; nx.append(m); continue } // ızgara
                let a = min(1, hi/150); lab[m] = 2; al[m] = a*255
                for c in 0..<3 { i.p[m*4+c] = min(255, max(0, bg[m*3+c] + d[c]/max(a, 0.02))) }
                if a < 0.75 { nx.append(m) } } }
            fr = nx; dep += 1 }
        // gerçek bir ışık kaynağına bağlı olmayan "ışıma" aslında koyu zırhtır: geri al
        var sn = [Bool](repeating: false, count: n)
        for s in 0..<n where lab[s] == 2 && !sn[s] { var comp = [s], q = [s], src2 = 0; sn[s] = true
            while let k = q.popLast() { if al[k] > 150, max(i.p[k*4],i.p[k*4+1],i.p[k*4+2]) - min(i.p[k*4],i.p[k*4+1],i.p[k*4+2]) > 90 { src2 += 1 }
                let x = k%w; for m in [x>0 ? k-1 : -1, x<w-1 ? k+1 : -1, k-w, k+w] where m >= 0 && m < n && lab[m] == 2 && !sn[m] { sn[m] = true; comp.append(m); q.append(m) } }
            if src2 < 12 { for k in comp { al[k] = 255; for c in 0..<3 { i.p[k*4+c] = src.p[k*4+c] } } } }
    }
    // ince mavi çizgiler (ızgara, zemin çizgisi): açma işleminden geçemeyen mavimsi pikseller silinir
    if thin {
        func box(_ m: [Bool], _ r: Int, _ all: Bool) -> [Bool] {
            func pass(_ m: [Bool], _ dx: Int) -> [Bool] { var o = m
                for y in 0..<h { for x in 0..<w { var v = all
                    for q in -r...r { let X = dx == 1 ? x+q : x, Y = dx == 1 ? y : y+q
                        let z = X >= 0 && X < w && Y >= 0 && Y < h ? m[Y*w+X] : all
                        if all { if !z { v = false; break } } else if z { v = true; break } }
                    o[y*w+x] = v } }; return o }
            return pass(pass(m, 1), 0) }
        let op = box(box(al.map { $0 > 0 }, 3, true), 4, false)
        for k in 0..<n where al[k] > 0 && !op[k] { let R = i.p[k*4], G = i.p[k*4+1], B = i.p[k*4+2]; if B > R+8 && G > R+3 && G < 150 { al[k] = 0 } }
    }
    // küçük artıkları at
    var id = [Bool](repeating: false, count: n)
    for s in 0..<n where al[s] > 0 && !id[s] { var comp = [s], q = [s]; id[s] = true
        while let k = q.popLast() { let x = k%w; for m in [x>0 ? k-1 : -1, x<w-1 ? k+1 : -1, k-w, k+w] where m >= 0 && m < n && al[m] > 0 && !id[m] { id[m] = true; comp.append(m); q.append(m) } }
        if comp.count < minPart { for k in comp { al[k] = 0 } } }
    // kenar yumuşatma
    let a0 = al
    for y in 1..<h-1 { for x in 1..<w-1 { let k = y*w+x; if a0[k] == 255 { var z = 0; for m in [k-1,k+1,k-w,k+w] where a0[m] == 0 { z += 1 }; if z > 0 { al[k] = z == 1 ? 150 : 80 } } } }
    for k in 0..<n { i.p[k*4+3] = al[k] }
    return i
}
/// Efektler: zeminden farkı alfa yapar.
func fx(_ src: Img, lo: Float = 22, hi: Float = 85) -> Img {
    var i = src; let bg = fitBG(i)
    for k in 0..<i.w*i.h { let d = (0..<3).map { i.p[k*4+$0]-bg[k*3+$0] }
        let grid = d[0] < 34 && d[1] < 44 && d[2] < 44 && d[1] > d[0]-2 && d.min()! > -14
        let m = max(d[0], d[1]*0.8, d[2]*0.7, -d.min()!*1.3)
        var a: Float = grid ? 0 : min(1, max(0, (m-lo)/(hi-lo)))
        if a < 0.02 { a = 0 }
        for c in 0..<3 { i.p[k*4+c] = min(255, max(0, bg[k*3+c] + d[c]/max(a, 0.25))) }
        i.p[k*4+3] = a*255 }
    return i
}
func opaque(_ i: Img) -> Img { var o = i; for k in 0..<o.w*o.h { o.p[k*4+3] = 255 }; return o }
/// Yazıyı silmek için satır satır iki yandan doldurur.
func wipe(_ s: Img, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, fill: [Float]? = nil) -> Img {
    var i = s; let a = Int(x0*K), b = Int(x1*K)
    for y in Int(y0*K)..<Int(y1*K) { for x in a...b { if let f = fill { for c in 0..<3 { i.p[(y*i.w+x)*4+c] = f[c] }; continue }; let t = Float(x-a)/Float(b-a); for c in 0..<3 { i.p[(y*i.w+x)*4+c] = i.p[(y*i.w+a)*4+c]*(1-t) + i.p[(y*i.w+b)*4+c]*t } } }
    return i
}
/// Köşeleri kırık dikdörtgen maske (düğmeler, tuşlar).
func cham(_ s: Img, _ l: Double, _ t: Double, _ r: Double, _ b: Double, _ q: Double) -> Img {
    var i = s
    for y in 0..<i.h { for x in 0..<i.w { let u = min(Double(x)-l*K, r*K-Double(x)), v = min(Double(y)-t*K, b*K-Double(y))
        i.p[(y*i.w+x)*4+3] = Float(min(1, max(0, min(u, v, (u+v-q*K)*0.7)+0.5)))*255 } }
    return i
}
func put(_ i: Img, _ n: String, _ s: Double = 1) { save(cg(i), n, s) }

// ---------- Hareket sayfaları (hareketler/*.jpeg, 512x288): yürüme w, saldırı v, ölme o; her biri 5 kare.
// Sayfa önce 2720 genişliğe büyütülür. Koordinatlar 2048 genişliğe göredir.
func buyut(_ ad: String, _ atla: Double = 80) -> Img { // atla: üstten kesilecek başlık payı
    let c = CIImage(contentsOf: URL(fileURLWithPath: "\(inDir)/hareketler/\(ad).jpeg"))!, s = 2720/c.extent.width, r = CGRect(x: 0, y: 0, width: 2720, height: 1530)
    let b = c.clampedToExtent().applyingFilter("CILanczosScaleTransform", parameters: ["inputScale": s]).applyingFilter("CIUnsharpMask", parameters: ["inputRadius": 4.0, "inputIntensity": 0.8]).cropped(to: r)
    let g = CIContext().createCGImage(b, from: r, format: .RGBA8, colorSpace: cs)!
    var p = [UInt8](repeating: 0, count: 2720*1530*4)
    CGContext(data: &p, width: 2720, height: 1530, bitsPerComponent: 8, bytesPerRow: 2720*4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.draw(g, in: r)
    let a = Int(atla*Z*K); var i = Img(2720, 1530-a); for k in 0..<i.p.count { i.p[k] = Float(p[k+a*2720*4]) }; return i
}
let Z = 2576.0/2048.0
/// Efektte kalan koyu / renksiz zemin kırıntılarını siler.
func isiltiKalsin(_ s: Img) -> Img { var i = s
    for k in 0..<i.w*i.h { let R = i.p[k*4], G = i.p[k*4+1], B = i.p[k*4+2], m = max(R, G, B), f = m-min(R, G, B); if m < 95 || (f < 30 && m < 170) { i.p[k*4+3] = 0 } }; return i }
/// Bir sıranın 5 karesi: (gövde merkezi, sol, sağ). sil: kareye giren rakamlar.
func sira(_ on: String, _ sh: Img, _ ust: Double, _ taban: Double, _ alt: Double, _ f: [(Double, Double, Double)], hw: Double = 230, hu: Double = 320, hd: Double = 22, sil: [(Double, Double, Double, Double)] = []) {
    griKoru = !on.hasPrefix("d_d") && !on.hasPrefix("d_c") && !on.hasSuffix("o"); defer { griKoru = false }
    for (i, k) in f.enumerated() {
        let (cx, l, r) = k, cut = sil.filter { $0.0 < r && $0.2 > l && $0.3 > ust && $0.1 < taban }.map { (max(0, $0.0-l)*Z, max(0, $0.1-ust)*Z, ($0.2-l)*Z, ($0.3-ust)*Z) }
        let c = key(crop(sh, l*Z, ust*Z, r*Z, (taban+alt)*Z), minPart: 130, thin: true, shadow: -55, cut: cut)
        var o = Img(Int(hw*2*Z*K), Int((hu+hd)*Z*K)); let ox = Int((l-cx+hw)*Z*K), oy = Int((hu-(taban-ust))*Z*K)
        for y in 0..<c.h { for x in 0..<c.w { let X = x+ox, Y = y+oy; if X >= 0 && X < o.w && Y >= 0 && Y < o.h { for q in 0..<4 { o.p[(Y*o.w+X)*4+q] = c.p[(y*c.w+x)*4+q] } } } }
        put(o, "\(on)\(i)", 0.6)
    } }
func hareketler() {
    let r = buyut("robot", 160)
    sira("d_r_w", r, 56, 270, 6, [(245, 90, 400), (637, 480, 780), (1030, 870, 1180), (1415, 1262, 1560), (1803, 1660, 1960)], sil: [(0, 50, 222, 66), (0, 90, 182, 160)])
    sira("d_r_v", r, 366, 585, 6, [(245, 90, 420), (640, 480, 780), (1015, 868, 1220), (1400, 1262, 1610), (1803, 1660, 1960)], sil: [(0, 360, 480, 377)])
    sira("d_r_o", r, 690, 897, 6, [(245, 90, 400), (638, 480, 790), (1010, 868, 1200), (1420, 1262, 1580), (1810, 1660, 1960)])
    let a = buyut("agresif", 160)
    sira("d_a_w", a, 18, 256, 5, [(238, 100, 400), (630, 480, 780), (1025, 870, 1180), (1415, 1265, 1560), (1812, 1665, 1960)], sil: [(0, 10, 198, 46)])
    sira("d_a_v", a, 350, 600, 5, [(238, 100, 400), (620, 412, 840), (1010, 872, 1200), (1390, 1264, 1600), (1810, 1665, 1960)], sil: [(440, 345, 480, 397)])
    sira("d_a_o", a, 697, 925, 1, [(235, 100, 400), (635, 480, 790), (1015, 868, 1180), (1420, 1265, 1580), (1810, 1660, 1960)])
    let c = buyut("canavar")
    let sc: [(Double, Double, Double, Double)] = [(50, 385, 80, 422), (440, 385, 472, 422), (832, 385, 866, 422), (1228, 385, 1260, 422), (1225, 742, 1260, 780), (1625, 742, 1656, 780)]
    sira("d_c_w", c, 66, 303, 8, [(235, 92, 400), (630, 490, 790), (1030, 865, 1200), (1430, 1256, 1615), (1820, 1660, 1980)])
    sira("d_c_v", c, 390, 655, 8, [(240, 66, 425), (630, 443, 820), (1025, 832, 1222), (1415, 1240, 1612), (1810, 1660, 1960)], sil: sc)
    sira("d_c_o", c, 742, 1012, 8, [(240, 80, 420), (635, 470, 800), (1030, 870, 1180), (1420, 1246, 1600), (1815, 1640, 1985)], sil: sc)
    let h = buyut("agir")
    let sh: [(Double, Double, Double, Double)] = [(50, 402, 80, 444), (436, 360, 486, 390), (440, 402, 472, 444), (832, 402, 866, 444), (1228, 402, 1262, 444), (1225, 762, 1260, 802), (1625, 762, 1656, 802)]
    sira("d_h_w", h, 62, 330, 8, [(225, 125, 415), (620, 518, 805), (1010, 905, 1200), (1400, 1280, 1580), (1795, 1690, 1985)])
    sira("d_h_v", h, 374, 682, 14, [(255, 62, 365), (650, 472, 765), (990, 832, 1222), (1390, 1240, 1612), (1795, 1695, 1985)], sil: sh+[(0, 360, 486, 397)])
    sira("d_h_o", h, 752, 1012, 10, [(230, 105, 435), (590, 490, 832), (1015, 905, 1150), (1420, 1212, 1600), (1810, 1640, 1985)], sil: sh)
    let d = buyut("drone")
    let sd: [(Double, Double, Double, Double)] = [(440, 84, 474, 120), (1228, 84, 1266, 120), (1625, 428, 1656, 464), (836, 770, 870, 808), (1625, 770, 1657, 808), (0, 745, 420, 763)]
    sira("d_d_w", d, 86, 300, 45, [(240, 92, 385), (632, 468, 800), (1025, 885, 1175), (1445, 1208, 1595), (1815, 1667, 1960)], hu: 230, hd: 50, sil: sd)
    sira("d_d_v", d, 430, 640, 45, [(240, 92, 385), (630, 482, 812), (1022, 872, 1212), (1414, 1267, 1640), (1815, 1667, 1965)], hu: 230, hd: 50, sil: sd)
    sira("d_d_o", d, 757, 990, 30, [(240, 90, 405), (640, 490, 800), (1025, 862, 1185), (1420, 1266, 1560), (1800, 1655, 1950)], hu: 240, hd: 50, sil: sd)
    // kılıç fırlatma / bumerang izi ve telekinetik itme
    let f = buyut("efekt")
    for (i, x) in [290.0, 678, 1066, 1490, 1852].enumerated() { let l = i == 0 ? 78.0 : x-203, y0 = i == 2 || i == 3 ? 343.0 : 364.0
        var o = Img(Int(340*Z*K), Int(180*Z*K)); let c = fx(crop(f, l*Z, y0*Z, (x+135)*Z, 518*Z), lo: 30), ox = Int((l-x+205)*Z*K), oy = Int((y0-338)*Z*K)
        for y in 0..<c.h { for q in 0..<c.w { let X = q+ox, Y = y+oy; if X >= 0 && X < o.w && Y < o.h { for j in 0..<4 { o.p[(Y*o.w+X)*4+j] = c.p[(y*c.w+q)*4+j] } } } }
        put(o, "x_firlat\(i)", 0.6) }
    for (i, x) in [246.0, 640, 1036, 1432, 1826].enumerated() { var c = crop(f, (x-172)*Z, 584*Z, (x+172)*Z, 796*Z)
        if i == 0 || i == 4 { c = wipe(c, 0, 10*Z, 14*Z, 48*Z, fill: [24, 42, 58]) }
        put(isiltiKalsin(fx(c, lo: 30)), "x_itme\(i)", 0.6) }
    // kılıç havadayken koşan / düşen kahraman: turuncu pikseller silinir, gövde üstündeki boşluk komşu renkle dolar
    for n in (1..<6).map({ "h_run\($0)" }) {
        let c = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: "\(outDir)/\(n).png") as CFURL, nil)!, 0, nil)!, w = c.width, t = c.height
        var p = [UInt8](repeating: 0, count: w*t*4); CGContext(data: &p, width: w, height: t, bitsPerComponent: 8, bytesPerRow: w*4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.draw(c, in: CGRect(x: 0, y: 0, width: w, height: t))
        var i = Img(w, t); for k in 0..<w*t { let q = Float(p[k*4+3]); i.p[k*4+3] = q; for j in 0..<3 { i.p[k*4+j] = q > 0 ? Float(p[k*4+j])*255/q : 0 } }
        var m = [Bool](repeating: false, count: w*t)
        for k in 0..<w*t where i.p[k*4+3] > 0 && i.p[k*4] > 105 && i.p[k*4]-i.p[k*4+2] > 62 { for y in -3...3 { for x in -3...3 { let z = k+y*w+x; if z >= 0 && z < w*t { m[z] = true } } } }
        let s = i
        for y in 0..<t { for x in 0..<w where m[y*w+x] { var l = -1, r = -1
            for q in 1...34 { if l < 0, x-q >= 0, !m[y*w+x-q], s.p[(y*w+x-q)*4+3] > 200 { l = x-q }; if r < 0, x+q < w, !m[y*w+x+q], s.p[(y*w+x+q)*4+3] > 200 { r = x+q } }
            let k = (y*w+x)*4; if l >= 0 && r >= 0 { let z = x-l < r-x ? l : r; for j in 0..<3 { i.p[k+j] = s.p[(y*w+z)*4+j] }; i.p[k+3] = 255 } else { i.p[k+3] = 0 } } }
        put(i, n.replacingOccurrences(of: "h_", with: "h_bos")) }
}
// ---------- Bölüm 2 ve 3 (hareketler/b2_*, b3_*). Koordinatlar yine 2048 genişliğe göre.
typealias Dort = (Double, Double, Double, Double)
/// Tek kare: gövde merkezi ve taban çizgisi ortak tuvalde sabit kalır.
func tek(_ ad: String, _ sh: Img, _ l: Double, _ t: Double, _ r: Double, _ b: Double, _ cx: Double, _ taban: Double, hw: Double = 230, hu: Double = 320, hd: Double = 22, _ olcek: Double = 0.6, sil: [Dort] = [], gri: Bool = false, parca: Int = 130) {
    let cut = sil.filter { $0.0 < r && $0.2 > l && $0.1 < b && $0.3 > t }.map { (max(0, $0.0-l)*Z, max(0, $0.1-t)*Z, ($0.2-l)*Z, ($0.3-t)*Z) }
    griKoru = gri; defer { griKoru = false }
    let c = key(crop(sh, l*Z, t*Z, r*Z, b*Z), minPart: parca, thin: true, shadow: -55, cut: cut)
    var o = Img(Int(hw*2*Z*K), Int((hu+hd)*Z*K)); let ox = Int((l-cx+hw)*Z*K), oy = Int((hu-(taban-t))*Z*K)
    for y in 0..<c.h { for x in 0..<c.w { let X = x+ox, Y = y+oy; if X >= 0 && X < o.w && Y >= 0 && Y < o.h { for q in 0..<4 { o.p[(Y*o.w+X)*4+q] = c.p[(y*c.w+x)*4+q] } } } }
    put(o, ad, olcek) }
func bolumler() {
    func kes(_ s: Img, _ d: Dort) -> Img { crop(s, d.0*Z, d.1*Z, d.2*Z, d.3*Z) }
    for no in [2, 3] { let s = buyut("b\(no)_cevre", 0), on = "c\(no)_"
        func dolu(_ n: String, _ d: Dort) { put(opaque(kes(s, d)), on+n, 0.9) }
        func pr(_ n: String, _ d: Dort, isik: Bool = true, golge: Float = -55) { put(key(kes(s, d), pocket: isik ? 90 : 999999, minPart: 200, glow: isik, thin: true, border: !isik && golge > -30, tol: golge > -30 ? 9 : 16, shadow: golge), on+n, 0.9) }
        if no == 2 {
            dolu("t_floorA", (364, 549, 464, 617)); dolu("t_floorB", (500, 549, 598, 617)); dolu("t_floorC", (230, 549, 330, 617))
            pr("t_floorL", (76, 546, 205, 620), isik: false); pr("t_floorR", (884, 546, 1014, 646), isik: false)
            dolu("t_wall1", (1850, 760, 1968, 802))
            pr("t_hang", (1315, 544, 1548, 670)); pr("t_float", (1040, 544, 1288, 640))
            pr("p_door", (992, 900, 1262, 1108)); pr("p_term", (1880, 955, 1978, 1104)); pr("p_core", (1278, 908, 1522, 1110)); pr("p_vent", (738, 940, 976, 1104))
            pr("pano", (78, 902, 272, 1106)); pr("tank", (270, 902, 488, 1112)); pr("kristal", (516, 922, 714, 1108)); do { var l = s; let z = [24, 42, 58] as [Float]; l = wipe(l, 1582*Z, 928*Z, 1660*Z, 1110*Z, fill: z); put(key(kes(l, (1542, 902, 1634, 1104)), minPart: 200, glow: false, thin: true, shadow: -30), on+"lamba", 0.9) }; do { var l = s; let z = [24, 42, 58] as [Float]; for d in [(1600.0, 930.0, 1631.0, 976.0), (1600, 930, 1641, 958), (1658, 930, 1700, 958), (1668, 930, 1700, 976)] { l = wipe(l, d.0*Z, d.1*Z, d.2*Z, d.3*Z, fill: z) }; put(key(kes(l, (1614, 946, 1680, 1104)), minPart: 200, glow: false, thin: true, shadow: -30), on+"levha", 0.9) }; pr("moloz", (1696, 1002, 1864, 1106)); pr("uyari", (1702, 912, 1784, 988))
        } else {
            dolu("t_floorA", (364, 549, 464, 628)); dolu("t_floorB", (500, 549, 598, 628)); dolu("t_floorC", (772, 549, 846, 628))
            pr("t_floorL", (76, 546, 205, 630), isik: false); pr("t_floorR", (882, 546, 1012, 630), isik: false)
            dolu("t_wall0", (1580, 550, 1694, 665)); dolu("t_wall1", (1580, 688, 1694, 802))
            pr("t_hang", (1310, 544, 1546, 668)); pr("t_float", (1100, 682, 1404, 808))
            pr("p_door", (1200, 900, 1516, 1108), isik: false); pr("p_term", (1020, 904, 1172, 1110)); pr("p_core", (224, 902, 354, 1112)); pr("p_vent", (380, 922, 530, 1106))
            pr("sutun", (76, 902, 194, 1112), isik: false, golge: -6); pr("kristal", (544, 908, 740, 1112)); pr("cit", (776, 906, 1000, 1108)); pr("kazan", (1814, 990, 1984, 1106), isik: false, golge: -8); pr("uyari", (1542, 914, 1620, 988)); pr("cable", (1704, 908, 1874, 980))
        } }
    let d2 = buyut("b2_dusman", 0), d3 = buyut("b3_dusman", 0)
    tek("q_kr_w0", d2, 120, 262, 450, 490, 290, 480); tek("q_kr_v0", d2, 1055, 280, 1352, 480, 1210, 470); tek("q_kr_o0", d2, 1530, 275, 1980, 490, 1760, 478)
    tek("q_ni_w0", d2, 165, 552, 440, 795, 275, 785, gri: true); tek("q_ni_w1", d2, 645, 556, 925, 792, 775, 782, gri: true); tek("q_ni_v0", d2, 1045, 595, 1338, 790, 1175, 780, gri: true); tek("q_ni_o0", d2, 1555, 580, 1970, 790, 1745, 778)
    tek("q_te_w0", d2, 620, 866, 915, 1100, 790, 1065); tek("q_te_v0", d2, 1030, 866, 1262, 1098, 1190, 1065); tek("q_te_o0", d2, 1545, 850, 1950, 1100, 1750, 1088)
    put(fx(kes(d2, (1232, 856, 1499, 1098)), lo: 30), "m_simsek", 0.8)
    tek("q_pa_w0", d3, 170, 278, 425, 535, 285, 522, gri: true); tek("q_pa_w1", d3, 575, 280, 915, 530, 790, 518); tek("q_pa_v0", d3, 1035, 248, 1500, 530, 1225, 515); tek("q_pa_o0", d3, 1600, 275, 1945, 530, 1740, 515)
    tek("q_pz_w0", d3, 112, 590, 442, 795, 331, 785); tek("q_pz_w1", d3, 585, 590, 950, 795, 838, 785); tek("q_pz_v0", d3, 1038, 590, 1310, 795, 1241, 785); tek("q_pz_o0", d3, 1570, 578, 1935, 820, 1755, 800)
    put(fx(kes(d3, (1280, 612, 1499, 772)), lo: 30), "m_demet", 0.8)
    tek("q_go_w0", d3, 130, 880, 412, 1115, 285, 1103, gri: true); tek("q_go_w1", d3, 575, 886, 940, 1108, 825, 1098); tek("q_go_v0", d3, 1068, 888, 1470, 1110, 1265, 1100); tek("q_go_o0", d3, 1595, 870, 1905, 1112, 1755, 1100)
    let v = buyut("b2_boss", 0)
    tek("q_va_b", v, 42, 238, 812, 1098, 400, 1075, hw: 430, hu: 860, sil: [(575, 862, 815, 1100)], parca: 300)
    for (n, l, t, r, b, cx, ta) in [("m1", 903.0, 236.0, 1112.0, 392.0, 975.0, 386.0), ("m2", 1178, 206, 1366, 392, 1278, 385), ("m3", 1448, 230, 1660, 390, 1560, 380), ("m4", 1742, 206, 1962, 394, 1852, 388),
        ("a1", 876, 453, 1072, 632, 990, 625), ("a2", 1168, 456, 1392, 632, 1245, 625), ("a3", 1452, 480, 1708, 630, 1545, 622), ("a4", 1750, 480, 1988, 632, 1820, 625),
        ("s1", 872, 692, 1092, 876, 990, 868), ("s2", 1168, 693, 1400, 878, 1240, 866), ("s3", 1412, 712, 1702, 876, 1540, 868),
        ("d1", 876, 934, 1088, 1112, 985, 1104), ("d2", 1176, 950, 1398, 1114, 1270, 1102), ("d3", 1456, 946, 1696, 1114, 1570, 1104), ("d4", 1742, 960, 1954, 1114, 1850, 1104)] {
        tek("q_va_\(n)", v, l, t, r, b, cx, ta, hw: 170, hu: 190, 1, sil: [(1426, 702, 1448, 730), (1714, 222, 1738, 248)]) }
    put(fx(kes(v, (1738, 694, 1990, 880)), lo: 30), "m_yildirim", 0.9); put(fx(kes(v, (1580, 716, 1704, 874)), lo: 30), "m_kasirga", 1)
    let w = buyut("b3_boss", 0)
    tek("q_om_b", w, 62, 212, 850, 1052, 450, 1042, hw: 430, hu: 860, sil: [(652, 878, 852, 1060)], parca: 300)
    var rakam: [Dort] = [(1160, 288, 1262, 362)] // ilk kutudaki duman + köşe rakamları
    for x in [890.0, 1170, 1450, 1730] { for y in [170.0, 422, 672, 922] { rakam.append((x-4, y, x+20, y+26)) } }
    for (n, l, t, r, b, cx, ta) in [("m1", 890.0, 172.0, 1150.0, 358.0, 1040.0, 348.0), ("m2", 1170, 172, 1428, 358, 1310, 346), ("m3", 1476, 172, 1708, 358, 1600, 346), ("m4", 1730, 172, 1990, 360, 1865, 355),
        ("a1", 890, 424, 1154, 610, 1030, 603), ("a2", 1168, 424, 1432, 610, 1300, 603), ("a3", 1450, 424, 1708, 582, 1570, 580), ("a4", 1730, 424, 1992, 610, 1862, 603),
        ("s1", 890, 672, 1154, 858, 1030, 845), ("s2", 1170, 672, 1312, 858, 1265, 852), ("s3", 1450, 672, 1594, 858, 1550, 852), ("s4", 1730, 672, 1992, 834, 1860, 832),
        ("d1", 890, 922, 1154, 1108, 1025, 1100), ("d2", 1170, 922, 1432, 1108, 1290, 1100), ("d3", 1450, 922, 1708, 1108, 1590, 1098), ("d4", 1730, 922, 1992, 1108, 1870, 1096)] {
        tek("q_om_\(n)", w, l, t, r, b, cx, ta, hw: 170, hu: 190, 1, sil: rakam) }
    var kd = fx(kes(w, (1592, 684, 1704, 796)), lo: 30)
    for y in 0..<kd.h { for x in 0..<kd.w { let r = hypot(Double(x)-Double(kd.w)/2, Double(y)-Double(kd.h)/2)/Double(kd.w)*2, k = (y*kd.w+x)*4; if r < 0.5 { kd.p[k+3] = 255 } else if r > 0.72 { kd.p[k+3] *= Float(max(0, 1-(r-0.72)*4)) } } } // kol kalıntısı silinir
    put(kd, "m_karadelik", 1)
}
if CommandLine.arguments.contains("--yalniz-bolum") { bolumler(); print("tamam"); exit(0) }
if CommandLine.arguments.contains("--yalniz-hareket") { hareketler(); print("tamam"); exit(0) }

// ---------- Oyuncu: her kare, ayak çizgisi ve gövde merkezi sabit kalacak şekilde kesilir
let hero = load("144a2f2b")
let HW = 250.0, HU = 262.0, HD = 14.0   // yarım genişlik, yukarı, aşağı
func heroFrame(_ n: String, _ cx: Double, _ base: Double, _ l: Double, _ r: Double, up: Double = 262, tol: Float = 16) {
    // l/r: komşu kareye taşmadan alınacak sınırlar
    var c = key(crop(hero, l, base-up, r, base+HD), pocket: n == "h_jump4" ? 999999 : 90, minPart: 400, thin: true, tol: tol)
    let legs = Int((up-130)*K), g0 = Int((up-5)*K), g1 = Int((up+6)*K)
    for y in legs..<c.h { for x in 0..<c.w { let k = (y*c.w+x)*4, R = c.p[k], G = c.p[k+1], B = c.p[k+2]
        let haze = B > R+18 && G > R+10 && B > 52 && B < 170
        let line = y > g0 && y < g1 && B > R+12 && G > R+7
        if haze || line { c.p[k+3] = 0 } } }
    var o = Img(Int(HW*2*K), Int((HU+HD)*K)); let ox = Int((l-cx+HW)*K), oy = Int((HU-up)*K)
    for y in 0..<c.h { for x in 0..<c.w { let X = x+ox, Y = y+oy; if X >= 0 && X < o.w && Y >= 0 && Y < o.h { for q in 0..<4 { o.p[(Y*o.w+X)*4+q] = c.p[(y*c.w+x)*4+q] } } } }
    put(o, n, 0.8)
}
for (i, cx) in [890.0, 1165, 1438, 1165].enumerated() { heroFrame("h_idle\(i)", cx, 420, cx-128, cx+92) }
for (i, f) in [(615.0,462.0,728.0),(890,735,975),(1168,1012,1306),(1450,1306,1545),(1725,1585,1852),(2003,1858,2102)].enumerated() { heroFrame("h_run\(i)", f.0, 722, f.1, f.2, up: 245) }
for (i, f) in [(612.0,450.0,708.0),(920,770,1146),(1290,1152,1505),(1640,1508,1858),(1975,1864,2115)].enumerated() { heroFrame("h_atk\(i)", f.0, 1040, f.1, f.2, up: 262) }
for (i, f) in [(620.0,480.0,710.0,1358.0),(950,812,1040,1352),(1290,1148,1395,1340),(1680,1460,1790,1358),(1990,1832,2108,1358)].enumerated() { heroFrame("h_jump\(i)", f.0, f.3, f.1, f.2, up: i == 0 || i == 4 ? 190 : 262, tol: 16) }

// ---------- Düşmanlar
let en = load("01d3643c")
put(key(crop(en, 160, 690, 520, 1278), thin: true), "e_robot", 0.5)
put(key(crop(en, 525, 565, 940, 898), minPart: 60, thin: true), "e_drone", 0.55)
put(key(crop(en, 910, 515, 1550, 1285), thin: true, cut: [(0, 100, 29, 180)]), "e_heavy", 0.6)
put(key(crop(en, 1600, 136, 2522, 1290), minPart: 1500, thin: true, cut: [(0, 930, 112, 1154)]), "e_boss", 0.75)
let ev = load("9d981caf")
put(key(crop(ev, 135, 450, 615, 1200), minPart: 800, thin: true, shadow: -48), "e_l1", 0.45)
put(key(crop(ev, 655, 455, 1150, 1200), minPart: 800, thin: true, shadow: -48), "e_l2", 0.45)
put(key(crop(ev, 1215, 405, 1815, 1205), minPart: 800, thin: true, shadow: -48), "e_l3", 0.5)
put(key(crop(ev, 1830, 280, 2510, 1210), minPart: 800, thin: true, shadow: -48), "e_l4", 0.5)

// ---------- Yeni set: savunma, parry, echo, hasar/ölüm + düşman ve boss saldırıları
/// Kareyi gövde merkezi (cx) ve ayak çizgisi (base) sabit kalacak ortak tuvale yerleştirir.
func poz(_ n: String, _ sh: Img, _ cx: Double, _ base: Double, _ l: Double, _ r: Double, _ ust: Double, dn: Double, hw: Double, hu: Double, hd: Double, _ olcek: Double, shadow: Float = -22, cizgi: Bool = false) {
    var c = key(crop(sh, l, ust, r, base+dn), minPart: 60, thin: true, shadow: shadow)
    if cizgi { let g0 = Int((base-ust-5)*K), g1 = Int((base-ust+6)*K) // ayak altındaki kılavuz çizgi
        for y in max(0, g0)..<min(c.h, g1) { for x in 0..<c.w { let k = (y*c.w+x)*4, R = c.p[k], G = c.p[k+1], B = c.p[k+2]; if B > R+12 && G > R+7 && B < 150 { c.p[k+3] = 0 } } } }
    var o = Img(Int(hw*2*K), Int((hu+hd)*K)); let ox = Int((l-cx+hw)*K), oy = Int((hu-(base-ust))*K)
    for y in 0..<c.h { for x in 0..<c.w { let X = x+ox, Y = y+oy; if X >= 0 && X < o.w && Y >= 0 && Y < o.h { for q in 0..<4 { o.p[(Y*o.w+X)*4+q] = c.p[(y*c.w+x)*4+q] } } } }
    put(o, n, olcek)
}
let sv = load("0ea83c45")
func kp(_ n: String, _ cx: Double, _ base: Double, _ l: Double, _ r: Double, _ ust: Double, _ dn: Double = 14) { poz(n, sv, cx, base, l, r, ust, dn: dn, hw: 300, hu: 250, hd: 45, 0.8, cizgi: true) }
kp("k_b0", 600, 420, 470, 725, 180); kp("k_b1", 990, 420, 860, 1130, 168); kp("k_b2", 1410, 420, 1240, 1670, 165); kp("k_b3", 1825, 420, 1695, 1950, 180)
kp("k_p0", 600, 724, 462, 778, 470); kp("k_p1", 990, 724, 862, 1188, 485); kp("k_p2", 1385, 724, 1230, 1632, 482); kp("k_p3", 1800, 724, 1680, 2045, 515)
kp("k_e0", 600, 1040, 465, 735, 815); kp("k_e1", 985, 1040, 770, 1192, 815, 43); kp("k_e2", 1480, 1040, 1203, 1767, 820, 43); kp("k_e3", 1960, 1040, 1830, 2095, 812)
kp("k_d0", 600, 1358, 480, 702, 1110); kp("k_d1", 945, 1358, 780, 1102, 1180, 18); kp("k_d2", 1290, 1358, 1145, 1430, 1205, 10); kp("k_d3", 1640, 1358, 1480, 1800, 1260, 10); kp("k_d4", 1980, 1358, 1820, 2142, 1260, 18)
var ds = load("e85f383a")
for (x, y) in [(555.0, 848.0), (1052, 848)] { for j in Int(y*K)..<Int((y+42)*K) { for i in Int(x*K)..<Int((x+36)*K) { for q in 0..<3 { ds.p[(j*ds.w+i)*4+q] = ds.p[((j)*ds.w+i-Int(40*K))*4+q] } } } } // "2" ve "3" rakamları
func dp(_ n: String, _ cx: Double, _ base: Double, _ l: Double, _ r: Double, _ ust: Double) { poz(n, ds, cx, base, l, r, ust, dn: 7, hw: 260, hu: 235, hd: 10, 0.85, shadow: -55) }
dp("a_s1_0", 282, 395, 138, 385, 185); dp("a_s2_1", 765, 395, 640, 990, 185); dp("a_s2_2", 1245, 390, 1088, 1515, 185); dp("a_s1_1", 1770, 395, 1685, 1905, 183); dp("a_s1_2", 2290, 395, 2185, 2375, 185)
dp("a_s3_0", 290, 728, 168, 430, 502); dp("a_s3_1", 800, 728, 622, 955, 505); dp("a_s3_2", 1288, 728, 1118, 1462, 520); dp("a_s3_3", 1800, 728, 1585, 1980, 512); dp("a_s3_4", 2220, 728, 2105, 2335, 538)
for (n, cx, l, r, u) in [("a_f_0", 300.0, 155.0, 432.0, 832.0), ("a_f_1", 735, 568, 1008, 835), ("a_f_2", 1300, 1070, 1502, 850), ("a_f_3", 1700, 1590, 2012, 852), ("a_f_4", 2265, 2135, 2402, 852)] { dp(n, cx, 1062, l, r, u) }
do { let k = (Int(1250*K)*ds.w+Int(1592*K))*4; ds = wipe(ds, 1769, 1160, 1840, 1281, fill: Array(ds.p[k..<k+3])) } // a_g_3'e taşan komşu pençe izi
for (n, cx, l, r, u) in [("a_g_0", 293.0, 165.0, 420.0, 1168.0), ("a_g_1", 690, 585, 830, 1180), ("a_g_2", 1290, 1125, 1465, 1165), ("a_g_3", 1715, 1600, 1835, 1180), ("a_g_4", 2275, 2145, 2402, 1163)] { dp(n, cx, 1393, l, r, u) }
// Boss hareket seti (koordinatlar 2000 genişliğe göre)
var bs = load("Image"); let Q = 1.288
for (x, y) in [(438.0, 148.0), (822, 148), (1593, 148), (438, 404), (822, 404), (1593, 404), (438, 662), (822, 662), (1207, 662), (1593, 662), (822, 918), (1593, 918)] { // rakamları sil
    for j in Int(y*Q*K)..<Int((y+26)*Q*K) { for i in Int((x-3)*Q*K)..<Int((x+20)*Q*K) { for q in 0..<3 { bs.p[(j*bs.w+i)*4+q] = bs.p[(j*bs.w+i-Int(26*Q*K))*4+q] } } } }
for (n, cx, base, l, r, u) in [("giris0", 240.0, 330.0, 130.0, 335.0, 132.0), ("giris1", 620, 330, 468, 752, 140), ("bekle", 1003, 328, 912, 1096, 138), ("yuru", 1375, 328, 1288, 1476, 138), ("kos", 1800, 322, 1588, 1892, 148),
    ("hazir", 240, 587, 108, 326, 390), ("ezme", 615, 587, 452, 762, 402), ("supur", 1000, 587, 815, 1168, 398), ("kol", 1370, 587, 1268, 1538, 402), ("son", 1790, 587, 1615, 1872, 400),
    ("sarj", 235, 845, 112, 332, 652), ("isin", 558, 845, 458, 655, 660), ("alan", 995, 845, 822, 1178, 675), ("yagmur", 1390, 845, 1226, 1542, 652), ("ofke", 1775, 845, 1662, 1890, 638),
    ("kalkan", 220, 1100, 132, 328, 912), ("hasar", 605, 1100, 518, 702, 905), ("diz", 1010, 1098, 908, 1098, 918), ("patla", 1385, 1100, 1272, 1498, 903), ("yenik", 1770, 1102, 1606, 1908, 930)] {
    poz("n_"+n, bs, cx*Q, base*Q, l*Q, r*Q, u*Q, dn: 8, hw: 245, hu: 268, hd: 10, 0.85, shadow: -55) }
put(fx(crop(ds, 1900, 222, 1980, 274)), "m_1", 1); put(fx(crop(ds, 2365, 550, 2460, 655)), "m_2", 0.9); put(fx(crop(ds, 1886, 1200, 1972, 1290)), "m_3", 0.9)
put(fx(crop(ds, 870, 1205, 1036, 1335)), "m_isin", 1)

// ---------- Çevre
let en1 = load("f346eeb1")
for (i, x) in [99.0, 903, 1708].enumerated() { save(cg(opaque(crop(en1, x+2, 249, x+767, 572))), "bg\(i)", 1.25, jpg: true) }
func t(_ n: String, _ a: Double, _ b: Double, _ c: Double, _ d: Double, _ s: Double = 0.9) { put(key(crop(en1, a, b, c, d), glow: false, thin: n.hasPrefix("t_h") || n == "t_float", border: true), n, s) }
t("t_floorL", 92, 684, 256, 790); t("t_floorR", 1114, 684, 1278, 790)
put(opaque(crop(en1, 613, 692, 757, 784)), "t_floorA", 0.9); put(opaque(crop(en1, 449, 692, 587, 784)), "t_floorB", 0.9)
put(opaque(crop(en1, 1306, 690, 1456, 839)), "t_wall0", 0.8); put(opaque(crop(en1, 1480, 690, 1629, 839)), "t_wall1", 0.8)
t("t_float", 970, 856, 1246, 1012); t("t_hang", 1684, 686, 1928, 908)
func pr(_ n: String, _ a: Double, _ b: Double, _ c: Double, _ d: Double, _ s: Double = 0.9, glow: Bool = true) {
    let full = !(n.hasPrefix("p_cable") || n == "p_truss") // içi dolu nesnelerde boşluk arama
    put(key(crop(en1, a, b, c, d), pocket: full ? 999999 : 90, minPart: 300, glow: glow && n != "p_door", thin: full, border: full, tol: n == "p_door" ? 15 : full ? 12 : 16), n, s) }
pr("p_door", 92, 1125, 424, 1384); pr("p_term", 478, 1172, 684, 1382); pr("p_core", 712, 1140, 1062, 1400)
pr("p_cable0", 1048, 1152, 1262, 1354, glow: false); pr("p_cable1", 1288, 1152, 1542, 1272, glow: false)
pr("p_truss", 1260, 1298, 1554, 1372, glow: false); pr("p_fan", 1584, 1146, 1706, 1268, glow: false)
pr("p_red", 1890, 1142, 1984, 1260); pr("p_amber", 1996, 1142, 2090, 1260)
pr("p_danger", 2118, 1154, 2232, 1250, glow: false); pr("p_caution", 2240, 1152, 2344, 1250); pr("p_danger2", 1892, 1274, 1980, 1380)
pr("p_vent", 2362, 1270, 2484, 1382, glow: false)

// ---------- Efektler
let vf = load("5fde92e4")
for (i, c) in [(325.0,355.0),(795,355),(1290,345),(1810,345),(2275,355)].enumerated() { put(fx(crop(vf, c.0-210, c.1-116, c.0+210, c.1+125)), "x_slash\(i)", 0.5) }
for (i, x) in [317.0, 802, 1300, 1780, 2262].enumerated() { put(fx(crop(vf, x-225, 548, x+225, 770), lo: 30), "x_pulse\(i)", 0.7) }
for (i, x) in [317.0, 800, 1282, 1777].enumerated() { put(fx(crop(vf, x-150, 862, x+150, 1098)), "x_hit\(i)", 0.5) }
for (i, x) in [317.0, 800, 1288, 1780, 2262].enumerated() { put(fx(crop(vf, x-165, 1168, x+165, 1408)), "x_boom\(i)", 0.65) }

// ---------- Arayüz
let ui = load("1b7296bb")
let hp = wipe(crop(ui, 92, 898, 745, 1034), 136, 50, 606, 86, fill: [16,21,27]), ep = wipe(crop(ui, 810, 898, 1456, 1034), 132, 50, 600, 86, fill: [16,21,27])
put(key(hp, pocket: 999999, glow: false, border: true, tol: 12), "u_hp", 0.55); put(key(ep, pocket: 999999, glow: false, border: true, tol: 12), "u_ep", 0.55)
put(opaque(crop(ui, 1546, 903, 1675, 1031)), "u_face", 0.6)
put(cham(wipe(crop(ui, 94, 1232, 448, 1340), 98, 32, 254, 76), 8, 8, 346, 100, 13), "u_btn", 0.8)
put(cham(wipe(crop(ui, 485, 1232, 839, 1340), 111, 32, 243, 76), 7, 6, 347, 102, 13), "u_btnH", 0.8)
put(key(crop(ui, 1548, 1216, 1596, 1262), minPart: 200, border: true, tol: 26), "u_heart", 1)
for (n, a, b) in [("k_e", 1838.0, 1912.0), ("k_space", 2022, 2174), ("k_shift", 2268, 2410)] { put(cham(crop(ui, a, 910, b, 986), 3, 3, b-a-3, 72, 8), n, 0.7) }
// Logo koyu zeminde: parlaklıktan alfa
var lg = crop(ui, 362, 246, 990, 390)
for k in 0..<lg.w*lg.h { let m = max(lg.p[k*4], lg.p[k*4+1], lg.p[k*4+2]), a = min(1, max(0, (m-58)/50)); lg.p[k*4+3] = a*255 }
put(lg, "u_logo", 1)

// ---------- Kapak (menü) ve uygulama simgesi. Bu sayfanın ölçeği 1752/1659 = K ile aynı.
let art = load("5a8b38cb")
save(cg(opaque(crop(art, 0, 740, 1659, 1673))), "menu", 0.8, jpg: true)
save(cg(opaque(crop(art, 330, 760, 850, 1280))), "icon", 1)
hareketler(); bolumler()
print("tamam")
