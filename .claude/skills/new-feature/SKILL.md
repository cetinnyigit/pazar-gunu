---
name: new-feature
description: Yeni özellik, ekran ya da kural işini baştan sona yürütür; dayanak bulma, kısa plan, uygulama, doğrulama ve belgeleme. Kullanıcı yeni bir özellik istediğinde ya da CLAUDE.md'deki sıradaki işe başlarken kullan. Küçük düzeltmede kullanma.
argument-hint: "[özellik]"
---

Özellik: $ARGUMENTS

1. **Durum.** `HANDOFF.md` "Kim nerede" bölümüne, `git status` ve `git branch` çıktısına bak. Öteki geliştirici aynı dosyadaysa dur, söyle. `main` üzerindeysen yeni dal öner.
2. **Dayanak.** Prototipte karşılığını bul (`game.js`, `index.html`, `engine.js`, `fx.js`, `guide.js`), dosya:satır yaz.
   - Karşılığı var: birebir taşınır.
   - Karşılığı yok ya da farklı isteniyor: farkı yaz, **kullanıcıya sor**, yanıtı `DECISIONS.md` içine ekle.
3. **Tasarım (yalnız gerekiyorsa, bir agent).** Yeni mekanik: `game-designer`. Geri dönüşü pahalı karar: `devils-advocate`. Birebir taşımada ikisi de gerekmez.
4. **Plan.** En çok 15 satır: dokunulacak dosyalar, yeni metin anahtarları, kayıt biçimi değişiyor mu, nasıl denenecek. `CLAUDE.md` büyük işte planın gösterilmesini ister.
5. **Uygula.** Bir seferde bir ekran. Yeni ekran kendi dosyasında, metin `tr_ek.json`, resim `arac/aktar.mjs`. Bağlam zaten sendeyse kendin yaz; büyük ve ayrılabilir işte `godot-engineer`, yalnız his işinde `game-feel`. İki yazan agent aynı anda çalışmaz.
6. **Doğrula.** `godot-check`; ekran değiştiyse `prototype-parity` ve `test-game`; kural değiştiyse `balance-check`. Bitince `review-changes`. Aynı sınavı değişiklik olmadan yeniden koşma.
7. **Belgele.** `CLAUDE.md` iş listesi, gerekiyorsa `BENIOKU.md`, sonra `HANDOFF.md`. Commit yalnız kullanıcı isterse.

Rapor: yapılan, prototipten farklar, koşulan sınavların gerçek sonuçları, denenmeyenler.
