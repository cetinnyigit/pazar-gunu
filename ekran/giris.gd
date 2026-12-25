extends Control
## Giriş ekranı: hareketli pazar sahnesi, logo, pazarcı şeridi ve tezgâh kartı.
## Ölçü ve süreler prototipteki index.html (#start, #scene) ve game.js (cast) ile aynıdır.
## Pencere, düğme yerleri ve kayıt oyun.gd'nindir; bu dosya onları sahip üzerinden kullanır.

const YUMUSAK = [0.42, 0.0, 0.58, 1.0]
const TAHTA_UST = Color("d08a4c")
const TAHTA_ALT = Color("a8622f")
const KISI_ORAN = 236.0 / 202.0
## Bulut: [yükseklik oranı, genişlik, süre, başlangıç]
const BULUT = [[0.17, 170.0, 46.0, 20.0], [0.27, 120.0, 62.0, 44.0]]
## Kuş: [yükseklik oranı, süre, başlangıç]
const KUS = [[0.24, 17.0, 0.0], [0.31, 21.0, 6.0], [0.20, 26.0, 12.0]]
## Balon: [yatay oran, süre, başlangıç]
const BALON = [[0.07, 19.0, 0.0], [0.88, 24.0, 7.0], [0.46, 29.0, 14.0], [0.72, 22.0, 21.0]]
## Balonun yolu: [an, x, ekran boyuna göre y, derece]
const YUKSELIS = [[0.0, 0.0, 0.0, -5.0], [0.25, 16.0, -0.30, 5.0], [0.5, -10.0, -0.60, -5.0], [0.75, 14.0, -0.92, 5.0], [1.0, 0.0, -1.28, -4.0]]

var sahip = null
var secim = "cemile"
var sn = 0.0
## Sakin efektlerde sahne bu anda durur.
const DURGUN = 3.0
var yer = {}
var katmanlar = {}

# ---- şeridin kayması ----
var kay = 0.0
var kay_bas = 0.0
var kay_hedef = 0.0
var kay_t = 1.0
var tutuldu = false
var surukluyor = false
var bas_x = 0.0
var son_x = 0.0
var son_an = 0.0
var hiz = 0.0


func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	for ad in ["sahne", "kisiler", "tezgah"]:
		var k = Control.new()
		k.set_script(load("res://ekran/katman.gd"))
		k.ad = ad
		k.sahip = self
		k.mouse_filter = MOUSE_FILTER_IGNORE
		k.clip_contents = ad == "kisiler"
		add_child(k)
		katmanlar[ad] = k


## Ekran her açıldığında çağrılır: süren oyunun pazarcısı seçili gelir.
func ac():
	if sahip.S != null:
		secim = sahip.S.char
	tutuldu = false
	surukluyor = false
	olc()
	kay = _sira(secim) * yer.pw
	kay_t = 1.0
	visible = true


func _sira(kim):
	return Motor.CHARS.keys().find(kim)


func _acik(kim):
	return Motor.pazarci_acik(kim, sahip.hazine.open)


func _soz():
	if _acik(secim):
		return "\"" + Dil.t("chars." + secim + ".lines.start") + "\""
	return Dil.t("ui.lockedChar", {"c": Dil.t("city." + Motor.CITY[Motor.CHARS[secim].city].id)})


# ---- yerler ----
func olc():
	var b = sahip.yer
	var w = minf(b.en, 520.0) - 20.0
	var x = (b.en - w) / 2.0
	# Tezgâh aşağıdan yukarı ölçülür: güç yazısı iki satıra çıkarsa kart uzar, pazarcılar yukarı kayar.
	var en = w - 40 - 34
	var satir = Cizim.satirlar(Dil.t("chars." + secim + ".power"), Gorunum.boy(17, 19), en).size()
	var satir2 = Cizim.satirlar(_soz(), Gorunum.boy(15, 19), en).size()
	var kart = maxf(104.0, 26 + 31.05 + 4 + satir * Gorunum.boy(17, 19) * 1.25 + satir2 * Gorunum.boy(15, 19) * 1.25)
	var h = 146.0 + kart
	var y = b.boy - b.alt_pay - h
	var pw = minf(b.en * 0.31, 156.0)
	yer = {
		"x": x, "w": w, "pw": pw, "satir": satir,
		"tezgah": Rect2(x, y, w, h),
		"kart": Rect2(x + 20, y + 18, w - 40, kart),
		"ac": Rect2(x + 20, y + 18 + kart + 14, w - 40, 52),
		"kunye": y + 18 + kart + 14 + 52 + 2 + 19,
		"kisiler": Rect2(x, y - pw * KISI_ORAN - 44, w, pw * KISI_ORAN + 44),
	}
	for ad in ["sahne", "tezgah"]:
		katmanlar[ad].size = Vector2(b.en, b.boy)
	katmanlar["kisiler"].position = yer.kisiler.position
	katmanlar["kisiler"].size = yer.kisiler.size


