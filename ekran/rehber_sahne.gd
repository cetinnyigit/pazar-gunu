extends Control
## Rehberdeki ve çırak örneklerindeki kendi kendine oynayan küçük tezgâh: 5 sütun, 4 satır.
## Ölçü ve süreler prototipteki guide.js (stage) ve index.html (.gst) ile aynıdır.
## Ne oynanacağını rehber.gd söyler: sayfanın oyunu bu dosyadaki hareketleri sırayla çağırır, bitince baştan başlar.
## Pencere kapanınca düğüm silinir; bekleyen oyun da onunla birlikte biter.

signal tik

const EN = 250.0
const KARE = Vector2(48.0, 47.5)
const SUTUN = 5
const SATIR = 4
const KAYMA = [0.35, 0.05, 0.5, 1.15]
const EASE = [0.25, 0.1, 0.25, 1.0]
const GIR_CIK = [0.42, 0.0, 0.58, 1.0]
const CIKIS = [0.0, 0.0, 0.58, 1.0]
const GIRIS = [0.42, 0.0, 1.0, 1.0]

## Sayfa: {"g": kareler, "s": çıraklar, "sev": {sütun: seviye}, "want", "n", "secs", "both", "up", "p", "mud"}
var sayfa = {}
var oyun = Callable()
var sehir = 0
var sn = 0.0

var g = []
var tahtadakiler = []
var camurlar = {}
var ucan = []
var el = {}
var yazi = {"p": "0", "m": "1", "top": "", "say": ""}
var nabiz = {}
var isikli = {}
var ustteki = []
var tahta = null
var tente = null


func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	tahta = Control.new()
	tahta.mouse_filter = MOUSE_FILTER_IGNORE
	tahta.clip_contents = true
	tahta.position = Vector2(5, _tahta_y() + 5)
	tahta.size = Vector2(240, 190)
	tahta.draw.connect(_ciz_tahta)
	add_child(tahta)
	tente = Control.new()
	tente.mouse_filter = MOUSE_FILTER_IGNORE
	tente.draw.connect(_ciz_tente)
	add_child(tente)
	_oynat()


static func yukseklik(s):
	return 272.16 + (36.3 if s.get("up", false) else 0.0)


func _tahta_y():
	return 72.16 + (36.3 if sayfa.get("up", false) else 0.0)


## Pencere her çizildiğinde yerini söyler; açılış hareketini tezgâh da yapar.
func yerles(taban, y):
	position = taban * Vector2(-EN / 2.0, y)
	scale = taban.get_scale()
	visible = true


func _process(d):
	sn += minf(d, 0.1)
	tik.emit()
	queue_redraw()
	tahta.queue_redraw()
	tente.queue_redraw()


func _oynat():
	while true:
		_kur()
		await bekle(500)
		await oyun.call(self)


func _kur():
	tahtadakiler = []
	camurlar = {}
	ucan = []
	for q in sayfa.get("mud", []):
		var t = _yeni({})
		t.res = [["engel/camur", "ov"]]
		_koy(t, q[0], q[1], 0)
		camurlar[str(q)] = t
	g = []
	for r in range(SATIR):
		var satir = []
		for c in range(SUTUN):
			var t = _yeni(sayfa.g[r][c])
			_koy(t, r, c, 0)
			satir.append(t)
		g.append(satir)
	el = {"ad": "rehber/el", "gen": 45.6, "a": Vector2(3.6, 3) * 48, "b": Vector2(3.6, 3) * 48, "t": 0.0, "sure": 0.0, "egri": GIR_CIK, "gor0": 0.0, "gor": 0.0, "gor_t": 0.0, "gor_sure": 0.2, "olcek": 1.0}
	hesap(0, 1)
	yazi.top = ""
	if sayfa.has("want"):
		sayac("0 / " + str(sayfa.want[1]))
	elif sayfa.has("n"):
		sayac(sayfa.n)


# ---- taşlar ----
## x: ürün numarası ya da {"v": ürün, "s": özel, "o": engel}
func _yeni(x):
	var t = {"v": -1, "res": [], "a": Vector2(), "b": Vector2(), "t": 0.0, "sure": 0.0, "yanan": -1.0, "giden": -1.0, "nab": [-9.0, 1.0], "hepsi": true, "ust": false}
	_doldur(t, x)
	tahtadakiler.append(t)
	return t


