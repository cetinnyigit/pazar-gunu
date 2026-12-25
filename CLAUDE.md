# Pazar Günü

Semt pazarı temalı match-3 roguelike mobil oyun. Hedef: Google Play ve App Store. Motor: Godot 4.7, GDScript.
Klasör düzeni ve kısayollar için `BENIOKU.md` dosyasını oku.

## Değişmez kural: prototiple birebir aynı

`prototip/` klasöründeki web oyunu doğru kabul edilen sürümdür. Bir ekran ya da davranış taşınırken ölçü, renk, süre, metin ve ses oradan okunur, tahmin edilmez.

- Ekranlar ve akış: `prototip/game.js`. Ölçü ve renkler: `prototip/index.html` içindeki stiller.
- Kurallar: `prototip/engine.js`. Efekt ve sesler: `prototip/fx.js`. Çizimler: `prototip/art*.js`. Rehber: `prototip/guide.js`.
- Prototipi açmak için `prototip/` içinde `npx serve` ya da `python -m http.server` çalıştır.
- Oyun Google Play ve App Store için yapılıyor. Prototipte yalnız tarayıcı için olan şeyler (kayıt kodu gibi) taşınmaz, telefondaki doğrusu yapılır. Farkı önce kullanıcıya söyle.
- `prototip/` klasörü değiştirilmez. Oyunda prototipten farklı bir şey yapılacaksa önce kullanıcıya sor.

## Çalışma biçimi

- Kullanıcıyla Türkçe konuş. Kod yorumları, fonksiyon ve değişken adları da Türkçedir; var olan üslubu sürdür.
- Oyuncunun gördüğü hiçbir metin koda yazılmaz. `veri/tr.json` içinde durur, `Dil.t("ui.ad")` ile okunur. O dosya prototipten aktarılır; yalnız bu oyunda olan yazılar `veri/tr_ek.json` içine girer.
- Kurallar (`kural/`) ekranı bilmez. Ekran kuralı kendi hesaplamaz, `Motor` fonksiyonlarını çağırır.
- `ekran/oyun.gd` büyüktür. Yeni ekran oraya eklenmez, kendi dosyasını alır: `giris.gd`, `harita.gd`, `dukkan.gd`, `ayarlar.gd`, `rehber.gd`, `defter.gd`.
- Yeni bir yazı ya da hareket eklerken `ekran/gorunum.gd` dosyasına uy: yazı boyunu `Gorunum.boy(olağan, büyük)` ile ver, yinelenen hareketi `Gorunum.sakin` açıkken durdur.
- Çizimde `Cizim` araçlarını kullan (kutu, yazı, düğme, resim). Bir birim prototipteki bir piksel, telefonda bir dp'dir; genişlik telefona göre değişir (`Gorunum.ekran_olcegi`).
- Resim ve efektler elle yapılmaz, `arac/aktar.mjs` ile prototipten aktarılır.
- Kayıt `veri/kayit.gd` üzerinden yazılır ve okunur, dosyaya doğrudan yazılmaz. Biçimini değiştirirsen oradaki `SURUM` sayısını artır ve eski kaydı okumaya devam et.
- Büyük bir işe başlamadan önce kısa bir plan göster. Bir seferde bir ekran bitir.

## Her işin sonunda

`godot` yerine bilgisayardaki Godot dosyasının yolunu yaz.

    godot --headless --path . --import
    godot --headless --path . -s res://test/esitlik.gd
    godot --headless --path . -s res://test/kayit.gd
    godot --path . --quit-after 600

İkincisi `fark 0`, üçüncüsü `hata 0` yazmalı, hiçbirinde hata çıkmamalı. Kurallara dokunmadığın hâlde `fark` çıkıyorsa bir şeyi bozmuşsundur.
Ekran işlerinde oyunu açıp görüntüyü prototiple karşılaştır, sonra bitti de.

## Git

- Her iş kendi dalında yapılır, `main` her zaman çalışır durumda kalır.
- İki kişi aynı anda aynı dosyada çalışmaz. Biri `oyun.gd` üzerindeyken öteki yeni bir ekran dosyası alır.
- `.godot/` depoya girmez. `.import` ve `.uid` dosyaları girer.
- İmza anahtarı ve parola depoya konmaz.

## Sıradaki işler

1. ~~Giriş ekranı ve pazarcı seçimi, menü müziği~~ (bitti)
2. ~~Harita: 11 bölge, 100 level, yıldız kapıları, zabıta, eski leveli tekrar oynama~~ (bitti)
3. ~~Sağlam kayıt, dükkân (altın paketleri 7. işe kadar gizli), ayarlar, Android geri tuşu~~ (bitti)
4. ~~Rehber, çırak örnekleri, kombo defteri~~ (bitti)
5. ~~Renk körü modu, büyük yazı, sakin efektler~~ (bitti)
6. Android paketi: gerçek telefonda deneme, akıcılık ölçümü, aramadan sonra sesin geri gelmesi, titreşim izni, telefonun kendi yedeği (Google), telefonun "hareketi azalt" ayarı (Godot bunu telefonda bildirmeyebilir)
7. iOS paketi, bulut kaydı (Play Games ve iCloud), sonra mağaza içi satın alma ve reklam, gizlilik politikası bağlantısı

Altın paketleri gerçek satın alma bağlanana kadar gösterilmez; fiyatı mağaza verir, koda yazılmaz. Oyun parası herkeste altındır, dil düğmesi ikinci dille birlikte gelir.

## Oturum başı ve yardımcılar

- İşe başlarken `HANDOFF.md` (şu anki durum, kim hangi dosyada), prototipten ayrılırken `DECISIONS.md` okunur. İş bırakılırken ikisi güncellenir.
- "Her işin sonunda" listesindeki sınavları `node .claude/betik/godot.mjs hepsi` tek seferde koşar, Godot'yu kendisi bulur. Çıkış kodu 3 "Godot yok" demektir, geçti sayılmaz. Godot'suz denetim: `.claude/betik/esitlik.mjs` ve `denetim.mjs`.
- Skill'ler `.claude/skills/`, agent'lar `.claude/agents/` altındadır ve depoyla paylaşılır. Kişisel ayar `.claude/settings.local.json` içine yazılır.
- Agent varsayılan değildir. Bağlamı zaten elinde olan ya da birkaç dosyada biten işi kendin yap. İş bir agent'ın tanımına açıkça uyuyorsa ona ver; bir işte en çok iki agent, yazanlardan (`godot-engineer`, `game-feel`) aynı anda yalnız biri.
- Agent'ın bulgusu iddiadır: kullanıcıya aktarmadan önce kaynağından doğrula.
