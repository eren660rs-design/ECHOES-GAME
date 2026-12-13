# ECHOES

Üç bölümlük 2D aksiyon-platform oyunu. Uyan Yankı, makineleri aş, üç bossu devir.

![Ana menü](indir/ekran/menu.jpg)

## İndir

### [⬇ ECHOES'i indir (M çipli Mac, 24 MB)](https://github.com/eren660rs-design/ECHOES-GAME/raw/main/indir/ECHOES-macOS-M.zip)

**Gereken:** Apple Silicon (M1 ve sonrası) işlemcili Mac, macOS 13 veya üstü. Intel Mac ve Windows desteklenmiyor.

1. İndirdiğin zip'i aç ve `ECHOES.app` dosyasına çift tıkla.
2. Oyun Apple tarafından onaylı olmadığı için Mac ilk açılışta engelleyebilir. Uyarıyı kapat, **Sistem Ayarları → Gizlilik ve Güvenlik** bölümüne git ve **Yine de Aç** düğmesine bas.

## Tuşlar

| Tuş | Hareket |
|---|---|
| A / D | Yürü |
| SPACE veya W | Zıpla |
| J | Hızlı vuruş (basılı tut: kombo) |
| K | Ağır vuruş |
| L | Kılıç fırlat, sana geri döner |
| M | Atıl (hasar almazsın) |
| SPACE + M | Uzağa atıl |
| S | Blok; tam vuruş anında karşı atak |
| E | Echo Pulse: sersemletir, kapıları açar |
| ESC | Duraklat |

Ok tuşları ve fareyle de oynanır.

## Bölümler

| Bölüm | Boss |
|---|---|
| 1. Uyanış | Reaktör Ünitesi |
| 2. Kayıp Şehir | Fırtına Muhafızı Valkyrie-X |
| 3. Son Yankı | Hiper-Yankı Hükümdarı Oblivion-Omega |

![Valkyrie-X](indir/ekran/valkyrie.jpg)
![Oblivion-Omega](indir/ekran/omega.jpg)

## Koddan derleme

Swift ve SpriteKit ile yazıldı. Xcode komut satırı araçları yeterli:

```bash
cd kaynak && ./derle.sh
```

Tasarım notları: [kaynak/TASARIM.md](kaynak/TASARIM.md)
