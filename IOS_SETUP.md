# iPhone'a kurmak

Ücretsiz Apple hesabıyla oyunu kendi iPhone'una kurma adımları. İki yol var: **Mac olmadan** (GitHub Actions ve Sideloadly) ya da **Mac ile** (Xcode).

**İki yol da henüz gerçek iPhone'da denenmedi.** Godot 4.7.2 kaynağına, Apple ve Sideloadly belgelerine göre yazıldı. İlk deneyen kişi yanlışı burada düzeltsin.

## Mac olmadan: GitHub Actions ve Sideloadly
GitHub'ın Mac'i oyunu imzasız derler, Windows'taki Sideloadly senin Apple hesabınla imzalayıp telefona kurar.

### Bir kez
1. Windows'a [Sideloadly](https://sideloadly.io/) kur. iTunes ve iCloud'un **Apple'ın sitesindeki** sürümlerini ister; Microsoft Store'dan kurulu olanlar varsa önce onları kaldır.
2. iPhone'u kabloyla bağla, telefonda **Bu bilgisayara güven** de.

### Her sürümde
1. GitHub'da **Actions > iOS deneme IPA'sı > Run workflow**, dalı ve kişiyi seç (`BENIOKU.md` "GitHub'da derlemek").
2. Bitince **Artifacts** bölümünden `pazar-gunu-0.1.0-ege-unsigned.ipa` dosyasını indir. Dosya olduğu gibi iner; `.zip` olarak inerse içinden `.ipa` dosyasını çıkar.
3. Sideloadly'de iPhone'unu seç, IPA'yı pencereye sürükle, Apple hesabını yaz, **Start** de.
4. iOS 16 ve üstünde **Ayarlar > Gizlilik ve Güvenlik > Geliştirici Modu**'nu aç, telefon yeniden başlar.
5. "Untrusted Developer" uyarısı çıkarsa **Ayarlar > Genel > VPN ve Cihaz Yönetimi** içinde hesabına dokun, **Güven** de.
6. "Telefonda bakılacaklar" listesini dene.

### Bilinmesi gerekenler
- **7 günde bir yenilenir.** Uygulamayı silmeden, aynı Apple hesabıyla üstüne kur; kaydın böyle korunması beklenir, denenmedi.
- **Kimlik değişir.** Sideloadly ücretsiz hesapta `com.pazargunu.oyun.ege` yerine kendi ürettiği benzersiz bir kimlik kullanır. Mac'te Xcode ile kurulan sürüm bu yüzden ayrı bir uygulama sayılır, kaydı taşınmaz.
- **Apple parolası:** Sideloadly Apple'ın değil, kapalı kaynaklı bir üçüncü taraf programıdır ve parolanı ister. Kendi sitesinde yalnız Apple'a gönderildiğini söyler; bunu doğrulamadık. Asıl hesabın yerine deneme için ayrı bir Apple hesabı açmanı öneririz.
- Sideloadly "herhangi bir IPA" der, imzasız olanı açıkça anmaz. IPA'nın buna uygunluğunu `ios.mjs` denetler: tek mimari (arm64), gerçek iPhone hedefi, şifresiz, eklentisiz, imza kaydına yer var. Asıl kanıt ilk kurulumdur.

## Ne nerede yapılır

| İş | Windows | Mac |
|---|---|---|
| Xcode projesini üretmek ve denetlemek (`ios.mjs`) | Evet | Evet |
| İmzasız IPA almak (`ios.mjs derle`) | Hayır, GitHub Actions'ta | Evet |
| İmzalamak, telefona kurmak | Evet, Sideloadly ile | Evet, Xcode ile |

## Ücretsiz hesabın sınırları
İki yolda da geçerlidir. Xcode bu hesabı "Personal Team" diye gösterir.
- Kurulan uygulama **7 gün** çalışır, sonra yeniden kurulur. Üstüne kurunca kayıt silinmez; uygulamayı silersen kayıt da gider.
- En çok 3 cihaz, cihaz başına 3 uygulama, 10 App ID. App ID ve cihaz kayıtları da 7 günde düşer.
- TestFlight, App Store ve uygulama içi satın alma yoktur. Onlar için Apple Developer Program gerekir (yılda 99 USD).

# Mac ile

## 1. Mac'i hazırla (bir kez)
1. App Store'dan **Xcode**'u kur, bir kez aç, iOS bileşenini indirmesine izin ver.
2. **Node.js** ile **Godot 4.7.2 Standard** kur. Godot'yu Uygulamalar klasörüne koy.
3. Godot'da **Editor > Manage Export Templates** ile 4.7.2 kalıplarını indir.
4. Depoyu klonla, `.claude/yerel.json` dosyasını oluştur (depoya girmez): `{"gelistirici": "ege"}` ya da `"yigit"`.
5. **Xcode > Settings > Accounts** içinde Apple hesabınla gir. Parolanı yalnız Xcode'a yaz, hiçbir dosyaya ya da betiğe yazma.

## 2. Projeyi üret
    node .claude/betik/ios.mjs

Sonunda `SONUÇ: GEÇTİ` ve projenin yolu yazar: deponun yanındaki `pazar-gunu-cikti/ios-ege/PazarGunu.xcodeproj`. Oyun her değiştiğinde yeniden üretilir; Xcode'da elle yaptığın değişiklik o zaman silinir.