func _doldur(t, x):
	if not x is Dictionary:
		x = {"v": x}
	var v = x.get("v", -1)
	var s = x.get("s", 0)
	var o = x.get("o", "")
	t.v = -1 if s == 4 else v
	t.res = []
	if s == 4:
		t.res.append(["ozel/4", "duz"])
	elif v >= 0 and o != "ortu":
		t.res.append(["urun/" + str(sehir) + "_" + str(v), "duz"])
	if s > 0 and s < 4:
		t.res.append(["ozel/" + str(s), "ov"])
	if o != "":
		t.res.append(["engel/" + o, "fl" if o == "sinek" else "ov"])


func _koy(t, r, c, ms):
	t.a = _yer(t) if ms > 0 else Vector2(c, r)
	t.b = Vector2(c, r)
	t.t = sn
	t.sure = ms / 1000.0


func _yer(t):
	if t.sure <= 0 or sn >= t.t + t.sure:
		return t.b
	return t.a + (t.b - t.a) * Cizim.egri(KAYMA, (sn - t.t) / t.sure)


func _nab_olcek(n):
	var u = (sn - n[0]) / 0.26
	if Gorunum.sakin or u < 0 or u >= 1:
		return 1.0
	return lerpf(1.0, n[1], 1.0 - absf(u * 2 - 1))


func _vur(ad, k):
	nabiz[ad] = [sn, k]


func _nab(ad):
	return _nab_olcek(nabiz[ad]) if nabiz.has(ad) else 1.0


# ---- hareketler ----
func bekle(ms):
	var son = sn + ms / 1000.0
	while sn < son:
		await tik


func _el_git(p, ms, egri = GIR_CIK):
	el.a = _el_yeri()
	el.b = p
	el.t = sn
	el.sure = ms / 1000.0
	el.egri = egri


func _el_yeri():
	if el.sure <= 0 or sn >= el.t + el.sure:
		return el.b
	return el.a.lerp(el.b, Cizim.egri(el.egri, (sn - el.t) / el.sure))


func _el_gor(v, sure = 0.2):
	el.gor0 = _el_saydam()
	el.gor = v
	el.gor_t = sn
	el.gor_sure = sure


func _el_saydam():
	return lerpf(el.gor0, el.gor, Cizim.egri(EASE, (sn - el.gor_t) / el.gor_sure))


func _goster(q, ms = 420):
	_el_gor(1.0)
	_el_git(Vector2(q[1] + 0.42, q[0] + 0.45) * 48, ms)
	await bekle(ms + 60)


## x karesindeki ürünü y ile değiştirir. bedava: eldivenle, hamle harcamadan.
func kaydir(x, y, bedava = false):
	if bedava:
		el.ad = "guc/eldiven"
	await _goster(x)
	el.gen = 39.6
	await bekle(160)
	var p = g[x[0]][x[1]]
	var q = g[y[0]][y[1]]
	p.ust = true
	_koy(p, y[0], y[1], 330)
	_koy(q, x[0], x[1], 330)
	Ses.cal("kaydir")
	await _goster(y, 330)
	g[x[0]][x[1]] = q
	g[y[0]][y[1]] = p
	el.gen = 45.6
	_el_gor(0.0)
	await bekle(200)


## Kareleri patlatır, üsttekileri düşürür. yeni: her sütuna sonradan gelenler, sondan başlayarak.
func patlat(kareler, yeni = null, buyuk = false):
	if yeni == null:
		yeni = []
		for c in range(SUTUN):
			yeni.append([(c + 1) % 5, (c + 3) % 5, (c + 2) % 5, c])
	var tek = []
	for q in kareler:
		if not tek.has(q):
			tek.append(q)
	for q in tek:
		g[q[0]][q[1]].yanan = sn
	await bekle(300)
	if buyuk:
		Ses.cal("bomba")
	else:
		Ses.pop(2, false)
	for q in tek:
		g[q[0]][q[1]].giden = sn
		g[q[0]][q[1]] = null
	await bekle(200)
	for c in range(SUTUN):
		var k = SATIR - 1
		for r in range(SATIR - 1, -1, -1):
			if g[r][c] != null:
				var t = g[r][c]
				g[r][c] = null
				g[k][c] = t
				k -= 1
		var gelen = []
		if c < yeni.size() and yeni[c] != null:
			gelen = yeni[c].duplicate()
		var i = 1
		while k >= 0:
			var t = _yeni(gelen.pop_back() if gelen.size() > 0 else 1)
			_koy(t, -i, c, 0)
			g[k][c] = t
			k -= 1
			i += 1
	for r in range(SATIR):
		for c in range(SUTUN):
			if g[r][c].b != Vector2(c, r):
				_koy(g[r][c], r, c, 330)
	await bekle(380)


