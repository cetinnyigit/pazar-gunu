// Godot'yu bulur ve projenin sınavlarını koşar. Bağımlılığı yoktur.
//   node .claude/betik/godot.mjs bul | ice-aktar | esitlik | kayit | acilis | hepsi
// Godot sırayla şuralarda aranır: GODOT ortam değişkeni, .claude/yerel.json {"godot": "yol"}, PATH, bilinen klasörler.
// GODOT_EKRANSIZ=1 açılışı pencere açmadan dener (GitHub Actions); çizim o zaman sınanmaz.
// Çıkış: 0 geçti, 1 kaldı, 3 çalıştırılamadı (Godot yok ya da sürümü uymuyor). 3 hiçbir zaman "geçti" sayılmaz.
import { spawn, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const is = process.argv[2] || 'hepsi';
const dosya = y => { try { return fs.statSync(y).isFile(); } catch { return false; } };
const listele = k => { try { return fs.readdirSync(k); } catch { return []; } };

function adaylar() {
  const o = [];
  if (process.env.GODOT) o.push(process.env.GODOT);
  try { o.push(JSON.parse(fs.readFileSync(path.join(KOK, '.claude/yerel.json'), 'utf8')).godot); } catch {}
  const win = process.platform === 'win32';
  for (const k of (process.env.PATH || '').split(path.delimiter))
    for (const ad of ['godot', 'godot4']) o.push(path.join(k, ad + (win ? '.exe' : '')));
  const ev = os.homedir(), kl = [path.join(ev, 'Downloads'), path.join(ev, 'Desktop'), path.join(ev, 'Godot')];
  if (win) {
    kl.push('C:/Godot', 'D:/Godot', 'C:/Program Files/Godot');
    const wg = path.join(process.env.LOCALAPPDATA || '', 'Microsoft/WinGet/Packages');
    for (const k of listele(wg)) if (/^GodotEngine\.GodotEngine/i.test(k)) kl.push(path.join(wg, k));
  } else kl.push('/Applications/Godot.app/Contents/MacOS', path.join(ev, 'Applications/Godot.app/Contents/MacOS'));
  for (const k of kl) for (const ad of listele(k).sort().reverse())
    if (win ? /^godot.*\.exe$/i.test(ad) : /^godot/i.test(ad)) o.push(path.join(k, ad));
  // Windows'ta çıktıyı konsola veren sürüm yanındaysa o kullanılır.
  return o.filter(Boolean).flatMap(y => win ? [y.replace(/\.exe$/i, '_console.exe'), y] : [y]).filter(dosya);
}

const istenen = /config\/features=PackedStringArray\("(\d+\.\d+)"/.exec(fs.readFileSync(path.join(KOK, 'project.godot'), 'utf8'))?.[1];
function bul() {
  const baska = [];
  for (const y of [...new Set(adaylar())]) {
    const s = (spawnSync(y, ['--version'], { encoding: 'utf8', timeout: 20000 }).stdout || '').trim().split(/\r?\n/).pop();
    if (s?.startsWith(istenen + '.')) return { y, s };
    if (s) baska.push(`${y} (${s})`);
  }
  console.log(`SONUÇ: ÇALIŞTIRILAMADI. Godot ${istenen}.x bulunamadı.`);
  if (baska.length) console.log(`Uymayan sürüm var, projeyi dönüştürmesin diye kullanılmadı: ${baska.join(', ')}`);
  console.log('Yolunu GODOT ortam değişkenine ya da .claude/yerel.json içine {"godot": "..."} diye yaz.');
  process.exit(3);
}

const HATA = /SCRIPT ERROR|Parse Error|(^|\s)ERROR:|Failed to load script/;
// tekrar: hataların hepsi buna uyuyorsa sınav bir kez daha koşulur; ikincide de çıkarsa kalır.
function kos(g, ad, arg, sart, sure, tekrar) {
  return new Promise(bitti => {
    const bas = Date.now(), c = spawn(g.y, arg, { cwd: KOK, windowsHide: true });
    let o = '', doldu = false, tamam = false;
    const say = setTimeout(() => { doldu = true; c.kill(); }, sure * 1000);
    c.stdout.on('data', d => o += d); c.stderr.on('data', d => o += d);
    const son = kod => {
      if (tamam) return; tamam = true; clearTimeout(say);
      const sat = o.split(/\r?\n/), h = sat.filter(l => HATA.test(l)), m = sart?.exec(o), neden = [];
      if (doldu) neden.push(`${sure} saniyede bitmedi`); else if (kod !== 0) neden.push(`çıkış kodu ${kod}`);
      if (sart && !m) neden.push('beklenen sonuç satırı yok');
      if (h.length) neden.push(`${h.length} hata satırı`);
      if (tekrar && kod === 0 && h.length && neden.length === 1 && h.every(l => tekrar.test(l))) {
        console.log(`YİNE   ${ad}: ${h[0].trim()}`);
        return bitti(kos(g, ad, arg, sart, sure));
      }
      const gecti = !neden.length, uyari = sat.filter(l => /WARNING:/.test(l)).length;
      console.log(`${gecti ? 'GEÇTİ ' : 'KALDI '} ${ad}: ${gecti ? m?.[0] || 'hata yok' : neden.join(', ')} (${((Date.now() - bas) / 1000).toFixed(1)} sn${uyari ? `, ${uyari} uyarı` : ''})`);
      if (!gecti) console.log((h.length ? h.slice(0, 15) : sat.filter(Boolean).slice(-15)).map(l => '    ' + l).join('\n'));
      bitti(gecti);
    };
    c.on('error', e => { o += '\nERROR: ' + e.message; son(1); }); c.on('close', son);
  });
}

const EKRANSIZ = process.env.GODOT_EKRANSIZ === '1';
// Ekransız kapanışta ses iş parçacığı seyrek olarak geç bırakıyor. Gerçek sızıntı ikinci koşuda da çıkar.
const GEC_BIRAKMA = /resources still in use at exit/;
const IS = {
  'ice-aktar': g => kos(g, 'içe aktarma', ['--headless', '--path', '.', '--import'], null, 420),
  esitlik: g => kos(g, 'esitlik.gd', ['--headless', '--path', '.', '-s', 'res://test/esitlik.gd'], /durum [1-9]\d*, fark 0(?!\d)/, 180),
  kayit: g => kos(g, 'kayit.gd', ['--headless', '--path', '.', '-s', 'res://test/kayit.gd'], /kayit [1-9]\d*, hata 0(?!\d)/, 180),
  acilis: g => kos(g, EKRANSIZ ? 'açılış (ekransız)' : 'açılış', [...(EKRANSIZ ? ['--headless'] : []), '--path', '.', '--quit-after', '600'], null, 120, EKRANSIZ ? GEC_BIRAKMA : null),
};
if (is !== 'bul' && is !== 'hepsi' && !IS[is]) { console.log('Bilinmeyen iş: ' + is); process.exit(1); }
const g = bul();
console.log(`Godot ${g.s}`);
if (is === 'bul') { console.log(g.y); process.exit(0); }
let ok;
if (is === 'hepsi') {
  const ilk = !fs.existsSync(path.join(KOK, '.godot'));
  ok = await IS['ice-aktar'](g);
  // İlk içe aktarmada sınıf listesi daha yokken geçici hata çıkabilir; bir kez daha bakılır.
  if (!ok && ilk) { console.log('İlk içe aktarmaydı, bir kez daha deneniyor.'); ok = await IS['ice-aktar'](g); }
  // Üçü birbirinden bağımsızdır; içe aktarma bittikten sonra aynı anda koşar.
  if (ok) ok = (await Promise.all(['esitlik', 'kayit', 'acilis'].map(k => IS[k](g)))).every(Boolean);
  else console.log('İçe aktarma kaldığı için öteki sınavlar koşulmadı.');
} else ok = await IS[is](g);
console.log('SONUÇ: ' + (ok ? 'GEÇTİ' : 'KALDI'));
process.exit(ok ? 0 : 1);
