extends Control
## Harita: 11 bölge, 100 level, yıldız kapıları, zabıtalar ve level kartı.
## Ölçü ve süreler prototipteki index.html (#map) ve game.js (openMap, nodes, card) ile aynıdır.
## Yerler veri/harita.json'dan gelir: 400 birim genişliğe göredir, ekrana sığacak kadar ölçeklenir. Düğmeler ölçeklenmez.
## Pencere, düğme yerleri ve kayıt oyun.gd'nindir; bu dosya onları sahip üzerinden kullanır.

const YUMUSAK = [0.42, 0.0, 0.58, 1.0]
const CSS_EASE = [0.25, 0.1, 0.25, 1.0]
const ZEMIN = Color("f6cf8e")
const RENK = {
	"gecti": [Color("8fe06a"), Color("3da32d")], "simdi": [Color("ffe67a"), Color("ffb51f")],
	"kilitli": [Color("cfc6d6"), Color("9a90a6")], "zabita": [Color("7d92c9"), Color("4a5f9b")],
}
const ALT_PAY = 88.0
const KISI_ORAN = 236.0 / 202.0
## Yolda yürüyenler, martılar ve fenerler: [an, x, y, derece, yatay ölçek]. x ve y resmin kendi boyuna orandır.
const YURUYEN = [
	[0.0, -0.9, -0.9, 0, 1], [0.125, -0.7, -0.97, 3, 1], [0.25, -0.5, -0.9, 0, 1], [0.375, -0.3, -0.97, -3, 1], [0.49, -0.1, -0.9, 0, 1],
	[0.51, -0.1, -0.9, 0, -1], [0.625, -0.3, -0.97, 3, -1], [0.75, -0.5, -0.9, 0, -1], [0.875, -0.7, -0.97, -3, -1], [0.99, -0.9, -0.9, 0, -1], [1.0, -0.9, -0.9, 0, 1],
]
const MARTI = [[0.0, -3.0, 0.0, 0, 1], [0.5, 2.0, -1.2, 0, 1], [0.501, 2.0, -1.2, 0, -1], [0.999, -3.0, 0.0, 0, -1], [1.0, -3.0, 0.0, 0, 1]]
const FENER = [[0.0, -0.5, 0.8, 0, 1], [0.5, 0.2, -1.2, 6, 1], [1.0, -0.3, -3.4, -4, 1]]

var sahip = null
var veri = {}
var sn = 0.0
## Sakin efektlerde haritadaki canlılar bu anda durur.
const DURGUN = 3.0
var yer = {}
var katmanlar = {}
var bolgeler = {}
var istenen = {}
## Harita her açıldığında artar; eski açılıştan kalan beklemeler sürmez.
var tur = 0
var piyon = {"a": Vector2(), "b": Vector2(), "t": 1.0}

# ---- kaydırma ----
var kay = 0.0
var gidis = null
var tutuldu = false
var surukluyor = false
var bas_y = 0.0
var son_y = 0.0
var son_an = 0.0
var hiz = 0.0


func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	veri = JSON.parse_string(FileAccess.get_file_as_string("res://veri/harita.json"))
	for ad in ["yol", "cubuk"]:
		var k = Control.new()
		k.set_script(load("res://ekran/katman.gd"))
		k.ad = ad
		k.sahip = self
		k.mouse_filter = MOUSE_FILTER_IGNORE
		k.clip_contents = ad == "yol"
		add_child(k)
		katmanlar[ad] = k


