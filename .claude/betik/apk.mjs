// Geliştiricinin kendi hata ayıklama APK'sını alır ve paketi doğrular: node .claude/betik/apk.mjs [ege|yigit]
// Kim olduğu verilmezse .claude/yerel.json içindeki {"gelistirici": "ege"} okunur; o dosya depoya girmez.
// APK depo dışına yazılır: yanındaki pazar-gunu-cikti klasörüne ya da yerel.json içindeki "cikti" yoluna.
// Profiller export_presets.cfg içindedir. "Android" yayın içindir, bu betik onu kullanmaz.
// Çıkış: 0 geçti, 1 kaldı, 3 çalıştırılamadı.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), ANA = 'com.pazargunu.oyun';
const dur = (kod, m) => { console.log(`SONUÇ: ${kod === 3 ? 'ÇALIŞTIRILAMADI' : 'KALDI'}. ${m}`); process.exit(kod); };

let yerel = {};
const yy = path.join(KOK, '.claude/yerel.json');
if (fs.existsSync(yy)) try { yerel = JSON.parse(fs.readFileSync(yy, 'utf8')); } catch (e) { dur(3, '.claude/yerel.json okunamadı: ' + e.message); }

// ---- profiller ----
const profil = {}, bolum = fs.readFileSync(path.join(KOK, 'export_presets.cfg'), 'utf8').replace(/\r/g, '').split(/^\[preset\.(\d+)(\.options)?\]$/m);
for (let i = 1; i < bolum.length; i += 3) Object.assign(profil[bolum[i]] ??= {}, Object.fromEntries(bolum[i + 2].split('\n').filter(l => l.includes('=')).map(l => [l.slice(0, l.indexOf('=')), l.slice(l.indexOf('=') + 1).replace(/^"|"$/g, '')])));
const hepsi = Object.values(profil), yayin = hepsi.find(p => p.name === 'Android');
if (yayin?.['package/unique_name'] !== ANA) dur(1, `"Android" profilinin paket adı ${ANA} olmalı.`);
// Profiller yalnız ad ve paket adında ayrılır; biri değişip öteki unutulursa burada görünür.
for (const p of hepsi) for (const k of new Set([...Object.keys(p), ...Object.keys(yayin)]))
  if (!['name', 'package/name', 'package/unique_name', 'export_path'].includes(k) && p[k] !== yayin[k]) dur(1, `"${p.name}" profili "Android" profilinden ayrılmış: ${k}`);
const kisiler = hepsi.filter(p => p !== yayin).map(p => p['package/unique_name'].slice(ANA.length + 1));
const kim = process.argv[2] || yerel.gelistirici;
if (!kisiler.includes(kim)) dur(3, `Kimin APK'sı? .claude/yerel.json içine {"gelistirici": "..."} yaz. Olanlar: ${kisiler.join(', ')}`);
const paket = `${ANA}.${kim}`, sec = hepsi.find(p => p['package/unique_name'] === paket);

// ---- paket ----
const b = spawnSync(process.execPath, [path.join(KOK, '.claude/betik/godot.mjs'), 'bul'], { encoding: 'utf8' });
if (b.status !== 0) { console.log(b.stdout.trim()); process.exit(3); }
const godot = b.stdout.trim().split(/\r?\n/)[1];
const surum = /config\/version="([^"]+)"/.exec(fs.readFileSync(path.join(KOK, 'project.godot'), 'utf8'))[1];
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
if (!java) try { java = JSON.parse(`"${/^export\/android\/java_sdk_path = "(.*)"/m.exec(fs.readFileSync(path.join(ayar, `editor_settings-${/^Godot (\d+\.\d+)/.exec(b.stdout)[1]}.tres`), 'utf8'))[1]}"`); } catch {}
const imza = spawnSync(`"${path.join(arac, 'apksigner' + (win ? '.bat' : ''))}" verify "${apk}"`, { shell: true, encoding: 'utf8', env: java ? { ...process.env, JAVA_HOME: path.normalize(java) } : process.env });
const bilgi = spawnSync(path.join(arac, 'aapt2' + (win ? '.exe' : '')), ['dump', 'badging', apk], { encoding: 'utf8' }).stdout || '';
const izin = [...bilgi.matchAll(/^uses-permission: name='([^']+)'/gm)].map(m => m[1]), gelen = /^package: name='([^']+)'/m.exec(bilgi)?.[1];
const bak = [['paket adı', gelen === paket, gelen], ['izinler', izin.join() === 'android.permission.VIBRATE', izin.join(', ')], ['imza', imza.status === 0, imza.status === 0 ? 'geçerli' : ((imza.stderr || '') + (imza.stdout || '')).trim()], ['ad', bilgi.includes(`application-label:'${sec['package/name']}'`), sec['package/name']]];
for (const [ad, ok, v] of bak) console.log(`${ok ? 'GEÇTİ ' : 'KALDI '} ${ad}: ${v}`);
console.log(`${apk} (${(fs.statSync(apk).size / 1e6).toFixed(0)} MB)`);
if (bak.some(x => !x[1])) dur(1, 'Paket beklenen gibi değil.');
console.log('SONUÇ: GEÇTİ. Telefonda denenmedi.');
