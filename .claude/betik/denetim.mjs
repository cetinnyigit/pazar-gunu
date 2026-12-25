// Projenin yazılı kurallarını kaynakta arar: node .claude/betik/denetim.mjs
// HATA kesin aykırılıktır, çıkış kodunu 1 yapar. BAK ipucudur, insan ya da inceleyen agent karar verir.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const git = (...a) => spawnSync('git', ['-c', 'core.quotepath=off', ...a], { cwd: KOK, encoding: 'utf8', maxBuffer: 1 << 26 });
const oku = f => fs.readFileSync(path.join(KOK, f), 'utf8');
// İzlenen ve henüz eklenmemiş dosyalar. İç içe bir klon klasör adı olarak gelir, içine girilmez.
const hepsi = [...new Set(git('ls-files', '-co', '--exclude-standard').stdout.split('\n'))].filter(f => f && !f.endsWith('/') && fs.existsSync(path.join(KOK, f)));
const gd = hepsi.filter(f => f.endsWith('.gd')), hata = [], bak = [];
const satirlar = f => oku(f).split(/\r?\n/).map((l, i) => [i + 1, l.replace(/^\s*#.*$/, '')]);

// Metin anahtarları
const yazi = JSON.parse(oku('veri/tr.json')), ek = JSON.parse(oku('veri/tr_ek.json'));
for (const k in ek) yazi[k] = { ...yazi[k], ...ek[k] };
const varMi = ad => { let v = yazi; for (const k of ad.split('.')) { if (v == null || typeof v !== 'object' || !(k in v)) return false; v = v[k]; } return true; };
let anahtar = 0;
for (const f of gd) for (const [n, l] of satirlar(f)) {
  for (const m of l.matchAll(/Dil\.t\("([^"]+)"\s*([,)])/g)) { anahtar++; if (!varMi(m[1])) hata.push(`${f}:${n} metin anahtarı yok: ${m[1]}`); }
  if (f.startsWith('ekran/')) for (const m of l.matchAll(/"([^"]*[çğıöşüÇĞİÖŞÜ][^"]*)"/g)) if (!/push_(warning|error)|print/.test(l)) bak.push(`${f}:${n} koda yazılmış metin olabilir: "${m[1].slice(0, 40)}"`);
  if (f.startsWith('kural/')) { const m = /\b(Cizim|Gorunum|Efekt|Dil|Ses|Kayit|Input|DisplayServer)\./.exec(l); if (m) hata.push(`${f}:${n} kural ekranı bilmez: ${m[1]}`); }
  if (/FileAccess\.(WRITE|READ_WRITE|WRITE_READ)/.test(l) && f !== 'veri/kayit.gd' && !f.startsWith('test/')) hata.push(`${f}:${n} dosyaya doğrudan yazıyor, Kayit kullanılmalı`);
  if (/^ekran\//.test(f) && /\brand[fi]\b|randi_range|randf_range/.test(l) && /\bS\.|Motor\./.test(l)) bak.push(`${f}:${n} oyun durumunda rastgelelik Motor.rnd/ri ile olmalı`);
}

// Prototip değişmez: ana dala ve son işe göre
const taban = ['origin/main', 'main'].find(d => git('rev-parse', '-q', '--verify', d).status === 0);
const pro = new Set(git('status', '--porcelain', '--', 'prototip').stdout.split('\n').filter(Boolean).map(l => l.slice(3)));
if (taban) for (const f of git('diff', '--name-only', taban + '...HEAD', '--', 'prototip').stdout.split('\n')) if (f) pro.add(f);
for (const f of pro) hata.push(`${f} prototip/ değiştirilmez`);

// Depoya girmemesi gerekenler
for (const f of hepsi) {
  if (/\.(keystore|jks|p12|p8|cer|certSigningRequest|mobileprovision|provisionprofile|apk|aab|ipa)$|(^|\/)(export_credentials\.cfg|\.env[^/]*|google-services\.json)$|^\.godot\/|settings\.local\.json$|^\.claude\/yerel\.json$/i.test(f)) hata.push(`${f} depoya girmez`);
  if (/\.(gd|js|mjs|json|md|cfg|godot|tscn)$/.test(f) && !f.startsWith('prototip/') && fs.statSync(path.join(KOK, f)).size < 1e6) {
    const m = /[A-Za-z]:[\\/]+Users[\\/]+[\w.-]+|\/(?:Users|home)\/[a-z][\w.-]+\//.exec(oku(f)); if (m) hata.push(`${f} kişisel yol içeriyor: ${m[0]}`);
    if (/-----BEGIN [A-Z ]*PRIVATE KEY|AKIA[0-9A-Z]{16}|AIza[\w-]{35}|gh[pousr]_\w{36}|sk-ant-[\w-]{20}/.test(oku(f))) hata.push(`${f} gizli anahtar gibi duran bir şey içeriyor`);
  }
}
// Apple Team ID kişiye özeldir; profilde yer tutucu durur, gerçeği yerel.json'dan gelir.
for (const m of oku('export_presets.cfg').matchAll(/app_store_team_id="(.*)"/g)) if (m[1] !== 'TEAMIDYOK0') hata.push('export_presets.cfg gerçek Team ID içeriyor, TEAMIDYOK0 olmalı');
// .import ve .uid eşleri
const kume = new Set(hepsi);
for (const f of gd) if (!kume.has(f + '.uid')) bak.push(`${f}.uid yok; Godot ile içe aktarınca oluşur, depoya eklenir`);
for (const f of hepsi) if (/^(gorsel|ses|font)\/.*\.(png|jpg|wav|mp3|ttf)$/.test(f) && !kume.has(f + '.import')) bak.push(`${f}.import yok`);
for (const f of hepsi) if (/\.(import|uid)$/.test(f) && !kume.has(f.replace(/\.(import|uid)$/, ''))) bak.push(`${f} sahipsiz`);

for (const h of hata) console.log('HATA  ' + h);
for (const b of bak.slice(0, 40)) console.log('BAK   ' + b);
if (bak.length > 40) console.log(`BAK   ... ${bak.length - 40} tane daha`);
console.log(`${gd.length} betik, ${anahtar} sabit metin anahtarı tarandı (parçalı kurulan anahtarlara bakılmaz)`);
console.log(`SONUÇ: ${hata.length ? 'KALDI' : 'GEÇTİ'} (hata ${hata.length}, bak ${bak.length})`);
process.exit(hata.length ? 1 : 0);
