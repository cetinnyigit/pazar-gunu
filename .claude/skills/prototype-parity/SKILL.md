---
name: prototype-parity
description: Godot sürümünün web prototipiyle aynı olduğunu denetler; kural, veri, metin, ölçü, renk, süre ve ses. Ekran ya da kural taşındığında, esitlik.gd fark verdiğinde ve "prototiple aynı mı" denince kullan.
argument-hint: "[ekran ya da kural adı]"
---

Konu: $ARGUMENTS

## 1. Kendiliğinden denetlenen
    node .claude/betik/esitlik.mjs          # Godot'suz: beklenen sonuç, level, sabit, metin, ses kopyaları
    node .claude/betik/godot.mjs esitlik    # Godot'lu: motor.gd aynı oyunları aynı sonuçla oynuyor mu

İlki GDScript çalıştırmaz. İkincisi 3 ile çıkarsa kural eşliği **doğrulanmadı** yaz.

## 2. Kural farkı çıkarsa
Çıktıdaki ilk `FARK bölge B kim satır S` satırından başla; sonrakiler onun sonucu olabilir. `Senaryo.ozet` sırasıyla hangi alanın ayrıldığını bul, `engine.js` ve `motor.gd` karşılığını yan yana oku. Sık nedenler: `ri()` çağrı sayısı ya da sırası, tam sayı bölmesi, paylaşılan dizi, JS'de yanlış sayılan 0.
`beklenen.json` yalnız prototip kullanıcı kararıyla değiştiyse üretilir: `node test/uret.js prototip/engine.js 1`. Bu 88 oyun yazar; depodaki dosyada 30 vardır.

## 3. Ekran karşılaştırması (elle)
Prototipi aç: `python -m http.server 8123 --bind 127.0.0.1 --directory prototip` (arka planda), adres `http://127.0.0.1:8123`. İş bitince yalnız bu sunucuyu durdur.
Aynı ekranı 390x844 boyda iki tarafta aç ve şunları yaz:

| Ne | Prototipte nerede | Oyunda nerede |
|---|---|---|
| Ölçü, renk, köşe, gölge | `index.html` stilleri | `Cizim.kutu`, `olc()`, ekran dosyası |
| Metin ve sıra | `lang/tr.json`, `game.js` | `Dil.t` anahtarı |
| Süre ve eğri | `transition`, `animation`, `wait(ms)` | `oynat(..., sure, egri)`, saniye |
| Ses ve parçacık | `Fx.sfx.*`, `Fx.burst` | `Ses.cal`, `Efekt.*` |
| Büyük yazı, sakin | `.big`, `.calm` | `Gorunum` |

Fark bulunca önce `DECISIONS.md` içinde kasıtlı mı diye bak. Yalnız tarayıcıya özgü şeyler (kayıt kodu, `localStorage`) fark sayılmaz.

## Rapor
Doğrulanan, farklı (iki taraftaki değer, dosya:satır), kasıtlı, bakılmayan. Görüntüye bakılmadıysa açıkça söyle.
