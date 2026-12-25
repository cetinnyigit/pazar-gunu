# Pazar Günü, Godot sürümü

Godot 4.7 projesi. Prototipin giriş ekranı, haritası, level ekranı ve bütün kuralları taşındı.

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
| `ekran/` | Giriş ekranı (`giris.gd`), harita (`harita.gd`, kartları `kart_parca.gd`), level ekranı (`oyun.gd`), dükkân (`dukkan.gd`), ayarlar (`ayarlar.gd`), renk körü modu, büyük yazı ve sakin efektler (`gorunum.gd`), rehber ve çırak örnekleri (`rehber.gd`, kendi kendine oynayan tezgâhı `rehber_sahne.gd`), kombo defteri (`defter.gd`), çizim araçları (`cizim.gd`), buz tutmuş kare (`buz.gd`), parçacık ve kombo sözü (`efekt.gd`) |
| `veri/` | Kaydın yazılıp okunması, Türkçe metinler, haritadaki yerler, çırak yazıları, ürün renkleri |
| `ses/` | Efektler, pazarcı sesleri, şehir müzikleri |
| `test/` | Kuralların prototiple aynı olduğunu denetleyen sınav |
| `ios/` | iPhone ikonu ve boş açılış resmi; yalnız iOS paketine girer (kurulum: `IOS_SETUP.md`) |
| `arac/` | Çizim, ses ve levelleri prototipten yeniden aktaran betikler |

## Var olanlar

- 100 level, 6 şehrin ürünleri, 40 çırak, 27 gizli kombo, 8 pazarcının özelliği
- Zincir gösterisi, özel ürünler, engeller, 5 hedef türü, süreli level, zabıta kuralları
- Açılış kartı, çırak seçimi (dokunarak ya da sürükleyerek; ilk seferlerde bir el gösterir), yeni yolculukta ekip seçimi, 3 can, +5 hamle, 4 güç
- Harita: 11 bölge, yıldız kapıları, level kartı, eski leveli tekrar oynama
- Giriş ekranı, pazarcı seçimi ve şehre göre menü müziği
- Dükkân (güçler oyun içi altınla), ayarlar, Android geri tuşu
- Rehber (29 sayfa), ilk karşılaşmada çıkan tanıtım turları, 40 çırağın canlı örneği, kombo defteri
- Kendiliğinden kayıt; dosya bozulursa yedekten açılır

## Henüz olmayanlar

Altın paketleri ve gerçek satın alma, bulut kaydı.

## Kuralların sınavı

    godot --headless --path . --import
    godot --headless --path . -s res://test/esitlik.gd
    godot --headless --path . -s res://test/kayit.gd

Sonunda `fark 0` yazmalı. Level verisi ya da prototipin kuralları değişirse beklenen sonuçlar `node test/uret.js <engine.js> 1` ile yeniden üretilir.

## GitHub'da derlemek

İki iş elle başlatılır. iOS işi `feature/ege-development` dalına her push'ta da çalışır (kişi `ege`); başka hiçbir şey kendiliğinden çalışmaz:

| İş | Ne verir |
|---|---|
| **iOS deneme IPA'sı** (`ios-build.yml`) | İmzasız IPA ve günlükler. Windows'ta Sideloadly ile imzalanıp kurulur (`IOS_SETUP.md`) |
| **Android deneme APK'sı** (`android-build.yml`) | Seçilen kişinin hata ayıklama APK'sı ve günlükler |

1. GitHub'da **Actions** sekmesinde soldan işi seç, **Run workflow** de.
2. **Use workflow from** içinde derlenecek dalı, **Kimin sürümü** içinde kişiyi seç.
3. Bitince çalıştırma sayfasının altındaki **Artifacts** bölümünden indir. Dosyalar 7 gün durur.

**Önce `main`:** GitHub, "Run workflow" düğmesini yalnız iş dosyası varsayılan dalda (`main`) duruyorsa gösterir. Dosyalar bir kez `main`'e girdikten sonra başka dal da seçilebilir; o zaman seçilen daldaki sürüm çalışır, o dalda da aynı dosya ve betikler bulunmalıdır.

- Depo herkese açıkken standart makineler ücretsizdir, ama GitHub'a giren herkes APK'yı ve günlükleri indirebilir (IPA için de geçerli). Depo özel yapılırsa dakikalar depo sahibinin kotasından düşer.
- İmza anahtarı depoda yoktur, her çalıştırmada geçici bir tane üretilir. GitHub'dan inen APK, bilgisayarda alınanın ya da bir önceki indirilenin üstüne kurulmaz; eskisi kaldırılır ve **o sürümün kaydı silinir**.
- Oyun ekran açılmadan denenir; görüntü, ses ve dokunma sınanmaz.
- Godot sürümü `.github/godot-kur.sh` içindedir.

## İnce ayar

Yazı çerçeveleri prototipten kalın ya da ince görünürse `ekran/cizim.gd` içindeki `KONTUR` sayısını değiştir.

Dışa aktarırken (Export) kaynaklar sekmesindeki süzgece `*.json` ekle, yoksa metinler pakete girmeyebilir.