# ---- zaman ----
func _process(d):
	if not visible:
		return
	sn += minf(d, 0.5)
	if kay_t < 1.0:
		kay_t = minf(1.0, kay_t + d / 0.4)
		kay = lerpf(kay_bas, kay_hedef, Cizim.egri(YUMUSAK, kay_t))
	for k in katmanlar:
		katmanlar[k].queue_redraw()


func _kaydir(hedef):
	kay_bas = kay
	kay_hedef = clampf(hedef, 0.0, (Motor.CHARS.size() - 1) * yer.pw)
	kay_t = 0.0


## CSS'teki "alternate": 0'dan 1'e gidip geri gelir.
func _git_gel(sure, egri):
	var u = fmod(Gorunum.saat(sn, DURGUN), sure * 2) / sure
	return Cizim.egri(egri, u if u <= 1 else 2 - u)


# ---- dokunma ----
func dokun(p):
	sahip.basili = sahip._hangi(p)
	if sahip.pencere != null or not yer.kisiler.has_point(p):
		return
	tutuldu = true
	surukluyor = false
	kay_t = 1.0
	bas_x = p.x
	son_x = p.x
	son_an = sn
	hiz = 0.0


func surukle(p):
	if not tutuldu:
		return
	if not surukluyor and absf(p.x - bas_x) < 6:
		return
	surukluyor = true
	sahip.basili = ""
	var d = p.x - son_x
	kay = clampf(kay - d, 0.0, (Motor.CHARS.size() - 1) * yer.pw)
	hiz = d / maxf(0.008, sn - son_an)
	son_x = p.x
	son_an = sn


func birak(p):
	if tutuldu and surukluyor:
		# Parmağın hızıyla biraz daha gider, en yakın pazarcıda durur.
		var ek = -hiz * 0.2 if sn - son_an < 0.06 else 0.0
		_kaydir(roundf((kay + ek) / yer.pw) * yer.pw)
	tutuldu = false
	surukluyor = false
	var b = sahip.basili
	sahip.basili = ""
	if b != "" and sahip._hangi(p) == b:
		bas(b)


func bas(ad):
	Ses.cal("dokun")
	var p = ad.split(":")
	match p[0]:
		"kisi":
			secim = p[1]
			olc()
			_kaydir(_sira(secim) * yer.pw)
			Ses.soyle("rehber", secim)
		"ac":
			_basla()
		"kapat":
			sahip.pencere = null
		"degis":
			sahip.pencere = null
			_degistir()


func _basla():
	var S = sahip.S
	if S == null:
		sahip.yeni_bolge(sahip.hazine.open, secim)
		sahip.kaydet()
	elif S.char != secim:
		var ekipli = S.start.any(func(q): return q != null)
		if S.day > 0 or S.live or ekipli:
			sahip.pencere_ac([["baslik", Dil.t("ui.swapT")], ["yazi", Dil.t("ui.swapP", {"s": Dil.t("semt")[S.semt]})], ["sira", ["kapat", Dil.t("ui.cancel"), 0], ["degis", Dil.t("ui.change"), 1]]])
			return
		_degistir()
		return
	if S != null and S.live and sahip.taslak == null:
		sahip.gir()
	else:
		sahip.haritaya()


## Bölge yeni pazarcıyla, bölgeye girerken eldeki ekiple baştan başlar.
func _degistir():
	sahip.bolge_bastan(secim)


