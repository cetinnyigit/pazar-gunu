// Oyun kuralları. Ekrandan ve dilden bağımsızdır; denge sayıları burada, level verisi levels.js'de, metinler lang/ altındadır.
const Engine = (() => {
  const LV = typeof LEVELS !== 'undefined' ? LEVELS : require('./levels.js');
  const W = 6, H = 7, NC = 5, Q = 6;
  /* Bir kare tek sayıdır: renk | özel << 4 | engel << 8 | can << 12.
     renk 0-4 ürün, 9 sepet (her rengi toplar), 15 ürün yok (kasa, çürük). */
  const ROW = 1, COL = 2, BOMB = 3, STAR_ = 4;                      // özel ürünler
  const BUZ = 1, KASA = 2, ORTU = 3, SINEK = 4, CURUK = 5;          // engeller; çamur ayrı katmandadır (S.mud)
  const OBS = ['', 'buz', 'kasa', 'ortu', 'sinek', 'curuk', 'camur'];
  const C = v => v & 15, SP = v => v >> 4 & 7, OB = v => v >> 8 & 15, HP = v => v >> 12 & 3, mk = (c, s = 0, o = 0, h = 0) => c | s << 4 | o << 8 | h << 12;
  /* 6 şehir, 11 bölge, 5 yolculuk (trip). Ekip yolculuk boyunca bozulmaz; yeni yolculuğa eski ekipten CARRY çırak götürülür.
     Can bölge başınadır: canlar bitince bölge, bölgeye girilen ekiple baştan başlar.
     need: kapıyı açan yıldız, rules: zabıta levellerinin kuralları */
  const CITY = [
    { id: 'istanbul', rule: '' }, { id: 'marakes', rule: 'gunun' }, { id: 'meksiko', rule: 'dortlu' }, { id: 'bangkok', rule: 'akinti' }, { id: 'tokyo', rule: 'acik' }, { id: 'provence', rule: 'ruzgar' }
  ];
  const SEMT = [
    { city: 0, need: 0, trip: 0, rules: ['yasak', 'muhur', 'erken'] }, { city: 0, need: 18, trip: 0, rules: ['perde', 'yasak', 'muhur'] }, { city: 0, need: 36, trip: 0, rules: ['erken', 'zincir', 'yasak'] },
    { city: 1, need: 53, trip: 1, rules: ['yasak', 'perde', 'muhur'] }, { city: 1, need: 70, trip: 1, rules: ['muhur', 'erken', 'zincir'] },
    { city: 2, need: 87, trip: 2, rules: ['perde', 'yasak', 'erken'] }, { city: 2, need: 104, trip: 2, rules: ['zincir', 'muhur', 'yasak'] },
    { city: 3, need: 121, trip: 3, rules: ['erken', 'perde', 'muhur'] }, { city: 3, need: 138, trip: 3, rules: ['yasak', 'zincir', 'perde'] },
    { city: 4, need: 155, trip: 4, rules: ['muhur', 'erken', 'zincir'] }, { city: 5, need: 172, trip: 4, rules: ['yasak', 'perde', 'muhur', 'zincir'] }
  ];
  SEMT.forEach((s, i) => { s.len = i === SEMT.length - 1 ? LV.length - 9 * i : 9; });
  const CARRY = 3, LIVES = 3, STAR = [1, 2, 3.5], MAX_BAG = 3, MAX_USE = 2, START_COIN = 100;
  const POWER = { kepce: { price: 40, aim: 1 }, eldiven: { price: 50, aim: 1 }, simit: { price: 70, moves: 3, secs: 12 }, karpuz: { price: 80, aim: 1 } };
  const MORE = { price: 100, moves: 5, secs: 20 };
  const CHARS = { // city: hangi şehre varınca açılır
    cemile: { moves: 2, city: 0 }, rifat: { mult: 2, city: 0 }, nur: { active: true, city: 0 },
    salma: { bomb: 1, city: 1 }, mateo: { chain: 1, city: 2 }, niran: { gift: 2, city: 3 }, haru: { lastX: 2, city: 4 }, colette: { lvUp: 1, city: 5 }
  };
  const near = (S, c) => [c - 1, c + 1].filter(k => S.slots[k]).length, full = S => S.slots.filter(Boolean).length, left = S => S.timed ? Math.floor(S.clock / 5) : S.moves;
  // k: rozet rengi (p puan, m çarpan, x katlama). a: açıklamadaki sayılar. lab: rozet yazısı. f: tetiklenince ne ekler.
  const n = x => String(Math.round(x * 10) / 10).replace('.', api.dec), plus = k => L => '+' + n(k * L), times = k => L => '×' + n(1 + k * L);
  const J = {};
  for (let i = 0; i < 5; i++) J[i + 1] = { k: 'm', lab: plus(2), a: L => ({ n: 2 * L, c: i }), f: (x, L) => x.color === i && ['m', 2 * L] };
  Object.assign(J, {
    6: { k: 'p', lab: plus(20), a: L => ({ n: 20 * L }), f: (x, L) => ['p', 20 * L] },
    7: { k: 'm', lab: plus(1), a: L => ({ n: L }), f: (x, L) => ['m', L] },
    8: { k: 'p', lab: plus(15), a: L => ({ n: 15 * L }), f: (x, L) => ['p', 15 * L * x.inCol] },
    9: { k: 'm', lab: plus(3), a: L => ({ n: 3 * L }), f: (x, L) => x.size >= 4 && ['m', 3 * L] },
    10: { k: 'x', lab: times(1), a: L => ({ n: 1 + L }), f: (x, L) => x.size >= 5 && ['x', 1 + L] },
    11: { k: 'm', lab: plus(2), a: L => ({ n: 2 * L }), f: (x, L) => x.step >= 2 && ['m', 2 * L] },
    12: { k: 'x', lab: times(1), a: L => ({ n: 1 + L }), f: (x, L) => x.step >= 3 && ['x', 1 + L] },
    13: { k: 'm', lab: plus(3), a: L => ({ n: 3 * L }), f: (x, L) => x.vert && ['m', 3 * L] },
    14: { k: 'm', lab: () => '←', a: L => ({ n: L }) },
    15: { k: 'm', lab: plus(4), a: L => ({ n: 4 * L }), f: (x, L) => x.first && ['m', 4 * L] },
    16: { k: 'x', lab: times(.5), a: L => ({ n: 1 + .5 * L }), f: (x, L) => x.last && ['x', 1 + .5 * L] },
    17: { k: 'p', lab: (L, s) => '+' + ((s && s.grow || 0) + 3 * L), a: L => ({ n: 3 * L }), f: (x, L, S, c) => ['p', S.slots[c].grow += 3 * L] },
    18: { k: 'm', lab: (L, s, r) => '+' + n((r || 0) + .5 * L), a: L => ({ n: .5 * L }), f: (x, L, S, c) => ['m', S.heat[c] += .5 * L] },
    19: { k: 'm', lab: plus(4), a: L => ({ n: 4 * L }), f: (x, L, S, c) => !near(S, c) && ['m', 4 * L] },
    20: { k: 'x', lab: times(.5), a: L => ({ n: 1 + .5 * L }), f: (x, L, S, c) => (c === 0 || c === W - 1) && ['x', 1 + .5 * L] },
    21: { k: 'm', lab: plus(3), a: L => ({ n: 3 * L }), f: (x, L) => x.boom && ['m', 3 * L] },
    22: { k: 'x', lab: times(.5), a: L => ({ n: 1 + .5 * L }), f: (x, L) => x.made && ['x', 1 + .5 * L] },
    23: { k: 'p', lab: plus(30), a: L => ({ n: 30 * L }), f: (x, L) => x.hits && ['p', 30 * L * x.hits] },
    24: { k: 'm', lab: plus(3), a: L => ({ n: 3 * L }), f: (x, L) => x.hits && ['m', 3 * L] },
    25: { k: 'm', lab: plus(2), a: L => ({ n: 2 * L }), f: (x, L, S, c) => near(S, c) && ['m', 2 * L * near(S, c)] },
    26: { k: 'p', lab: plus(10), a: L => ({ n: 10 * L }), f: (x, L, S) => ['p', 10 * L * full(S)] },
    27: { k: 'm', lab: plus(1), a: L => ({ n: L }), f: (x, L, S) => full(S) < W && ['m', L * (W - full(S))] },
    28: { k: 'm', lab: plus(4), a: L => ({ n: 4 * L }), f: (x, L) => x.many && ['m', 4 * L] },
    29: { k: 'm', lab: plus(3), a: L => ({ n: 3 * L }), f: (x, L) => x.low && ['m', 3 * L] },
    30: { k: 'm', lab: plus(4), a: L => ({ n: 4 * L }), f: (x, L) => x.high && ['m', 4 * L] },
    31: { k: 'm', lab: plus(1), a: L => ({ n: L }), f: (x, L, S) => left(S) > 0 && ['m', L * Math.min(8, left(S))] },
    32: { k: 'm', lab: plus(1), a: L => ({ n: L }), f: (x, L, S) => (S.purse || 0) >= 100 && ['m', L * Math.min(5, Math.floor(S.purse / 100))] },
    33: { k: 'x', lab: times(.5), a: L => ({ n: 1 + .5 * L }), f: (x, L) => x.kinds >= 3 && ['x', 1 + .5 * L] },
    34: { k: 'm', lab: plus(3), a: L => ({ n: 3 * L }), f: (x, L, S) => (S.prev || []).includes(x.color) && ['m', 3 * L] },
    35: { k: 'x', lab: times(1), a: L => ({ n: 1 + L }), f: (x, L) => x.third && ['x', 1 + L] },
    36: { k: 'm', lab: L => '+?', a: L => ({ n: L, m: 6 * L }), f: (x, L) => ['m', L * (1 + ri(6))] },
    37: { k: 'm', lab: () => '→', a: L => ({ n: L }) },
    38: { k: 'm', lab: (L, s) => '+' + (s && s.grow || 0), a: L => ({ n: L }), f: (x, L, S, c) => { if (x.step === 3) S.slots[c].grow += L; return S.slots[c].grow > 0 && ['m', S.slots[c].grow]; } },
    39: { k: 'p', lab: plus(8), a: L => ({ n: 8 * L }), f: (x, L, S) => ['p', 8 * L * S.slots.reduce((a, s) => a + (s ? s.lv : 0), 0)] },
    40: { k: 'm', lab: plus(4), a: L => ({ n: 4 * L }), f: (x, L, S) => S.total >= target(S) && ['m', 4 * L] }
  });
  const NJ = Object.keys(J).length;
  /* Gizli kombolar: iki çırak yan yana durunca her hamle bu bonusla başlar. city: yalnız o şehirde geçen tarifler (1-5 ürün satan çıraklar). */
  const COMBO = [
    { id: 'menemen', p: [1, 3], m: 3, city: 0 }, { id: 'karniyarik', p: [1, 4], m: 3, city: 0 }, { id: 'meydansuyu', p: [1, 5], m: 3, city: 1 }, { id: 'nanelicay', p: [2, 3], m: 3, city: 1 },
    { id: 'guacamole', p: [1, 3], m: 3, city: 2 }, { id: 'esquites', p: [1, 2], m: 3, city: 2 }, { id: 'mangolupirinc', p: [2, 3], m: 3, city: 3 }, { id: 'meyvetabagi', p: [1, 4], m: 3, city: 3 },
    { id: 'sonbahar', p: [4, 5], m: 3, city: 4 }, { id: 'yaz', p: [1, 5], m: 3, city: 5 }, { id: 'recel', p: [1, 4], m: 3, city: 5 },
    { id: 'zincirleme', p: [11, 12], m: 4 }, { id: 'toptan', p: [9, 10], m: 4 }, { id: 'vatandas', p: [7, 40], m: 3 }, { id: 'sabahaksam', p: [15, 16], m: 4 }, { id: 'ustaeli', p: [21, 22], m: 5 }, { id: 'temizlik', p: [23, 24], m: 4 },
    { id: 'karagun', p: [17, 32], pt: 60 }, { id: 'tamkilo', p: [6, 8], pt: 60 }, { id: 'yanki', p: [14, 37], m: 4 }, { id: 'kahvemolasi', p: [35, 39], m: 4 }, { id: 'ciftalti', p: [36, 28], m: 4 }, { id: 'gokdelen', p: [13, 30], m: 4 },
    { id: 'mahalle', p: [25, 26], m: 4 }, { id: 'inatlasma', p: [34, 18], m: 4 }, { id: 'asure', p: [33, 38], m: 4 }, { id: 'dipnot', p: [29, 31], m: 4 }
  ];
  const ri = k => Math.floor(Math.random() * k);
  const grid = f => Array.from({ length: H }, (_, y) => Array.from({ length: W }, (_, x) => f(y, x)));
  const inb = (y, x) => y >= 0 && x >= 0 && y < H && x < W, D4 = [[-1, 0], [1, 0], [0, -1], [0, 1]];
  const city = S => CITY[SEMT[S.semt].city], lv = S => S.semt * 9 + S.day, level = S => LV[lv(S)], target = S => level(S).t;
  const pairs = S => { const o = [], ct = SEMT[S.semt].city; for (let c = 0; c + 1 < W; c++) { const a = S.slots[c], b = S.slots[c + 1]; if (!a || !b || S.sealed === c || S.sealed === c + 1) continue; const k = COMBO.find(k => (k.city == null || k.city === ct) && ((k.p[0] === a.id && k.p[1] === b.id) || (k.p[1] === a.id && k.p[0] === b.id))); if (k) o.push({ ...k, at: c }); } return o; };

  const kind = v => { const c = v & 15, o = v >> 8 & 15; return c < NC && o !== ORTU && o !== SINEK ? c : -1; };   // eşleşebilen renk, yoksa -1
  function matches(b) {
    let m = null, v; const hit = () => { if (!m) { m = grid(() => false); v = grid(() => false); } };
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const c = kind(b[y][x]); if (c < 0) continue;
      if (x + 2 < W && kind(b[y][x + 1]) === c && kind(b[y][x + 2]) === c) { hit(); m[y][x] = m[y][x + 1] = m[y][x + 2] = true; }
      if (y + 2 < H && kind(b[y + 1][x]) === c && kind(b[y + 2][x]) === c) { hit(); for (let k = 0; k < 3; k++) m[y + k][x] = v[y + k][x] = true; }
    }
    return m && { m, v };
  }
  const run = (cells, dy, dx) => { const s = new Set(cells.map(([y, x]) => y * 8 + x)); let best = 0; for (const [y, x] of cells) { if (s.has((y - dy) * 8 + x - dx)) continue; let k = 0; while (s.has((y + dy * k) * 8 + x + dx * k)) k++; best = Math.max(best, k); } return best; };
  function groups(b, { m, v }) {
    const seen = grid(() => false), out = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (m[y][x] && !seen[y][x]) {
      const color = C(b[y][x]), cells = [], st = [[y, x]]; let vert = false; seen[y][x] = true;
      while (st.length) { const [a, c] = st.pop(); cells.push([a, c]); vert = vert || v[a][c];
        for (const [dy, dx] of D4) { const e = a + dy, f = c + dx; if (inb(e, f) && m[e][f] && !seen[e][f] && C(b[e][f]) === color) { seen[e][f] = true; st.push([e, f]); } } }
      out.push({ color, cells, vert });
    }
    return out;
  }
  // 4'lü sıra süpürür, L ve T bomba olur, düz 5'li sepete dönüşür.
  const shape = g => { if (g.cells.length < 4) return 0; const h = run(g.cells, 0, 1), v = run(g.cells, 1, 0); return h >= 5 || v >= 5 ? STAR_ : h >= 3 && v >= 3 ? BOMB : h >= 4 ? ROW : v >= 4 ? COL : 0; };
  const reach = (y, x, s) => { const o = []; if (s === ROW) for (let k = 0; k < W; k++) o.push([y, k]); else if (s === COL) for (let k = 0; k < H; k++) o.push([k, x]); else if (s === BOMB) return area(y, x); return o; };
  const area = (y, x, r = 1) => { const o = []; for (let a = y - r; a <= y + r; a++) for (let b = x - r; b <= x + r; b++) if (inb(a, b)) o.push([a, b]); return o; };
  const ofColor = (b, c) => { const o = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (C(b[y][x]) === c) o.push([y, x]); return o; };
  // İki özel ürün birleşirse ya da sepet bir ürünle değişirse ne olur.
  const fusable = (a, b) => !OB(a) && !OB(b) && ((SP(a) && SP(b)) || (SP(a) === STAR_ && C(b) < NC) || (SP(b) === STAR_ && C(a) < NC));
  function fuse(b, p, q) {
    const a = b[p[0]][p[1]], e = b[q[0]][q[1]]; if (!fusable(a, e)) return null; const s = SP(a), t = SP(e), [y, x] = q, all = [];
    if (s === STAR_ && t === STAR_) { for (let i = 0; i < H; i++) for (let k = 0; k < W; k++) all.push([i, k]); return { name: 'bosalt', cells: all }; }
    if (s === STAR_ || t === STAR_) { const o = s === STAR_ ? e : a; return { name: SP(o) ? 'firtina' : 'topla', cells: ofColor(b, C(o)), turn: SP(o), color: C(o) }; }
    if (s < BOMB && t < BOMB) return { name: 'capraz', cells: [...reach(y, x, ROW), ...reach(y, x, COL)] };
    if (s === BOMB && t === BOMB) return { name: 'kocabomba', cells: area(y, x, 2) };
    for (let i = -1; i <= 1; i++) { for (let k = 0; k < W; k++) if (inb(y + i, k)) all.push([y + i, k]); for (let k = 0; k < H; k++) if (inb(k, x + i)) all.push([k, x + i]); } return { name: 'devsupurge', cells: all };
  }
  // Bir çırağı çalıştırır. owner: rozeti yanan sütun (Taklitçi ve Mıknatıs kendi sütununda yanar).
  function trigger(S, x, c, owner, out, dir = 0, depth = 0) {
    const s = S.slots[c]; if (!s || S.sealed === c) return;
    if (s.id === 14 || s.id === 37) { const d = s.id === 14 ? -1 : 1; if (dir && dir !== d || depth > 4 || c + d < 0 || c + d >= W) return; for (let i = 0; i < s.lv; i++) trigger(S, x, c + d, owner, out, d, depth + 1); return; }
    const j = J[s.id]; if (j.k === 'x' && x.fired[owner]) return;
    const r = j.f(x, s.lv, S, c); if (!r) return;
    if (r[0] === 'x') x.fired[owner] = true;
    out.push({ col: owner, kind: r[0], v: r[1] });
  }
  const isLast = S => S.timed ? S.clock <= 8 : S.moves === 0;
  /* Hamleyi adım adım çözer; her adım için bir kayıt verir, ekran bunu oynatır.
     o.swap: [a, b] kaydırılan iki kare. o.smash: bir güçle patlayan kareler (çırak çalıştırmaz, ardından gelen zincirler çalıştırır). o.free: hamle sayılmaz. */
  function* resolve(S, o = {}) {
    const ch = CHARS[S.char], ct = city(S).rule, pre = o.smash, b = S.board, real = !pre && !o.free;
    const x = { step: 0, first: real && S.used === 0, last: real && isLast(S), third: real && S.used % 3 === 2, fired: {}, boom: 0 }, sold = new Set(), firstSold = []; let p = 0, m = 1 + (ch.mult || 0), rot = false, hit = matches(b), blast = null, after = false;
    if (!pre) for (const k of pairs(S)) { m += k.m || 0; p += k.pt || 0; }
    if (pre) blast = { name: 'guc', cells: pre }; else if (o.swap) { blast = fuse(b, ...o.swap); if (blast) { blast.own = o.swap; blast.at = o.swap[1]; } }
    while ((hit || blast) && x.step < 40) {
      x.step++; if (x.step > 1 && S.rule !== 'zincir') m += 1 + (ch.chain || 0);
      const p0 = p, m0 = m, mask = grid(() => false), done = grid(() => false), queue = [], blasts = [], hits = [], made = [], evs = [], muddy = [];
      const count = (y, c, col) => { sold.add(col); if (x.step === 1) firstSold.push(col); S.sold[col]++; if (S.mud[y][c]) { S.mud[y][c] = 0; S.got.camur++; muddy.push([y, c]); hits.push({ y, x: c, o: 'camur', gone: true }); return 0; } return col === S.banned ? 0 : 10 * (col === S.star ? 2 : 1); };
      const damage = (y, c) => { if (done[y][c]) return; const v = b[y][c], ob = OB(v); if (!ob) return; done[y][c] = true;
        if (ob === KASA && HP(v) > 1) { b[y][c] = mk(15, 0, KASA, 1); hits.push({ y, x: c, o: 'kasa', gone: false, v: b[y][c] }); return; }
        hits.push({ y, x: c, o: OBS[ob], gone: true, v: v & ~(15 << 8) & 0xfff });
        if (ob === KASA) { mask[y][c] = true; S.got.kasa++; p += 50; } else if (ob === CURUK) { mask[y][c] = true; rot = true; } else b[y][c] = v & 0x7f; };
      const kill = (y, c, list) => { const v = b[y][c]; if (mask[y][c]) return; if (OB(v)) return damage(y, c); mask[y][c] = true; if (C(v) < NC) { list.push([y, c, C(v)]); p += count(y, c, C(v)); } if (SP(v)) queue.push([y, c, SP(v)]); };
      const gs = hit ? groups(b, hit) : [];
      for (const g of gs) {
        const e = { ...g, banned: g.color === S.banned, base: 0, trigs: [], sold: [] };
        for (const [y, c] of g.cells) { const v = b[y][c]; if (OB(v) === BUZ) { damage(y, c); continue; } mask[y][c] = true; e.sold.push([y, c]); e.base += count(y, c, g.color); if (SP(v)) queue.push([y, c, SP(v)]); }
        const t = shape(g); if (t && !e.banned) { const ok = ([y, c]) => !SP(b[y][c]) && mask[y][c], at = (x.step === 1 && o.swap ? [o.swap[1], o.swap[0]] : []).find(q => g.cells.some(k => k[0] === q[0] && k[1] === q[1]) && ok(q)) || g.cells.filter(ok)[e.sold.length >> 1] || g.cells.find(ok); if (at) made.push({ y: at[0], x: at[1], s: t, color: g.color }); }
        evs.push(e);
      }
      if (blast) { const list = [];
        for (const [y, c] of blast.own || []) { if (SP(b[y][c]) === STAR_) { b[y][c] = 9; mask[y][c] = true; } else if (!blast.turn) b[y][c] &= 15; } // birleşenler ayrıca patlamaz
        if (blast.turn) for (const [y, c] of blast.cells) if (!OB(b[y][c]) && !SP(b[y][c])) b[y][c] |= (blast.turn === BOMB ? BOMB : 1 + ri(2)) << 4;
        for (const [y, c] of blast.cells) kill(y, c, list);
        blasts.push({ y: (blast.at || blast.cells[0])[0], x: (blast.at || blast.cells[0])[1], s: 0, name: blast.name, cells: list, turn: blast.turn }); if (!pre) { m += 2; x.boom++; } }
      let boom = 0; while (queue.length) { const [y, c, s] = queue.shift(), list = []; let cells = reach(y, c, s); if (s === STAR_) { const col = [0, 1, 2, 3, 4].map(k => [ofColor(b, k).filter(([a, d]) => !mask[a][d]).length, k]).sort((a, d) => d[0] - a[0])[0][1]; cells = ofColor(b, col); } for (const [a, d] of cells) kill(a, d, list); boom++; m++; blasts.push({ y, x: c, s, cells: list }); }
      for (const e of evs) for (const [y, c] of e.sold) for (const [dy, dx] of D4) { const a = y + dy, d = c + dx; if (inb(a, d) && !mask[a][d] && OB(b[a][d]) > BUZ) damage(a, d); }
      x.boom = boom + (x.boom || 0); x.made = made.length; x.hits = hits.length; x.many = gs.length > 1; x.kinds = sold.size;
      for (const e of evs) { p += e.base; if (e.banned || !e.sold.length) continue; const inc = Array(W).fill(0); e.sold.forEach(([, c]) => inc[c]++); Object.assign(x, { color: e.color, size: e.cells.length, vert: e.vert, low: e.cells.some(q => q[0] === H - 1), high: e.cells.some(q => q[0] < 2) });
        for (let c = 0; c < W; c++) if (inc[c]) { x.inCol = inc[c]; trigger(S, x, c, c, e.trigs); }
        if (ct === 'dortlu' && e.cells.length >= 4) e.trigs.push({ col: -1, kind: 'm', v: 2 });
        for (const t of e.trigs) { if (t.kind === 'p') p += t.v; else if (t.kind === 'm') m += t.v; else m *= t.v; t.p = p; t.m = m; } }
      for (const q of made) { mask[q.y][q.x] = false; b[q.y][q.x] = mk(q.s === STAR_ ? 9 : q.color, q.s); }
      drop(S, mask); S.top = Math.max(S.top || 0, x.step);
      yield { step: x.step, smash: !!pre && x.step === 1, groups: evs, blasts, hits, made, mask, p0, m0, p, m };
      x.boom = boom; blast = null; hit = matches(b);
      if (!hit && real && !after) { after = true; yield* tail(S, ch, ct, rot); hit = matches(b); }
    }
    if (real && x.step === 0) yield* tail(S, ch, ct, rot);
    if (real) { S.prev = [...new Set(firstSold)]; for (const [ok, why] of [[ch.lastX && (S.timed ? S.clock <= 10 : S.moves <= 1), 'haru'], [ct === 'acik' && x.third, 'acik']]) if (ok && p) { m *= 2; yield { bonus: why, p, m }; } }
    S.total += Math.round(p * m);
  }
  // Hamle bitince olanlar: sinek konar, çürük yayılır, akıntı ya da rüzgâr kayar, Niran'ın teknesi gelir.
  function* tail(S, ch, ct, rot) {
    const b = S.board, after = true, all = f => { const o = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (f(b[y][x])) o.push([y, x]); return o; }, plain = v => C(v) < NC && !SP(v) && !OB(v);
    const flies = all(v => OB(v) === SINEK); if (flies.length) { const hops = []; for (const [y, x] of flies) { const to = D4.map(([a, c]) => [y + a, x + c]).filter(([a, c]) => inb(a, c) && plain(b[a][c])); if (!to.length) continue; const q = to[ri(to.length)]; b[y][x] &= 0x7f; b[q[0]][q[1]] |= SINEK << 8; hops.push([[y, x], q]); } if (hops.length) yield { after, hops }; }
    const bad = all(v => OB(v) === CURUK); if (bad.length && !rot && bad.length < 12) { const o = bad.flatMap(([y, x]) => D4.map(([a, c]) => [y + a, x + c]).filter(([a, c]) => inb(a, c) && plain(b[a][c]))); if (o.length) { const q = o[ri(o.length)]; b[q[0]][q[1]] = mk(15, 0, CURUK, 1); yield { after, spread: q }; } }
    if (ch.gift && (S.used + 1) % ch.gift === 0) { const o = all(plain); if (o.length) { const q = o[ri(o.length)], s = 1 + ri(2); b[q[0]][q[1]] |= s << 4; yield { after, gift: [...q, s] }; } }
    if (ct === 'akinti') { b[H - 1].unshift(b[H - 1].pop()); yield { after, drift: true }; }
    if (ct === 'ruzgar') { S.queue.push(S.queue.shift()); yield { after, wind: true }; }
  }
  function drop(S, m) {
    for (let x = 0; x < W; x++) { let w = H - 1;
      for (let y = H - 1; y >= 0; y--) if (!m[y][x]) S.board[w--][x] = S.board[y][x];
      for (; w >= 0; w--) { S.board[w][x] = S.queue[x].shift(); S.queue[x].push(ri(NC)); } }
  }
  const swap = (b, [a, c], [e, f]) => { [b[a][c], b[e][f]] = [b[e][f], b[a][c]]; };
  const canMove = v => C(v) !== 15 && (OB(v) === 0 || OB(v) === SINEK);
  function moves(b) { const out = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (canMove(b[y][x])) for (const [e, f] of [[y, x + 1], [y + 1, x]]) if (e < H && f < W && b[y][x] !== b[e][f] && canMove(b[e][f])) {
      if (fusable(b[y][x], b[e][f])) { out.push([[y, x], [e, f]]); continue; }
      swap(b, [y, x], [e, f]); if (matches(b)) out.push([[y, x], [e, f]]); swap(b, [y, x], [e, f]); }
    return out; }
  // Engellerin tahtadaki yeri. levels.js'de 'buz:orta:6' gibi yazılır.
  const PLACE = { alt: (y, x) => -y * 10 + Math.abs(x - 2.5), ust: (y, x) => y * 10 + Math.abs(x - 2.5), orta: (y, x) => Math.hypot(y - 3, x - 2.5), yan: (y, x) => -Math.abs(x - 2.5) * 10 + Math.abs(y - 3), kose: (y, x) => -Math.abs(x - 2.5) - Math.abs(y - 3), dama: (y, x) => (y + x) % 2 * 100 + Math.hypot(y - 3, x - 2.5), sira: (y, x) => Math.abs(y - 3) * 10 + Math.abs(x - 2.5), rast: () => Math.random() };
  function deal(S, keep) {
    const plan = grid(() => 0), L = level(S);
    if (!keep) { S.mud = grid(() => 0); for (const t of L.o || []) { const [o, where, k] = t.split(':'), mud = o === 'camur', cells = grid((y, x) => [y, x]).flat().filter(([y, x]) => mud ? !S.mud[y][x] : !plan[y][x]).map(q => [PLACE[where](...q) + Math.random() * .01, q]).sort((a, b) => a[0] - b[0]).slice(0, +k); cells.forEach(([, [y, x]]) => { if (mud) S.mud[y][x] = 1; else plan[y][x] = o === 'kilitli' ? 9 : OBS.indexOf(o); }); } }
    const make = keep ? (y, x) => { const v = S.board[y][x]; return C(v) < NC ? v & ~15 | ri(NC) : v; } : (y, x) => { const o = plan[y][x]; return o === KASA ? mk(15, 0, KASA, 1) : o === 9 ? mk(15, 0, KASA, 2) : o === CURUK ? mk(15, 0, CURUK, 1) : mk(ri(NC), 0, o, o ? 1 : 0); };
    let b, i = 0; do { b = grid(make); i++; } while (i < 400 && (matches(b) || moves(b).length < (i < 200 ? 3 : 1)));
    S.board = b; if (!keep) { S.queue = Array.from({ length: W }, () => Array.from({ length: Q }, () => ri(NC))); if (CHARS[S.char].bomb) { const o = []; grid((y, x) => { const v = b[y][x]; if (C(v) < NC && !OB(v)) o.push([y, x]); }); const [y, x] = o[ri(o.length)]; b[y][x] |= BOMB << 4; } }
  }
  /* ---- hedefler: her levelde hasılat; üstüne sipariş, kasa, temizlik ya da süre ---- */
  const goal = S => { const L = level(S), g = L.g || 'hasilat'; if (g === 'siparis') return { k: g, want: S.wants[S.day].slice(0, L.two ? 2 : 1).map(c => ({ c, n: L.n, got: Math.min(L.n, S.sold[c]) })) }; if (g === 'kasa') return { k: g, n: S.plan.kasa, got: S.got.kasa }; if (g === 'temizlik') return { k: g, n: S.plan.camur, got: S.got.camur }; return { k: g }; };
  const goalOk = S => { const g = goal(S); return g.want ? g.want.every(w => w.got >= w.n) : g.n ? g.got >= g.n : true; };
  const passed = S => S.total >= target(S) && goalOk(S), over = S => S.timed ? S.clock <= 0 : S.moves < 1;
  const isBoss = d => d % 3 === 2 || d === 9;
  function startDay(S) {
    const L = level(S), c = CHARS[S.char];
    Object.assign(S, { total: 0, used: 0, heat: Array(W).fill(0), power: !!c.active, banned: -1, sealed: -1, star: -1, uses: MAX_USE, more: true, prev: [], sold: Array(NC).fill(0), got: { kasa: 0, camur: 0 }, timed: L.g === 'sure', plan: { kasa: 0, camur: 0 } });
    for (const t of L.o || []) { const [o, , k] = t.split(':'), q = o === 'kilitli' ? 'kasa' : o; if (S.plan[q] != null) S.plan[q] += +k; }
    S.snap = JSON.stringify(S.slots); S.moves = L.m + (c.moves || 0); S.clock = S.timed ? L.n + 4 * (c.moves || 0) : 0; S.span = S.clock;
    const r = isBoss(S.day) ? S.rules[bossNo(S.day)] : null; S.rule = r ? r.id : '';
    if (S.rule === 'yasak') S.banned = r.veg;
    if (S.rule === 'erken') { S.moves--; S.clock -= S.timed ? 5 : 0; }
    if (S.rule === 'muhur') { const f = S.slots.map((s, i) => s ? i : -1).filter(i => i >= 0); S.sealed = f.length ? f[ri(f.length)] : -1; }
    if (city(S).rule === 'gunun') S.star = S.stars[S.day];
    deal(S);
  }
  const bossNo = d => d === 9 ? 3 : (d - 2) / 3;
  const same = s => s > 0 && SEMT[s].trip === SEMT[s - 1].trip, copy = t => t.map(q => q && { ...q });
  // team: bölgeye girerken eldeki ekip. choose: yeni yolculukta eski ekipten (from) kaç çırak seçilecek.
  const create = (char, semt = 0, team) => { const R = SEMT[semt], rules = R.rules.map(id => ({ id, veg: ri(NC) })), S = { char, semt, day: 0, slots: Array(W).fill(null), best: 0, picks: 0, choose: 0, rules, lives: LIVES }, has = team ? team.filter(Boolean).length : 0;
    if (!has) S.picks = semt ? 5 : 0; else if (same(semt) || has <= CARRY) S.slots = copy(team); else { S.from = copy(team); S.choose = CARRY; } S.start = copy(S.slots);
    const ban = d => { const r = isBoss(d) && rules[bossNo(d)]; return r && r.id === 'yasak' ? r.veg : -1; }, pick = (d, k) => { const o = []; while (o.length < k) { const c = ri(NC); if (c !== ban(d) && !o.includes(c)) o.push(c); } return o; };
    S.wants = Array.from({ length: R.len }, (_, d) => pick(d, 2)); S.stars = Array.from({ length: R.len }, (_, d) => pick(d, 1)[0]); startDay(S); return S; };
  const carry = (S, keep) => { S.slots = S.from.map((q, i) => keep.includes(i) ? q : null); S.start = copy(S.slots); S.from = null; S.choose = 0; };
  // Yanan level aynı çıraklarla yeniden başlar; o denemede büyüyenler geri alınır.
  const retry = S => { if (S.snap) S.slots = JSON.parse(S.snap); startDay(S); };
  // Çırağın o sütunda işe yarayıp yaramadığı: true, false ya da yeri fark etmiyorsa null.
  const fits = (S, id, c) => id === 19 ? !near(S, c) : id === 25 ? near(S, c) > 0 : id === 20 ? c === 0 || c === W - 1 : id === 14 ? c > 0 && !!S.slots[c - 1] : id === 37 ? c < W - 1 && !!S.slots[c + 1] : null;
  const hushes = (S, c) => [c - 1, c + 1].some(k => S.slots[k]?.id === 19 && !S.slots[c] && !near(S, k));
  // Bu çırak c sütununa konursa hangi gizli kombo doğar.
  const sparks = (S, id, c) => { const T = { ...S, sealed: -1, slots: S.slots.slice() }; T.slots[c] = { id, lv: 1, grow: 0 }; const old = pairs({ ...S, sealed: -1 }).map(k => k.id); return pairs(T).find(k => !old.includes(k.id)) || null; };
  const stars = S => passed(S) ? STAR.filter(k => S.total >= target(S) * k).length : 0;
  // Havuz yolculukla büyür. Üç karttan biri çoğu zaman eldekini yükseltir ya da bir gizli komboyu tamamlar.
  const pool = semt => { const k = Math.min(NJ, 24 + 4 * semt), dry = !LV.slice(semt * 9, semt * 9 + SEMT[semt].len).some(l => l.o); return Array.from({ length: k }, (_, i) => i + 1).filter(i => !(dry && (i === 23 || i === 24))); };
  const offer = S => { const all = S ? pool(S.semt) : pool(0), o = []; if (S && Math.random() < .55) { const own = S.slots.filter(Boolean).map(s => s.id), ct = SEMT[S.semt].city, mates = COMBO.filter(k => k.city == null || k.city === ct).flatMap(k => own.includes(k.p[0]) !== own.includes(k.p[1]) ? k.p : []).filter(i => !own.includes(i) && all.includes(i)), c = Math.random() < .5 && mates.length ? mates : own; if (c.length) o.push(c[ri(c.length)]); }
    while (o.length < 3) { const k = all[ri(all.length)]; if (!o.includes(k)) o.push(k); } return o.sort(() => Math.random() - .5); };
  const place = (S, id, c) => { const own = S.slots.findIndex(s => s && s.id === id); if (own >= 0) S.slots[own].lv++; else S.slots[c] = { id, lv: 1 + (CHARS[S.char].lvUp || 0), grow: 0 }; };
  const api = { dec: ',', W, H, NC, NJ, LIVES, LV, CITY, SEMT, STAR, POWER, MORE, MAX_BAG, MAX_USE, START_COIN, CHARS, J, COMBO, OBS, C, SP, OB, HP, mk, city, lv, level, target, goal, goalOk, passed, over, left, isBoss, bossNo, isLast, stars, area, pairs, sparks, matches, fusable, canMove, resolve, swap, moves, deal, startDay, create, carry, same, copy, CARRY, retry, fits, hushes, pool, offer, place, n };
  return api;
})();
if (typeof module !== 'undefined') module.exports = Engine;
