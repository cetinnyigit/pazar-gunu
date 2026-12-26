// Xcode proje dosyasını (project.pbxproj) baştan sona okur; Mac olmadan sözdizimi hatası yakalansın.
// Sorun yoksa '' döner, varsa satırıyla birlikte ne olduğunu söyler.
export function pbxHata(t) {
  let i = 0;
  const no = m => { throw new SyntaxError(`satır ${t.slice(0, i).split('\n').length}: ${m}`); };
  const al = r => { r.lastIndex = i; const m = r.exec(t); if (m) i += m[0].length; return m?.[0]; };
  const bosluk = () => al(/(?:\s+|\/\*[\s\S]*?\*\/|\/\/[^\n]*)*/y);
  const iste = c => { bosluk(); if (t[i] !== c) no(`"${c}" bekleniyordu`); i++; };
  const yazi = () => al(/"(?:[^"\\]|\\[\s\S])*"|[A-Za-z0-9_.\/$]+/y) || no('değer eksik');
  const deger = () => {
    bosluk();
    if (t[i] === '{') { i++; const o = {}; for (;;) { bosluk(); if (t[i] === '}') { i++; return o; } const k = yazi(); iste('='); o[k] = deger(); iste(';'); } }
    if (t[i] === '(') { i++; const a = []; for (;;) { bosluk(); if (t[i] === ')') { i++; return a; } a.push(deger()); bosluk(); if (t[i] === ',') i++; else if (t[i] !== ')') no('"," bekleniyordu'); } }
    return yazi();
  };
  try {
    const kok = deger(); bosluk();
    if (i < t.length) no('dosya sonunda fazlalık');
    return kok.objects?.[kok.rootObject] ? '' : 'kök nesne yok';
  } catch (e) { if (e instanceof SyntaxError) return e.message; throw e; }
}