# ---- sahne ----
func ciz_sahne(ci):
	sahip.dugmeler = []
	Cizim.taban = Transform2D()
	Cizim.duzelt(ci)
	var en = sahip.yer.en
	var boy = sahip.yer.boy
	var o = maxf(en / 9.0, boy / 16.0)
	Cizim.resim(ci, "giris/zemin", en / 2.0, boy / 2.0, o * 9)
	for q in BULUT:
		Cizim.resim(ci, "giris/bulut", _gecen(q[2], q[3], en) + q[1] / 2.0, boy * q[0] + 40, q[1], 1.0, 0.0, 0.85)
	var ust = Rect2(-o * 4.5, 0, o * 9, o * 16 / 3.0)
	var a = _git_gel(7.0, YUMUSAK)
	_tente(ci, "giris/tente0", ust, en, a)
	_tente(ci, "giris/tente1", ust, en, 1.0 - _git_gel(5.5, YUMUSAK))
	Cizim.duzelt(ci)
	ust.position.x += en / 2.0
	ci.draw_texture_rect(Cizim.doku("giris/ip"), ust, false)
	var isik = _git_gel(1.6, YUMUSAK)
	ci.draw_texture_rect(Cizim.doku("giris/ampul0"), ust, false, Color(1, 1, 1, lerpf(0.12, 1.0, isik)))
	ci.draw_texture_rect(Cizim.doku("giris/ampul1"), ust, false, Color(1, 1, 1, lerpf(1.0, 0.12, isik)))
	var kanat = lerpf(1.0, 0.25, _git_gel(0.32, YUMUSAK))
	for q in KUS:
		Cizim.donustur(ci, _gecen(q[1], q[2], en) + 17, boy * q[0] + 11.7, 0.0, 1.0, kanat)
		ci.draw_texture_rect(Cizim.doku("giris/kus"), Rect2(-17, -11.2, 34, 17), false)
	Cizim.duzelt(ci)
	for i in range(BALON.size()):
		_balon(ci, i, en, boy)
	_logo(ci, en)


## Soldan sağa durmadan geçen bulut ve kuşların yeri.
func _gecen(sure, bas, en):
	return lerpf(-220.0, en + 60, fmod(Gorunum.saat(sn, DURGUN) + bas, sure) / sure)


func _tente(ci, ad, r, en, u):
	var egim = tan(deg_to_rad(lerpf(-0.9, 0.9, u)))
	var uzama = lerpf(0.985, 1.035, u)
	ci.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(egim * uzama, uzama), Vector2(en / 2.0, 0)))
	ci.draw_texture_rect(Cizim.doku(ad), r, false)


func _balon(ci, i, en, boy):
	var u = fmod(Gorunum.saat(sn, DURGUN) + BALON[i][2], BALON[i][1]) / BALON[i][1]
	var k = mini(int(u * 4), 3)
	var a = YUKSELIS[k]
	var b = YUKSELIS[k + 1]
	var v = (u - a[0]) / 0.25
	var x = en * BALON[i][0] + 21 + lerpf(a[1], b[1], v)
	var y = boy + 94 + boy * lerpf(a[2], b[2], v)
	Cizim.resim(ci, "giris/balon" + str(i), x, y, 42, 1.0, deg_to_rad(lerpf(a[3], b[3], v)))


func _logo(ci, en):
	var ad = Dil.t("_.title")
	var f = clampf(en * 0.18, 48.0, 90.0)
	var h = f * 0.92
	var g1 = Cizim.gen(ad[0], f)
	var g2 = Cizim.gen(ad[1], f)
	var w = maxf(g1, g2 + f * 0.5)
	var ust = sahip.yer.ust_pay + clampf(sahip.yer.boy * 0.09, 20.0, 84.0)
	var m = Vector2(en / 2.0, ust + h)
	Cizim.donustur(ci, m.x, m.y, deg_to_rad(-4))
	for q in [[ad[0], 0.0, -h / 2.0, Cizim.BEYAZ], [ad[1], f * 0.25, h / 2.0, Cizim.SARI]]:
		Cizim.yazi(ci, q[0], q[1], q[2] + 9, f, Cizim.INK)
		Cizim.yazi(ci, q[0], q[1], q[2], f, q[3], 0, 14.0)
	Cizim.duzelt(ci)
	var g = w * 0.27
	Cizim.resim(ci, "urun/0_3", m.x - w * 0.67 + g / 2.0, m.y + h * 1.4 - g / 2.0, g, 1.0, deg_to_rad(-16))
	Cizim.resim(ci, "urun/0_0", m.x + w * 0.67 - g / 2.0, m.y - h * 1.4 + g / 2.0, g, 1.0, deg_to_rad(14))


