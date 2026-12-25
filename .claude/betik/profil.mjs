// apk.mjs ve ios.mjs'in ortak işleri: kişisel ayar, dışa aktarma profilleri, Godot'nun yeri.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), ANA = 'com.pazargunu.oyun';
export const dur = (kod, m) => { console.log(`SONUÇ: ${kod === 3 ? 'ÇALIŞTIRILAMADI' : 'KALDI'}. ${m}`); process.exit(kod); };
export const surum = /config\/version="([^"]+)"/.exec(fs.readFileSync(path.join(KOK, 'project.godot'), 'utf8'))[1];

export function yerelOku() {
  const y = path.join(KOK, '.claude/yerel.json');
  if (!fs.existsSync(y)) return {};
  try { return JSON.parse(fs.readFileSync(y, 'utf8')); } catch (e) { dur(3, '.claude/yerel.json okunamadı: ' + e.message); }
}

// Bir platformun profilleri. Aynı platformdakiler yalnız ad ve paket adında (ve "ayri" alanlarda) ayrılır;
// biri değişip öteki unutulursa burada görünür.
export function profiller(platform, kimlik, ayri = []) {
  const p = {}, bolum = fs.readFileSync(path.join(KOK, 'export_presets.cfg'), 'utf8').replace(/\r/g, '').split(/^\[preset\.(\d+)(\.options)?\]$/m);
  for (let i = 1; i < bolum.length; i += 3) Object.assign(p[bolum[i]] ??= {}, Object.fromEntries(bolum[i + 2].split('\n').filter(l => l.includes('=')).map(l => [l.slice(0, l.indexOf('=')), l.slice(l.indexOf('=') + 1).replace(/^"|"$/g, '')])));
  const hepsi = Object.values(p).filter(x => x.platform === platform), yayin = hepsi.find(x => x.name === platform);
  if (yayin?.[kimlik] !== ANA) dur(1, `"${platform}" profilinin paket adı ${ANA} olmalı.`);
  for (const x of hepsi) for (const k of new Set([...Object.keys(x), ...Object.keys(yayin)]))
    if (!['name', 'export_path', kimlik, ...ayri].includes(k) && x[k] !== yayin[k]) dur(1, `"${x.name}" profili "${platform}" profilinden ayrılmış: ${k}`);
  return { hepsi, yayin };
}

export function godotBul() {
  const b = spawnSync(process.execPath, [path.join(KOK, '.claude/betik/godot.mjs'), 'bul'], { encoding: 'utf8' });
  if (b.status !== 0) { console.log(b.stdout.trim()); process.exit(3); }
  const [s, yol] = b.stdout.trim().split(/\r?\n/);
  return { surum: s, yol };
}