# ---- açılış ----
## gelinen: yeni geçilen level. Verilirse pazarcı oradan sıradaki levele yürür.
func ac(gelinen = -1):
	var S = sahip.S
	var hazine = sahip.hazine
	visible = true
	tur += 1
	var t = tur
	hiz = 0.0
	gidis = null
	tutuldu = false
	surukluyor = false
	olc()
	var n = Motor.lv(S)
	var dx = -30.0 if Motor.is_boss(S.day) else 0.0
	if kapida() and Motor.yildizlar(hazine.stars) >= Motor.SEMT[S.semt].need:
		var yeni_sehir = Motor.SEMT[S.semt].city != Motor.SEMT[hazine.open].city
		hazine.open = S.semt
		sahip.kaydet()
		_git(n)
		_koy(n, dx)
		await sahip.bekle(0.25)
		if t != tur or not visible:
			return
		Ses.cal("kombo5")
		sahip.pencere_ac(_karsilama() if yeni_sehir else [
			["kisi", S.char, "happy"], ["uzun_baslik", Dil.t("ui.opened", {"s": Dil.t("semt")[S.semt]})],
			["yazi", Dil.t("ui.openedP", {"n": Motor.yildizlar(hazine.stars)})], ["dugme", "kapat", Dil.t("ui.letsgo"), -1]])
		return
	sahip.kaydet()
	if gelinen < 0:
		_koy(n, dx)
		_git(n)
		return
	_koy(gelinen, 0.0)
	_git(gelinen)
	await sahip.bekle(0.35)
	if t != tur or not visible:
		return
	piyon = {"a": piyon.b, "b": _nokta(n) + Vector2(dx, 0), "t": 0.0}
	_git(n, true)
	for i in range(4):
		Ses.cal("adim" + str(i + 2))
		await sahip.bekle(0.17)
	await sahip.bekle(0.17)
	if t == tur and visible and Motor.is_boss(S.day):
		Ses.cal("duduk")


func kapa():
	visible = false
	tur += 1
	bolgeler = {}
	istenen = {}


func kapida():
	return Motor.kapida(sahip.S, sahip.hazine.open)


func _karsilama():
	var S = sahip.S
	var c = Motor.SEMT[S.semt].city
	var o = [["uzun_baslik", Dil.t("ui.welcome", {"c": Dil.t("city." + Motor.CITY[c].id)})], ["urunler", c], ["metin", Dil.t("ui.welcomeP"), 2, 2]]
	var r = Motor.CITY[c].rule
	if r != "":
		o.append(["uyari", _sehir_kurali(r), true])
	if c > 0:
		for kim in Motor.CHARS:
			if Motor.CHARS[kim].city == c:
				o.append(["yeni", kim, Dil.t("ui.newChar", {"n": Dil.t("chars." + kim + ".name")}) + "<br>" + Dil.t("chars." + kim + ".power")])
				break
	o.append(["dugme", "kapat", Dil.t("ui.letsgo"), -1])
	return o


func _sehir_kurali(r):
	var y = Dil.t("cityrule." + r)
	return "<b>" + y[0] + ".</b> " + y[1]


# ---- yerler ----
func olc():
	var b = sahip.yer
	var en = minf(b.en, 520.0)
	var eski = yer.get("o", 0.0)
	yer = {"en": en, "x": (b.en - en) / 2.0, "boy": b.boy, "o": en / veri.en, "dunya": en * veri.boy / veri.en}
	if eski > 0:
		kay = kay * yer.o / eski
	kay = _sinirla(kay)
	katmanlar["yol"].position = Vector2(yer.x, 0)
	katmanlar["yol"].size = Vector2(en, b.boy)
	katmanlar["cubuk"].size = Vector2(b.en, b.boy)


func _sinirla(v):
	return clampf(v, 0.0, maxf(0.0, yer.dunya + ALT_PAY - yer.boy))


## Levelin haritadaki yeri (kaydırma hariç).
func _nokta(n):
	return Vector2(veri.nokta[n][0], veri.nokta[n][1]) * yer.o


func _koy(n, dx):
	var p = _nokta(n) + Vector2(dx, 0)
	piyon = {"a": p, "b": p, "t": 1.0}


## Leveli ekranın ortasının biraz altına getirir.
func _git(n, yumusak = false):
	var v = _sinirla(_nokta(n).y - yer.boy * 0.56)
	hiz = 0.0
	if yumusak:
		gidis = {"a": kay, "b": v, "t": 0.0}
	else:
		gidis = null
		kay = v
		_yukle(true)