# ---- pazarcılar ----
func ciz_kisiler(ci):
	for kim in Motor.CHARS:
		if kim != secim:
			_kisi(ci, kim)
	_kisi(ci, secim)


func _kisi(ci, kim):
	var acik = _acik(kim)
	var o = 1.16 if kim == secim else 0.86
	var g = yer.pw * o
	var h = g * KISI_ORAN
	var x = yer.w / 2.0 - kay + _sira(kim) * yer.pw
	var alt = yer.kisiler.size.y
	var r = Rect2(x - g / 2.0, alt - h, g, h)
	if r.end.x < 0 or r.position.x > yer.w:
		return
	var ad = "kisi/" + kim + "_happy"
	if not acik:
		ad = "giris/" + kim + "_kilitli"
	elif kim != secim:
		ad = "giris/" + kim + "_soluk"
	ci.draw_texture_rect(Cizim.doku(ad), r, false)
	if not acik:
		Cizim.resim(ci, "giris/kilit", x, alt - h * 0.48, 40 * o)
	sahip.dugme_koy("kisi:" + kim, Rect2(r.position + yer.kisiler.position, r.size).intersection(yer.kisiler))


# ---- tezgâh ----
func ciz_tezgah(ci):
	var S = sahip.S
	var acik = _acik(secim)
	var t = yer.tezgah
	var ic = t.grow(-2)
	Cizim.kutu(ci, t, Cizim.INK, 18, 0, 7)
	Cizim.gecis(ci, ic, TAHTA_UST, TAHTA_ALT, 16)
	Cizim.kutu(ci, t, Color(1, 1, 1, 0), 18, 4)
	Cizim.kutu(ci, Rect2(t.position.x + 12, t.position.y + 10, t.size.x - 24, 6), Color(1, 1, 1, 0.28), 3, 0)
	Cizim.kutu(ci, yer.kart, Cizim.KAGIT, 12, 3)
	var x = yer.kart.get_center().x
	var en = yer.kart.size.x - 34
	var y = yer.kart.position.y + 13
	var ad = Dil.t("chars." + secim + ".name")
	Cizim.yazi(ci, ad, x, y + 15.5, Cizim.sigan(ad, 23, en), Cizim.INK)
	y += 33.05
	y += Cizim.paragraf(ci, Dil.t("chars." + secim + ".power"), x, y, Gorunum.boy(17, 19), en, Cizim.INK, 1.25) + 2
	Cizim.paragraf(ci, _soz(), x, y, Gorunum.boy(15, 19), en, Color(Cizim.INK, 0.72), 1.25)
	if not acik:
		_kapali_dugme(ci, yer.ac, Dil.t("ui.locked"))
	else:
		var suruyor = S != null and S.char == secim and (S.day > 0 or S.live or S.semt > 0 or sahip.taslak != null)
		sahip.dugme_ciz(ci, "ac", yer.ac, Dil.t("ui.resumeN", {"n": Motor.lv(S) + 1}) if suruyor else Dil.t("ui.openMap"), 19)
	# Kayıt kodu bağlantısı ayarlar ekranıyla birlikte gelecek; şimdilik yalnız yıldız ve deneme sayısı yazılır.
	var yildiz = 0
	for n in sahip.hazine.stars:
		yildiz += sahip.hazine.stars[n]
	if yildiz > 0:
		Cizim.yazi(ci, Dil.t("ui.log", {"s": yildiz, "g": sahip.hazine.games}), x, yer.kunye, Gorunum.boy(15, 17), Cizim.BEYAZ, 0, 0.0, Cizim.ince)
	if sahip.pencere != null:
		sahip.dugmeler = []
		sahip._ciz_pencere(ci)


## Prototipte kilitli düğme yüzde 45 görünür: renkleri arkasındaki tahtaya karışır.
func _kapali_dugme(ci, r, metin):
	var t = yer.tezgah
	var tahta = TAHTA_UST.lerp(TAHTA_ALT, (r.get_center().y - t.position.y) / t.size.y)
	var ink = tahta.lerp(Cizim.INK, 0.45)
	Cizim.kutu(ci, r, tahta.lerp(Cizim.SARI, 0.45), 16, 3, 5, ink)
	Cizim.yazi(ci, metin, r.get_center().x, r.get_center().y, 19, ink)
