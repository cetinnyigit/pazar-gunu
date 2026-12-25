// iPhone uygulamasının çalıştırılabilir dosyasını (Mach-O) okur: mimari, hedef platform, şifreleme, imza yeri.
// Apple'ın araçlarına gerek duymaz; ios.mjs IPA'yı bununla denetler.
const PLATFORM = { 1: 'macOS', 2: 'iOS', 6: 'Mac Catalyst', 7: 'iOS Simulator' };
const surumYaz = v => `${v >> 16}.${(v >> 8) & 255}`;

// Mach-O değilse null. Çok mimarili (fat) dosyada yalnız { fat: true } döner.
export function machO(b) {
  if (b.length < 32) return null;
  const im = b.readUInt32LE(0);
  if (im === 0xbebafeca || im === 0xbfbafeca) return { fat: true };
  if (im !== 0xfeedfacf) return null;
  const cpu = b.readUInt32LE(4), n = b.readUInt32LE(16), boy = b.readUInt32LE(20);
  const o = { mimari: cpu === 0x0100000c ? ((b.readUInt32LE(8) & 0xffffff) === 2 ? 'arm64e' : 'arm64') : cpu === 0x01000007 ? 'x86_64' : 'cpu ' + cpu, tur: b.readUInt32LE(12), platform: '', enDusuk: '', sifreli: false, imzali: false, yer: 0 };
  let ilk = Infinity;
  for (let i = 0, k = 32; i < n; i++) {
    const c = b.readUInt32LE(k), l = b.readUInt32LE(k + 4);
    if (c === 0x32) { o.platform = PLATFORM[b.readUInt32LE(k + 8)] || 'platform ' + b.readUInt32LE(k + 8); o.enDusuk = surumYaz(b.readUInt32LE(k + 12)); }
    else if (c === 0x25) { o.platform = 'iOS'; o.enDusuk = surumYaz(b.readUInt32LE(k + 8)); }
    else if (c === 0x2c) o.sifreli = b.readUInt32LE(k + 16) !== 0;
    else if (c === 0x1d) o.imzali = true;
    else if (c === 0x19) for (let s = 0, a = k + 72; s < b.readUInt32LE(k + 64); s++, a += 80) { const y = b.readUInt32LE(a + 48); if (y) ilk = Math.min(ilk, y); }
    k += l;
  }
  // İmzalayan araç buraya 16 baytlık bir kayıt ekler; yer yoksa uygulama yeniden imzalanamaz.
  o.yer = ilk === Infinity ? 0 : ilk - 32 - boy;
  return o;
}
