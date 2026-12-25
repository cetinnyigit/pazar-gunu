// levels.js değişince kural/leveller.gd dosyasını yeniden üretir: node arac/leveller-aktar.js <levels.js>
const fs = require('fs'), path = require('path'), src = fs.readFileSync(process.argv[2], 'utf8');
const LV = new Function(src + ';return LEVELS')(), out = path.join(__dirname, '../kural/leveller.gd'), old = fs.readFileSync(out, 'utf8');
const q = v => Array.isArray(v) ? '[' + v.map(q).join(', ') + ']' : JSON.stringify(v), sira = ['m', 'g', 'n', 'two', 'o', 't'];
const satir = LV.map((l, i) => { const k = Object.keys(l); return '\t{' + [...sira.filter(x => k.includes(x)), ...k.filter(x => !sira.includes(x))].map(x => `"${x}": ${q(l[x])}`).join(', ') + `},  # ${i + 1}`; });
fs.writeFileSync(out, old.slice(0, old.indexOf('const LV = [')) + 'const LV = [\n' + satir.join('\n') + '\n]\n');
console.log(LV.length, 'level yazıldı');
