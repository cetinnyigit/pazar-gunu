// Geliştirme ortamında ne var, ne yok: node .claude/betik/ortam.mjs
// Yalnız okur ve yazar; bir şey kurmaz. Kişisel yolları göstermez.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), win = process.platform === 'win32', ev = os.homedir();
const calis = (k, a) => { const r = spawnSync(k, a, { encoding: 'utf8', timeout: 20000, windowsHide: true }); return r.error || r.status !== 0 ? '' : (r.stdout + r.stderr).trim().split(/\r?\n/)[0]; };
const liste = k => { try { return fs.readdirSync(k); } catch { return []; } };
const yaz = (ad, v, not = '') => console.log(`${v ? 'VAR ' : 'YOK '} ${ad.padEnd(24)} ${v || not}`);

const g = spawnSync(process.execPath, [path.join(KOK, '.claude/betik/godot.mjs'), 'bul'], { encoding: 'utf8' });
yaz('Godot 4.7.x', g.status === 0 && g.stdout.split(/\r?\n/)[0], 'Godot sınavları koşamaz');
const ver = win ? path.join(process.env.APPDATA || '', 'Godot/export_templates') : process.platform === 'darwin' ? path.join(ev, 'Library/Application Support/Godot/export_templates') : path.join(ev, '.local/share/godot/export_templates');
yaz('Dışa aktarma kalıpları', liste(ver).join(', '), 'paket alınamaz');
yaz('Git', calis('git', ['--version']));
yaz('Node.js', process.version);
const py = ['python', 'python3'].find(k => calis(k, ['--version']).startsWith('Python'));
yaz('Python', py && calis(py, ['--version']));
yaz('gdtoolkit', py && calis(py, ['-c', 'from importlib.metadata import version;print(version("gdtoolkit"))']), 'isteğe bağlı');
let pw = '';
try { pw = JSON.parse(fs.readFileSync(path.join(process.env.PLAYWRIGHT_KLASORU || path.join(KOK, 'node_modules'), 'playwright/package.json'))).version; } catch {}
yaz('Playwright (node)', pw, 'yalnız arac/aktar.mjs için gerekir');
const jdk = process.env.JAVA_HOME && calis(path.join(process.env.JAVA_HOME, 'bin/java'), ['-version']) || calis('java', ['-version']);
const jd = liste(path.join(ev, '.jdks'));
yaz('JDK', jdk, jd.length ? `PATH ve JAVA_HOME'da yok; ~/.jdks içinde: ${jd.join(', ')}` : 'Android derlemesi için 17 önerilir');
const sdk = [process.env.ANDROID_HOME, process.env.ANDROID_SDK_ROOT, win ? path.join(process.env.LOCALAPPDATA || '', 'Android/Sdk') : path.join(ev, process.platform === 'darwin' ? 'Library/Android/sdk' : 'Android/Sdk')].find(k => k && fs.existsSync(k));
yaz('Android SDK', sdk && 'platform: ' + (liste(path.join(sdk, 'platforms')).join(', ') || '-') + ' | build-tools: ' + (liste(path.join(sdk, 'build-tools')).join(', ') || '-'));
yaz('adb', calis('adb', ['--version']) || (sdk && fs.existsSync(path.join(sdk, 'platform-tools')) && 'SDK içinde'), 'telefonda deneme için gerekir');
if (process.platform === 'darwin') yaz('Xcode', calis('xcodebuild', ['-version']), 'iPhone derlemesi için gerekir');
yaz('export_presets.cfg', fs.existsSync(path.join(KOK, 'export_presets.cfg')) && 'depoda', 'dışa aktarma ayarı henüz yapılmamış');
