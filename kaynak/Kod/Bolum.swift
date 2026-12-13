// Bölüm 1: Uyanış. Yerleşimin tamamı burada; sayılar dünya birimi (ekran 1280x720 birim gösterir).
import Foundation

struct Bolum {
    var zeminler: [Kutu], raflar: [Kutu], hareketliler: [(Double, Double, Double, Double, Double)]
    var dusmanlar: [(Tur, Double, Double)], kapilar: [Kapi], kayitlar: [(Double, Double)], buharlar: [Buhar]
    var sozler: [(Double, String)], ipuclari: [(Double, Double, [String], String)], dekor: [(String, Double, Double, Double)]
    var kalpler: [(Double, Double)], arena: (Double, Double), son: Double, bolgeler: [(Double, String)]
    var no = 1, ad = "UYANIŞ", on = "", arenaZemin = 150.0 // on: bölümün görsel öneki (c2_, c3_)
    var bossAdi = "REAKTÖR ÜNİTESİ", bossDuyuru = "BOSS", bossSozleri = ("REAKTÖR ÜNİTESİ: “Yankın burada sona erecek.”", "REAKTÖR ÜNİTESİ: “Çekirdek serbest!”", "Reaktör aşırı yükleniyor!")
    static let hepsi = [uyanis, sehir, cekirdek]
    static func z(_ a: Double, _ b: Double, _ ust: Double) -> Kutu { Kutu(x: a, y: -400, w: b-a, h: ust+400) }
    static func raf(_ x: Double, _ ust: Double) -> Kutu { Kutu(x: x, y: ust-24, w: 235, h: 24) }

    static let uyanis: Bolum = {
        func z(_ a: Double, _ b: Double, _ ust: Double) -> Kutu { Kutu(x: a, y: -400, w: b-a, h: ust+400) }
        func raf(_ x: Double, _ ust: Double) -> Kutu { Kutu(x: x, y: ust-24, w: 235, h: 24) }
        return Bolum(
            zeminler: [z(0, 950, 150), z(950, 1250, 225), z(1250, 1700, 150), z(1880, 2900, 150), z(3700, 4900, 200),
                       z(4900, 5900, 150), z(6700, 7700, 180), z(8010, 9750, 150),
                       z(9750, 10800, 170), z(11650, 12900, 150), z(12900, 14350, 150)],
            raflar: [raf(2960, 230), raf(3300, 310), raf(6980, 320), raf(7260, 430), raf(9000, 290), raf(9230, 420), raf(10850, 250), raf(11130, 350), raf(11390, 250)],
            hareketliler: [(5930, 6440, 170, 235, 120)],
            dusmanlar: [(.robot, 1480, 150), (.robot, 2250, 150), (.s1, 2680, 150), (.drone, 3500, 480), (.robot, 4000, 200), (.s1, 4300, 200),
                        (.s1, 5300, 150), (.s2, 5560, 150), (.drone, 6500, 440), (.agir, 7250, 180), (.drone, 7500, 460),
                        (.s2, 8400, 150), (.drone, 8600, 420), (.s3, 8850, 150), (.robot, 9420, 150),
                        (.s2, 10150, 170), (.s3, 10500, 170), (.drone, 11000, 520), (.s1, 11900, 150), (.s4, 12250, 150), (.boss, 14000, 150)],
            kapilar: [Kapi(x: 4720, zemin: 200, terminalX: 4520, terminalY: 200), Kapi(x: 9640, zemin: 150, terminalX: 9345, terminalY: 420), Kapi(x: 12830, zemin: 150, terminalX: 12640, terminalY: 150)],
            kayitlar: [(160, 150), (3820, 200), (5020, 150), (6800, 180), (8130, 150), (9900, 170), (11760, 150), (12480, 150)],
            buharlar: [Buhar(x: 5450, y: 150, kayma: 0), Buhar(x: 5740, y: 150, kayma: 1.6), Buhar(x: 7560, y: 180, kayma: 0.6), Buhar(x: 8650, y: 150, kayma: 1.0), Buhar(x: 10330, y: 170, kayma: 0), Buhar(x: 10690, y: 170, kayma: 1.6)],
            sozler: [(0, "Sistem yeniden başlatılıyor... Uyan, Yankı."), (3750, "Çekirdekler seni tanıyor. Öldüğünde buraya döneceksin."), (4960, "FABRİKA KATMANI: Üretim hattı hâlâ çalışıyor."),
                     (6900, "Uyarı: ağır zırhlı birim. Çekicinin dalgasının üstünden atla."), (9800, "REAKTÖR KATMANI: Enerji, makineleri değiştiriyor."), (12050, "Nihai Öfke. Artık robot değil.")],
            ipuclari: [(330, 150, ["A", "D"], "YÜRÜ"), (820, 150, ["k_space"], "ZIPLA"), (1370, 150, ["J", "K"], "J: HIZLI VURUŞ   K: AĞIR VURUŞ"), (2420, 150, ["L"], "KILICI FIRLAT, sana geri döner"), (1960, 150, ["S"], "BLOK: tam vuruş anında basarsan karşı atak"), (3800, 200, ["M"], "ATIL (hasar almazsın)"), (4520, 200, ["E"], "ECHO PULSE: terminali çalıştır"), (9060, 150, ["E"], "Terminal yukarıda"), (7640, 180, ["k_space", "M"], "İKİSİ BİRDEN: UZAĞA ATIL"), (12640, 150, ["E"], "SON KAPI")],
            dekor: [("p_cable0", 520, 720, 1), ("p_cable1", 1500, 720, 1), ("p_danger2", 1620, 270, 0.9), ("p_cable0", 2400, 720, 1.1), ("p_caution", 2820, 265, 0.9), ("p_truss", 2100, 560, 1.2), ("p_fan", 4050, 400, 1), ("p_cable1", 4300, 720, 1.2), ("p_red", 4720, 520, 1),
                    ("p_amber", 5200, 420, 1), ("p_fan", 5350, 460, 1), ("p_danger", 5640, 320, 0.9), ("p_cable0", 5800, 720, 1), ("p_truss", 6900, 600, 1.2), ("p_amber", 7100, 560, 1), ("p_danger", 7420, 330, 0.9), ("p_fan", 8250, 430, 1), ("p_cable1", 8600, 720, 1.2), ("p_fan", 8380, 430, 1), ("p_amber", 9560, 420, 1),
                    ("p_red", 10050, 430, 1), ("p_cable0", 10400, 720, 1.2), ("p_danger2", 10600, 300, 0.9), ("p_red", 11850, 430, 1), ("p_truss", 12100, 590, 1.2), ("p_cable1", 12350, 720, 1.2), ("p_red", 12700, 430, 1), ("p_red", 13050, 500, 1), ("p_cable0", 13400, 720, 1.2), ("p_cable1", 13800, 720, 1.2), ("p_red", 14250, 500, 1)],
            kalpler: [(7377, 430), (3417, 310), (11247, 350)],
            arena: (12960, 14330), son: 14350, bolgeler: [(0, "bg0"), (4900, "bg1"), (9750, "bg2")])
    }()

