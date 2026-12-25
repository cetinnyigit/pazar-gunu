// Çizimler SVG'dir. iPhone her yeni <img> için SVG'yi baştan çizdiğinden, her çizim bir kez PNG'ye çevrilir ve sonra hep o kullanılır.
// Bitmap(uri): hazırsa PNG adresini, değilse SVG'nin kendisini verir ve sırada çevirir.
const Bitmap = (() => {
  const done = new Map(), line = [], keep = []; let work = false;
  const one = async u => { const s = decodeURIComponent(u.slice(u.indexOf(',') + 1)), [, , w, h] = /viewBox="([^"]+)"/.exec(s)[1].split(/[ ,]+/).map(Number), k = 240 / Math.max(w, h), W = Math.round(w * k), H = Math.round(h * k);
    const i = new Image(); i.src = 'data:image/svg+xml,' + encodeURIComponent(s.replace('<svg ', `<svg width="${W}" height="${H}" `)); await i.decode();
    const c = document.createElement('canvas'); c.width = W; c.height = H; c.getContext('2d').drawImage(i, 0, 0, W, H);
    const b = await new Promise(r => c.toBlob(r)); c.width = c.height = 0; if (!b) return; const url = URL.createObjectURL(b), p = new Image(); p.src = url; await p.decode(); keep.push(p); done.set(u, url); };
  const run = async () => { work = true; while (line.length) { const u = line.shift(); try { await one(u); } catch {} await new Promise(r => setTimeout(r, 4)); } work = false; };
  // Harita bölgesi: iki yüz parçalı çizim kaydırırken her an yeniden boyanmasın diye tek resme çevrilir. Yazılar oyunun fontunu kullandığı için ayrı kalır.
  const region = async s => { const [, , w, h] = /viewBox="([^"]+)"/.exec(s)[1].split(/[ ,]+/).map(Number), k = Math.min(2.5, Math.max(1.5, devicePixelRatio || 1)), W = Math.round(w * k), H = Math.round(h * k), txt = (s.match(/<text[\s\S]*?<\/text>/g) || []).join(''), open = /<svg[^>]*>/.exec(s)[0];
    const i = new Image(); i.src = 'data:image/svg+xml,' + encodeURIComponent(s.replace(/<text[\s\S]*?<\/text>/g, '').replace('<svg ', `<svg width="${W}" height="${H}" `)); await i.decode();
    const c = document.createElement('canvas'); c.width = W; c.height = H; c.getContext('2d').drawImage(i, 0, 0, W, H); const b = await new Promise(r => c.toBlob(r, 'image/jpeg', .93)); c.width = c.height = 0;
    const p = new Image(); p.alt = ''; p.className = 'rimg'; p.src = URL.createObjectURL(b); await p.decode(); return [p, txt ? open + txt + '</svg>' : '']; };
  const get = u => { const d = done.get(u); if (d) return d; if (d === undefined && u.startsWith('data:image/svg')) { done.set(u, null); line.push(u); if (!work) run(); } return u; };
  return Object.assign(get, { region, get left() { return line.length + work; } });
})();
