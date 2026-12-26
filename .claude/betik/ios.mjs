// iPhone paketi: node .claude/betik/ios.mjs [proje|derle|cihaz] [ege|yigit|yayin]
//   proje  Xcode projesini üretir ve içini denetler. Her bilgisayarda çalışır (olağan iş).
//   derle  Gerçek iPhone için imzasız derler ve IPA yapar. Mac ve Xcode ister; Apple hesabı istemez.
//          IPA olduğu gibi kurulmaz, önce yeniden imzalanır (Windows'ta Sideloadly, bak IOS_SETUP.md).
//   cihaz  Telefona kurulabilen, imzalı hata ayıklama uygulaması. Mac, Xcode, Xcode'da açık Apple hesabı ve Team ID ister.
// .claude/yerel.json (depoya girmez): {"gelistirici": "ege", "apple_team": "10 harflik Team ID"}. Team ID APPLE_TEAM_ID ile de verilir.
// Çıktı depo dışına yazılır: yanındaki pazar-gunu-cikti klasörüne ya da yerel.json içindeki "cikti" yoluna.
// Çıkış: 0 geçti, 1 kaldı, 3 çalıştırılamadı.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { machO } from './macho.mjs';
import { pbxHata } from './pbx.mjs';
import { KOK, ANA, dur, yerelOku, profiller, godotBul, surum } from './profil.mjs';

const GODOT = '4.7.2', YER_TUTUCU = 'TEAMIDYOK0', AD = 'PazarGunu', mac = process.platform === 'darwin';
const arg = process.argv.slice(2), is = ['proje', 'derle', 'cihaz'].includes(arg[0]) ? arg.shift() : 'proje', yerel = yerelOku();
const sat = (ok, ad, v) => (console.log(`${ok === null ? 'BAK   ' : ok ? 'GEÇTİ ' : 'KALDI '} ${ad}: ${v}`), ok !== false);
const cal = (k, a, sn = 60, cwd = KOK) => { const r = spawnSync(k, a, { cwd, encoding: 'utf8', timeout: sn * 1000, maxBuffer: 1 << 28 }); return { ok: !r.error && r.status === 0, o: ((r.stdout || '') + (r.stderr || '')).trim() || r.error?.message || '' }; };

// ---- kim ----
const { hepsi, yayin } = profiller('iOS', 'application/bundle_identifier', ['custom_features']);
const kim = arg[0] || yerel.gelistirici, kisiler = hepsi.filter(p => p !== yayin).map(p => p.custom_features);
const sec = kim === 'yayin' ? yayin : hepsi.find(p => p !== yayin && p.custom_features === kim);
if (!sec) dur(3, `Kimin sürümü? .claude/yerel.json içine {"gelistirici": "..."} yaz. Olanlar: ${kisiler.join(', ')}, yayin`);
const kimlik = sec['application/bundle_identifier'], beklenen = ANA + (sec === yayin ? '' : '.' + kim);
if (kimlik !== beklenen) dur(1, `"${sec.name}" profilinin kimliği ${beklenen} olmalı, ${kimlik} yazıyor.`);
// Ücretsiz hesapla alınan kimlik o hesaba bağlanır; yayın adı stüdyonun hesabına kalmalı.
if (is === 'cihaz' && sec === yayin) dur(3, 'Yayın kimliği kişisel hesapla telefona kurulmaz. ege ya da yigit seç.');

