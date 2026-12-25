# Kararlar

Kodu okuyunca nedeni anlaşılmayan, geri dönüşü pahalı ya da prototipten ayrılan kararlar. En yenisi üstte. Eski karar silinmez, "yerine geçti" diye işaretlenir. Genel kurallar `CLAUDE.md` içindedir, burada yinelenmez.

Biçim: `## tarih: karar`, sonra **Neden**, **Sonuç** ve prototipten farksa **Prototip**.

## 2026-12-26: Mac'siz iPhone denemesi: imzasız IPA ve Sideloadly
**Neden:** Mac yok, ücretli Apple üyeliği alınmadı.
**Sonuç:** `ios.mjs derle` arm64 cihaz için imzasız IPA yapar. `ENABLE_DEBUG_DYLIB=NO` ile kod tek dosyada kalır, yeniden imzalama kolaylaşır. Apple hesabı GitHub'a hiç girmez, imza geliştiricinin bilgisayarında atılır.
**Bekleyen:** Gerçek iPhone'da denenmedi. Mağaza ve TestFlight için bu yol geçmez.

## 2026-12-26: GitHub'da derleme yalnız elle başlar ve sır taşımaz
**Neden:** Depo herkese açık; her push'ta derleme gereksiz, imza anahtarı orada durmamalı.
**Sonuç:** İşlerin yetkisi yalnız okumadır, action'lar commit özetiyle, Godot SHA-512 ile sabittir. iOS imzasız derlenir. Android her seferinde geçici anahtarla imzalanır, APK eskisinin üstüne kurulmaz.
**Ek:** iOS işi `feature/ege-development` dalına push ile de başlar; `main`'e girmeden denenebilsin diye. Dal birleşince bu tetikleyici kaldırılır.
**Bekleyen:** Üstüne kurulsun istenirse hata ayıklama anahtarı GitHub gizli değişkeni olarak verilir.

## 2026-12-26: iOS profilleri Android ile aynı adları kullanır
**Neden:** İki mağazada ve iki geliştiricide tek ad düzeni kalsın.
**Sonuç:** Kimlikler ve görünen adlar Android'dekilerle aynıdır; Apple tarafında alınabildikleri doğrulanmadı, geçicidir. Görünen ad `project.godot` içindeki `config/name.ege` ve `config/name.yigit` ile gelir, çünkü iOS profilinde ad alanı yoktur. Profildeki `TEAMIDYOK0` yer tutucudur (Godot boş bırakmaz); gerçek Team ID `.claude/yerel.json` içinden gelir. Yayın kimliği kişisel hesapla kurulmaz, o hesaba bağlanabilir. Yalnız iPhone hedeflenir; iPad'de iPhone görünümüyle açılır.
**Bekleyen:** Stüdyo adı belirlenince iki platformda birlikte değişir.

## 2026-12-26: Android paket adları
**Neden:** İki geliştiricinin deneme sürümü aynı telefonda, birbirinin kaydını silmeden durmalı.
**Sonuç:** Yayın `com.pazargunu.oyun` ("Android" profili), denemeler `com.pazargunu.oyun.ege` ve `com.pazargunu.oyun.yigit`. Telefonda ayırt edilsin diye görünen adları "Pazar Günü Ege" ve "Pazar Günü Yiğit". Ortak bir ayar üç profilde birden değiştirilir; `apk.mjs` ayrılan profili kabul etmez.
**Bekleyen:** Yayın adı geçicidir, stüdyo adı belirlenince değişecek. Play'e ilk yüklemeden sonra değiştirilemez.

## 2026-12-25: Bir birim bir dp'dir, tuval 390'a sabit değil
**Neden:** `expand` kısa ekranda her şeyi birlikte küçültüyordu: 320x568'de 48'lik düğme 32 oluyordu. Prototipte düğme aynı kalır, tahta küçülür.
**Sonuç:** Ölçeği `Gorunum.ekran_olcegi` verir (Android'de `screen_get_dpi() / 160`; `screen_get_scale` orada yuvarlanır). `project.godot` içinde `stretch` ayarı yoktur, geri konmaz. Kısa ekran ölçüleri `Gorunum.kisa(660)` ve `kisa(700)`, prototipin `max-height` kurallarıdır.
**Prototip:** Ekrana sığmayan pencereyi kaydırıyor, uzun rehber sayfasında düğmeler aşağıda kalıyordu. Oyunda pencere sığana kadar bütünüyle küçülür. 320x568 dp altındaki ekranda her şey birlikte küçülür.

## 2026-12-25: MCP, GUT ve GdUnit4 kurulmayacak (onaylandı)
**Neden:** Oyun tek sahnede `_draw` ile çizilir; MCP'lerin düğüm ve sahne araçları burada az iş görür. Var olan sınavlar bağımlılıksız koşar.
**Sonuç:** Ortak komutlar `.claude/betik/` altındadır. Kalıcı ekran sınavı yazılmaya karar verilirse bu karar yeniden açılır; ilk aday GUT.

## 2026-12-25: Godot sürümü 4.7.2 Standard
**Neden:** Proje 4.7 ile yapıldı; 4.8 proje dosyalarını yükseltebilir.
**Sonuç:** İki geliştirici de 4.7.2 kullanır. `.claude/betik/godot.mjs` 4.7 dışındaki sürümü çalıştırmaz. Yükseltme ayrı bir iş ve ayrı bir karardır.

## 2026-12-25: İnceleyen agent'lar yazamaz
**Neden:** Kendi önerisini uygulayan inceleme bağımsız değildir.
**Sonuç:** Yalnız `godot-engineer` ve `game-feel` dosya değiştirir. Ötekilerde Write ve Edit yoktur; Bash'i olanlar `.claude/betik/salt-okunur.mjs` ile sınırlıdır.

## Koddan aktarılan eski kararlar
- **Sakin modda taşlar kayar.** Prototip: birden atlıyordu, hamlenin ne yaptığı izlenmiyordu (`ekran/gorunum.gd`).
- **Kayıt kodu taşınmadı.** Prototip: tarayıcı kaydı için vardı. Telefonda kayıt kendiliğindendir, bozulursa yedekten açılır (`veri/kayit.gd`).
- **Hamle oynanırken kayıt yazılmaz.** Prototiple aynıdır: eldeki son kayıt hamleden önceki tezgâhtır (`ekran/oyun.gd` `_notification`).