    // ---- Bölüm 2: Kayıp Şehir ve Çürüyen Metropol
    static let sehir = Bolum(
        zeminler: [z(0, 1100, 150), z(1260, 2100, 180), z(2100, 2500, 260), z(2500, 3300, 180), z(4030, 5200, 220), z(5200, 6000, 150), z(6800, 7900, 180), z(8060, 9300, 150), z(9300, 10300, 190), z(11190, 12300, 150), z(12300, 13750, 150)],
        raflar: [raf(3370, 265), raf(3700, 350), raf(7080, 320), raf(7350, 430), raf(8550, 290), raf(8780, 420), raf(10360, 280), raf(10650, 370), raf(10930, 270)],
        hareketliler: [(6030, 6540, 170, 235, 130)],
        dusmanlar: [(.kristal, 850, 150), (.kristal, 1700, 180), (.nisanci, 2360, 260), (.kristal, 2800, 180), (.robot, 3080, 180), (.tesla, 3600, 520), (.s1, 4350, 220), (.nisanci, 4680, 220),
                    (.kristal, 5550, 150), (.nisanci, 5880, 150), (.tesla, 6560, 420), (.agir, 7200, 180), (.nisanci, 7720, 180), (.tesla, 7500, 560), (.kristal, 8420, 150), (.s2, 8720, 150), (.nisanci, 9080, 150),
                    (.kristal, 9700, 190), (.tesla, 9950, 430), (.s3, 10120, 190), (.tesla, 10850, 560), (.kristal, 11480, 150), (.s3, 11660, 150), (.valkyrie, 13400, 150)],
        kapilar: [Kapi(x: 5020, zemin: 220, terminalX: 4820, terminalY: 220), Kapi(x: 9190, zemin: 150, terminalX: 8895, terminalY: 420), Kapi(x: 12230, zemin: 150, terminalX: 12040, terminalY: 150)],
        kayitlar: [(160, 150), (2620, 180), (4130, 220), (5320, 150), (6900, 180), (8180, 150), (9420, 190), (11300, 150), (11880, 150)],
        buharlar: [Buhar(x: 1960, y: 180, kayma: 0), Buhar(x: 5440, y: 150, kayma: 0.8), Buhar(x: 5720, y: 150, kayma: 2.2), Buhar(x: 7560, y: 180, kayma: 0.4), Buhar(x: 8640, y: 150, kayma: 1.2), Buhar(x: 9850, y: 190, kayma: 2.0)],
        sozler: [(0, "Yüzey... Şehir yıllardır sessiz."), (1150, "Kristaller makineleri ele geçirmiş. Sıçramalarına dikkat et."), (2050, "Keskin nişancı! Kırmızı çizgi kilitlenince atıl ya da blokla."), (5250, "ESKİ METRO HATTI: Elektrik hâlâ akıyor."), (9350, "BATIK MAHALLE: Fırtına yaklaşıyor."), (11900, "Gökyüzünde bir şey var.")],
        ipuclari: [(760, 150, ["J", "K"], "KRİSTAL PARAZİT: sıçrayınca karşıla"), (1330, 180, ["S"], "Nişancının mermisini tam anında blokla: geri döner"), (3180, 180, ["L"], "Tesla uzaktan kılıçla düşer"), (4820, 220, ["E"], "Terminali çalıştır"), (7840, 180, ["k_space", "M"], "UZAĞA ATIL"), (8620, 150, ["E"], "Terminal yukarıda"), (12040, 150, ["E"], "SON KAPI")],
        dekor: [("c2_pano", 420, 145, 1.1), ("c2_lamba", 980, 145, 1.35), ("c2_moloz", 1450, 176, 0.9), ("c2_kristal", 1860, 176, 0.75), ("c2_levha", 2560, 176, 0.9), ("c2_tank", 3000, 176, 0.85), ("c2_lamba", 3230, 176, 1.35), ("c2_moloz", 4240, 216, 0.9), ("c2_pano", 4520, 216, 1.1), ("c2_kristal", 5330, 146, 0.7), ("c2_levha", 5600, 146, 0.9), ("c2_lamba", 5930, 146, 1.35),
                ("c2_tank", 7000, 176, 0.9), ("c2_uyari", 7640, 420, 0.8), ("c2_moloz", 7820, 176, 0.9), ("c2_pano", 8300, 146, 1.1), ("c2_kristal", 9020, 146, 0.8), ("c2_lamba", 9550, 186, 1.35), ("c2_moloz", 10020, 186, 0.9), ("c2_kristal", 10240, 186, 0.8), ("c2_pano", 11400, 146, 1.1), ("c2_tank", 11760, 146, 0.9), ("c2_lamba", 12480, 146, 1.35), ("c2_moloz", 13050, 146, 0.9), ("c2_lamba", 13640, 146, 1.35)],
        kalpler: [(3817, 350), (7467, 430), (10767, 370)], arena: (12360, 13730), son: 13750, bolgeler: [(0, "c2_bg0"), (5200, "c2_bg1"), (9300, "c2_bg2"), (12300, "c2_bg0")],
        no: 2, ad: "KAYIP ŞEHİR", on: "c2_", arenaZemin: 150, bossAdi: "FIRTINA MUHAFIZI VALKYRIE-X", bossDuyuru: "VALKYRIE-X",
        bossSozleri: ("VALKYRIE-X: “Gökyüzü bana ait, Yankı.”", "VALKYRIE-X: “Fırtınayı serbest bırakıyorum!”", "Kanatları parçalanıyor, son gücüyle saldırıyor!"))