# ---- bölge resimleri ----
## Yaklaşan bölgeler arkada yüklenir, uzaklaşanlar bırakılır. hemen: ekranda görünenleri bekleyerek yükler.
func _yukle(hemen = false):
	for s in range(veri.alt.size()):
		var alt = veri.alt[s] * yer.o - kay
		var ust = alt - veri.yuk[s] * yer.o
		if alt < -1500 or ust > yer.boy + 1500:
			bolgeler.erase(s)
			continue
		if bolgeler.has(s) or alt < -500 or ust > yer.boy + 500:
			continue
		var yol = "res://gorsel/harita/bolge" + str(s) + ".jpg"
		if hemen and alt > 0 and ust < yer.boy:
			bolgeler[s] = ResourceLoader.load_threaded_get(yol) if istenen.has(s) else load(yol)
			istenen.erase(s)
		elif not istenen.has(s):
			ResourceLoader.load_threaded_request(yol)
			istenen[s] = true
		elif ResourceLoader.load_threaded_get_status(yol) == ResourceLoader.THREAD_LOAD_LOADED:
			bolgeler[s] = ResourceLoader.load_threaded_get(yol)
			istenen.erase(s)


# ---- zaman ----
func _process(d):
	if not visible:
		return
	d = minf(d, 0.1)
	sn += d
	if Gorunum.sakin:
		piyon.t = 1.0
		if gidis != null:
			gidis.t = 1.0
	if piyon.t < 1.0:
		piyon.t = minf(1.0, piyon.t + d / 0.75)
	if gidis != null:
		gidis.t = minf(1.0, gidis.t + d / 0.5)
		kay = _sinirla(lerpf(gidis.a, gidis.b, Cizim.egri(YUMUSAK, gidis.t)))
		if gidis.t >= 1.0:
			gidis = null
	elif not tutuldu and absf(hiz) > 0:
		# Bırakınca kayarak durur: hız her karede (1/60 sn) yüzde 6 azalır.
		kay = _sinirla(kay - hiz * d * 60)
		hiz *= pow(0.94, d * 60)
		if absf(hiz) < 0.4:
			hiz = 0.0
	_yukle()
	for k in katmanlar:
		katmanlar[k].queue_redraw()


func _git_gel(sure, egri, bas = 0.0):
	var u = fmod(Gorunum.saat(sn, DURGUN) + bas, sure * 2) / sure
	return Cizim.egri(egri, u if u <= 1 else 2 - u)


# ---- dokunma ----
func dokun(p):
	sahip.basili = sahip._hangi(p)
	if sahip.pencere != null:
		return
	tutuldu = true
	surukluyor = false
	hiz = 0.0
	bas_y = p.y
	son_y = p.y
	son_an = sn


func surukle(p):
	if not tutuldu:
		return
	if not surukluyor and absf(p.y - bas_y) < 6:
		return
	surukluyor = true
	gidis = null
	sahip.basili = ""
	var d = p.y - son_y
	kay = _sinirla(kay - d)
	hiz = d / maxf(0.008, sn - son_an) / 60.0
	son_y = p.y
	son_an = sn


func birak(p):
	if surukluyor and sn - son_an > 0.06:
		hiz = 0.0
	tutuldu = false
	surukluyor = false
	var b = sahip.basili
	sahip.basili = ""
	if b != "" and sahip._hangi(p) == b:
		bas(b)


func bas(ad):
	var p = ad.split(":")
	match p[0]:
		"level":
			Ses.cal("dokun")
			kart(int(p[1]))
		"kapi":
			Ses.cal("dokun")
			_kapi(int(p[1]))
		"oyna":
			Ses.cal("dokun")
			_oyna()
		"yuz":
			sahip.giris_ac()
		"basla":
			Ses.cal("dokun")
			sahip.pencere = null
			sahip.gir()
		"tekrar":
			Ses.cal("dokun")
			sahip.tekrar_oyna(int(p[1]))
		_:
			sahip.bas(ad)


