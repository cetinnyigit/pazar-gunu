---
name: test-game
description: Oyunu gerçekten açıp bir akışı elle dener ya da kullanıcıya denetir; değişikliğe göre deneme adımları çıkarır. Ekran, dokunma, animasyon ya da kayıt davranışı değiştiğinde ve "oyunu dene" denince kullan.
argument-hint: "[denenecek akış]"
---

Akış: $ARGUMENTS

Bu projede ekranlar için otomatik sınav **yoktur**. Bu skill kod sınavlarının üstüne elle denemeyi düzenler.

1. `godot-check` skill'ini uygula. Godot yoksa burada dur: "oyun açılamadı" de ve 3. adımdaki listeyi kullanıcıya bırak.
2. Oyunu aç: `node .claude/betik/godot.mjs bul` Godot'nun yolunu verir. O yolla, arka planda: `"<yol>" --path .` (belli boyda görmek için `--resolution 360x800`). Yalnız kendi açtığın pencereyi kapat.
   Bu, geliştiricinin kendi `user://` kaydını kullanır. Kaydı silmeyi gerektiren denemeyi önce sor.
3. Değişen dosyaya göre adımları seç, her birine beklenen sonucu yaz:

| Değişen | Dene |
|---|---|
| `kural/`, `goster` | 4'lü, L/T, 5'li, iki özel birleştirme; N ile kazan, K ile bitir |
| `giris.gd` | pazarcı kaydırma, kilitli pazarcı, yeni oyun ve devam |
| `harita.gd`, `kart_parca.gd` | baştan sona kaydırma, kapalı kapı, eski leveli tekrar, sonra asıl oyuna dönüş |
| `dukkan.gd` | yeterli ve yetersiz altın, çanta dolu (3) |
| `ayarlar.gd`, `gorunum.gd` | renk körü, büyük yazı, sakin; oyunu kapatıp açınca ayarlar duruyor mu |
| `rehber*.gd`, `defter.gd` | ilk karşılaşma turu, sayfa geçişi, bitirme; liste kaydırma |
| `kayit.gd`, `kaydet/yukle` | level ortasında kapat, aç; hamle animasyonu sürerken kapat |
| `ses.gd` | müzik geçişi, söz sırasında kısılma, kapalı ses |

4. Süreli level, zabıta leveli ve bölge sonu her kural değişikliğinde bir kez oynanır. Sağ ve sol ok level değiştirir (level ekranında, yalnız hata ayıklama derlemesinde).
5. Dar (320x568) ve uzun (430x932) pencerede bak.

Ekran görüntüsünü alacak bir aracın varsa al ve Read ile aç; yoksa kullanıcıdan iste. Görmediğin ekrana "iyi görünüyor" deme.

## Rapor
Adım → beklenen → görülen. Denenmeyenler ayrı. Bulunan hatada en az yeniden üretme adımı.
