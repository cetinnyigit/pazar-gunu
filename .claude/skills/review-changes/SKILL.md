---
name: review-changes
description: Dalda ya da çalışma klasöründe biriken değişikliği birleştirmeden önce inceler; proje denetimleri ve bağımsız code-reviewer. "Değişiklikleri incele", "birleştirmeye hazır mı" denince ve büyük bir iş bitince kullan.
argument-hint: "[dosya ya da dal]"
---

Kapsam: $ARGUMENTS (boşsa `origin/main` ile fark, kaydedilmemişler ve yeni dosyalar).

1. Aynı anda: `git status --short`, `git diff --stat origin/main...HEAD`, `git diff --stat HEAD`, `node .claude/betik/denetim.mjs`, `node .claude/betik/esitlik.mjs`. `origin/main` eski olabilir; ne zaman çekildiğini söyle.
2. Fark yoksa dur. Yalnız belge ya da `.claude/` değiştiyse kendin oku, agent çağırma.
3. Kod değiştiyse `code-reviewer` agent'ını **bir kez** çağır; kapsamı ve değişikliğin amacını ver, kendi kanaatini verme.
4. En çok bir uzman daha, yalnız gerekiyorsa:

| Değişen | Agent |
|---|---|
| level, fiyat, ödül, çırak değeri | balance-analyst |
| yeni ya da yeniden düzenlenen ekran | ui-ux-designer |
| `_process`, `ciz_*`, `efekt.gd` sıcak yolu | performance-engineer |
| kayıt biçimi, satın alma, eklenti | devils-advocate |

5. Dönen her bulguyu kaynağı açarak kendin doğrula; doğrulanmayanı at. Aynı kökten gelenleri birleştir.
6. Kod değiştiyse `godot-check` içindeki Godot sınavlarını koş.

Düzeltmeleri kullanıcı istemeden uygulama. Commit, push ve birleştirme yapma.

## Rapor
**Hüküm:** hazır / düzeltmeden sonra hazır / hazır değil. Bulgular önem sırasıyla (dosya:satır, bozan durum, öneri), koşulan sınavlar, bakılmayanlar. Kod değişip Godot koşulmadıysa hüküm "hazır" olamaz.
