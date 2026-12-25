# Devir notu

Yeni oturum buradan başlar. Yalnız **şu anki** durum yazılır; biten iş silinir, geçmiş `git log` içindedir. İş sırası `CLAUDE.md` "Sıradaki işler", kararlar `DECISIONS.md`. İş bırakılırken güncellenir, 60 satırı geçmez.

## Kim nerede
İşe başlarken satırını yaz, bitince sil. Aynı dosyayı iki kişi almaz.

| Kim | Dal | Aldığı dosyalar | İş |
|---|---|---|---|
| | | | |

## Durum (2026-12-26)
- 1-5. işler bitti, 6. iş (Android paketi) sürüyor: hata ayıklama APK'sı alındı, içeriği ve imzası doğrulandı. **Gerçek telefonda henüz denenmedi.**
- Godot'suz denetimler geçiyor: eşlik fark 0 (30 oyun, 1047 durum), 100 level ve kural sabitleri prototiple aynı.
- Godot 4.7.2 ile bütün sınavlar geçti: içe aktarma, `esitlik.gd` fark 0, `kayit.gd` hata 0, açılış.
- Masaüstünde giriş, harita, level, hamle, kazanma, çırak seçimi, dükkân, ayarlar, defter, rehber ve "Hamlen bitti" penceresi açıldı. Telefonda, sesle, çırağı yerleştirmede ve bölge sonunda denenmedi.

## 6. iş için kaynaktan görülenler
- APK: `node .claude/betik/apk.mjs`. Kimin sürümü olduğunu `.claude/yerel.json` söyler: `{"gelistirici": "ege"}` ya da `"yigit"` (dosyada `godot` satırı varsa yanına eklenir). Profiller `export_presets.cfg` içinde: arm64, API 24-36, tek izin titreşim. JDK ve SDK yolu Godot'nun Editör Ayarları'na yazılır, depoya girmez.
- Hata ayıklama anahtarını her bilgisayarda Godot kendisi üretir. Paket adları ayrı olduğu için iki sürüm aynı telefonda yan yana durur. Aynı kişinin APK'sı hep aynı bilgisayarda alınır; başka bilgisayarda alınan üstüne kurulmaz.
- Telefonun kendi yedeği (`user_data_backup/allow`) kapalı, kararı 6. işte verilecek.
- `oyun.gd` `_notification` arka plana geçişi işliyor, geri dönüşü (`APPLICATION_RESUMED`) işlemiyor. Aramadan sonra ses telefonda denenmeli.
- Üç katman her karede yeniden çiziliyor (`oyun.gd` `_process`), durgun ekranda da. Telefonda ölçülmeden değiştirilmesin.
- Küçük ekran düzeltildi (`Gorunum.ekran_olcegi`): bir birim bir dp. 240x426 ile 768x1000 arasında sekiz boyda denendi, Mi Note 10 Lite kendi dp ölçüsünde (393x851). Android'in yoğunluk değeri ve güvenli alan gerçek telefonda doğrulanmalı.

## 7. iş (iOS) için hazır olanlar
- `node .claude/betik/ios.mjs` Xcode projesini üretir ve denetler; Windows'ta denendi. `derle` (imzasız IPA) ve `cihaz` Mac ister, **yalnız sahte Xcode ile denendi**. Mac yok; plan GitHub Actions'ta IPA alıp Windows'ta Sideloadly ile kurmak, adımlar `IOS_SETUP.md` içinde.
- **Hiçbir şey Xcode'da derlenmedi, iPhone'da açılmadı.** Yerleşim dokuz iPhone boyunda masaüstünde ölçüldü: `godot --path . -s res://test/ekran.gd`.
- iOS güvenli alanı geç bildirebilir; `oyun.gd` `_process` yalnız iOS'ta her karede bakar (`Gorunum.pay_olc`).
- Godot kaynağına göre: ses kesintisini ve arka planı motor yönetir, titreşim izin istemez, sessiz anahtarı oyunu susturur. Kayıt `Documents` içindedir, telefonun iCloud yedeğine girer (Android'de yedek kapalı).
- iOS ikonu ve boş açılış resmi `ios/` klasöründedir (`.gdignore`, pakete girmez). İkonu `arac/aktar.mjs` yazar.

## GitHub Actions
`.github/workflows/` içinde iki elle başlatılan iş var, **hiç çalıştırılmadı**. Adımları temiz klonda, Windows'ta denendi (iOS derlemesi sahte Xcode ile). Çalışmaları için dosyalar önce `main`'e girmeli; ayrıntı `BENIOKU.md` "GitHub'da derlemek".
Ekransız açılış nadiren "resources still in use at exit" verir (bir kez görüldü, sonraki 24 denemede çıkmadı; neden bulunamadı). `godot.mjs` yalnız bu durumda bir kez yineler.

## Bilgisayarı hazırlamak
`node .claude/betik/ortam.mjs` neyin eksik olduğunu söyler.

| Araç | Gerekli mi |
|---|---|
| Godot **4.7.2** Standard (4.8 değil, bak `DECISIONS.md`) | Evet |
| 4.7.2 dışa aktarma kalıpları, JDK 17, Android SDK (platform-tools, build-tools 35.0.1) | APK almak için |
| Playwright | Yalnız `arac/aktar.mjs` koşulacaksa |
| gdtoolkit | İsteğe bağlı |

Godot PATH'te değilse yolunu `GODOT` ortam değişkenine ya da depoya girmeyen `.claude/yerel.json` içine yaz: `{"godot": "..."}`.
