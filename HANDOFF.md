# Devir notu

Yeni oturum buradan başlar. Yalnız **şu anki** durum yazılır; biten iş silinir, geçmiş `git log` içindedir. İş sırası `CLAUDE.md` "Sıradaki işler", kararlar `DECISIONS.md`. İş bırakılırken güncellenir, 60 satırı geçmez.

## Kim nerede
İşe başlarken satırını yaz, bitince sil. Aynı dosyayı iki kişi almaz.

| Kim | Dal | Aldığı dosyalar | İş |
|---|---|---|---|
| | | | |

## Durum (2026-12-25)
- 1-5. işler bitti, sıradaki 6: Android paketi.
- Godot'suz denetimler geçiyor: eşlik fark 0 (30 oyun, 1047 durum), 100 level ve kural sabitleri prototiple aynı.
- Godot 4.7.2 ile bütün sınavlar geçti: içe aktarma, `esitlik.gd` fark 0, `kayit.gd` hata 0, açılış.
- Masaüstünde giriş, harita, level, hamle, kazanma, çırak seçimi, dükkân, ayarlar, defter rehber ve "Hamlen bitti" penceresi açıldı. Telefonda, sesle, çırağı yerleştirmede ve bölge sonunda denenmedi.

## 6. iş için kaynaktan görülenler
- `export_presets.cfg` yok. Kurulunca: titreşim izni, `*.json` süzgeci, arm64, hedef API düzeyi.
- `oyun.gd` `_notification` arka plana geçişi işliyor, geri dönüşü (`APPLICATION_RESUMED`) işlemiyor. Aramadan sonra ses telefonda denenmeli.
- Üç katman her karede yeniden çiziliyor (`oyun.gd` `_process`), durgun ekranda da. Telefonda ölçülmeden değiştirilmesin.
- Küçük ekran düzeltildi (`Gorunum.ekran_olcegi`): bir birim bir dp. 240x426 ile 768x1000 arasında sekiz boyda denendi, Mi Note 10 Lite kendi dp ölçüsünde (393x851). Android'in yoğunluk değeri ve güvenli alan gerçek telefonda doğrulanmalı.

## Bilgisayarı hazırlamak
`node .claude/betik/ortam.mjs` neyin eksik olduğunu söyler.

| Araç | Gerekli mi |
|---|---|
| Godot **4.7.2** Standard (4.8 değil, bak `DECISIONS.md`) | Evet |
| 4.7.2 dışa aktarma kalıpları, JDK 17, Android SDK | 6. işte |
| Playwright | Yalnız `arac/aktar.mjs` koşulacaksa |
| gdtoolkit | İsteğe bağlı |

Godot PATH'te değilse yolunu `GODOT` ortam değişkenine ya da depoya girmeyen `.claude/yerel.json` içine yaz: `{"godot": "..."}`.
