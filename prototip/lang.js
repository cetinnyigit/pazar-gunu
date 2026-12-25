// Dil katmanı. Bütün metinler lang/<kod>.json içindedir. Yeni dil eklemek için oraya bir dosya koymak yeter:
// cihazın dili o dosyayla eşleşirse kendiliğinden açılır, eksik kalan cümleler Türkçeden tamamlanır.
const Lang = (() => {
  const CODES = ['tr', 'en', 'de', 'fr', 'es', 'it', 'pt', 'ja', 'ko', 'ar']; let base = {}, over = {}, code = 'tr', found = null;
  const get = async c => { const r = await fetch(`lang/${c}.json`); if (!r.ok) throw Error(c); return r.json(); };
  const dig = (o, k) => k.split('.').reduce((a, p) => a == null ? a : a[p], o);
  const use = async c => { code = 'tr'; over = {}; if (c && c !== 'tr') try { over = await get(c); code = c; } catch {} apply(); return code; };
  const apply = () => { const m = val('_'); document.documentElement.lang = code; if (typeof Engine !== 'undefined') Engine.dec = m.dec; };
  const val = k => dig(over, k) ?? dig(base, k);
  const init = async want => { base = await get('tr'); const q = new URLSearchParams(location.search).get('dil'); return use(q || want || (navigator.language || 'tr').slice(0, 2).toLowerCase()); };
  const list = async () => found ??= (await Promise.all(CODES.map(c => get(c).then(d => ({ c, name: d._?.name || c })).catch(() => null)))).filter(Boolean);
  const fmt = x => Math.round(x).toLocaleString(val('_.locale'));
  return { init, use, list, val, fmt, get code() { return code; } };
})();
// T('ui.level', { n: 5 }) -> "Level 5"
const T = (k, v) => { let s = Lang.val(k); if (s == null) return k; if (v) s = String(s).replace(/\{(\w+)\}/g, (m, q) => v[q] ?? m); return s; };
