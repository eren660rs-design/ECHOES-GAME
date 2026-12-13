# ECHOES – Bölüm 1: Uyanış (tasarım, 2026-12-13)

**Amaç:** Art Bible'daki çizimlerle, MacBook'u yormadan (az RAM/CPU) çevrimdışı oynanan 2D aksiyon-platform oyunu.

**Yaklaşım:** Swift + SpriteKit (seçilen; macOS'un parçası, motor taşımaz). Elenenler: Godot (belgede geçiyor, kurulum + daha büyük çalışma zamanı), tarayıcı/Electron (en ağır).

**Kapsam:** tek bölüm, 3 bölge (mağara / fabrika / reaktör), kılıç, atılma, Echo Pulse, robot + drone + ağır zırhlı + 4 evrim seviyesi, Reaktör Ünitesi boss, kayıt noktaları, ana menü / ayarlar / duraklatma.
**Kapsam dışı:** Windows, çevrimiçi.

**Hedefler:** < 150 MB bellek, 60 FPS sınırı, arka planda tamamen durma.

**Yapı**
- `Araclar/VarlikHazirla.swift`: görsel sayfalarından şeffaf sprite keser -> `Varliklar/`
- `Kod/Oyun.swift`: saf oyun mantığı (SpriteKit'siz, sabit 60 adım/sn, test edilebilir)
- `Kod/Bolum.swift`: bölüm yerleşimi
- `Kod/Sahne.swift`, `Arayuz.swift`, `Ses.swift`, `main.swift`: çizim, menü, ses, pencere
- `Test/`: mantık testleri + bölümü baştan sona oynayan bot
- `derle.sh`: `ECHOES.app` üretir

## Güncelleme (aynı gün): savunma seti, saldırı kareleri, boss seti
- Blok (basılı tut, enerji harcar), parry (ilk 0,22 sn) + otomatik karşı atak, mermi geri savurma
- Düşmanlar: S1 ateş, S2 saplama, S3 sıçrama / döner darbe / plazma
- Boss: giriş, Faz 1 fiziksel, Faz 2 reaktör (%50), öfke (%20), kalkan, yenilgi
- Tuşlar: aşağıdaki güncellemeye bak. Varsayılan zorluk: kolay (hasar x0,6)
- Sesler geçici; kullanıcıyla birlikte seçilecek

## Güncelleme: yeni tuşlar, kılıç fırlatma, canavar hareket sayfaları
- Tuşlar: A D yürü, SPACE / W zıpla, J hızlı vuruş (basılı tut: kombo), K ağır vuruş, L kılıç fırlat, M atıl, SPACE + M uzağa atıl, S blok / parry, E Echo Pulse. Yedek: ok + Z X C V B, fare
- Kılıç fırlatma: bumerang; giderken 28, dönerken 18 hasar, öndeki düşmana yönelir, mermileri düşürür. Havadayken L / J / K geri çağırır
- Canavarlar: `oyun görselleri/hareketler/` sayfalarından yürüme / saldırı / ölme (5'er kare, `d_*`). S4'ün sayfası yok, eski çizimle kalır
- Davranış: devriyede durup bakınma, vuruştan sonra geri adım, yere yığılarak ölme
- Yalnız bu kareleri yeniden kesmek: `VarlikHazirla <görseller> Varliklar --yalniz-hareket`
- Ana menü sol üst: `Kod/HareketKosesi.swift`, 9 hareketi tuşuyla sırayla canlandırır

## Güncelleme: Bölüm 2 ve 3
- Kaynak: `2. SEVİYE/`, `3. SEVİYE/` (kopyası `oyun görselleri/hareketler/b2_*, b3_*`). Kesim: `VarlikHazirla ... --yalniz-bolum` -> `c2_* c3_*` çevre, `q_*` düşman / boss
- Bölüm 2 Kayıp Şehir: kristal parazit (atılır, kristal atar), keskin nişancı (lazer nişan, hızlı mermi; parry geri yollar), tesla nöbetçisi (kısa menzil şimşek). Boss Valkyrie-X: mızrak, hücum, yıldırım sütunları, hortum, patlama
- Bölüm 3 Son Yankı: paladin (ağır, dalga), reaktör paraziti (yatay ışın), gölge (arkana ışınlanır). Boss Oblivion-Omega: çift kılıç, ışınlanma, ışın, kara delik (Echo söndürür), plazma
- Yeni bosslar Echo ile sersemledikten sonra 7 sn bağışıktır
- Menü: BÖLÜMLER (üçü de açık). Bölüm bitince SONRAKİ BÖLÜM. Kayıt: `bolum` + `kayit`
- Görünen kare: `--demo <klasör> [kayıt] [saniye] [bölüm]`

## Güncelleme: boss zorluğu ve arka planlar
- Boss canı 1600 / 2000 / 2250; daha kısa bekleme, art arda hamle, Echo sersemletmesinden sonra 8 sn bağışıklık. Boss dövüşünde kolay mod hasarı en az x0,9. Faz değişince kalp düşer
- Ölçüm (20 dövüş, bloksuz bot, normal): ortalama 2 / 3 / 8 ölüm; blok-parry yapan bot neredeyse hiç ölmez. Önceki ayarda 0 / 0 / 0,25 idi
- Bölüm 2-3 arka planları `Araclar/arkaplan.sh` ile üretilir (JPEG blok temizliği). Bölge geçişi kısa kararmayla, resimler bölüm başında yüklenir