## 3. iPhone'a kur
1. iPhone'u kabloyla bağla, telefonda **Bu bilgisayara güven** de.
2. `PazarGunu.xcodeproj` dosyasını Xcode'da aç. Solda projeye, sonra **Signing & Capabilities** sekmesine gir.
3. **Automatically manage signing** açık kalsın, **Team** olarak kendi adının yanındaki "Personal Team"i seç.
4. Telefonda **Ayarlar > Gizlilik ve Güvenlik > Geliştirici Modu**'nu aç, telefon yeniden başlar. Seçenek, telefon Mac'e bağlanınca görünür.
5. Xcode'un üstünde iPhone'unu seç, **Run** (▶) de.
6. "Untrusted Developer" uyarısı çıkarsa telefonda **Ayarlar > Genel > VPN ve Cihaz Yönetimi** içinde hesabına dokun, **Güven** de, yeniden aç.

## 4. Komutla derlemek (isteğe bağlı)
İlk kurulum Xcode'dan yapıldıktan sonra Team ID'yi `yerel.json` içine ekle: `{"gelistirici": "ege", "apple_team": "ABCDE12345"}`. Xcode her üretimde takımı yeniden sormaz.

Team ID'yi bulmak için (çıktıdaki `OU` değeri):

    security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject

Sonra:

    node .claude/betik/ios.mjs cihaz     imzalı uygulama; telefona kurma komutunu da yazar
    node .claude/betik/ios.mjs derle     imzasız IPA; Sideloadly ile kurulur

## Sorun çıkarsa
- **Bundle identifier kullanılamıyor:** Ad Apple'da başka bir hesaptadır. `export_presets.cfg` içindeki adı değiştirmeden önce ikiniz konuşun. Üç ad da Apple tarafında doğrulanana kadar geçicidir.
- **`com.pazargunu.oyun` ile kurma:** Yayın adıdır. Kişisel hesap onu kendine bağlayabilir; `ios.mjs cihaz yayin` bu yüzden çalışmaz.
- **Uygulama açılmıyor, 7 gün geçti:** 2. ve 3. adımı yinele.
- **xcodebuild bulunamadı:** `sudo xcode-select -s /Applications/Xcode.app`

## Telefonda bakılacaklar
1. Üst panel çentiğin ya da Dynamic Island'ın altında mı, alt düğmeler çubuğa değiyor mu?
2. Alttan yukarı kaydırınca oyun yanlışlıkla kapanıyor mu?
3. Ses: sessiz anahtarı kapalıyken ve açıkken (sessizde susması beklenir). Arama gelince ve ana ekrandan dönünce ses geri geliyor mu?
4. Titreşim: hamle, zincir, ayarlardaki aç kapa.
5. Level ortasında ana ekrana geç, uygulamayı kapat, aç: tezgâh duruyor mu?
6. Açılışta düz mavi zemin görünmeli, Godot simgesi çıkmamalı.
7. Zincir gösterisi ve harita kaydırma akıcı mı, telefon ısınıyor mu?

## Bulutta derlemenin maliyeti
Fiyatlar 26 Aralık 2026'da resmi sayfalardan okundu. GitHub için imzasız derleme işi hazırdır (`.github/workflows/ios-build.yml`), **henüz hiç çalıştırılmadı**; nasıl başlatılacağı `BENIOKU.md` "GitHub'da derlemek" bölümündedir. Codemagic kurulmadı.

| | GitHub Actions | Codemagic |
|---|---|---|
| Ücretsiz | Herkese açık depoda sınırsız. Özel depoda ayda 12 USD'lik kullanım, macOS'ta yaklaşık 193 dakika | Kişisel hesapta ayda 250 dakika (M2). Takım hesabında yok |
| Sonrası | Dakikası 0,062 USD. Ödeme yöntemi yoksa durur, borç yazmaz | Dakikası 0,095 USD, faturalama açılırsa |
| İmzasız derleme | Apple hesabı istemez | Apple hesabı istemez |
| İmzalı derleme | Sertifika (.p12), parolası ve provisioning profile gizli değişken olarak verilir | Apple Developer Program üyeliği ister; App Store Connect anahtarı önerilir |

- İmzasız IPA olduğu gibi kurulmaz, Sideloadly gibi bir araçla yeniden imzalanır.
- Ücretsiz hesabın imzası Xcode'da oturum açılarak alınır ve 7 gün sürer, bulutta kullanışlı değildir. Başkalarına dağıtmanın düzgün yolu Apple Developer Program ve TestFlight'tır.

Kaynaklar: [Actions fiyatları](https://docs.github.com/en/billing/reference/actions-runner-pricing), [Actions kotası](https://docs.github.com/en/billing/concepts/product-billing/github-actions), [Codemagic fiyatları](https://docs.codemagic.io/billing/pricing/), [Codemagic imzalama](https://docs.codemagic.io/yaml-code-signing/signing-ios/), [Apple üyelik karşılaştırması](https://developer.apple.com/support/compare-memberships/), [Sideloadly SSS](https://sideloadly.io/faq.html), [Geliştirici Modu](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).

## Depoya girmeyenler
Apple parolası, Team ID, sertifika (`.cer`, `.p12`), özel anahtar (`.p8`), provisioning profile ve derleme çıktıları. `.gitignore` bunları tutar, `denetim.mjs` yanlışlıkla eklenirse hata verir.
