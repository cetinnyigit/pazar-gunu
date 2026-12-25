// Godot gerektirmeyen eşlik denetimi: prototip ile oyuna aktarılmış veriler hâlâ aynı mı?
//   node .claude/betik/esitlik.mjs
// GDScript'i çalıştırmaz. motor.gd'nin davranışını yalnız test/esitlik.gd (Godot ile) doğrular.
import { spawnSync } from 'node:child_process';
import crypto from 'node:crypto';
import fs from 'node:fs';
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), yol = (...a) => path.join(KOK, ...a);
const oku = y => fs.readFileSync(yol(y), 'utf8');
let kaldi = 0;
const ol = (ad, ok, ek = '') => { if (!ok) kaldi++; console.log(`${ok ? 'GEÇTİ ' : 'KALDI '} ${ad}${ek ? ': ' + ek : ''}`); };
const ayni = (a, b) => Array.isArray(a) ? Array.isArray(b) && a.length === b.length && a.every((v, i) => ayni(v, b[i]))
  : typeof a === 'number' && typeof b === 'number' ? Math.abs(a - b) <= 1e-6 * Math.max(1, Math.abs(b)) : a === b;

// 1. Beklenen sonuçlar bugünkü prototipten mi? uret.js depodakinden çok oyun üretir; oyunlar tohumla eşleşir.
const gecici = fs.mkdtempSync(path.join(os.tmpdir(), 'pazar-'));
try {
  const cikti = path.join(gecici, 'b.json'), r = spawnSync(process.execPath, [yol('test/uret.js'), yol('prototip/engine.js'), '1', cikti], { encoding: 'utf8' });
  if (r.status !== 0) ol('beklenen.json', false, 'uret.js çalışmadı: ' + (r.stderr || '').trim().split('\n').slice(-1));
  else {
    const ad = o => [o.tohum, o.semt, o.chr].join(), m = new Map(JSON.parse(fs.readFileSync(cikti)).map(o => [ad(o), o]));
    const bek = JSON.parse(oku('test/beklenen.json')), fark = bek.filter(o => !m.has(ad(o)) || !ayni(m.get(ad(o)).satir, o.satir));
    ol('beklenen.json prototiple aynı', bek.length > 0 && !fark.length, `${bek.length} oyun, ${bek.reduce((s, o) => s + o.satir.length, 0)} durum, fark ${fark.length}`);
  }
} finally { fs.rmSync(gecici, { recursive: true, force: true }); }

// 2. Leveller
const LV = new Function(oku('prototip/levels.js') + ';return LEVELS')(), gd = [...oku('kural/leveller.gd').matchAll(/^\t(\{.*\}),  # \d+/gm)].map(m => JSON.parse(m[1]));
const sirali = o => JSON.stringify(Object.entries(o).sort()), lf = LV.map((l, i) => gd[i] && sirali(l) === sirali(gd[i]) ? 0 : i + 1).filter(Boolean);
ol('leveller', LV.length === gd.length && !lf.length, lf.length ? 'farklı level: ' + lf.slice(0, 10).join(', ') : `${gd.length} level`);

// 3. Kural sabitleri. Yazılışları ayrıdır (lastX / last_x, 1 / true, yok / 0 / -1); sadeleştirilip karşılaştırılır.
const E = createRequire(import.meta.url)(yol('prototip/engine.js')), motor = oku('kural/motor.gd');
const sabit = ad => { const m = new RegExp(`^const ${ad} = ([\\s\\S]*?)\\n(?=const |##|static |\\n|#)`, 'm').exec(motor); return JSON.parse(m[1].replace(/^(\s*|.*[,{]\s*)(\d+):/gm, '$1"$2":').replace(/([,{]\s*)(\d+):/g, '$1"$2":').replace(/,(\s*[\]}])/g, '$1')); };
const sade = v => {
  if (Array.isArray(v)) return v.map(sade);
  if (v && typeof v === 'object') return Object.fromEntries(Object.entries(v).map(([k, d]) => [k.replace(/[A-Z]/g, c => '_' + c.toLowerCase()), sade(d)])
    .filter(([, d]) => d !== 0 && d !== -1 && d !== '' && d != null).sort(([a], [b]) => a < b ? -1 : 1));
  return v === true ? 1 : v === false ? 0 : v;
};
for (const ad of ['CITY', 'SEMT', 'POWER', 'MORE', 'CHARS', 'COMBO', 'STAR', 'CARRY', 'LIVES', 'MAX_BAG', 'MAX_USE', 'START_COIN', 'KIND', 'NJ']) {
  let a, b = ad === 'KIND' ? Object.fromEntries(Object.entries(E.J).map(([k, v]) => [k, v.k])) : E[ad], ek = '';
  try { a = sabit(ad); } catch (e) { ek = 'motor.gd içinde okunamadı: ' + e.message; }
  if (!ek && JSON.stringify(sade(a)) !== JSON.stringify(sade(b))) {
    ek = 'farklı'; const x = sade(a), y = sade(b);
    if (typeof x === 'object') ek += ' → ' + [...new Set([...Object.keys(x), ...Object.keys(y)])].filter(k => JSON.stringify(x[k]) !== JSON.stringify(y[k])).slice(0, 6).join(', ');
  }
  ol('sabit ' + ad, !ek, ek);
}

// 4. Olduğu gibi kopyalanan dosyalar
const ozet = y => crypto.createHash('sha256').update(fs.readFileSync(yol(y))).digest('hex');
const kopya = [['prototip/lang/tr.json', 'veri/tr.json']];
for (const f of fs.readdirSync(yol('prototip/voice'))) kopya.push(['prototip/voice/' + f, 'ses/soz/' + f]);
for (const f of fs.readdirSync(yol('prototip')).filter(f => f.endsWith('.mp3'))) kopya.push(['prototip/' + f, 'ses/muzik/' + f.replace('muzik-', '').replace('menu', 'istanbul')]);
const kf = kopya.filter(([a, b]) => !fs.existsSync(yol(b)) || ozet(a) !== ozet(b));
ol('metin, söz ve müzik kopyaları', !kf.length, kf.length ? kf.slice(0, 8).map(k => k[1]).join(', ') : `${kopya.length} dosya`);

console.log('BAKILMADI  motor.gd davranışı, ekran ölçüleri, renkler, süreler, efektler, aktarılmış resimler');
console.log('SONUÇ: ' + (kaldi ? `KALDI (${kaldi})` : 'GEÇTİ'));
process.exit(kaldi ? 1 : 0);
