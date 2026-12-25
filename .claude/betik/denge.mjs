// Denge ölçümü: basit bir oyuncu prototipin kurallarıyla (prototip/engine.js) baştan sona yolculuk yapar.
//   node .claude/betik/denge.mjs [oyun=24] [kim=cemile] [tohum=1] [sure=50] [oyuncu=acgozlu|rastgele] [--tam]
// Bu bir insan ölçümü değildir. Mutlak oran değil, leveller arası ve değişiklik öncesi/sonrası fark anlamlıdır.
// oyuncu=rastgele hamleyi, çırağı ve yerini rastgele seçer: alt sınır. Gerçek oyuncu ikisinin arasında bir yerdedir.
// oyuncu=acgozlu her hamlede bir adım ileri bakıp hasılatı ve hedefi en çok artıranı seçer. Güç, +5 hamle, erken paydos, çırak yenileme
// ve Nur'un gücünü kullanmaz. Süreli levelde her hamle 3,5 saniye sayılır (test/uret.js ile aynı). Bir levelde 3 denemede kalırsa geçmiş sayılır.
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';

const BU = fileURLToPath(import.meta.url), E = createRequire(import.meta.url)(path.resolve(path.dirname(BU), '../../prototip/engine.js'));
const DENEME = 3;

function yolculuk(tohum, kim, rast) {
  let t = tohum >>> 0;
  Math.random = () => { t = t + 0x6D2B79F5 | 0; let r = Math.imul(t ^ t >>> 15, 1 | t); r = r + Math.imul(r ^ r >>> 7, 61 | r) ^ r; return ((r ^ r >>> 14) >>> 0) / 4294967296; };
  const ilerleme = S => { const h = E.goal(S); return h.want ? h.want.reduce((a, w) => a + w.got / w.n, 0) / h.want.length : h.n ? Math.min(1, h.got / h.n) : 1; };
  const oyna = (S, m) => { E.swap(S.board, ...m); if (S.timed) S.clock -= 3.5; else S.moves--; for (const _ of E.resolve(S, { swap: m })); S.used++; }; // resolve üreteçtir, tüketilmezse hiçbir şey olmaz
  const cirak = S => {
    const o = E.offer(S), own = id => S.slots.some(q => q && q.id === id); let iyi = null;
    if (rast) { const id = o[Math.floor(Math.random() * o.length)], bos = S.slots.flatMap((q, i) => q ? [] : [i]), c = bos.length ? bos : [0, 1, 2, 3, 4, 5]; return E.place(S, id, c[Math.floor(Math.random() * c.length)]); }
    for (const id of o) for (let c = 0; c < E.W; c++) {
      const q = S.slots[c], puan = own(id) ? 3 : (E.sparks(S, id, c) ? 4 : 1) + (E.fits(S, id, c) === false ? -3 : 0) + (q ? -2 - q.lv : 1);
      if (!iyi || puan > iyi[0]) iyi = [puan, id, c];
    }
    E.place(S, iyi[1], iyi[2]);
  };
  const out = []; let ekip;
  for (let semt = 0; semt < E.SEMT.length; semt++) {
    const S = E.create(kim, semt, ekip);
    if (S.choose) E.carry(S, S.from.map((q, i) => [q ? q.lv : 0, i]).filter(q => q[0]).sort((a, b) => b[0] - a[0]).slice(0, E.CARRY).map(q => q[1]));
    while (S.picks > 0) { cirak(S); S.picks--; }
    S.purse = E.START_COIN;
    for (S.day = 0; S.day < E.SEMT[semt].len; S.day++) {
      let ilk = null, gecti = false;
      E.startDay(S);
      for (let d = 0; d < DENEME && !gecti; d++) {
        if (d) E.retry(S);
        while (!E.over(S)) {
          let m = E.moves(S.board);
          if (!m.length) { E.deal(S, true); m = E.moves(S.board); if (!m.length) break; }
          let iyi = null;
          if (rast) { oyna(S, m[Math.floor(Math.random() * m.length)]); continue; }
          for (const q of m) { const K = JSON.parse(JSON.stringify(S)); oyna(K, q); const v = K.total + E.target(S) * ilerleme(K); if (!iyi || v > iyi[0]) iyi = [v, q]; }
          oyna(S, iyi[1]);
        }
        gecti = E.passed(S);
        ilk ??= [gecti ? 1 : 0, S.total / E.target(S), E.goalOk(S) ? 1 : 0, E.stars(S)];
      }
      out.push([E.lv(S), ...ilk, gecti ? 1 : 0]);
      if (S.day < E.SEMT[semt].len - 1) cirak(S);
    }
    ekip = S.slots;
  }
  return out;
}