## Gücü (kepçe, karpuz) kareye götürüp kullanır.
func alet(q, buyuk = false):
	el.ad = "guc/" + sayfa.p
	el.gen = 60.0
	await _goster([q[0] - 0.25, q[1] - 0.25], 620)
	if buyuk:
		_vur("tahta", 1.04)
	await bekle(200)
	_el_gor(0.0)
	await bekle(80)


## Simit yukarıdaki sayaca uçar.
func yedir():
	el.ad = "guc/simit"
	el.gen = 60.0
	await _goster([1.2, 1.7], 500)
	await bekle(200)
	_el_git(Vector2(2, -1.6) * 48, 500, GIRIS)
	el.olcek = 0.3
	_el_gor(0.0, 0.5)
	await bekle(480)


func cevir(r, c, s, o = ""):
	var t = g[r][c]
	_doldur(t, {"o": o} if o != "" else {"v": t.v, "s": s})
	t.nab = [sn, 1.5]
	t.hepsi = true


## Karenin üstündeki engeli kaldırır; o verilirse yerine onu koyar.
func ac(r, c, o = ""):
	var t = g[r][c]
	_doldur(t, {"o": o} if o != "" else {"v": 1 if t.v < 0 else t.v})
	t.nab = [sn, 1.35]
	t.hepsi = false


func hepsi(v):
	var o = []
	for r in range(SATIR):
		for c in range(SUTUN):
			if g[r][c].v == v:
				o.append([r, c])
	return o


func temizle(kareler):
	for q in kareler:
		if camurlar.has(str(q)):
			camurlar[str(q)].giden = sn


## Sinek bir kareden ötekine atlar.
func zipla(x, y, o):
	var f = _yeni({"o": o})
	f.ust = true
	_koy(f, x[0], x[1], 0)
	ac(x[0], x[1])
	_koy(f, y[0], y[1], 420)
	Ses.cal("sinek")
	await bekle(440)
	tahtadakiler.erase(f)
	var t = g[y[0]][y[1]]
	_doldur(t, {"v": t.v, "o": o})


func hesap(p, m):
	if yazi.p != str(p):
		yazi.p = str(p)
		_vur("p", 1.3)
	if yazi.m != str(m):
		yazi.m = str(m)
		_vur("m", 1.5)


func toplam(x):
	yazi.top = "= " + str(x)
	_vur("top", 1.4)


func sayac(x, vurus = false):
	yazi.say = str(x)
	if vurus:
		_vur("say", 1.25)


func isik(c):
	isikli[c] = sn + 1.5


## Çırak çalışır.
func tetik(c):
	_vur("sutun" + str(c), 1.35)
	Ses.cal("tetik" + str(clampi(c + 1, 0, 9)))


func ucur(r, c, metin, boy = 19.0, renk = Cizim.BEYAZ):
	ucan.append({"x": (c + 0.5) * KARE.x, "y": (r + 0.5) * KARE.y, "metin": metin, "boy": boy, "renk": renk, "t": sn})


func bagir(metin):
	ucur(1.6, 2, metin, minf(29.0, 370.0 / metin.length()), Color("ffe04a"))
	Ses.cal("kombo2")


## Nur'un sayfasında tentenin altından düşecek ürünler.
func ustte(l, vurus = false):
	ustteki = l
	if vurus:
		_vur("ustte", 1.6)


# ---- çizim ----
func _draw():
	Cizim.taban = Transform2D()
	_ciz_ust_yazi()
	if sayfa.get("up", false):
		draw_rect(Rect2(0, 71.16, EN, 46.3), Color("d9a866"))
		draw_rect(Rect2(0, 71.16, 3, 46.3), Cizim.INK)
		draw_rect(Rect2(EN - 3, 71.16, 3, 46.3), Cizim.INK)
		for i in range(ustteki.size()):
			Cizim.resim(self, "urun/" + str(sehir) + "_" + str(ustteki[i]), 8 + 46.8 * (i + 0.5), 71.16 + 12 + 12.15, 24.3, _nab("ustte"))
	var o = _nab("tahta")
	var m = Vector2(EN / 2.0, _tahta_y() + 100)
	Cizim.donustur(self, m.x, m.y, 0.0, o, o)
	Cizim.kutu(self, Rect2(-128, -103, 256, 206), Cizim.INK, 12, 0)
	Cizim.kutu(self, Rect2(-125, -100, 250, 200), Color("a8622f"), 9, 0)
	Cizim.duzelt(self)


