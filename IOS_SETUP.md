# iPhone'a kurmak

Ücretsiz Apple hesabıyla oyunu kendi iPhone'una kurma adımları. **Bu adımlar henüz bir Mac'te ve gerçek iPhone'da denenmedi**; Godot 4.7.2 kaynağına ve Apple belgelerine göre yazıldı. İlk deneyen kişi yanlışı burada düzeltsin.

## Ne nerede yapılır

| İş | Windows | Mac |
|---|---|---|
| Xcode projesini üretmek ve denetlemek (`ios.mjs`) | Evet | Evet |
| Derlemek, imzalamak, telefona kurmak | Hayır | Evet, Xcode ile |

## Ücretsiz hesabın sınırları
Xcode bu hesabı "Personal Team" diye gösterir.
- Kurulan uygulama **7 gün** çalışır, sonra yeniden kurulur. Üstüne kurunca kayıt silinmez; uygulamayı silersen kayıt da gider.
- En çok 3 cihaz, cihaz başına 3 uygulama, 10 App ID. App ID ve cihaz kayıtları da 7 günde düşer.
- TestFlight, App Store ve uygulama içi satın alma yoktur. Onlar için Apple Developer Program gerekir (yılda 99 USD).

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
    node .claude/betik/ios.mjs derle     imzasız; yalnız derlenip derlenmediğini gösterir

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

## Mac yoksa
Fiyatlar 26 Aralık 2026'da resmi sayfalardan okundu. GitHub için imzasız derleme işi hazırdır (`.github/workflows/ios-build.yml`), **henüz hiç çalıştırılmadı**; nasıl başlatılacağı `BENIOKU.md` "GitHub'da derlemek" bölümündedir. Codemagic kurulmadı.

| | GitHub Actions | Codemagic |
|---|---|---|
| Ücretsiz | Herkese açık depoda sınırsız. Özel depoda ayda 12 USD'lik kullanım, macOS'ta yaklaşık 193 dakika | Kişisel hesapta ayda 250 dakika (M2). Takım hesabında yok |
| Sonrası | Dakikası 0,062 USD. Ödeme yöntemi yoksa durur, borç yazmaz | Dakikası 0,095 USD, faturalama açılırsa |
| İmzasız derleme | Apple hesabı istemez | Apple hesabı istemez |
| İmzalı derleme | Sertifika (.p12), parolası ve provisioning profile gizli değişken olarak verilir | Apple Developer Program üyeliği ister; App Store Connect anahtarı önerilir |

- İmzasız derleme yalnız "derleniyor mu" sorusunu yanıtlar, iPhone'a kurulmaz.
- Ücretsiz hesabın imzası Xcode'da oturum açılarak alınır ve 7 gün sürer, bulutta kullanışlı değildir. Bulutta derleyip telefona kurmanın düzgün yolu Apple Developer Program ve TestFlight'tır.
- Ücretsiz hesapla en kısa yol bir Mac ödünç almaktır.

Kaynaklar: [Actions fiyatları](https://docs.github.com/en/billing/reference/actions-runner-pricing), [Actions kotası](https://docs.github.com/en/billing/concepts/product-billing/github-actions), [Codemagic fiyatları](https://docs.codemagic.io/billing/pricing/), [Codemagic imzalama](https://docs.codemagic.io/yaml-code-signing/signing-ios/), [Apple üyelik karşılaştırması](https://developer.apple.com/support/compare-memberships/), [Geliştirici Modu](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).

## Depoya girmeyenler
Apple parolası, Team ID, sertifika (`.cer`, `.p12`), özel anahtar (`.p8`), provisioning profile ve derleme çıktıları. `.gitignore` bunları tutar, `denetim.mjs` yanlışlıkla eklenirse hata verir.
