// Salt okunur agent'ların Bash kapısı (PreToolUse). Yalnız listedeki komutlara izin verir, gerisini 2 ile durdurur.
// Agent dosyalarındaki hooks alanından çağrılır; öteki oturumları etkilemez.
let g = '';
for await (const p of process.stdin) g += p;
const dur = n => { process.stderr.write(`Bu agent salt okunur: ${n}. İzinliler: git status/diff/log/show/blame/ls-files/merge-base/rev-parse ve node .claude/betik/{godot,esitlik,denetim,denge,ortam}.mjs. Her çağrıda tek komut; boru, yönlendirme, zincir yok.\n`); process.exit(2); };
let k;
try { k = JSON.parse(g).tool_input.command.trim(); } catch { dur('komut okunamadı'); }
if (/[;&|<>`$\n\r(){}\\]/.test(k)) dur('kabuk işareti var');
if (/\s(--ou|--ext|--textc|-O)/.test(k)) dur('yazan ya da başka program açan seçenek');
const izin = [
  /^git (--no-pager )?(status|diff|log|show|blame|ls-files|merge-base|rev-parse)(\s|$)/,
  /^node (\.\/)?\.claude\/betik\/(godot|esitlik|denetim|denge|ortam)\.mjs(\s+[\w=.,-]+)*$/,
];
if (!izin.some(r => r.test(k))) dur('komut listede yok');
