---
name: godot-check
description: Projenin zorunlu sınavlarını koşar (içe aktarma, GDScript hataları, esitlik.gd, kayit.gd, açılış) ve Godot gerektirmeyen eşlik ile kural denetimini yapar. Bir kod işini bitirmeden önce ya da "sınavları koş" denince kullan.
argument-hint: "[bul|ice-aktar|esitlik|kayit|acilis]"
---

Depo kökünden, üçünü aynı anda (ayrı Bash çağrıları, tek mesaj) koş:

    node .claude/betik/denetim.mjs
    node .claude/betik/esitlik.mjs
    node .claude/betik/godot.mjs hepsi

Bir adım istendiyse (`$ARGUMENTS`) yalnız `node .claude/betik/godot.mjs <adım>`.

`godot.mjs` önce içe aktarır, sonra `esitlik.gd`, `kayit.gd` ve 600 karelik açılışı aynı anda koşar. Çıkış kodu 0 olsa bile çıktıda `SCRIPT ERROR`, `Parse Error` ya da `ERROR:` varsa KALDI der. Açılış sınavı kısa süre pencere açar.

## Sonucu okumak
- **ÇALIŞTIRILAMADI (çıkış 3):** Godot 4.7.x yok. Bu geçti demek değildir. Kurulum önerisi `HANDOFF.md` içinde; kendiliğinden kurma.
- **esitlik.gd `fark` > 0:** kurala dokunulmadıysa bir şey bozulmuştur. Dokunulduysa `prototype-parity` skill'ine geç. `beklenen.json` farkı gizlemek için yeniden üretilmez.
- **esitlik.mjs kaldı:** prototip ile aktarılmış veri ayrılmış. Hangisinin değiştiğine `git log -- prototip kural veri test` ile bak.
- **Yeni .import ya da .uid dosyası:** içe aktarma oluşturur, `git status` ile bak; depoya girer.

GDScript hataları içe aktarma ve açılış çıktısından yakalanır; açılışta yüklenmeyen betikteki hata kaçabilir. Ayrı bir biçim denetleyicisi (gdtoolkit) kurulu değildir.

## Rapor
Her sınav için bir satır: ad, GEÇTİ / KALDI / ÇALIŞTIRILAMADI, sonuç satırı. Koşulmayanı ayrıca yaz.