func _oyna():
	if not kapida():
		kart(Motor.lv(sahip.S))
		return
	var n = Motor.en_zayif(sahip.S, sahip.hazine.stars)
	if n < 0:
		return
	_git(n, true)
	var t = tur
	await sahip.bekle(0.42)
	if t == tur and visible and sahip.pencere == null:
		kart(n)


# ---- pencereler ----
func _kapi(s):
	sahip.pencere_ac([
		["baslik", Dil.t("semt")[s]], ["yazi", Dil.t("ui.gateP", {"n": Motor.SEMT[s].need, "h": Motor.yildizlar(sahip.hazine.stars)})],
		["yazi", Dil.t("ui.gateP2")], ["dugme", "kapat", Dil.t("ui.ok"), -1]])


## Levelin kartı: hedef, yıldız sınırları, engeller, zabıta, şehrin kuralı.
func kart(n):
	var S = sahip.S
	var stars = sahip.hazine.stars
	if kapida() and n == Motor.lv(S):
		_kapi(S.semt)
		return
	var q = Motor.level_bilgi(S, n)
	var hal = Motor.level_hali(S, stars, n)
	var sehir = Motor.SEMT[q.semt].city
	var o = []
	if q.zabita != null and yer.boy > 740:
		o.append(["kisi", "zabita", ""])
	o.append(["baslik", Dil.t("ui.level", {"n": n + 1})])
	o.append(["tur", q.tur])
	o.append(["metin", Dil.t("ui.cardT" if q.sureli else "ui.cardP", {"s": Dil.t("semt")[q.semt], "n": q.hamle}), 2, 0])
	o.append(["metin", Dil.doldur(Dil.t("goal." + q.tur)[1], {"t": Dil.para(q.hedef), "n": q.adet}), 7, 4])
	if q.tur == "siparis":
		var l = []
		for c in q.istek:
			l.append(["urun/" + str(sehir) + "_" + str(c), "× " + str(q.adet)])
		if l.is_empty():
			l.append(["", "? × " + str(q.adet)])
		o.append(["istek", l])
	o.append(["sinirlar", q.hedef])
	if q.engel.size() > 0:
		o.append(["engeller", q.engel])
	if q.zabita != null:
		var v = q.zabita.veg
		var ad = Dil.t("rule.bir") if v < 0 else Dil.t("prod." + Cizim.urun_adi(sehir, v))
		o.append(["uyari", Dil.t("ui.zabita", {"r": Dil.doldur(Dil.t("rule." + q.zabita.id)[1], {"v": ad})}), false])
	var r = Motor.CITY[sehir].rule
	if r != "" and hal != "kilitli":
		o.append(["uyari", _sehir_kurali(r), true])
	var kapat = ["kapat", Dil.t("ui.close"), 0]
	if hal == "simdi":
		var rozet = []
		for c in S.slots:
			if c != null:
				rozet.append(Cirak.resim(c.id, sahip.sehir()))
		if rozet.size() > 0:
			o.append(["rozetler", rozet])
		o.append(["sira", kapat, ["basla", Dil.t("ui.cont" if S.live else "ui.go"), 1]])
	elif hal == "gecti":
		o.append(["yazi_altin", Dil.t("ui.starsNow", {"n": stars.get(n, 0), "g": ""}).strip_edges(), 15, ""])
		o.append(["sira", kapat, ["tekrar:" + str(n), Dil.t("ui.redo"), 1]])
	else:
		if q.semt > sahip.hazine.open:
			o.append(["yazi", Dil.t("ui.needStars", {"n": Motor.SEMT[q.semt].need})])
		else:
			o.append(["yazi", Dil.t("ui.needLevel", {"n": Motor.lv(S) + 1})])
		o.append(["sira", kapat])
	sahip.pencere_ac(o)