    // ---- Bölüm 3: Son Yankı ve Reaktör Çekirdeği
    static let cekirdek = Bolum(
        zeminler: [z(0, 900, 150), z(1530, 2600, 200), z(2760, 3600, 150), z(4400, 5600, 180), z(5600, 6400, 240), z(7310, 8500, 180), z(8650, 9500, 230), z(10360, 11500, 180), z(11500, 13000, 180)],
        raflar: [raf(960, 240), raf(1240, 330), raf(4900, 320), raf(5130, 450), raf(6460, 330), raf(6750, 420), raf(7040, 320)],
        hareketliler: [(3630, 4140, 170, 235, 140), (9530, 10100, 235, 235, 150)],
        dusmanlar: [(.golge, 650, 150), (.parazit, 1300, 480), (.s2, 1780, 200), (.paladin, 2120, 200), (.golge, 3080, 150), (.parazit, 3450, 380), (.parazit, 4250, 420), (.paladin, 4760, 180), (.golge, 5080, 180),
                    (.s4, 5980, 240), (.golge, 6230, 240), (.parazit, 6900, 580), (.golge, 7700, 180), (.paladin, 8050, 180), (.parazit, 8300, 420), (.s4, 9050, 230), (.golge, 9350, 230), (.parazit, 10150, 470),
                    (.paladin, 10700, 180), (.golge, 10900, 180), (.omega, 12600, 180)],
        kapilar: [Kapi(x: 2480, zemin: 200, terminalX: 2300, terminalY: 200), Kapi(x: 5480, zemin: 180, terminalX: 5247, terminalY: 450), Kapi(x: 11430, zemin: 180, terminalX: 11240, terminalY: 180)],
        kayitlar: [(160, 150), (1640, 200), (2870, 150), (4500, 180), (5710, 240), (7420, 180), (8760, 230), (10460, 180), (11060, 180)],
        buharlar: [Buhar(x: 1980, y: 200, kayma: 1.0), Buhar(x: 3230, y: 150, kayma: 0), Buhar(x: 3480, y: 150, kayma: 1.6), Buhar(x: 5850, y: 240, kayma: 0.5), Buhar(x: 7620, y: 180, kayma: 0), Buhar(x: 7900, y: 180, kayma: 1.6), Buhar(x: 8920, y: 230, kayma: 1.0)],
        sozler: [(0, "Sinyalin kaynağı burada. Son yankı."), (480, "Gölgeler arkanda belirir. Arkanı kolla."), (1650, "Paladin ağır vurur: dalgasının üstünden atla."), (4450, "ÇEKİRDEK ODASI: Reaktör kalp gibi atıyor."), (7360, "DERİN KOVUK: Makineler burada nefes alıyor."), (11080, "Kapının ardında seni yaratan ses var.")],
        ipuclari: [(420, 150, ["S"], "GÖLGE arkanda belirince blokla"), (1640, 200, ["L"], "Paraziti havada kılıçla düşür"), (2300, 200, ["E"], "Yankı taşını uyandır"), (4980, 180, ["E"], "Yankı taşı yukarıda"), (8420, 180, ["k_space", "M"], "UZAĞA ATIL"), (11240, 180, ["E"], "SON KAPI")],
        dekor: [("c3_sutun", 380, 146, 1.2), ("c3_cable", 600, 720, 1.3), ("c3_kristal", 820, 146, 0.8), ("c3_sutun", 1600, 196, 1.2), ("c3_cit", 1880, 196, 0.8), ("c3_cable", 2050, 720, 1.4), ("c3_kazan", 2200, 196, 1), ("c3_kristal", 3000, 146, 0.8), ("c3_cable", 3300, 720, 1.4), ("c3_sutun", 3560, 146, 1.2),
                ("c3_kazan", 4620, 176, 1), ("c3_kristal", 5350, 176, 0.8), ("c3_cable", 5000, 720, 1.4), ("c3_cit", 6080, 236, 0.8), ("c3_sutun", 6340, 236, 1.2), ("c3_uyari", 7520, 420, 0.8), ("c3_kristal", 7780, 176, 0.9), ("c3_cable", 8000, 720, 1.4), ("c3_sutun", 8440, 176, 1.2), ("c3_kazan", 9200, 226, 1), ("c3_cable", 9100, 720, 1.4),
                ("c3_sutun", 10600, 176, 1.2), ("c3_kristal", 10980, 176, 0.9), ("c3_cable", 10800, 720, 1.4), ("c3_sutun", 11720, 176, 1.3), ("c3_kristal", 12100, 176, 0.9), ("c3_cable", 12250, 720, 1.5), ("c3_sutun", 12880, 176, 1.3)],
        kalpler: [(1357, 330), (6867, 420), (5950, 240)], arena: (11560, 12980), son: 13000, bolgeler: [(0, "c3_bg2"), (4400, "c3_bg0"), (7310, "c3_bg2"), (11500, "c3_bg1")],
        no: 3, ad: "SON YANKI", on: "c3_", arenaZemin: 180, bossAdi: "HİPER-YANKI HÜKÜMDARI OBLIVION-OMEGA", bossDuyuru: "FİNAL BOSS",
        bossSozleri: ("OBLIVION-OMEGA: “Sen benim ilk yankımsın.”", "OBLIVION-OMEGA: “Işığın bile kaçamadığı yere bak!”", "Çekirdeği çatlıyor. Bitir bu işi!"))
}
