---
name: mobile-check
description: Android ve iOS'a hazırlığı denetler; dışa aktarma ayarı, izinler, yaşam döngüsü, güvenli alan, geri tuşu, başarım ve gerçek telefonda deneme. 6. ve 7. işlerde ve telefona özgü bir hata bildirildiğinde kullan.
argument-hint: "[android|ios]"
---

Hedef: $ARGUMENTS

## 1. Ortam
    node .claude/betik/ortam.mjs

`export_presets.cfg` yoksa paket ayarı hiç yapılmamıştır. SDK ya da kalıp yoksa paket adımlarını ÇALIŞTIRILAMADI yaz, 2. adımla sürdür.

## 2. Kaynaktan bakılacaklar (hep yapılabilir)
- **Titreşim:** `oyun.gd` `titre()` → `Input.vibrate_handheld`; pakette `permissions/vibrate=true` ister.
- **JSON:** `include_filter` içinde `*.json` olmalı; metin, harita ve renkler oradan okunur.
- **Yaşam döngüsü:** `oyun.gd` `_notification` arka plana geçişte kaydeder, `mesgul` iken kaydetmez. `NOTIFICATION_APPLICATION_RESUMED` işlenmiyor: aramadan sonra sesin dönmesi telefonda denenmeli.
- **Geri tuşu:** `quit_on_go_back=false` ve `geri()`; yeni pencereler tanınıyor mu?
- **Güvenli alan:** `olc()` `get_display_safe_area` kullanır; çentik ve alt çubuk.
- **Hareketi azalt:** `Gorunum.oku` `accessibility_should_reduce_animation` sorar; telefonda bildirilmeyebilir.
- **Kısayollar:** N, K, C `OS.is_debug_build()` ile açılır; hata ayıklama APK'sında da açıktır, yayın paketinde kapalı olmalı.
- **İzinler:** oyunun bugün ihtiyacı yalnız titreşimdir; INTERNET satın alma ve reklamla gelir.

## 3. Android paketi (ayar ve SDK varsa)
`node .claude/betik/apk.mjs` geliştiricinin kendi deneme APK'sını depo dışına alır; paket adını, izinleri ve imzayı denetler. Kimin olduğu `.claude/yerel.json` içindedir. 16 KB hizası için SDK `build-tools` içinden `zipalign -c -P 16 4 <apk>`. Yayın paketi "Android" profilidir, henüz alınmadı. İmza anahtarı ve parola depoya yazılmaz.
Yayın paketi arm64-v8a içerir, hedef API düzeyi Play'in o günkü koşulunu karşılar. 31 Ağustos 2026'dan beri yeni uygulamada API 36 istenir; 16 KB bellek sayfası desteği de koşuldur. İkisini o gün resmi sayfadan doğrula: developer.android.com/google/play/requirements/target-sdk ve developer.android.com/guide/practices/page-sizes.

## 4. Gerçek telefonda (insan dener)
`adb devices` telefonu gösteriyorsa `adb install -r <apk>`, `adb logcat -s godot`. Telefona kurmadan önce sor.
1. Level ortasında ana ekrana geç, 1 dakika bekle, dön. 2. Arama gelsin; ses dönüyor mu? 3. Son uygulamalardan kapat, aç; tezgâh duruyor mu? 4. Her pencerede geri tuşu. 5. Zincir gösterisi, harita kaydırma, konfeti akıcı mı? 6. 15 dakika oyunda ısınma ve pil. 7. Sessiz mod, kulaklık. 8. Telefonun hareketi azalt ayarı.

## 5. iOS
- `node .claude/betik/ios.mjs` (her bilgisayarda): Xcode projesini depo dışına üretir; kimlik, ad, yön, izin, ikon, imzalama ayarı ve oyun dosyalarını denetler.
- `"<godot>" --path . -s res://test/ekran.gd` (pencere açar): dokuz iPhone boyunda çentik ve alt çubuk paylarıyla yerleşim; `hata 0` yazmalı. Sonuna `-- <klasör>` eklenirse ekran görüntülerini yazar.
- `ios.mjs derle` ve `ios.mjs cihaz` Mac ve Xcode ister. Windows'ta ÇALIŞTIRILAMADI yaz. Kurulum ve telefonda bakılacaklar `IOS_SETUP.md` içindedir.

## Rapor
Hazır / eksik / telefonda denenmeli. Telefon yokken telefon sonucu yazılmaz. Akıcılık şikâyeti varsa `performance-engineer`.