// ---- ortam ----
const g = godotBul(), kalipAdi = /^Godot (\d+(?:\.\d+)+\.[a-z]+\d*)/.exec(g.surum)?.[1] || '';
if (!sat(kalipAdi === GODOT + '.stable', 'Godot', g.surum.replace('Godot ', ''))) dur(3, `Godot ${GODOT} gerekir; kalıplar yalnız kendi sürümüyle çalışır.`);
const ev = os.homedir(), veri = process.platform === 'win32' ? path.join(process.env.APPDATA || '', 'Godot') : mac ? path.join(ev, 'Library/Application Support/Godot') : path.join(process.env.XDG_DATA_HOME || path.join(ev, '.local/share'), 'godot');
const kalip = path.join(veri, 'export_templates', kalipAdi, 'ios.zip');
if (!sat(fs.existsSync(kalip), 'Dışa aktarma kalıbı', `${kalipAdi}/ios.zip`)) dur(3, 'Godot içinde Editor > Manage Export Templates ile kur.');
const team = process.env.APPLE_TEAM_ID || yerel.apple_team || '';
if (team && !/^[A-Z0-9]{10}$/.test(team)) dur(3, 'Team ID on büyük harf ya da rakamdır; hesap adı değildir.');
if (is !== 'proje') {
  if (!mac) dur(3, `"${is}" Mac ister. Bu bilgisayarda yalnız "proje" çalışır.`);
  const x = cal('xcodebuild', ['-version']);
  if (!sat(x.ok, 'Xcode', x.o.split('\n')[0])) dur(3, 'Xcode App Store\'dan kurulur, bir kez açılır. Kuruluysa: sudo xcode-select -s /Applications/Xcode.app');
  if (+/Xcode (\d+)/.exec(x.o)?.[1] < 26) sat(null, 'Xcode', 'App Store yüklemesi Xcode 26 ister; telefonda deneme eskisiyle de olabilir');
  const s = cal('xcrun', ['--sdk', 'iphoneos', '--show-sdk-version']);
  if (!sat(s.ok, 'iOS SDK', s.o)) dur(3, 'Xcode > Settings > Components içinden iOS kur.');
}
if (is === 'cihaz') {
  if (!sat(!!team, 'Team ID', team ? 'verilmiş' : 'yok')) dur(3, '.claude/yerel.json içine {"apple_team": "..."} yaz. Nereden bulunur: IOS_SETUP.md');
  const n = (cal('security', ['find-identity', '-v', '-p', 'codesigning']).o.match(/"(Apple Development|iPhone Developer)/g) || []).length;
  sat(n ? true : null, 'İmza sertifikası', n ? `${n} geliştirme sertifikası` : 'yok; Xcode hesabı açıksa derlerken kendisi oluşturur');
}

// ---- Xcode projesi ----
const klasor = path.join(path.resolve(KOK, yerel.cikti || '../pazar-gunu-cikti'), `ios-${kim}`), ic = path.join(klasor, AD), pbx = path.join(klasor, AD + '.xcodeproj/project.pbxproj'), pck = path.join(klasor, AD + '.pck');
fs.mkdirSync(klasor, { recursive: true });
// Üretim yarıda kalırsa eskisi yenisi sanılmasın.
for (const y of [pbx, pck]) fs.rmSync(y, { force: true });
const r = spawnSync(g.yol, ['--headless', '--path', '.', sec === yayin ? '--export-release' : '--export-debug', sec.name, path.join(klasor, AD + '.ipa')], { cwd: KOK, encoding: 'utf8', timeout: 300000, maxBuffer: 1 << 28, windowsHide: true });
const cikti = (r.stdout || '') + (r.stderr || ''), hata = cikti.split(/\r?\n/).filter(l => /ERROR:|Parse Error/.test(l));
if (r.status !== 0 || hata.length || !fs.existsSync(pbx) || !fs.existsSync(pck)) dur(1, `Xcode projesi üretilemedi (çıkış ${r.status}).\n` + (hata.length ? hata : cikti.split(/\r?\n/).filter(Boolean)).slice(-15).join('\n'));

const oku = f => fs.readFileSync(f, 'utf8'), degis = (f, fn) => fs.writeFileSync(f, fn(oku(f)));
// Profildeki yer tutucunun yerine gerçek Team ID. Yoksa boş kalır, takım Xcode'da elle seçilir.
// Boş değer "" yazılır; "DevelopmentTeam = ;" Xcode'un projeyi hiç açamamasına yol açar.
degis(pbx, t => t.replaceAll(`= ${YER_TUTUCU};`, `= ${team || '""'};`).replaceAll(YER_TUTUCU, team));
degis(path.join(ic, 'export_options.plist'), t => t.replaceAll(YER_TUTUCU, team));
// Godot kamera, mikrofon ve fotoğraf açıklamasını boş da olsa yazar. Oyun hiçbirini kullanmaz.
const plist = path.join(ic, AD + '-Info.plist');
degis(plist, t => t.replace(/\s*<key>NS\w+UsageDescription<\/key>\s*<string>\s*<\/string>/g, ''));
const diller = fs.readdirSync(ic).filter(d => d.endsWith('.lproj')).map(d => path.join(ic, d, 'InfoPlist.strings')).filter(f => fs.existsSync(f));
for (const f of diller) degis(f, t => t.replace(/^NS\w+UsageDescription = "";\r?\n/gm, ''));

// ---- denetim ----
const p = oku(pbx), pl = oku(plist), alan = k => [...new Set([...p.matchAll(new RegExp(`\\b${k} = "?([^";]*)"?;`, 'g'))].map(m => m[1]))].join(', ');
const ad = sec === yayin ? 'config/name' : 'config/name.' + kim, gorunen = new RegExp(`^${ad.replace('.', '\\.')}="(.*)"`, 'm').exec(oku(path.join(KOK, 'project.godot')))?.[1];
const yon = /UISupportedInterfaceOrientations<\/key>\s*<array>([\s\S]*?)<\/array>/.exec(pl)?.[1].match(/UIInterface\w+/g) || [];
const izin = [...new Set([pl, ...diller.map(oku)].join('\n').match(/NS\w+UsageDescription/g) || [])];
const ikonYeri = path.join(ic, 'Images.xcassets/AppIcon.appiconset'), ikonlar = JSON.parse(oku(path.join(ikonYeri, 'Contents.json'))).images, buyuk = ikonlar.find(i => i.size === '1024x1024');
const ikonEksik = ikonlar.filter(i => !fs.existsSync(path.join(ikonYeri, i.filename))).length, en = buyuk && fs.readFileSync(path.join(ikonYeri, buyuk.filename)).readUInt32BE(16);
const gizlilik = [path.join(klasor, 'PrivacyInfo.xcprivacy'), path.join(ic, 'PrivacyInfo.xcprivacy')].find(f => fs.existsSync(f));
const lib = fs.readdirSync(klasor).concat(fs.readdirSync(ic)).filter(f => f.endsWith('.xcframework'));
// Pakette olması gerekenler: içe aktarılan her kaynak, her betik ve her JSON.
const paket = fs.readFileSync(pck), disi = /^(test|arac|prototip|ios)\//;
const depo = cal('git', ['-C', KOK, 'ls-files']).o.split(/\r?\n/).filter(f => !disi.test(f) && !f.startsWith('.'));
const gerek = depo.filter(f => /\.(import|gd|json)$/.test(f)).map(f => f.replace(/\.gd$/, '.gdc')), eksik = gerek.filter(f => !paket.includes(f));
const bozuk = pbxHata(p);
const bak = [
  ['proje dosyası', !bozuk, bozuk || 'baştan sona okundu'],
  ['kimlik', alan('PRODUCT_BUNDLE_IDENTIFIER') === kimlik, alan('PRODUCT_BUNDLE_IDENTIFIER')],
  ['ad', !!gorunen && alan('INFOPLIST_KEY_CFBundleDisplayName') === gorunen && diller.every(f => !/DisplayName/.test(oku(f)) || oku(f).includes(`"${gorunen}"`)), gorunen],
  ['sürüm', alan('MARKETING_VERSION') === surum, alan('MARKETING_VERSION')],
  ['en düşük iOS', alan('IPHONEOS_DEPLOYMENT_TARGET').split(', ').includes(sec['application/min_ios_version']), alan('IPHONEOS_DEPLOYMENT_TARGET')],
  ['yön', yon.join() === 'UIInterfaceOrientationPortrait', yon.join(', ')],
  ['izin açıklamaları', !izin.length, izin.join(', ') || 'yok, oyun izin istemez'],
  ['imzalama', alan('CODE_SIGN_STYLE').includes('Automatic') && !p.includes(YER_TUTUCU), `otomatik, takım ${team ? 'yazıldı' : 'boş (Xcode\'da seçilir)'}`],
  ['ikon', !ikonEksik && en === 1024, `${ikonlar.length} boy, en büyüğü ${en}`],
  ['gizlilik bildirimi', !!gizlilik && !/<array>\s*<\/array>/.test(/NSPrivacyAccessedAPITypes[\s\S]*?NSPrivacyTracking/.exec(oku(gizlilik))?.[0] || ''), gizlilik ? 'var' : 'yok'],
  ['Godot kitaplığı', lib.length > 0, lib.join(', ')],
  ['oyun dosyaları', gerek.length > 400 && !eksik.length, `${gerek.length} dosya, eksik ${eksik.length}${eksik.length ? ': ' + eksik.slice(0, 5).join(', ') : ''}`],
];
if (bak.map(b => sat(b[1], b[0], b[2])).includes(false)) dur(1, 'Xcode projesi beklenen gibi değil.');
console.log(path.join(klasor, AD + '.xcodeproj'));
if (is === 'proje') { console.log('SONUÇ: GEÇTİ. Xcode projesi hazır; derlenmedi, telefonda denenmedi.'); process.exit(0); }

// ---- derleme (yalnız Mac) ----
const yap = sec === yayin ? 'Release' : 'Debug', dd = path.join(klasor, 'derleme'), gunluk = path.join(klasor, 'xcodebuild.log'), app = path.join(dd, `Build/Products/${yap}-iphoneos/${AD}.app`);
fs.rmSync(app, { recursive: true, force: true });
// Günlük derleme sürerken yazılır; iş yarıda kesilirse de elde kalır.
const fd = fs.openSync(gunluk, 'w');
const d = spawnSync('xcodebuild', ['-project', path.join(klasor, AD + '.xcodeproj'), '-scheme', AD, '-configuration', yap, '-destination', 'generic/platform=iOS', '-derivedDataPath', dd,
  ...(is === 'cihaz' ? ['-allowProvisioningUpdates'] : ['ARCHS=arm64', 'ENABLE_DEBUG_DYLIB=NO', 'CODE_SIGNING_ALLOWED=NO']), 'build'], { stdio: ['ignore', fd, fd], timeout: 1800000 });
fs.closeSync(fd);
const x = { ok: !d.error && d.status === 0, o: (oku(gunluk) + (d.error ? '\n' + d.error.message : '')).trim() };
if (!x.ok || !fs.existsSync(app)) dur(1, `Xcode derleyemedi. Tamamı: ${gunluk}\n` + (x.o.split('\n').filter(l => /error:|No Account|No profiles|FAILED/.test(l)).slice(0, 12).join('\n') || x.o.split('\n').slice(-15).join('\n')));
if (is === 'derle') ipaYap();
const gelen = cal('plutil', ['-extract', 'CFBundleIdentifier', 'raw', path.join(app, 'Info.plist')]).o, son = [sat(gelen === kimlik, 'uygulama kimliği', gelen)];
const im = cal('codesign', ['--verify', '--deep', '--strict', app]);
son.push(sat(im.ok, 'imza', im.ok ? 'geçerli' : im.o));
const bitis = /<key>ExpirationDate<\/key>\s*<date>([^<]+)/.exec(cal('security', ['cms', '-D', '-i', path.join(app, 'embedded.mobileprovision')]).o)?.[1];
son.push(sat(!!bitis, 'telefonda çalışma süresi', bitis ? bitis + ' tarihine kadar' : 'imza profili okunamadı'));
if (son.includes(false)) dur(1, 'Uygulama beklenen gibi değil.');
console.log(app);
console.log(`Kurmak için: xcrun devicectl list devices, sonra xcrun devicectl device install app --device <kimlik> "${app}"`);
console.log('SONUÇ: GEÇTİ. Telefonda denenmedi.');

// ---- imzasız IPA ----
// Standart yapı: kökte yalnız Payload/, içinde tek .app. Denetim, arşivden yeniden açılan kopyada yapılır.
function ipaYap() {
  const ipa = path.join(path.dirname(klasor), `pazar-gunu-${surum}-${kim}-unsigned.ipa`), hazir = path.join(klasor, 'ipa'), acik = path.join(klasor, 'ipa-denetim');
  for (const y of [ipa, hazir, acik]) fs.rmSync(y, { recursive: true, force: true });
  fs.mkdirSync(path.join(hazir, 'Payload'), { recursive: true }); fs.mkdirSync(acik);
  for (const [k, a, c] of [['ditto', [app, path.join(hazir, 'Payload', AD + '.app')]], ['zip', ['-q', '-r', '-y', '-X', ipa, 'Payload'], hazir], ['unzip', ['-q', ipa, '-d', acik]]]) {
    const s = cal(k, a, 300, c); if (!s.ok) dur(1, `IPA yapılamadı (${k}): ${s.o}`);
  }
  const kok = fs.readdirSync(acik), ic2 = kok.includes('Payload') ? fs.readdirSync(path.join(acik, 'Payload')) : [], u = path.join(acik, 'Payload', ic2[0] || '');
  if (!sat(kok.join() === 'Payload' && ic2.length === 1 && ic2[0].endsWith('.app'), 'IPA yapısı', `${kok.join(', ')}/ içinde ${ic2.join(', ')}`)) dur(1, 'IPA standart yapıda değil.');
  const js = cal('plutil', ['-convert', 'json', '-o', '-', path.join(u, 'Info.plist')]);
  let i = {}; try { i = JSON.parse(js.o); } catch { dur(1, 'IPA içindeki Info.plist okunamadı: ' + js.o); }
  const yollar = fs.readdirSync(u, { recursive: true, withFileTypes: true }).filter(f => f.isFile()).map(f => path.join(f.parentPath, f.name));
  const ikili = yollar.map(f => ({ ad: path.relative(u, f), m: machO(fs.readFileSync(f)) })).filter(x => x.m), ana = ikili.find(x => x.ad === i.CFBundleExecutable), m = ana?.m || {};
  const var_ = a => fs.existsSync(path.join(u, a)), lipo = ana ? cal('lipo', ['-archs', path.join(u, ana.ad)]).o : '';
  const kotu = ikili.filter(x => x.m.fat || x.m.mimari !== 'arm64' || x.m.platform !== 'iOS' || x.m.sifreli || (!x.m.imzali && x.m.yer < 16)), ek = ['PlugIns', 'Extensions', 'Watch'].filter(var_), dylib = ikili.filter(x => x.ad.endsWith('.dylib')).map(x => x.ad);
  const s = [
    ['IPA kimliği', i.CFBundleIdentifier === kimlik && i.CFBundleDisplayName === gorunen, `${i.CFBundleIdentifier}, ${i.CFBundleDisplayName}`],
    ['cihaz hedefi', i.DTPlatformName === 'iphoneos' && (i.CFBundleSupportedPlatforms || []).join() === 'iPhoneOS' && (i.UIDeviceFamily || []).join() === '1', `${i.DTPlatformName}, iOS ${i.MinimumOSVersion} ve üstü`],
    ['çalıştırılabilir dosya', m.tur === 2 && (process.platform === 'win32' || !!(fs.statSync(path.join(u, ana.ad)).mode & 0o111)), i.CFBundleExecutable],
    ['mimari', ikili.length > 0 && !kotu.length && lipo === 'arm64', ikili.map(x => `${x.ad}: ${x.m.fat ? 'çok mimarili' : `${x.m.mimari}, ${x.m.platform} ${x.m.enDusuk}`}`).join('; ')],
    ['yeniden imzalanabilirlik', !!ana && !kotu.length && !ek.length && !dylib.length && !var_('embedded.mobileprovision'), `${ikili.some(x => x.m.sifreli) ? 'şifreli' : 'şifresiz'}, imza kaydı ${m.imzali ? 'var' : `yok, yeri ${m.yer} bayt`}, eklenti ${ek.join(', ') || 'yok'}, ayrı dylib ${dylib.join(', ') || 'yok'}`],
    ['oyun paketi', var_(AD + '.pck') && fs.readFileSync(path.join(u, AD + '.pck')).equals(fs.readFileSync(pck)), AD + '.pck, projedekiyle aynı'],
    ['ikon ve açılış', var_('Assets.car') && yollar.some(f => f.includes('.storyboardc')), 'Assets.car, açılış ekranı'],
  ].map(b => sat(b[1], b[0], b[2]));
  for (const y of [hazir, acik]) fs.rmSync(y, { recursive: true, force: true });
  if (s.includes(false)) { fs.rmSync(ipa, { force: true }); dur(1, 'IPA beklenen gibi değil, silindi.'); }
  console.log(`${ipa} (${(fs.statSync(ipa).size / 1e6).toFixed(0)} MB)`);
  console.log('SONUÇ: GEÇTİ. İmzasız IPA hazır; yeniden imzalanmadı, iPhone\'da denenmedi.');
  process.exit(0);
}
