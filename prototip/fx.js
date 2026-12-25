// Ses, parçacık ve kombo şovu. Oyun kuralı içermez.
const Fx = (() => {
  /* Zincir uzadıkça büyüyen sözlerin rengi ve boyu (2'den 7'ye). */
  const COMBO = [null, null, { c: '#ffffff', s: 44 }, { c: '#ffe04a', s: 50 }, { c: '#ff9d2e', s: 58 }, { c: '#ff6b6b', s: 64 }, { c: '#c99bff', s: 70 }, { c: '#5ff0d0', s: 76 }];
  /* Pazarcı sözleri dil dosyasındadır, sesi: voice/<pazarcı>_<anahtar>.mp3. Gerçek kayıt gelince yalnız o dosyayı değiştir. */
  const KEYS = ['start', 'c2', 'c3', 'c4', 'c5', 'c6', 'c7', 'aksam', 'win', 'yandi'];
  const line = (who, key) => T(`chars.${who}.lines.${key}`);
  const tier = n => Math.min(n, 7), system = matchMedia('(prefers-reduced-motion:reduce)').matches;
  let calm = system;
  const opt = { sound: true, voice: true, music: true, vib: true };
  const buzz = p => { if (opt.vib) try { navigator.vibrate?.(p); } catch {} };

  /* ---------- ses ---------- */
  /* iPhone arama, alarm, bildirim ya da başka uygulama sesi gelince ses motorunu durdurur. Bazen "çalışıyor" der ama ses çıkmaz.
     Bu yüzden Apple cihazında her kesintiden sonraki ilk dokunuşta motor baştan kurulur. Müzik kaldığı yerden sürer. */
  const Ctx = window.AudioContext || window.webkitAudioContext, apple = /iP(hone|ad|od)/.test(navigator.userAgent) || /Safari\//.test(navigator.userAgent) && !/Chrom|Android|Edg/.test(navigator.userAgent);
  let ac, out, wet, nz, ir, stale = false, woke = -1e9, born = 0, seenT = -1;
  const start = () => { ac = new Ctx(); born = performance.now(); seenT = -1; stale = false; build(ac); const me = ac; me.onstatechange = () => { if (me === ac && me.state !== 'running' && me.state !== 'closed') stale = true; }; };
  const rebuild = () => { const old = ac; for (const k in live) { const q = live[k]; if (k === place) spot = (q.from + Math.max(0, old.currentTime - q.t0)) % SONGS[k][1]; delete live[k]; } old.onstatechange = null; talk = null; vol = null; playing = false; start(); try { old.close()?.catch?.(() => {}); } catch {} };
  const again = () => { try { ac.resume()?.catch?.(() => {}); } catch {} };
  // e: dokunuş. iPhone sese yalnız parmak kalkarken izin verir, o yüzden basmayı değil kalkmayı da dinliyoruz.
  const wake = e => { const lift = !e || e.type !== 'pointerdown' || e.pointerType === 'mouse'; woke = performance.now(); const first = !ac; try { if (!ac) { if (apple && !lift) return; start(); } else if (stale && lift) rebuild(); } catch { return; } if (ac.state !== 'running') again(); if (first || !playing) tune(); if (first && want) load(want); };
  for (const k of ['pointerdown', 'pointerup', 'touchend', 'click', 'keydown']) addEventListener(k, wake, { capture: true, passive: true });
  // Hiç belirti vermeden susan motor için: level başında ve ses ayarına dokununca Apple cihazında tazele.
  const fresh = now => { if (ac && apple && (now || performance.now() - born > 45000)) { try { rebuild(); again(); tune(); } catch {} } };
  const back = () => { if (!ac || document.hidden) return; if (apple) stale = true; again(); };
  document.addEventListener('visibilitychange', () => { if (!ac) return; if (document.hidden) { if (apple) stale = true; try { ac.suspend()?.catch?.(() => {}); } catch {} } else back(); });
  addEventListener('pageshow', e => { if (e.persisted) back(); }); addEventListener('focus', () => { if (ac && ac.state !== 'running') back(); });
  setInterval(() => { if (!ac || document.hidden) return; if (ac.state !== 'running') again(); else { if (ac.currentTime === seenT) stale = true; seenT = ac.currentTime; } }, 1000);
  // Motor uyurken nota biriktirme, yoksa uyanınca hepsi bir anda çalar.
  const can = () => ac && (ac.state === 'running' || performance.now() - woke < 350);
  const build = c => { const comp = c.createDynamicsCompressor(); comp.threshold.value = -14; comp.ratio.value = 5; comp.attack.value = .003; comp.release.value = .18; const lim = c.createGain(); lim.gain.value = 1.9; const sh = c.createWaveShaper(); sh.curve = Float32Array.from({ length: 1025 }, (_, i) => Math.tanh((i / 512 - 1) * 2) ); comp.connect(lim); const half = c.createGain(); half.gain.value = .5; lim.connect(half).connect(sh).connect(c.destination); out = comp;
    if (!nz) { nz = c.createBuffer(1, c.sampleRate * 2, c.sampleRate); const d = nz.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; }
    if (ir?.sampleRate !== c.sampleRate) { ir = c.createBuffer(2, c.sampleRate * 1.5, c.sampleRate); for (let k = 0; k < 2; k++) { const r = ir.getChannelData(k); for (let i = 0; i < r.length; i++) r[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / r.length, 3.2); } }
    const cv = c.createConvolver(); cv.buffer = ir; wet = c.createGain(); wet.gain.value = .5; wet.connect(cv).connect(comp); };
  const env = (g, t, v, a, d) => { g.gain.setValueAtTime(.0001, t); g.gain.exponentialRampToValueAtTime(v, t + a); g.gain.exponentialRampToValueAtTime(.0001, t + a + d); };
  const note = (f, o = {}) => { if (!opt.sound || !can()) return; const { t = 0, d = .18, type = 'triangle', v = .16, a = .004, to, rev = .25, lp } = o, T = ac.currentTime + t, s = ac.createOscillator(), g = ac.createGain(); s.type = type; s.frequency.setValueAtTime(f, T); if (to) s.frequency.exponentialRampToValueAtTime(to, T + a + d); env(g, T, v, a, d); let n = s; if (lp) { const b = ac.createBiquadFilter(); b.type = 'lowpass'; b.frequency.setValueAtTime(lp * .4, T); b.frequency.linearRampToValueAtTime(lp, T + .05); n = s.connect(b); } n.connect(g); g.connect(out); if (rev) { const w = ac.createGain(); w.gain.value = rev; g.connect(w).connect(wet); } s.start(T); s.stop(T + a + d + .03); };
  const noise = (o = {}) => { if (!opt.sound || !can()) return; const { t = 0, d = .1, v = .15, type = 'bandpass', f = 2000, to, q = 1, a = .002, rev = .1 } = o, T = ac.currentTime + t, s = ac.createBufferSource(), b = ac.createBiquadFilter(), g = ac.createGain(); s.buffer = nz; b.type = type; b.Q.value = q; b.frequency.setValueAtTime(f, T); if (to) b.frequency.exponentialRampToValueAtTime(to, T + a + d); env(g, T, v, a, d); s.connect(b).connect(g); g.connect(out); if (rev) { const w = ac.createGain(); w.gain.value = rev; g.connect(w).connect(wet); } s.start(T, Math.random()); s.stop(T + a + d + .03); };
  const pluck = (f, t = 0, v = .2, d = .28) => { note(f, { t, d, v, rev: .35 }); note(f * 4, { t, d: d * .3, v: v * .3, type: 'sine' }); note(f * 2, { t, d: d * .6, v: v * .35, type: 'sine' }); };
  const dum = (t = 0, v = .5) => note(125, { t, d: .22, v, type: 'sine', to: 58, rev: .05 }), tek = (t = 0, v = .2) => { noise({ t, d: .045, v, f: 3200, q: 1.4 }); note(520, { t, d: .04, v: v * .5, type: 'sine', to: 380 }); };
  const boom = (t = 0, v = .7) => { note(160, { t, d: .42, v, type: 'sine', to: 38, rev: .2 }); noise({ t, d: .3, v: v * .35, type: 'lowpass', f: 1400, to: 160 }); };
  const brass = (fs, t = 0, d = .3, v = .075) => fs.forEach(f => [-4, 4].forEach(c => note(f * Math.pow(2, c / 1200), { t, d, v, type: 'sawtooth', a: .02, lp: 2600, rev: .4 })));
  // kalabalık: iki formantlı çok sesli "hey"
  const crowd = (t = 0, d = .5, v = .05) => { if (!opt.sound || !can()) return; const T = ac.currentTime + t, sum = ac.createGain(); env(sum, T, v, .07, d); [620, 1150, 2500].forEach((f, i) => { const b = ac.createBiquadFilter(); b.type = 'bandpass'; b.frequency.setValueAtTime(f * .85, T); b.frequency.linearRampToValueAtTime(f, T + .12); b.Q.value = 5; const g = ac.createGain(); g.gain.value = [1, .8, .3][i]; sum.connect(b).connect(g); g.connect(out); g.connect(wet); }); for (let i = 0; i < 9; i++) { const o = ac.createOscillator(), f = 125 + i * 27 + Math.random() * 12; o.type = 'sawtooth'; o.frequency.setValueAtTime(f * .86, T); o.frequency.linearRampToValueAtTime(f * 1.06, T + .13); o.frequency.linearRampToValueAtTime(f * .92, T + d); const g = ac.createGain(); g.gain.value = 1.3; o.connect(g).connect(sum); o.start(T + Math.random() * .04); o.stop(T + d + .15); } };
  const PEN = [0, 2, 4, 7, 9], step = i => 392 * Math.pow(2, (12 * Math.floor(i / 5) + PEN[i % 5]) / 12);
  const sfx = {
    tap: () => pluck(660, 0, .1, .1), swap: () => { noise({ d: .09, v: .08, f: 900, to: 2600, q: .8 }); note(330, { d: .07, v: .08, type: 'sine', to: 440 }); }, bad: () => { note(200, { d: .13, v: .1, type: 'square', to: 130, lp: 900 }); note(150, { t: .1, d: .14, v: .1, type: 'square', to: 100, lp: 800 }); },
    // n: zincirin kaçıncı adımı. Her adım bir üst nota, altına gittikçe dolan ritim.
    pop: (n, big) => { const i = Math.min(n - 1, 9); noise({ d: .05, v: .26, f: 1500 + i * 260, q: .7 }); noise({ t: .02, d: .07, v: .1, f: 5200, q: .6 }); pluck(step(i), 0, .28); if (big) pluck(step(i + 2), .05, .16); if (n === 1) dum(0, .22); else { dum(0, .34 + .04 * i); tek(.09, .14); } if (n >= 3) tek(.14, .16); if (n >= 4) boom(0, .4); },
    trig: i => { const f = step(Math.min(i + 4, 13)); note(f, { d: .07, v: .055, type: 'square', lp: 4200 }); note(f * 2, { t: .02, d: .09, v: .05, type: 'sine' }); }, times: () => { note(300, { d: .24, v: .1, type: 'sawtooth', to: 1200, lp: 4000 }); pluck(1568, .16, .14); },
    combo: n => { const t = tier(n), r = step(t - 2), third = r * 1.26, fifth = r * 1.5;
      [r, third, fifth, r * 2].slice(0, t + 1).forEach((f, i) => pluck(f, i * .045, .13 + t * .008, .35));
      if (t >= 3) { [0, .06, .12].forEach((x, i) => note(step(8 + i), { t: .16 + x, d: .16, v: .05, type: 'sine', rev: .6 })); noise({ t: .02, d: .35, v: .05, type: 'highpass', f: 6500 }); }
      if (t >= 4) { [0, .07, .14, .21, .25, .29].forEach((x, i) => (i % 3 ? tek : dum)(x, i % 3 ? .2 : .45)); crowd(.05, .4, .045); brass([r / 2, r * .75], 0, .22); }
      if (t >= 5) { boom(0, .75); brass([r / 2, r * .63, r * .75], .16, .4, .06); noise({ t: 0, d: .9, v: .11, type: 'highpass', f: 5200, a: .01, rev: .5 }); crowd(.2, .7, .06); }
      if (t >= 6) { boom(.3, .7); brass([r, r * 1.26, r * 1.5], .36, .7, .05); [.25, .5, .72].forEach(x => { noise({ t: x, d: .4, v: .13, f: 900, to: 260, q: .6, rev: .7 }); noise({ t: x + .1, d: .45, v: .05, type: 'highpass', f: 7000 }); }); crowd(.42, 1.1, .07); }
      if (t >= 7) for (let i = 0; i < 10; i++) pluck(step(5 + i), .5 + i * .055, .1, .3); },
    bomb: () => { boom(0, .8); noise({ d: .22, v: .25, f: 700, to: 2200, q: .5, rev: .3 }); }, coin: (i = 0) => { note(1319 * Math.pow(2, i / 12), { d: .07, v: .07, type: 'square', lp: 6000 }); note(1976 * Math.pow(2, i / 12), { t: .06, d: .2, v: .07, type: 'square', lp: 6000, rev: .4 }); },
    cash: () => { sfx.coin(0); sfx.coin(3); noise({ d: .05, v: .1, f: 4500 }); }, star: i => { [0, 4, 7].forEach((k, j) => pluck(523 * Math.pow(2, (k + i * 4) / 12), j * .05, .18, .5)); noise({ t: .05, d: .5, v: .06, type: 'highpass', f: 6000, rev: .6 }); },
    win: () => { [[0, 523], [.13, 659], [.26, 784], [.4, 1047]].forEach(([t, f]) => pluck(f, t, .2, .4)); brass([262, 330, 392], .4, .8, .06); [0, .13, .26, .4].forEach((t, i) => (i % 2 ? tek : dum)(t, .35)); crowd(.45, .9, .06); }, lose: () => [392, 349, 311, 262].forEach((f, i) => note(f, { t: i * .19, d: i === 3 ? .7 : .2, v: .12, to: i === 3 ? 240 : f, lp: 2200, type: 'sawtooth' })),
    sweep: () => { noise({ d: .34, v: .2, f: 600, to: 5200, q: .7, rev: .4 }); note(330, { d: .3, v: .09, type: 'sawtooth', to: 1320, lp: 3600 }); }, made: () => { [0, 4, 7, 12].forEach((k, i) => pluck(660 * Math.pow(2, k / 12), i * .05, .15, .3)); noise({ t: .1, d: .3, v: .05, type: 'highpass', f: 6500, rev: .5 }); }, gather: () => { for (let i = 0; i < 9; i++) pluck(step(i), i * .045, .12, .2); boom(.42, .5); },
    crack: () => { noise({ d: .09, v: .22, type: 'highpass', f: 3800 }); [2900, 3700, 4600].forEach((f, i) => note(f, { t: i * .025, d: .1, v: .05, type: 'sine' })); }, wood: () => { note(190, { d: .12, v: .3, type: 'sine', to: 90 }); noise({ d: .09, v: .22, f: 900, q: .8 }); noise({ t: .05, d: .08, v: .12, f: 1700 }); }, buzzz: () => note(210, { d: .22, v: .06, type: 'sawtooth', to: 260, lp: 1500 }), squish: () => { note(240, { d: .14, v: .16, type: 'sine', to: 90 }); noise({ d: .12, v: .14, type: 'lowpass', f: 1400, to: 300 }); }, tick: () => note(1200, { d: .03, v: .05, type: 'square', lp: 3000 }), water: () => { [500, 700, 620].forEach((f, i) => note(f, { t: i * .06, d: .1, v: .07, type: 'sine', to: f * 1.5 })); },
    whistle: () => { [0, .22].forEach(t => { note(2350, { t, d: .15, v: .06, type: 'square', to: 2500, lp: 5000 }); note(2420, { t, d: .15, v: .05, type: 'sine', to: 2300 }); noise({ t, d: .15, v: .03, f: 5000 }); }); }, step: i => pluck(step(i % 8), 0, .1, .12)
  };

  /* ---------- pazarcı sesi ve menü müziği ---------- */
  const clips = {}; let want, talk, vol;
  const grab = (key, url) => clips[key] ??= fetch(url).then(r => r.ok ? r.arrayBuffer() : Promise.reject()).then(b => ac.decodeAudioData(b)).catch(() => { delete clips[key]; return null; });
  const load = who => { want = who; if (ac) for (const k of KEYS) grab(who + k, `${T('_.voice')}${who}_${k}.mp3`); };
  const voice = async (who, key) => { if (!opt.voice || !ac) return; const b = await grab(who + key, `${T('_.voice')}${who}_${key}.mp3`); if (!b || !opt.voice || !can()) return; try { talk?.stop(); } catch {} const s = ac.createBufferSource(), g = ac.createGain(); s.buffer = b; g.gain.value = 1.15; s.connect(g).connect(ac.destination); s.start(); talk = s; if (vol && playing) { vol.gain.cancelScheduledValues(ac.currentTime); vol.gain.setTargetAtTime(.1, ac.currentTime, .06); vol.gain.setTargetAtTime(MUS, ac.currentTime + b.duration, .25); } return b.duration; };
  const hush = () => { try { talk?.stop(); } catch {} };
  /* Her şehrin menü müziği: dosya ve döngü süresi. Dosyaların iki ucunda yarım saniye pay var. */
  const SONGS = { istanbul: ['menu.mp3', 64 * 60 / 116], marakes: ['muzik-marakes.mp3', 64 * 60 / 108], meksiko: ['muzik-meksiko.mp3', 48 * 60 / 132], bangkok: ['muzik-bangkok.mp3', 64 * 60 / 104], tokyo: ['muzik-tokyo.mp3', 64 * 60 / 120], provence: ['muzik-provence.mp3', 48 * 60 / 126] };
  const MUS = .34, live = {}; let playing = false, wish = false, place = 'istanbul', spot = 0;
  const tune = async () => { if (!ac) return; const on = wish && opt.music, want = place;
    for (const k in live) if ((k !== want || !on) && live[k].on) { const q = live[k]; q.on = false; q.vol.gain.cancelScheduledValues(ac.currentTime); q.vol.gain.setTargetAtTime(.0001, ac.currentTime, .22); if (k !== want) { delete live[k]; setTimeout(() => { try { q.src.stop(); } catch {} }, 1500); } }
    if (!on) { playing = false; return; }
    if (!live[want]) { const [file, len] = SONGS[want], b = await grab('muzik' + want, file); if (!b || live[want] || place !== want || !ac) return; const g = ac.createGain(), src = ac.createBufferSource(); g.gain.value = .0001; src.buffer = b; src.loop = true; src.loopStart = .5; src.loopEnd = .5 + len; src.connect(g).connect(ac.destination); src.start(0, .5 + spot); live[want] = { src, vol: g, on: false, from: spot, t0: ac.currentTime }; spot = 0; return tune(); }
    vol = live[want].vol; playing = true; if (live[want].on) return; live[want].on = true; vol.gain.cancelScheduledValues(ac.currentTime); vol.gain.setTargetAtTime(MUS, ac.currentTime, .5); };
  const music = (on, where) => { wish = on; if (where && where !== place) { place = where; spot = 0; } tune(); };

  /* ---------- parçacıklar ---------- */
  let cv, cx, dpr = 1, bits = [], run = false, vegs = [], coinImg, coinSrc;
  const stage = (canvas, w, h, vegURIs, coinURI) => { cv = canvas; cx = cv.getContext('2d'); dpr = Math.min(1.5, devicePixelRatio || 1); cv.width = w * dpr; cv.height = h * dpr; if (vegs.key !== vegURIs) { const pre = u => { const c = document.createElement('canvas'); c.width = c.height = 72; const i = new Image(); i.onload = () => c.getContext('2d').drawImage(i, 0, 0, 72, 72); i.src = u; return c; }; vegs = vegURIs.map(pre); vegs.key = vegURIs; } if (coinURI !== coinSrc) { coinSrc = coinURI; const i = new Image(); coinImg = document.createElement('canvas'); coinImg.width = coinImg.height = 72; i.onload = () => coinImg.getContext('2d').drawImage(i, 0, 0, 72, 72); i.src = coinURI; } };
  /* Telefon yetişemezse parçacıklar kendiliğinden azalır: 0 tam, 1 yarım, 2 az. */
  let lite = 0, slow = 0; const some = n => Math.ceil(n * [1, .5, .25][lite]);
  const go = () => { if (!run) { run = true; cv.style.visibility = 'visible'; last = 0; requestAnimationFrame(tick); } };
  const put = b => { if (!calm && bits.length < [420, 200, 90][lite]) { bits.push({ l: 1, dl: .019, g: .3, r: 4, a: 0, va: 0, ...b }); go(); } };
  const rnd = (a, b) => a + Math.random() * (b - a);
  const burst = (x, y, cols, n, pow = 1) => { n = some(n); for (let i = 0; i < n; i++) { const a = rnd(0, 6.28), v = rnd(1.5, 6) * pow; put({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v - 2.2 * pow, r: rnd(2, 6), c: cols[i % cols.length] }); } };
  const ring = (x, y, c, r = 60) => put({ k: 'ring', x, y, vx: 0, vy: 0, g: 0, r, c, dl: .045 });
  const confetti = (w, n, y = -10) => { n = some(n); for (let i = 0; i < n; i++) put({ k: 'conf', x: rnd(0, w), y: y - rnd(0, 160), vx: rnd(-1.5, 1.5), vy: rnd(2, 6), g: .05, r: rnd(5, 9), a: rnd(0, 6), va: rnd(-.25, .25), dl: .0062, c: ['#ffcf33', '#ff5d73', '#35c4d8', '#63bf3a', '#b07af0', '#fff'][i % 6] }); };
  const rain = (w, n) => { n = some(n); for (let i = 0; i < n; i++) put({ k: 'veg', i: i % 5, x: rnd(0, w), y: -40 - rnd(0, 320), vx: rnd(-1, 1), vy: rnd(4, 8), g: .16, r: rnd(15, 26), a: rnd(0, 6), va: rnd(-.12, .12), dl: .0066 }); };
  const orb = (x, y, tx, ty, c, delay = 0) => put({ k: 'orb', x, y, sx: x, sy: y, tx, ty, bx: (x + tx) / 2 + rnd(-70, 70), by: Math.min(y, ty) + rnd(-20, 60), q: -delay, r: 5, c, dl: 0, g: 0 });
  const coins = (x, y, tx, ty, n) => { for (let i = 0; i < n; i++) put({ k: 'orb', coin: 1, x, y, sx: x, sy: y, tx, ty, bx: x + rnd(-110, 110), by: y + rnd(-120, 40), q: -i * .07, r: 13, dl: 0, g: 0 }); };
  const work = (w, h) => { const x = rnd(w * .15, w * .85), y = rnd(h * .12, h * .5), c = ['#ffcf33', '#ff5d73', '#5ff0d0', '#c99bff'][Math.floor(rnd(0, 4))]; ring(x, y, c, 90); const m = some(34); for (let i = 0; i < m; i++) { const a = i / m * 6.28, v = rnd(4, 7.5); put({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, g: .1, r: rnd(2.5, 5), c: i % 3 ? c : '#fff', dl: .014 }); } };
  let last = 0; const tick = t => { const gap = last ? t - last : 16, f = Math.min(3, gap / 16.7); last = t; if (gap > 26 && gap < 400) { if (++slow > 24 && lite < 2) { lite++; slow = 0; } } else slow = Math.max(0, slow - .25); cx.setTransform(dpr, 0, 0, dpr, 0, 0); cx.clearRect(0, 0, cv.width, cv.height);
    bits = bits.filter(b => { if (b.k === 'orb') { b.q += .036 * f; if (b.q >= 1) return false; if (b.q < 0) return true; const q = b.q * b.q * (3 - 2 * b.q), u = 1 - q; b.x = u * u * b.sx + 2 * u * q * b.bx + q * q * b.tx; b.y = u * u * b.sy + 2 * u * q * b.by + q * q * b.ty; return true; } b.l -= b.dl * f; b.x += b.vx * f; b.y += b.vy * f; b.vy += b.g * f; b.a += b.va * f; return b.l > 0; });
    for (const b of bits) { if (b.q < 0) continue; cx.globalAlpha = Math.min(1, b.l * 2.4); cx.fillStyle = cx.strokeStyle = b.c;
      if (b.k === 'ring') { cx.lineWidth = 9 * b.l; cx.beginPath(); cx.arc(b.x, b.y, b.r * (1.15 - b.l), 0, 6.29); cx.stroke(); }
      else if (b.k === 'conf') { cx.save(); cx.translate(b.x, b.y); cx.rotate(b.a); cx.scale(1, Math.cos(b.a * 2)); cx.fillRect(-b.r / 2, -b.r / 3, b.r, b.r * .66); cx.restore(); }
      else if (b.k === 'veg' || b.coin) { cx.save(); cx.translate(b.x, b.y); cx.rotate(b.a); cx.drawImage(b.coin ? coinImg : vegs[b.i], -b.r, -b.r, b.r * 2, b.r * 2); cx.restore(); }
      else { cx.beginPath(); cx.arc(b.x, b.y, b.k === 'orb' ? b.r : b.r * (.4 + .6 * b.l), 0, 6.29); cx.fill(); if (b.k === 'orb') { cx.globalAlpha = .35; cx.beginPath(); cx.arc(b.x, b.y, b.r * 2, 0, 6.29); cx.fill(); } } }
    if (bits.length) requestAnimationFrame(tick); else { run = false; cx.clearRect(0, 0, cv.width, cv.height); cv.style.visibility = 'hidden'; } };

  /* ---------- söz ---------- */
  let gone; const letters = t => t.split(' ').map(w => `<span class="wd">${[...w].map(c => `<b>${c}</b>`).join('')}</span>`).join(' ');
  // Işık huzmesi her renk için bir kez çizilir, sonra yalnız döner.
  const RAY = {}, ray = c => RAY[c] ??= (() => { const v = document.createElement('canvas'), x = v.getContext('2d'); v.width = v.height = 560; v.className = 'rays'; const g = x.createRadialGradient(280, 280, 47, 280, 280, 269); g.addColorStop(0, c); g.addColorStop(1, c + '00'); x.fillStyle = g; x.globalAlpha = .75; for (let i = 0; i < 18; i++) { const a = i * Math.PI / 9; x.beginPath(); x.moveTo(280, 280); x.arc(280, 280, 270, a, a + Math.PI / 20); x.fill(); } return v; })();
  const word = (host, text, o = {}) => { const { c = '#fff', s = 48, sub = '', rays = 0, ms = 900 } = o, w = host.clientWidth, long = Math.max(...text.split(' ').map(x => x.length)), size = Math.min(s, w / (long * .82)); clearTimeout(gone);
    host.innerHTML = `<div class="shout" style="--w:${c};font-size:${size}px"><div class="wrd">${letters(text)}</div>${sub ? `<em>${sub}</em>` : ''}</div>`; if (rays && lite < 2) host.firstChild.prepend(ray(c)); host.querySelectorAll('.wrd b').forEach((b, i) => b.style.animationDelay = i * 22 + 'ms'); gone = setTimeout(() => host.innerHTML = '', ms); };
  return { get ac() { return ac; }, get lite() { return lite; }, fresh, COMBO, line, tier, opt, buzz, system, wake, sfx, load, voice, hush, music, tune, get place() { return place; }, get playing() { return playing; }, stage, burst, ring, confetti, rain, orb, coins, work, word, get calm() { return calm; }, set calm(v) { calm = v; document.documentElement.classList.toggle('calm', v); }, build, get size() { return bits.length; } };
})();