if (!isMainThread) {
  parentPort.on('message', n => parentPort.postMessage(yolculuk(workerData.tohum * 100003 + n, workerData.kim, workerData.rast)));
} else {
  const al = (ad, v) => process.argv.slice(2).find(a => a.startsWith(ad + '='))?.split('=')[1] ?? v;
  const N = +al('oyun', 24), kim = al('kim', 'cemile'), tohum = +al('tohum', 1), sure = +al('sure', 50), oyuncu = al('oyuncu', 'acgozlu'), bas = Date.now();
  if (!E.CHARS[kim] || !(N > 0) || !(sure > 0) || !Number.isInteger(tohum) || !['acgozlu', 'rastgele'].includes(oyuncu)) { console.log('Geçersiz seçenek. kim: ' + Object.keys(E.CHARS).join(', ')); process.exit(1); }
  const L = E.LV.map(() => []); let sira = 0, biten = 0;
  await Promise.all(Array.from({ length: Math.min(N, 4, Math.max(1, os.cpus().length >> 1)) }, () => new Promise((ok, ret) => {
    const w = new Worker(BU, { workerData: { tohum, kim, rast: oyuncu === 'rastgele' } }), ver = () => sira < N && Date.now() - bas < sure * 1000 ? w.postMessage(sira++) : w.terminate().then(ok);
    w.on('message', r => { biten++; for (const [n, ...q] of r) L[n].push(q); ver(); }); w.on('error', ret); ver();
  })));
  const ort = (a, i) => a.reduce((s, q) => s + q[i], 0) / a.length, orta = a => [...a].sort((x, y) => x - y)[a.length >> 1], yz = v => String(Math.round(v * 100)).padStart(3) + '%';
  console.log(`${kim}, ${oyuncu} oyuncu, ${biten}/${N} yolculuk, tohum ${tohum}, ${((Date.now() - bas) / 1000).toFixed(1)} sn. Tek levelde oranın payı yaklaşık ±${Math.round(98 / Math.sqrt(biten))} puan.`);
  if (biten < N) console.log('Süre doldu, istenenden az yolculuk oynandı; iki ölçümü karşılaştırırken sayıları eşitle.');
  console.log('\nbölge  ilk denemede  kalınan  hasılat/hedef  yıldız');
  E.SEMT.forEach((_, s) => { const a = L.slice(s * 9, s * 9 + E.SEMT[s].len).flat(); console.log(`${String(s + 1).padStart(5)}  ${yz(ort(a, 0)).padStart(12)}  ${yz(1 - ort(a, 4)).padStart(7)}  ${orta(a.map(q => q[1])).toFixed(2).padStart(13)}  ${ort(a, 3).toFixed(1).padStart(6)}`); });
  const sat = L.map((a, i) => ({ n: i + 1, g: E.LV[i].g || 'hasilat', ilk: ort(a, 0), o: orta(a.map(q => q[1])), h: ort(a, 2), y: ort(a, 3), kal: 1 - ort(a, 4), b: E.isBoss(i % 9 === 0 && i === 99 ? 9 : i % 9) }));
  const goster = q => console.log(`${String(q.n).padStart(5)}  ${(q.g + (q.b ? '*' : '')).padEnd(10)}  ${yz(q.ilk)}  ${q.o.toFixed(2).padStart(6)}  ${yz(q.h)}  ${q.y.toFixed(1)}  ${yz(q.kal)}`);
  const bas2 = '\nlevel  hedef       ilk   has/hed  hedef  yıldız  kalınan   (* zabıta)';
  if (process.argv.includes('--tam')) { console.log(bas2); sat.forEach(goster); }
  else {
    console.log('\nEn zor 10' + bas2); [...sat].sort((a, b) => a.ilk - b.ilk || a.o - b.o).slice(0, 10).forEach(goster);
    console.log('\nEn kolay 10' + bas2); [...sat].sort((a, b) => b.ilk - a.ilk || b.o - a.o).slice(0, 10).forEach(goster);
  }
}
