# Pazar Günü, Godot sürümü

Godot 4.7 projesi. Prototipin giriş ekranı, level ekranı ve bütün kuralları taşındı.

## Açmak

1. Klasörü bir yere çıkar.
2. Godot'yu aç, **Import** de, bu klasördeki `project.godot` dosyasını seç.
3. İlk açılışta resimler ve sesler içe aktarılır, bitmesini bekle. Sonra F5.

## Denerken kısayollar

Yalnız editörden çalıştırınca açıktır, mağaza sürümünde kapanır.

| Tuş | Ne yapar |
|---|---|
| N | Leveli kazandırır |
| K | Hamleyi bitirir |
| Sağ, sol ok | Sonraki, önceki level |
| C | Pazarcıyı değiştirir |

## Klasörler

| Klasör | İçinde ne var |
|---|---|
| `kural/` | Oyun kuralları (`motor.gd`) ve 100 level (`leveller.gd`). Ekrandan bağımsız. |
| `ekran/` | Giriş ekranı (`giris.gd`), level ekranı (`oyun.gd`), çizim araçları (`cizim.gd`), parçacık ve kombo sözü (`efekt.gd`) |
| `veri/` | Türkçe metinler, çırak yazıları, ürün renkleri |
| `ses/` | Efektler, pazarcı sesleri, şehir müzikleri |
| `test/` | Kuralların prototiple aynı olduğunu denetleyen sınav |
| `arac/` | Çizim, ses ve levelleri prototipten yeniden aktaran betikler |

## Var olanlar

- 100 level, 6 şehrin ürünleri, 40 çırak, 27 gizli kombo, 8 pazarcının özelliği
- Zincir gösterisi, özel ürünler, engeller, 5 hedef türü, süreli level, zabıta kuralları
- Açılış kartı, çırak seçimi, yeni yolculukta ekip seçimi, 3 can, +5 hamle, 4 güç
- Giriş ekranı, pazarcı seçimi ve şehre göre menü müziği
- Kendiliğinden kayıt

## Henüz olmayanlar

Harita ve yıldız kapıları, eski level tekrarı, dükkân, kayıt kodu, rehber ve çırak örnekleri, kombo defteri, renk körü modu ve öteki görünüm ayarları. Harita gelene kadar bölgeler yıldız istemeden sırayla açılır, gücü biten düğmeye basınca küçük bir satın alma penceresi çıkar. Girişteki "Haritaya çık" doğrudan leveli açar, girişe ayarlardaki "Pazarcı değiştir" ile dönülür.

## Kuralların sınavı

    godot --headless --path . --import
    godot --headless --path . -s res://test/esitlik.gd

Sonunda `fark 0` yazmalı. Level verisi ya da prototipin kuralları değişirse beklenen sonuçlar `node test/uret.js <engine.js> 1` ile yeniden üretilir.

## İnce ayar

Yazı çerçeveleri prototipten kalın ya da ince görünürse `ekran/cizim.gd` içindeki `KONTUR` sayısını değiştir.

Dışa aktarırken (Export) kaynaklar sekmesindeki süzgece `*.json` ekle, yoksa metinler pakete girmeyebilir.
