---
name: balance-check
description: 100 leveli prototip kurallarıyla baştan sona oynatıp zorluk eğrisini ölçer, değişiklik öncesi ve sonrasını karşılaştırır. Level hedefi, hamle, engel, çırak, kombo, pazarcı ya da ödül değişeceğinde ve "denge nasıl" denince kullan.
argument-hint: "[kim=cemile] [oyun=60]"
---

Godot gerekmez. Alt ve üst sınırı aynı anda ölç (iki ayrı Bash çağrısı, tek mesaj):

    node .claude/betik/denge.mjs oyun=60 oyuncu=rastgele
    node .claude/betik/denge.mjs oyun=60 oyuncu=acgozlu

Seçenekler: `kim=` (cemile, rifat, nur, salma, mateo, niran, haru, colette), `tohum=`, `sure=` saniye sınırı, `--tam` 100 levelin hepsi. İstenen seçenekler: $ARGUMENTS

## Doğru okumak
- İki bilgisayar oyuncusudur, insan değil. Geçme oranı oyuncu oranı olarak sunulmaz.
- Betiğin yazdığı paydan küçük fark bulgu değildir. Tek level için `oyun=200` ve iki ayrı `tohum`.
- Güçler, +5 hamle, erken paydos, çırak yenileme, Nur'un gücü ölçülmez; sürede hamle başına 3,5 saniye varsayılır.
- Ölçülen `prototip/engine.js`'tir. `node .claude/betik/esitlik.mjs` geçiyorsa level ve sabitler oyunda da aynıdır.

## Değişikliği denemek
`prototip/` değiştirilmez. Denenecek sayı için geçici bir klasöre `prototip/engine.js`, `prototip/levels.js` ve `.claude/betik/denge.mjs` dosyalarını aynı klasör düzeniyle kopyala. Sayıyı kopyada değiştir, aynı `tohum` ve `oyun` ile iki tarafı koş. Bu klasör depoya girmez.
Beğenilen değişikliği oyuna almak prototipten sapmadır: önce kullanıcıya sor, kararı `DECISIONS.md` içine yaz.

Yorum derinse `balance-analyst` agent'ına ver; tek ölçüm için gerekmez.

## Rapor
Komutlar, iki oyuncunun bölge tablosu, göze çarpan en çok 5 level, pay, ölçülemeyenler.