# ---- yol ----
func ciz_yol(ci):
	sahip.dugmeler = []
	Cizim.taban = Transform2D()
	Cizim.duzelt(ci)
	ci.draw_rect(Rect2(0, 0, yer.en, yer.boy), ZEMIN)
	var o = yer.o
	var gorunen = []
	for s in range(veri.alt.size()):
		var alt = veri.alt[s] * o - kay
		var ust = alt - veri.yuk[s] * o
		if alt < -40 or ust > yer.boy + 40:
			continue
		gorunen.append(s)
		if bolgeler.has(s):
			ci.draw_texture_rect(bolgeler[s], Rect2(0, ust, yer.en, veri.yuk[s] * o + 1), false)
			_tabela(ci, s, alt)
	for s in gorunen:
		for q in veri.canli[s]:
			if q.k != "drift":
				_canli(ci, q)
	var S = sahip.S
	var simdi = Motor.lv(S)
	var zabitalar = []
	for n in range(veri.nokta.size()):
		var y = veri.nokta[n][1] * o - kay
		if y < -60 or y > yer.boy + 120:
			continue
		var hal = Motor.level_hali(S, sahip.hazine.stars, n)
		var boss = Motor.is_boss(n - Motor.semt_of(n) * 9)
		if n != simdi:
			_dugum(ci, n, hal, boss)
		if boss and hal != "gecti":
			zabitalar.append([n, 34.0 if hal == "simdi" else 0.0])
	if veri.nokta[simdi][1] * o - kay > -60 and veri.nokta[simdi][1] * o - kay < yer.boy + 120:
		_dugum(ci, simdi, "simdi", Motor.is_boss(S.day))
	for q in zabitalar:
		var p = _nokta(q[0]) + Vector2(q[1], -kay)
		_piyon(ci, "kisi/zabita", p, 70, 104, 0.0)
	for s in gorunen + [gorunen[-1] + 1]:
		if s < veri.alt.size() and s > sahip.hazine.open:
			_ciz_kapi(ci, s)
	var m = piyon.a.lerp(piyon.b, Cizim.egri(YUMUSAK, piyon.t)) - Vector2(0, kay)
	_piyon(ci, "kisi/" + S.char + "_happy", m, 78, 112, 0.0 if Gorunum.sakin else 9.0 * _git_gel(0.55, [0.3, 0.0, 0.6, 1.0]))
	for s in gorunen:
		for q in veri.canli[s]:
			if q.k == "drift":
				_canli(ci, q)


## Bölgenin tabelasındaki yazılar. Uzun adlar prototipteki oranla küçülür.
func _tabela(ci, s, alt):
	var o = yer.o
	var c = Motor.SEMT[s].city
	_svg_yazi(ci, Dil.t("semt")[s], alt - 66 * o, 24, Cizim.BEYAZ, 5)
	if s == 0 or Motor.SEMT[s - 1].city != c:
		_svg_yazi(ci, Dil.t("city." + Motor.CITY[c].id), alt - 107 * o, 21, Cizim.INK, 0)
	if s == veri.alt.size() - 1:
		_svg_yazi(ci, Dil.t("ui.soon"), 53 * o - kay, 18, Cizim.BEYAZ, 0)


## y: yazının taban çizgisi. Prototipte bu yazılar Titan One değil, sayfanın kendi yazı tipi Baloo ile çıkıyor.
func _svg_yazi(ci, metin, y, boy, renk, kontur):
	var b = boy * (0.4 + 0.6 * minf(1.0, 15.0 / metin.length())) * yer.o
	var f = Cizim.ince
	var i = int(round(b))
	Cizim.yazi(ci, metin, yer.en / 2.0, y - (f.get_ascent(i) - f.get_descent(i)) / 2.0, b, renk, 0, kontur * yer.o, f)


func _elips(ci, m, gen, yuk, renk):
	Cizim.donustur(ci, m.x, m.y, 0.0, 1.0, yuk / gen)
	Cizim.kutu(ci, Rect2(-gen / 2.0, -gen / 2.0, gen, gen), renk, gen / 2.0, 0)
	Cizim.duzelt(ci)