## Üstteki puan × çarpan ya da hamle, süre ve sipariş sayacı.
func _ciz_ust_yazi():
	var sayacli = sayfa.has("want") or sayfa.has("n")
	var ikisi = sayfa.get("both", false)
	var parca = []
	if sayacli:
		var ad = "" if sayfa.has("want") else Dil.t("ui.secsW" if sayfa.get("secs", false) else "guide.moves")
		var g0 = 22.0 if ad == "" else Cizim.gen(ad, 17)
		parca.append(["say", maxf(44.0, g0 + 5 + Cizim.gen(yazi.say, 17) + 26), ad, g0])
	if not sayacli or ikisi:
		var pay = 20.0 if ikisi else 26.0
		var dar = 34.0 if ikisi else 44.0
		parca.append(["p", maxf(dar, Cizim.gen(yazi.p, 17) + pay)])
		parca.append(["x", Cizim.gen("×", 17)])
		parca.append(["m", maxf(dar, Cizim.gen(yazi.m, 17) + pay)])
		parca.append(["top", maxf(34.0 if ikisi else 58.0, Cizim.gen(yazi.top, 17))])
	var w = 6.0 * (parca.size() - 1)
	for q in parca:
		w += q[1]
	var x = (EN - w) / 2.0
	for q in parca:
		var o = _nab(q[0])
		var y = q[1] / 2.0
		Cizim.donustur(self, x + y, 16, 0.0, o, o)
		match q[0]:
			"x":
				Cizim.yazi(self, "×", 0, 0, 17, Cizim.INK)
			"top":
				Cizim.yazi(self, yazi.top, -y, 0, 17, Cizim.INK, -1)
			_:
				Cizim.kutu(self, Rect2(-y, -15.5, q[1], 31), Cizim.MAVI if q[0] == "p" else Cizim.KIRMIZI, 9, 3)
				if q[0] != "say":
					Cizim.yazi(self, yazi[q[0]], 0, 0, 17, Cizim.BEYAZ)
				else:
					var sol = -(q[3] + 5 + Cizim.gen(yazi.say, 17)) / 2.0
					if q[2] == "":
						Cizim.resim_yerel(self, "urun/" + str(sehir) + "_" + str(sayfa.want[0]), sol + 11, 0, 22)
					else:
						Cizim.yazi(self, q[2], sol, 0, 17, Cizim.BEYAZ, -1)
					Cizim.yazi(self, yazi.say, sol + q[3] + 5, 0, 17, Cizim.BEYAZ, -1)
		x += q[1] + 6
	Cizim.duzelt(self)


func _tente_stili(renk, kenar):
	var s = StyleBoxFlat.new()
	s.bg_color = renk
	s.border_color = Cizim.INK
	if kenar:
		s.set_border_width_all(2)
		s.border_width_top = 4
	s.corner_radius_bottom_left = 21
	s.corner_radius_bottom_right = 21
	return s


func _ciz_tente():
	Cizim.taban = Transform2D()
	var s = sayfa.get("s", [null, null, null, null, null])
	for tur in range(2):
		for i in range(SUTUN):
			var yanik = isikli.get(i, -1.0) > sn
			# Işıklı sütun beyaz çerçevesiyle komşularının üstünde kalır.
			if yanik != (tur == 1):
				continue
			var o = _nab("sutun" + str(i))
			Cizim.donustur(tente, 5 + 48 * i + 24, 37 + 22.08, 0.0, o, o)
			var r = Rect2(-24, -22.08, 48, 44.16)
			if yanik:
				tente.draw_style_box(_tente_stili(Cizim.BEYAZ, false), r.grow(4))
			tente.draw_style_box(_tente_stili(Cizim.SARI if yanik else (Cizim.BEYAZ if i % 2 else Color("e63b28")), true), r)
			if s[i] == null:
				continue
			Cizim.resim_yerel(tente, Cirak.resim(s[i], sehir), 0, 1, 34.3)
			var lv = sayfa.get("sev", {}).get(i, 1)
			if lv > 1:
				var g0 = Cizim.gen(str(lv), 11) + 12
				Cizim.kutu(tente, Rect2(25 - g0, 25.08 - 19, g0, 19), Cizim.YESIL, 7, 2)
				Cizim.yazi(tente, str(lv), 25 - g0 / 2.0, 25.08 - 9.5, 11, Cizim.BEYAZ)
	Cizim.duzelt(tente)


