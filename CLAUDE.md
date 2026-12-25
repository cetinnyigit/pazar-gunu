# Pazar Günü

Semt pazarı temalı match-3 roguelike mobil oyun. Hedef: Google Play ve App Store. Motor: Godot 4.7, GDScript.
Klasör düzeni ve kısayollar için `BENIOKU.md` dosyasını oku.

## Değişmez kural: prototiple birebir aynı

`prototip/` klasöründeki web oyunu doğru kabul edilen sürümdür. Bir ekran ya da davranış taşınırken ölçü, renk, süre, metin ve ses oradan okunur, tahmin edilmez.

- Ekranlar ve akış: `prototip/game.js`. Ölçü ve renkler: `prototip/index.html` içindeki stiller.
- Kurallar: `prototip/engine.js`. Efekt ve sesler: `prototip/fx.js`. Çizimler: `prototip/art*.js`. Rehber: `prototip/guide.js`.
- Prototipi açmak için `prototip/` içinde `npx serve` ya da `python -m http.server` çalıştır.
- `prototip/` klasörü değiştirilmez. Oyunda prototipten farklı bir şey yapılacaksa önce kullanıcıya sor.

## Çalışma biçimi

- Kullanıcıyla Türkçe konuş. Kod yorumları, fonksiyon ve değişken adları da Türkçedir; var olan üslubu sürdür.
- Oyuncunun gördüğü hiçbir metin koda yazılmaz. `veri/tr.json` içinde durur, `Dil.t("ui.ad")` ile okunur.
- Kurallar (`kural/`) ekranı bilmez. Ekran kuralı kendi hesaplamaz, `Motor` fonksiyonlarını çağırır.
- `ekran/oyun.gd` büyüktür. Yeni ekran oraya eklenmez, kendi dosyasını alır: `giris.gd`, `harita.gd`, `dukkan.gd`, `rehber.gd`, `defter.gd`.
- Çizimde `Cizim` araçlarını kullan (kutu, yazı, düğme, resim). Ölçüler 390 birim genişliğe göredir.
- Resim ve efektler elle yapılmaz, `arac/aktar.mjs` ile prototipten aktarılır.
- Kayıt biçimini değiştirirsen `surum` sayısını artır ve eski kaydı okumaya devam et.
- Büyük bir işe başlamadan önce kısa bir plan göster. Bir seferde bir ekran bitir.

## Her işin sonunda

`godot` yerine bilgisayardaki Godot dosyasının yolunu yaz.

    godot --headless --path . --import
    godot --headless --path . -s res://test/esitlik.gd
    godot --path . --quit-after 600

İkincisi `fark 0` yazmalı, hiçbirinde hata çıkmamalı. Kurallara dokunmadığın hâlde `fark` çıkıyorsa bir şeyi bozmuşsundur.
Ekran işlerinde oyunu açıp görüntüyü prototiple karşılaştır, sonra bitti de.

## Git

- Her iş kendi dalında yapılır, `main` her zaman çalışır durumda kalır.
- İki kişi aynı anda aynı dosyada çalışmaz. Biri `oyun.gd` üzerindeyken öteki yeni bir ekran dosyası alır.
- `.godot/` depoya girmez. `.import` ve `.uid` dosyaları girer.
- İmza anahtarı ve parola depoya konmaz.

## Sıradaki işler

1. ~~Giriş ekranı ve pazarcı seçimi, menü müziği~~ (bitti)
2. Harita: 11 bölge, 100 level, yıldız kapıları, zabıta, eski leveli tekrar oynama
3. Dükkân (şimdilik para çekmeden) ve ayarların tamamı, girişteki kayıt kodu
4. Rehber, çırak örnekleri, kombo defteri
5. Renk körü modu, büyük yazı, sakin efektler
6. Android paketi: gerçek telefonda deneme, akıcılık ölçümü, aramadan sonra sesin geri gelmesi
7. iOS paketi, sonra mağaza içi satın alma ve reklam

Harita gelene kadar bölgeler yıldız istemeden açılır ve biten güç küçük bir pencereden alınır. "Haritaya çık" doğrudan leveli açar, girişe ayarlardaki "Pazarcı değiştir" ile dönülür. Hepsi geçicidir; harita ve dükkân gelince kaldırılır.