func _dugum(ci, n, hal, boss):
	var gen = 72.0 if boss else 62.0
	var yuk = 66.0 if boss else 58.0
	var p = _nokta(n) - Vector2(gen / 2.0, gen / 2.0) + Vector2(0, -kay)
	var m = p + Vector2(gen, yuk) / 2.0
	var b = 1.0
	if hal == "simdi" and not Gorunum.sakin:
		b = lerpf(1.0, 1.13, _git_gel(0.8, CSS_EASE))
	var renk = RENK["zabita" if boss and hal == "kilitli" else hal]
	var oran = yuk / gen
	var r = gen / 2.0
	Cizim.donustur(ci, m.x, m.y + 6 * b, 0.0, b, b * oran)
	Cizim.kutu(ci, Rect2(-r, -r, gen, gen), Cizim.INK, r, 0)
	Cizim.donustur(ci, m.x, m.y, 0.0, b, b * oran)
	# Üstteki parlak hilal: önce açık renk, üstüne 4 birim aşağı kaymış asıl renk, en son çerçeve.
	Cizim.kutu(ci, Rect2(-r + 1, -r + 1, gen - 2, gen - 2), renk[0].lerp(Cizim.BEYAZ, 0.55), r - 1, 0)
	Cizim.gecis(ci, Rect2(-r + 4, -r + 8, gen - 8, gen - 9), renk[0], renk[1], r - 4.5)
	Cizim.kutu(ci, Rect2(-r, -r, gen, gen), Color(1, 1, 1, 0), r, 4)
	Cizim.donustur(ci, m.x, m.y, 0.0, b, b)
	Cizim.yazi(ci, str(n + 1), 0, 0, 23, Cizim.BEYAZ, 0, 5.0)
	var tur_ad = Leveller.LV[n].get("g", "")
	var sol = -gen / 2.0 + 4
	var ust = -yuk / 2.0 + 4
	if tur_ad != "":
		var asagi = boss and hal != "gecti"
		var g = Vector2(sol - (17 if asagi else 13) + 15.5, ust + (22 if asagi else -13) + 15.5)
		Cizim.kutu(ci, Rect2(g.x - 15.5, g.y - 15.5, 31, 31), Cizim.BEYAZ, 15.5, 3)
		Cizim.resim_yerel(ci, KartParca.simge(tur_ad), g.x, g.y, 21)
	var k = sahip.hazine.stars.get(n, 0)
	if k > 0 or hal == "gecti":
		var h = 23.0 * Cizim.doku("simge/yildiz1").get_height() / Cizim.doku("simge/yildiz1").get_width()
		var y = yuk / 2.0 - 4 + 21 - h - 5
		for i in range(3):
			Cizim.resim_yerel(ci, "simge/yildiz" + str(1 if k > i else 0), (i - 1) * 21, y + h / 2.0 + (5 if i == 1 else 0), 23)
	Cizim.duzelt(ci)
	sahip.dugme_koy("level:" + str(n), Rect2(p + Vector2(yer.x, 0), Vector2(gen, yuk)))


func _piyon(ci, ad, p, gen, yukari, zipla):
	var h = gen * KISI_ORAN
	var ust = p.y - yukari
	_elips(ci, Vector2(p.x, ust + h + 5 - 6.5), gen * 0.72, 13, Color(Cizim.INK, 0.32))
	ci.draw_texture_rect(Cizim.doku(ad), Rect2(p.x - gen / 2.0, ust - zipla, gen, h), false)


func _ciz_kapi(ci, s):
	var y = (veri.alt[s] - 30) * yer.o - kay
	if y < -40 or y > yer.boy + 40:
		return
	var lazim = Motor.SEMT[s].need
	var metin = str(mini(Motor.yildizlar(sahip.hazine.stars), lazim)) + " / " + str(lazim)
	var g = 8 + 9 + 30 + 7 + Cizim.gen(metin, 20) + 16
	var r = Rect2(yer.en / 2.0 - g / 2.0, y - 23, g, 46)
	Cizim.kutu(ci, r, Cizim.KAGIT, 15, 4, 5)
	Cizim.resim(ci, "simge/yildiz1", r.position.x + 28, y, 30)
	Cizim.yazi(ci, metin, r.position.x + 50, y, 20, Cizim.INK, -1)
	sahip.dugme_koy("kapi:" + str(s), Rect2(r.position + Vector2(yer.x, 0), r.size))