func _ciz_tahta():
	Cizim.taban = Transform2D()
	for r in range(SATIR):
		for c in range(SUTUN):
			tahta.draw_rect(Rect2(Vector2(c, r) * KARE, KARE), Color("f6dcae") if (r + c) % 2 else Color("efcf9a"))
	var kalan = []
	for t in tahtadakiler:
		if t.giden < 0 or sn < t.giden + 0.22:
			kalan.append(t)
	tahtadakiler = kalan
	for ust in [false, true]:
		for t in tahtadakiler:
			if t.ust == ust:
				_ciz_tas(t)
	var s = _el_saydam()
	if s > 0.01:
		var d = Cizim.doku(el.ad)
		var p = _el_yeri()
		var o = 1.0
		if el.olcek < 1.0:
			o = lerpf(1.0, el.olcek, Cizim.egri(GIRIS, (sn - el.t) / maxf(0.01, el.sure)))
		var m = p + Vector2(el.gen, el.gen * d.get_height() / float(d.get_width())) / 2.0
		Cizim.resim(tahta, el.ad, m.x, m.y + 3, el.gen, o, 0.0, 0.35 * s, Color(0, 0, 0))
		Cizim.resim(tahta, el.ad, m.x, m.y, el.gen, o, 0.0, s)
	kalan = []
	for q in ucan:
		var u = sn - q.t
		if u < 1.0:
			kalan.append(q)
			var a = Cizim.egri(CIKIS, u / 0.25) if u < 0.25 else Cizim.egri(CIKIS, (u - 0.25) / 0.75)
			var o = lerpf(0.5, 1.2, a) if u < 0.25 else lerpf(1.2, 1.0, a)
			var y = lerpf(0.3, -0.1, a) if u < 0.25 else lerpf(-0.1, -1.4, a)
			var renk = Color(q.renk, 1.0 if u < 0.7 else 1.0 - Cizim.egri(CIKIS, (u - 0.7) / 0.3))
			Cizim.donustur(tahta, q.x, q.y + y * q.boy, 0.0, o, o)
			Cizim.yazi(tahta, q.metin, 0, 0, q.boy, renk, 0, 5.0)
			Cizim.duzelt(tahta)
	ucan = kalan


func _ciz_tas(t):
	var m = (_yer(t) + Vector2(0.5, 0.5)) * KARE
	var o = 1.0
	var aci = 0.0
	if t.yanan >= 0:
		o = lerpf(1.0, 1.22, Cizim.egri(EASE, (sn - t.yanan) / 0.13))
	if t.giden >= 0:
		var u = Cizim.egri(EASE, (sn - t.giden) / 0.13)
		o *= 1.0 - u
		aci = deg_to_rad(40) * u
	elif t.yanan >= 0:
		Cizim.resim(tahta, "ekran/parla", m.x, m.y, 58, 1.0, 0.0, 0.8 * (o - 1.0) / 0.22)
	var buzlu = t.res.any(func(q): return q[0] == "engel/buz")
	if buzlu:
		Buz.arka(tahta, m.x, m.y, 45, o)
	for i in range(t.res.size()):
		var q = t.res[i]
		var k = o * (_nab_olcek(t.nab) if t.hepsi or i == 0 else 1.0)
		if q[0] == "engel/buz":
			Buz.on(tahta, m.x, m.y, 45, sn, k)
			continue
		match q[1]:
			"duz":
				Cizim.resim(tahta, q[0], m.x, m.y, 37.5 if buzlu else 41.28, k, aci)
			"ov":
				Cizim.resim(tahta, q[0], m.x, m.y, 44.65, k, aci)
			"fl":
				Cizim.resim(tahta, q[0], m.x + 9.12, m.y - 9.03, 29.45, k, aci)
