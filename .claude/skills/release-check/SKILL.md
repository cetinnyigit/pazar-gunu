---
name: release-check
description: Mağazaya ya da deneme kanalına paket çıkmadan önceki son kapı; sınavlar, sürüm, gizli dosya, dışa aktarma ayarı, mağaza koşulları. Yalnız kullanıcı /release-check yazınca çalışır, yayın yapmaz.
argument-hint: "[android|ios]"
disable-model-invocation: true
---

Hedef: $ARGUMENTS

Bu skill denetler; paketi yüklemez, imzalamaz, etiketlemez, commit atmaz. Her satır GEÇTİ / KALDI / BAKILAMADI alır. BAKILAMADI geçti sayılmaz.

1. **Depo:** `git status --short` boş, dal `main` ile güncel, `node .claude/betik/denetim.mjs` geçti.
2. **Sınavlar:** `node .claude/betik/esitlik.mjs` ve `node .claude/betik/godot.mjs hepsi`.
3. **Ortam:** `node .claude/betik/ortam.mjs`: Godot, kalıplar, SDK, JDK, `export_presets.cfg`.
4. **Sürüm:** `project.godot` `config/version` ile paket sürüm adı aynı; Android sürüm kodu bir öncekinden büyük. Kayıt `SURUM` değiştiyse eski kaydın açıldığı gerçek telefonda denendi.
5. **Paket:** `mobile-check` 2. ve 3. adım. İmza anahtarı depo dışında ve yedekli. Yayın paketinde N, K, C çalışmıyor.
6. **İçerik:** altın paketi gerçek satın alma bağlanmadan görünmüyor, koda yazılmış fiyat yok; yazı tiplerinin lisansı (`font/*-LISANS.txt`) duruyor; ses ve müziğin kullanım hakkını kullanıcı doğruladı.
7. **Mağaza (kullanıcı doğrular):** gizlilik politikası adresi, veri güvenliği formu, yaş derecelendirmesi, hedef API düzeyi, 16 KB sayfa desteği, mağaza görselleri. Güncel koşulu o gün resmi sayfadan oku.
8. **Telefon:** `mobile-check` 4. adım en az iki telefonda, biri zayıf.

## Rapor
**Karar:** ÇIKABİLİR / ÇIKAMAZ. KALDI ya da zorunlu BAKILAMADI varsa ÇIKAMAZ. Engeller, sorumlusu ve bir sonraki adım.