# ---- haritada gezenler ----
## Bir hareket çizelgesinde u anındaki yer. egri: her aralıkta ayrı uygulanır.
func _an(tablo, u, egri = []):
	for i in range(tablo.size() - 1):
		if u <= tablo[i + 1][0]:
			var a = tablo[i]
			var b = tablo[i + 1]
			var v = Cizim.egri(egri, (u - a[0]) / (b[0] - a[0]))
			return [lerpf(a[1], b[1], v), lerpf(a[2], b[2], v), lerpf(a[3], b[3], v), lerpf(a[4], b[4], v)]
	return tablo[-1].slice(1)


func _canli(ci, q):
	var o = yer.o
	var d = Cizim.doku("harita/canli" + str(int(q.r)))
	var w = q.w * o
	var h = w * d.get_height() / float(d.get_width())
	var m = Vector2(q.x * o + w / 2.0, q.y * o - kay + h / 2.0)
	if m.y < -h * 5 or m.y > yer.boy + h * 5:
		return
	var u = fmod(Gorunum.saat(sn, DURGUN) + q.d, q.t) / q.t
	var y = [0.0, 0.0, 0.0, 1.0]
	var olcek = 1.0
	var dikey = 1.0
	var saydam = 1.0
	match q.k:
		"stroll":
			y = _an(YURUYEN, u)
		"stroll back":
			y = _an(YURUYEN, 1.0 - u)
		"fly":
			y = _an(MARTI, u)
			dikey = lerpf(1.0, 0.25, _git_gel(0.32, YUMUSAK))
		"bob":
			var v = _git_gel(q.t, YUMUSAK, q.d)
			y = [lerpf(-0.5, -0.46, v), lerpf(-0.5, -0.6, v), lerpf(-5.0, 5.0, v), 1.0]
		"puff":
			var v = Cizim.egri([0.0, 0.0, 0.58, 1.0], u)
			y = [lerpf(-0.5, 0.1, v), lerpf(0.0, -1.6, v), 0.0, 1.0]
			olcek = lerpf(0.3, 1.3, v)
			saydam = lerpf(0.9, 0.0, v)
		"wink":
			saydam = lerpf(0.12, 1.0, _git_gel(q.t, YUMUSAK, q.d))
		"lant":
			y = _an(FENER, u, YUMUSAK)
			saydam = Cizim.egri(YUMUSAK, minf(1.0, minf(u, 1.0 - u) / 0.15))
		"drift":
			y = [lerpf(-0.3, 3.8, u), 0.0, 0.0, 1.0]
			saydam = 0.55
	m += Vector2(y[0] * w, y[1] * h)
	# Ayna çevrilince CSS'teki dönüş yönü de tersine döner.
	var aci = deg_to_rad(y[2] if y[3] > 0 else -y[2])
	# Kanatlar resmin yüzde 65'inden çırpar.
	Cizim.donustur(ci, m.x, m.y + h * 0.15 * (1.0 - dikey), aci, y[3] * olcek, olcek * dikey)
	ci.draw_texture_rect(d, Rect2(-w / 2.0, -h / 2.0, w, h), false, Color(1, 1, 1, saydam))
	Cizim.duzelt(ci)


