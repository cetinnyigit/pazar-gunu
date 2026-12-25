// Geliştiricinin kendi hata ayıklama APK'sını alır ve paketi doğrular: node .claude/betik/apk.mjs [ege|yigit]
// Kim olduğu verilmezse .claude/yerel.json içindeki {"gelistirici": "ege"} okunur; o dosya depoya girmez.
// APK depo dışına yazılır: yanındaki pazar-gunu-cikti klasörüne ya da yerel.json içindeki "cikti" yoluna.
// Profiller export_presets.cfg içindedir. "Android" yayın içindir, bu betik onu kullanmaz.
// Çıkış: 0 geçti, 1 kaldı, 3 çalıştırılamadı.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { KOK, ANA, dur, yerelOku, profiller, godotBul, surum } from './profil.mjs';

const yerel = yerelOku();

// ---- profiller ----
const { hepsi, yayin } = profiller('Android', 'package/unique_name', ['package/name']);
const kisiler = hepsi.filter(p => p !== yayin).map(p => p['package/unique_name'].slice(ANA.length + 1));
const kim = process.argv[2] || yerel.gelistirici;
if (!kisiler.includes(kim)) dur(3, `Kimin APK'sı? .claude/yerel.json içine {"gelistirici": "..."} yaz. Olanlar: ${kisiler.join(', ')}`);
const paket = `${ANA}.${kim}`, sec = hepsi.find(p => p['package/unique_name'] === paket);

// ---- paket ----
const g = godotBul(), godot = g.yol;
const klasor = path.resolve(KOK, yerel.cikti || '../pazar-gunu-cikti'), apk = path.join(klasor, `pazar-gunu-${surum}-${kim}-debug.apk`);
fs.mkdirSync(klasor, { recursive: true });
// Paket alınamazsa eski dosya yenisi sanılmasın.
for (const y of [apk, apk + '.idsig']) fs.rmSync(y, { force: true });
const r = spawnSync(godot, ['--headless', '--path', '.', '--export-debug', sec.name, apk], { cwd: KOK, encoding: 'utf8', timeout: 300000, maxBuffer: 1 << 28, windowsHide: true });
const cikti = (r.stdout || '') + (r.stderr || ''), hata = cikti.split(/\r?\n/).filter(l => /ERROR:|Parse Error/.test(l));
if (r.status !== 0 || hata.length || !fs.existsSync(apk)) dur(1, `Paket alınamadı (çıkış ${r.status}).\n` + (hata.length ? hata : cikti.split(/\r?\n/).filter(Boolean)).slice(-15).join('\n'));

// ---- doğrulama ----
const arac = /^(.*[\\/]build-tools[\\/][^\\/]+)[\\/]apksigner/m.exec(cikti)?.[1];
if (!arac) dur(1, 'İmza aracı çıktıda bulunamadı, paket doğrulanamadı.');
const win = process.platform === 'win32', ev = os.homedir();
// apksigner Java ister. JAVA_HOME yoksa Godot'nun Editör Ayarları'ndaki yol kullanılır.
let java = process.env.JAVA_HOME;
const ayar = win ? path.join(process.env.APPDATA || '', 'Godot') : process.platform === 'darwin' ? path.join(ev, 'Library/Application Support/Godot') : path.join(process.env.XDG_CONFIG_HOME || path.join(ev, '.config'), 'godot');
if (!java) try { java = JSON.parse(`"${/^export\/android\/java_sdk_path = "(.*)"/m.exec(fs.readFileSync(path.join(ayar, `editor_settings-${/^Godot (\d+\.\d+)/.exec(g.surum)[1]}.tres`), 'utf8'))[1]}"`); } catch {}
const imza = spawnSync(`"${path.join(arac, 'apksigner' + (win ? '.bat' : ''))}" verify "${apk}"`, { shell: true, encoding: 'utf8', env: java ? { ...process.env, JAVA_HOME: path.normalize(java) } : process.env });
const bilgi = spawnSync(path.join(arac, 'aapt2' + (win ? '.exe' : '')), ['dump', 'badging', apk], { encoding: 'utf8' }).stdout || '';
const izin = [...bilgi.matchAll(/^uses-permission: name='([^']+)'/gm)].map(m => m[1]), gelen = /^package: name='([^']+)'/m.exec(bilgi)?.[1];
const bak = [['paket adı', gelen === paket, gelen], ['izinler', izin.join() === 'android.permission.VIBRATE', izin.join(', ')], ['imza', imza.status === 0, imza.status === 0 ? 'geçerli' : ((imza.stderr || '') + (imza.stdout || '')).trim()], ['ad', bilgi.includes(`application-label:'${sec['package/name']}'`), sec['package/name']]];
for (const [ad, ok, v] of bak) console.log(`${ok ? 'GEÇTİ ' : 'KALDI '} ${ad}: ${v}`);
console.log(`${apk} (${(fs.statSync(apk).size / 1e6).toFixed(0)} MB)`);
if (bak.some(x => !x[1])) dur(1, 'Paket beklenen gibi değil.');
console.log('SONUÇ: GEÇTİ. Telefonda denenmedi.');