# ---- üst ve alt çubuk ----
func ciz_cubuk(ci):
	var S = sahip.S
	var b = sahip.yer
	var sol = yer.x + 10
	var sag = yer.x + yer.en - 10
	var y = b.ust_pay
	var para = Dil.para(sahip.hazine.coins)
	# Dar ekranda prototipteki gibi altın, artı ve kalpler küçülür; o da yetmezse paranın yazısı.
	var eksik = maxf(0.0, 98 + Cizim.gen(para, 19) + 8 + 85 + 8 + 104 - (yer.en - 20))
	var altin_g = maxf(16.0, 34 - eksik * 0.39)
	var arti_g = maxf(14.0, 25 - eksik * 0.24)
	var kalp_g = maxf(15.0, 21 - eksik * 0.123)
	var kalp_en = kalp_g * 3 + 22
	var boy = Cizim.sigan(para, 19, yer.en - 20 - 104 - 16 - kalp_en - 39 - altin_g - arti_g)
	var g = 39 + altin_g + arti_g + Cizim.gen(para, boy)
	var ky = y + (3 if sahip.basili == "dukkan" else 0)
	Cizim.kutu(ci, Rect2(sol, ky, g, 48), Cizim.KAGIT, 16, 3, 1 if ky > y else 4)
	Cizim.resim(ci, "simge/altin", sol + 8 + altin_g / 2.0, ky + 24, altin_g)
	Cizim.yazi(ci, para, sol + 17 + altin_g, ky + 24, boy, Cizim.INK, -1)
	Cizim.kutu(ci, Rect2(sol + g - 15 - arti_g, ky + 11.5, arti_g, 25), Cizim.YESIL, minf(8.0, arti_g / 2.0), 2)
	Cizim.yazi(ci, "+", sol + g - 15 - arti_g / 2.0, ky + 24, minf(17.0, arti_g), Cizim.BEYAZ)
	sahip.dugme_koy("dukkan", Rect2(sol, y, g, 48))
	var kalp = Cizim.doku("simge/kalp1")
	var kh = kalp_g * kalp.get_height() / kalp.get_width()
	var cx = sol + g + 8
	Cizim.kutu(ci, Rect2(cx, y + 24 - (kh + 16) / 2.0, kalp_en, kh + 16), Cizim.KAGIT, 14, 3, 4)
	for i in range(Motor.LIVES):
		Cizim.resim(ci, "simge/kalp" + str(1 if i < S.lives else 0), cx + 10 + kalp_g / 2.0 + i * (kalp_g + 1), y + 24, kalp_g)
	_kare(ci, "menu", Rect2(sag - 48, y, 48, 48), "simge/menu", 27)
	_kare(ci, "yuz", Rect2(sag - 104, y, 48, 48), "harita/yuz_" + S.char, 42)
	var rehber = Dil.t("ui.guide")
	var rg = Cizim.gen(rehber, 16) + 30
	var w = minf(280.0, yer.en - 20 - rg - 56 - 16)
	var alt = b.boy - maxf(14.0, b.alt_pay) - 58
	var metin = Dil.t("ui.levelGo" if S.live else "ui.level", {"n": Motor.lv(S) + 1})
	if kapida():
		metin = Dil.t("ui.moreStars", {"n": Motor.SEMT[S.semt].need - Motor.yildizlar(sahip.hazine.stars)})
	var x = b.en / 2.0 - (rg + 56 + w + 16) / 2.0
	sahip.dugme_ciz(ci, "rehber", Rect2(x, alt, rg, 58), rehber, 16, Cizim.BEYAZ)
	_kare(ci, "defter", Rect2(x + rg + 8, alt, 56, 58), "simge/defter", 34)
	sahip.dugme_ciz(ci, "oyna", Rect2(x + rg + 72, alt, w, 58), metin, Cizim.sigan(metin, 20, w - 20))
	if sahip.pencere != null:
		sahip.dugmeler = []
		sahip._ciz_pencere(ci)


func _kare(ci, ad, r, resim, gen):
	var basili = sahip.basili == ad
	var a = Rect2(r.position + Vector2(0, 3 if basili else 0), r.size)
	Cizim.kutu(ci, a, Cizim.BEYAZ, 15, 3, 1 if basili else 4)
	Cizim.resim(ci, resim, a.get_center().x, a.get_center().y, gen)
	sahip.dugme_koy(ad, r)
