class_name Rehber
extends RefCounted
## Rehber sayfaları ve çırak örnekleri. Her sayfa küçük bir tezgâhta (rehber_sahne.gd) kendi kendine oynar.
## Sayfalar, kareler ve süreler prototipteki guide.js ile aynıdır. Yazılar "guide" altındadır, sesleri rehber_<sayfa>.mp3.
## o: oyun.gd, a: rehber_sahne.gd

const SEKME = [
	["swap", "cirak", "defter", "siparis", "sure"], ["mult", "zincir"], ["dort", "bomba", "sepet", "birles"],
	["buz", "kasa", "ortu", "sinek", "camur", "curuk"], ["kepce", "eldiven", "simit", "karpuz"],
	["cemile", "rifat", "nur", "salma", "mateo", "niran", "haru", "colette"],
]
## Sayfayı kim anlatır. Pazarcı sayfalarını pazarcının kendisi anlatır.
const KIM = {
	"swap": "cemile", "cirak": "rifat", "defter": "nur", "siparis": "cemile", "sure": "cemile", "mult": "rifat", "zincir": "rifat",
	"dort": "rifat", "bomba": "rifat", "sepet": "rifat", "birles": "rifat", "buz": "cemile", "kasa": "rifat", "ortu": "nur",
	"sinek": "cemile", "camur": "nur", "curuk": "cemile", "kepce": "nur", "eldiven": "nur", "simit": "nur", "karpuz": "nur",
}

# ---- tezgâhlar ----
const DUZ = [[1, 2, 3, 4, 1], [0, 3, 0, 2, 4], [2, 0, 1, 3, 2], [4, 1, 2, 1, 3]]
const DORT = [[1, 2, 3, 4, 1], [0, 0, 3, 0, 4], [2, 4, 0, 1, 2], [4, 1, 2, 3, 1]]
const BES = [[1, 2, 3, 4, 1], [0, 0, 3, 0, 0], [2, 4, 0, 1, 2], [4, 1, 2, 3, 1]]
const KOSE = [[1, 2, 3, 4, 1], [0, 0, 3, 0, 4], [2, 4, 0, 1, 2], [4, 1, 0, 3, 1]]
const ZINCIR = [[3, 1, 4, 2, 4], [4, 2, 2, 1, 3], [2, 0, 0, 3, 1], [1, 3, 4, 0, 2]]
const DIK = [[1, 0, 3, 4, 1], [2, 0, 1, 3, 4], [4, 3, 0, 1, 2], [1, 2, 4, 3, 1]]
const ALT = [[1, 2, 3, 4, 1], [3, 4, 2, 1, 4], [2, 0, 1, 3, 2], [0, 3, 0, 1, 3]]
const IKI = [[1, 2, 3, 4, 1], [0, 2, 0, 3, 4], [2, 0, 2, 1, 3], [4, 1, 3, 4, 1]]
const KEPCE = [[1, 2, 4, 3, 1], [4, 0, 1, 2, 4], [0, 3, 0, 4, 2], [2, 1, 3, 1, 3]]
const UCLU = [[1, 0], [1, 1], [1, 2]]
const GELEN = [[3], [4], [2]]

## Çırak örnekleri. sc: sahne, at: çırağın sütunu, w: yanındaki çıraklar, ch: zincir sayısı, on: hangi adımda çalışır,
## note: koşul yazısı, v: [p puan / m çarpan / x katlama, sabit, seviye başına].
const ORNEK = {
	6: {"v": ["p", 0, 20]}, 7: {"v": ["m", 0, 1]}, 8: {"sc": "dik", "v": ["p", 0, 45]}, 9: {"sc": "dort", "v": ["m", 0, 3]},
	10: {"sc": "bes", "v": ["x", 1, 1]}, 11: {"ch": 2, "on": [2], "v": ["m", 0, 2]}, 12: {"ch": 3, "on": [3], "v": ["x", 1, 1]},
	13: {"sc": "dik", "v": ["m", 0, 3]}, 14: {"at": 1, "w": {0: 7}, "v": ["m", 0, 1]}, 15: {"note": "first", "v": ["m", 0, 4]},
	16: {"note": "last", "v": ["x", 1, 0.5]}, 17: {"ch": 2, "on": [1, 2], "kat": true, "v": ["p", 0, 3]},
	18: {"ch": 2, "on": [1, 2], "kat": true, "v": ["m", 0, 0.5]}, 19: {"v": ["m", 0, 4]}, 20: {"at": 0, "v": ["x", 1, 0.5]},
	21: {"sc": "patla", "v": ["m", 0, 3]}, 22: {"sc": "dort", "made": true, "v": ["x", 1, 0.5]}, 23: {"sc": "engel", "v": ["p", 0, 30]},
	24: {"sc": "engel", "v": ["m", 0, 3]}, 25: {"w": {0: 6, 2: 7}, "mute": true, "v": ["m", 0, 4]},
	26: {"w": {3: 6, 4: 7}, "mute": true, "v": ["p", 0, 30]}, 27: {"v": ["m", 0, 4]}, 28: {"sc": "iki", "v": ["m", 0, 4]},
	29: {"sc": "alt", "v": ["m", 0, 3]}, 30: {"v": ["m", 0, 4]}, 31: {"note": "left", "v": ["m", 0, 5]},
	32: {"note": "purse", "v": ["m", 0, 3]}, 33: {"ch": 3, "on": [3], "v": ["x", 1, 0.5]}, 34: {"note": "again", "v": ["m", 0, 3]},
	35: {"note": "third", "v": ["x", 1, 1]}, 36: {"rnd": true, "v": ["m", 0, 1]}, 37: {"at": 1, "w": {2: 7}, "v": ["m", 0, 1]},
	38: {"ch": 3, "on": [3], "v": ["m", 0, 1]}, 39: {"w": {3: 6, 4: 7}, "mute": true, "note": "lv", "v": ["p", 0, 40]},
	40: {"note": "goal", "v": ["m", 0, 4]},
}


static func sira(r, a, b):
	var o = []
	for i in range(a, b + 1):
		o.append([r, i])
	return o


## Tezgâhın birkaç karesini değiştirir: {[satır, sütun]: yeni kare}
static func _yama(g, fark):
	var o = g.duplicate(true)
	for q in fark:
		o[q[0]][q[1]] = fark[q]
	return o


# ================= PENCERE =================
## liste verilmezse bütün rehber sekmeleriyle açılır. sonra: kapanınca çağrılır.
static func ac(o, liste = [], sonra = Callable()):
	var hepsi = liste
	if liste.is_empty():
		hepsi = []
		for s in SEKME:
			hepsi.append_array(s)
	o.pencere_ac([["baslik", ""]])
	o.pencere["rehber"] = {"i": 0, "hepsi": hepsi, "sekmeli": liste.is_empty(), "sonra": sonra, "soz": [0.0, 0.0]}
	_goster(o)


## Sayfalar daha önce gösterilmediyse gösterir ve true verir.
static func tanit(o, anahtar, liste, sonra):
	if o.hazine.gorulen.has(anahtar):
		return false
	o.hazine.gorulen[anahtar] = true
	o.kaydet()
	ac(o, liste, sonra)
	return true


## Çırağın canlı örneği.
static func ornek(o, id, lv):
	o.pencere_ac([["baslik", ""]])
	o.pencere["rehber"] = {"sonra": Callable()}
	var s = _ornek_sayfasi(id, lv)
	_sahne_kur(o, s, func(a): await _ornek_oyna(a, id, lv), o.sehir())
	var yazi = Cirak.aciklama(id, lv, o.sehir()).replace("<b>", "").replace("</b>", "")
	o.pencere.parca = [
		["baslik", Cirak.ad(id, o.sehir())], ["sahne", o.pencere.sahne, o.pencere.sahne.yukseklik(s), 8, 0],
		["metin", "<b>" + yazi + "</b>", 10, 12], ["dugme", "rehber_bitir", Dil.t("guide.ok"), -1],
	]


static func _goster(o):
	var r = o.pencere.rehber
	var id = r.hepsi[r.i]
	var son = r.i == r.hepsi.size() - 1
	var s = _sayfa(id)
	_sahne_kur(o, s, func(a): await _oyna(a, id), 0)
	var y = Dil.t("guide." + id)
	var l = []
	var grup = r.hepsi
	if r.sekmeli:
		for i in range(SEKME.size()):
			if SEKME[i].has(id):
				grup = SEKME[i]
				l.append(["sekmeler", i])
	l.append(["rehber_baslik", y[0] if y[0] != "" else Dil.t("chars." + id + ".name"), s.get("p", "")])
	l.append(["sahne", o.pencere.sahne, o.pencere.sahne.yukseklik(s), 8, 0])
	l.append(["soz_kutusu", KIM.get(id, id), y[1]])
	l.append(["noktalar", grup.size(), grup.find(id)])
	var alt = ["sira"]
	if r.sekmeli:
		alt.append(["rehber_bitir", Dil.t("guide.close"), 0])
	elif not son:
		alt.append(["rehber_bitir", Dil.t("guide.skip"), 0])
	alt.append(["rehber_ileri", Dil.t("guide.next") if not son else Dil.t("guide.again" if r.sekmeli else "guide.ok"), 1])
	l.append(alt)
	o.pencere.parca = l
	_konus(o)


static func _sahne_kur(o, sayfa, oyun, sehir):
	if o.pencere.has("sahne"):
		o.pencere.sahne.queue_free()
	var a = Control.new()
	a.set_script(load("res://ekran/rehber_sahne.gd"))
	a.sayfa = sayfa
	a.oyun = oyun
	a.sehir = sehir
	o.pencere["sahne"] = a
	o.add_child(a)


## Anlatanın sesi; konuşurken ağzı açılıp kapanır.
static func _konus(o):
	var r = o.pencere.rehber
	Ses.sus()
	var sure = Ses.soyle("rehber", r.hepsi[r.i])
	r.soz = [o.pencere.t, o.pencere.t + sure - 0.25]


static func _bitir(o):
	var sonra = o.pencere.rehber.sonra
	o.pencere = null
	if sonra.is_valid():
		sonra.call()


## Düğme rehberin değilse false verir. p: ":" ile bölünmüş düğme adı.
static func bas(o, p):
	if p[0] == "rehber_yuz":
		_konus(o)
		return true
	if not p[0] in ["rehber", "rehber_sekme", "rehber_ileri", "rehber_bitir", "ornek"]:
		return false
	Ses.cal("dokun")
	match p[0]:
		"rehber":
			ac(o)
		"ornek":
			ornek(o, int(p[1]), int(p[2]))
		"rehber_bitir":
			_bitir(o)
		"rehber_sekme":
			o.pencere.rehber.i = o.pencere.rehber.hepsi.find(SEKME[int(p[1])][0])
			_goster(o)
		"rehber_ileri":
			var r = o.pencere.rehber
			if r.i == r.hepsi.size() - 1 and not r.sekmeli:
				_bitir(o)
			else:
				r.i = (r.i + 1) % r.hepsi.size()
				_goster(o)
	return true


# ---- pencerenin parçaları ----
static func boy(p, en):
	match p[0]:
		"sekmeler":
			return [83, 0, 9]
		"rehber_baslik":
			return [34.0 if p[2] != "" else 25.2, 0, 0]
		"sahne":
			return [p[2], p[3], p[4]]
		"soz_kutusu":
			return [maxf(86.0, _soz_boyu(p, en)), 9, 0]
		"noktalar":
			return [9, 9, 0]
	return null


static func _soz_boyu(p, en):
	return maxf(66.0, Cizim.satirlar("<b>" + p[2] + "</b>", Gorunum.boy(16, 19), en - 126).size() * Gorunum.boy(20, 23.75) + 24)


static func ciz(o, ci, p, y, en, m):
	match p[0]:
		"sekmeler":
			var ad = Dil.t("guide.tabs")
			var w = (en - 10) / 3.0
			for i in range(SEKME.size()):
				var r = Rect2(-en / 2.0 + (i % 3) * (w + 5), y - 2 + (i / 3) * 45, w, 40)
				Cizim.kutu(ci, r, Cizim.SARI if i == p[1] else Cizim.BEYAZ, 11, 3)
				Cizim.yazi(ci, ad[i], r.get_center().x, r.get_center().y, Cizim.sigan(ad[i], Gorunum.boy(13, 15), w - 8), Cizim.INK)
				o.dugme_koy("rehber_sekme:" + str(i), Rect2(r.position + m, r.size))
		"rehber_baslik":
			if p[2] == "":
				Cizim.yazi(ci, p[1], 0, y + 12.6, Cizim.sigan(p[1], 24, en), Cizim.INK)
			else:
				var g = 40 + Cizim.gen(p[1], 24)
				Cizim.resim(ci, "guc/" + p[2], -g / 2.0 + 17, y + 17, 34)
				Cizim.yazi(ci, p[1], -g / 2.0 + 40, y + 17, 24, Cizim.INK, -1)
		"sahne":
			p[1].yerles(Cizim.taban, y)
		"soz_kutusu":
			var h = maxf(86.0, _soz_boyu(p, en))
			var r = Rect2(-en / 2.0, y + h - 86, 86, 86)
			var s = o.pencere.rehber.soz
			var acik = o.pencere.t < s[1] and int((o.pencere.t - s[0]) / 0.135) % 2 == 1
			Cizim.kutu(ci, r, Color("7cd3cf"), 18, 3)
			Cizim.resim(ci, "rehber/yuz_" + p[1] + ("_happy" if acik else "_calm"), r.get_center().x, r.get_center().y, 80)
			o.dugme_koy("rehber_yuz", Rect2(r.position + m, r.size))
			var sh = _soz_boyu(p, en)
			var k = Rect2(-en / 2.0 + 96, y + h - sh, en - 96, sh)
			ci.draw_style_box(_soz_stili(), k)
			var yh = Cizim.satirlar("<b>" + p[2] + "</b>", Gorunum.boy(16, 19), en - 126).size() * Gorunum.boy(20, 23.75)
			Cizim.paragraf(ci, "<b>" + p[2] + "</b>", k.position.x + 15, k.get_center().y - yh / 2.0, Gorunum.boy(16, 19), en - 126, Cizim.INK, 1.25, -1)
		"noktalar":
			for i in range(p[1]):
				ci.draw_circle(Vector2((i - (p[1] - 1) / 2.0) * 14, y + 4.5), 4.5, Cizim.KIRMIZI if i == p[2] else Color("d9c9a6"), true, -1.0, true)


static func _soz_stili():
	var s = StyleBoxFlat.new()
	s.bg_color = Cizim.BEYAZ
	s.border_color = Cizim.INK
	s.set_border_width_all(3)
	s.set_corner_radius_all(15)
	s.corner_radius_bottom_left = 3
	return s


# ================= SAYFALAR =================
static func _sayfa(id):
	var s = {"g": DUZ}
	match id:
		"cirak":
			s["s"] = [null, 1, null, null, 7]
		"defter":
			s["s"] = [null, 9, 10, null, null]
		"siparis":
			s["want"] = [0, 3]
		"sure":
			s["n"] = 8
			s["secs"] = true
		"mult":
			s["s"] = [1, 13, 7, null, null]
		"zincir", "mateo":
			s.g = ZINCIR
		"dort":
			s.g = DORT
		"bomba":
			s.g = KOSE
		"sepet":
			s.g = BES
		"birles":
			s.g = _yama(DUZ, {[1, 1]: {"v": 3, "s": 1}, [1, 2]: {"v": 4, "s": 2}})
		"buz":
			s.g = _yama(DUZ, {[1, 0]: {"v": 0, "o": "buz"}, [2, 2]: {"v": 1, "o": "buz"}})
		"kasa":
			s.g = _yama(DUZ, {[2, 0]: {"o": "kasa"}, [2, 2]: {"o": "kilitli"}})
		"ortu":
			s.g = _yama(DUZ, {[0, 2]: {"v": 3, "o": "ortu"}, [2, 0]: {"v": 2, "o": "ortu"}})
		"sinek":
			s.g = _yama(DUZ, {[0, 3]: {"v": 4, "o": "sinek"}})
		"camur":
			s["mud"] = UCLU + [[2, 1]]
		"curuk":
			s.g = _yama(DUZ, {[2, 0]: {"o": "curuk"}})
		"kepce":
			s.g = KEPCE
			s["p"] = "kepce"
		"eldiven":
			s["p"] = "eldiven"
			s["n"] = 5
		"simit":
			s["p"] = "simit"
			s["n"] = 1
		"karpuz":
			s["p"] = "karpuz"
		"cemile", "niran":
			s["n"] = 5
		"nur":
			s["up"] = true
		"salma":
			s.g = _yama(DUZ, {[1, 2]: {"v": 0, "s": 3}})
		"haru":
			s["n"] = 1
			s["both"] = true
		"colette":
			s["s"] = [null, 7, null, null, null]
	return s


## Sayfanın oyunu; bitince tezgâh onu baştan oynatır.
static func _oyna(a, id):
	match id:
		"swap":
			await _bir(a)
			await a.bekle(900)
		"cirak":
			await a.bekle(300)
			await a.kaydir([2, 1], [1, 1])
			a.hesap(30, 1)
			a.isik(1)
			await a.bekle(500)
			a.tetik(1)
			a.hesap(30, 3)
			await a.bekle(900)
			await a.patlat(UCLU, GELEN)
			await a.bekle(1000)
		"defter":
			await a.bekle(500)
			a.isik(1)
			a.isik(2)
			a.bagir(Dil.t("combo.toptan") + "!")
			Ses.cal("kombo4")
			a.hesap(0, 5)
			await a.bekle(1500)
			await a.kaydir([2, 1], [1, 1])
			a.hesap(30, 5)
			a.toplam(150)
			await a.patlat(UCLU, GELEN)
			await a.bekle(1100)
		"siparis":
			await a.bekle(500)
			await a.kaydir([2, 1], [1, 1])
			await a.patlat(UCLU, GELEN)
			for k in [1, 2, 3]:
				a.sayac(str(k) + " / 3", true)
				Ses.cal("adim" + str(k + 1))
				await a.bekle(200)
			Ses.cal("yildiz1")
			await a.bekle(1500)
		"sure":
			for k in [7, 6]:
				await a.bekle(520)
				a.sayac(k, true)
				Ses.cal("tik")
			await a.kaydir([2, 1], [1, 1])
			await a.patlat(UCLU, GELEN)
			for k in [5, 4]:
				a.sayac(k, true)
				Ses.cal("tik")
				await a.bekle(520)
			await a.bekle(700)
		"mult":
			await a.kaydir([2, 1], [1, 1])
			a.hesap(30, 1)
			a.toplam(30)
			await a.bekle(1100)
			a.tetik(0)
			a.hesap(30, 3)
			a.toplam(90)
			await a.bekle(1000)
			a.tetik(2)
			a.hesap(30, 4)
			a.toplam(120)
			await a.bekle(1300)
			await a.patlat(UCLU, GELEN)
			await a.bekle(500)
		"zincir":
			await a.kaydir([3, 3], [2, 3])
			a.hesap(30, 1)
			await a.patlat(sira(2, 1, 3), [null, [3], [0], [4]])
			a.bagir(Dil.t("guide.chain", {"n": 2}))
			a.hesap(60, 2)
			a.toplam(120)
			await a.bekle(700)
			await a.patlat(sira(2, 0, 2), [[0], [2], [1]])
			await a.bekle(1100)
		"dort":
			await a.kaydir([2, 2], [1, 2])
			a.cevir(1, 2, 1)
			Ses.cal("yapildi")
			await a.patlat([[1, 0], [1, 1], [1, 3]], [[3], [4], null, [2]])
			await a.bekle(800)
			Ses.cal("supur")
			await a.patlat(sira(1, 0, 4), [[2], [1], [4], [3], [2]], true)
			a.ucur(1, 2, "+50")
			await a.bekle(1100)
		"bomba":
			await a.kaydir([1, 3], [1, 2])
			a.cevir(1, 2, 3)
			Ses.cal("yapildi")
			await a.patlat([[1, 0], [1, 1], [2, 2], [3, 2]], [[3], [4], [1, 4]])
			await a.bekle(900)
			await a.patlat(sira(2, 1, 3) + sira(3, 1, 3), [null, [2, 3], [0, 1], [4, 2]], true)
			a.ucur(2, 2, "+60")
			await a.bekle(1200)
		"sepet":
			await a.kaydir([2, 2], [1, 2])
			a.cevir(1, 2, 4)
			Ses.cal("yapildi")
			await a.patlat([[1, 0], [1, 1], [1, 3], [1, 4]], [[1], [4], null, [2], [1]])
			await a.bekle(700)
			await a.kaydir([1, 2], [0, 2])
			Ses.cal("topla")
			await a.patlat([[0, 2]] + a.hepsi(3), null, true)
			await a.bekle(1200)
		"birles":
			await a.bekle(300)
			await a.kaydir([1, 1], [1, 2])
			a.bagir(Dil.t("fuse.capraz"))
			Ses.cal("supur")
			await a.patlat(sira(1, 0, 4) + [[0, 2], [2, 2], [3, 2]], null, true)
			await a.bekle(1300)
		"buz":
			await a.bekle(300)
			await a.kaydir([2, 1], [1, 1])
			a.ac(1, 0)
			Ses.cal("buz")
			await a.patlat([[1, 1], [1, 2]], [null, [4], [2]])
			await a.bekle(1300)
		"kasa":
			await a.kaydir([2, 1], [1, 1])
			a.ac(2, 2, "kasa")
			Ses.cal("tahta")
			a.ucur(2, 0, "+50")
			await a.patlat(UCLU + [[2, 0]], [[3, 4], [4], [2]])
			await a.bekle(1400)
		"ortu":
			await a.bekle(300)
			await a.kaydir([2, 1], [1, 1])
			a.ac(0, 2)
			a.ac(2, 0)
			Ses.cal("supur")
			await a.patlat(UCLU, GELEN)
			await a.bekle(1300)
		"sinek":
			await a.bekle(500)
			await a.zipla([0, 3], [0, 2], "sinek")
			await a.bekle(300)
			await a.kaydir([2, 1], [1, 1])
			a.ac(0, 2)
			Ses.cal("vicik")
			await a.patlat(UCLU, GELEN)
			await a.bekle(1200)
		"camur":
			await a.kaydir([2, 1], [1, 1])
			a.hesap(0, 1)
			await a.patlat(UCLU, GELEN)
			a.temizle(UCLU)
			Ses.cal("vicik")
			await a.bekle(1300)
		"curuk":
			await a.bekle(700)
			a.cevir(3, 0, 0, "curuk")
			Ses.cal("vicik")
			await a.bekle(900)
			await a.kaydir([2, 1], [1, 1])
			await a.patlat(UCLU + [[2, 0]], [[3, 4], [4], [2]])
			await a.bekle(1200)
		"kepce":
			await a.alet([2, 1])
			await a.patlat([[2, 1]], [null, [4]])
			await a.bekle(250)
			a.ucur(2, 1, "+30")
			await a.patlat(sira(2, 0, 2), [[3], [1], [2]])
			await a.bekle(1000)
		"eldiven":
			await a.kaydir([2, 1], [1, 1], true)
			a.ucur(1, 1, "+30")
			await a.patlat(UCLU, GELEN)
			a.sayac(5, true)
			await a.bekle(1200)
		"simit":
			await a.bekle(500)
			await a.yedir()
			for k in [2, 3, 4]:
				a.sayac(k, true)
				Ses.cal("adim" + str(k))
				await a.bekle(260)
			await a.bekle(1500)
		"karpuz":
			await a.alet([2, 2], true)
			await a.patlat(sira(1, 1, 3) + sira(2, 1, 3) + sira(3, 1, 3), [null, [3, 0, 4], [1, 4, 0], [2, 3, 1]], true)
			a.ucur(2, 2, "+90")
			await a.bekle(1200)
		"cemile":
			await a.bekle(900)
			a.sayac(6, true)
			Ses.cal("adim3")
			await a.bekle(350)
			a.sayac(7, true)
			Ses.cal("adim5")
			await a.bekle(700)
			await a.kaydir([2, 1], [1, 1])
			a.sayac(6)
			await a.patlat(UCLU, GELEN)
			await a.bekle(1000)
		"rifat":
			a.hesap(0, 1)
			await a.bekle(800)
			a.hesap(0, 3)
			a.bagir(Dil.t("chars.rifat.short"))
			await a.bekle(800)
			await a.kaydir([2, 1], [1, 1])
			a.hesap(30, 3)
			a.toplam(90)
			await a.patlat(UCLU, GELEN)
			await a.bekle(1100)
		"nur":
			a.ustte([3, 4, 2, 1, 3])
			await a.bekle(900)
			a.ustte([0, 0, 0, 0, 0], true)
			Ses.cal("kasa_sesi")
			await a.bekle(900)
			await a.kaydir([2, 1], [1, 1])
			await a.patlat(UCLU, [[0], [0], [0]])
			a.bagir(Dil.t("guide.chain", {"n": 2}))
			await a.bekle(450)
			await a.patlat(sira(0, 0, 2), GELEN)
			await a.bekle(1100)
		"salma":
			await a.bekle(900)
			await a.kaydir([2, 1], [1, 1])
			a.hesap(110, 2)
			a.toplam(220)
			await a.patlat([[1, 0]] + sira(0, 1, 3) + sira(1, 1, 3) + sira(2, 1, 3), [[3], [4, 1, 2], [3, 0, 1], [2, 4, 3]], true)
			await a.bekle(1200)
		"mateo":
			await a.kaydir([3, 3], [2, 3])
			a.hesap(30, 1)
			await a.patlat(sira(2, 1, 3), [null, [3], [0], [4]])
			a.bagir(Dil.t("chars.mateo.short"))
			a.hesap(60, 3)
			a.toplam(180)
			await a.bekle(800)
			await a.patlat(sira(2, 0, 2), [[0], [2], [1]])
			await a.bekle(1100)
		"niran":
			await _bir(a)
			a.sayac(4, true)
			await a.bekle(500)
			a.cevir(2, 3, 1)
			Ses.cal("su")
			await a.bekle(1600)
		"haru":
			await a.bekle(500)
			await a.kaydir([2, 1], [1, 1])
			a.sayac(0)
			a.hesap(30, 1)
			a.toplam(30)
			await a.bekle(800)
			a.bagir("×2")
			Ses.cal("katla")
			a.hesap(30, 2)
			a.toplam(60)
			await a.patlat(UCLU, GELEN)
			await a.bekle(1200)
		"colette":
			await a.bekle(600)
			a.isik(1)
			a.bagir(Dil.t("ui.lvl", {"n": 2}))
			Ses.cal("yildiz1")
			await a.bekle(1200)
			await a.kaydir([2, 1], [1, 1])
			a.tetik(1)
			a.hesap(30, 3)
			a.toplam(90)
			await a.patlat(UCLU, GELEN)
			await a.bekle(1000)


static func _bir(a):
	await a.kaydir([2, 1], [1, 1])
	a.hesap(30, 1)
	a.ucur(1, 1, "+30")
	await a.patlat(UCLU, GELEN)


# ================= ÇIRAK ÖRNEKLERİ =================
static func _ornek_bilgisi(id):
	return ORNEK.get(id, {"v": ["m", 0, 2], "col": id - 1})


## [tezgâh, nereden, nereye, satılan kareler, yeni gelenler, puan]
static func _ornek_sahnesi(ad):
	match ad:
		"dort":
			return [DORT, [2, 2], [1, 2], sira(1, 0, 3), [[3], [4], [2], [1]], 40]
		"bes":
			return [BES, [2, 2], [1, 2], sira(1, 0, 4), [[3], [4], [2], [1], [3]], 50]
		"dik":
			return [DIK, [2, 2], [2, 1], [[0, 1], [1, 1], [2, 1]], [null, [3, 4, 2]], 30]
		"alt":
			return [ALT, [2, 1], [3, 1], sira(3, 0, 2), GELEN, 30]
		"iki":
			return [IKI, [2, 1], [1, 1], sira(1, 0, 2) + sira(2, 0, 2), [[3, 1], [4, 3], [1, 4]], 60]
		"engel":
			return [_yama(DUZ, {[2, 0]: {"o": "kasa"}}), [2, 1], [1, 1], UCLU + [[2, 0]], [[3, 4], [4], [2]], 80]
		"patla":
			return [_yama(DUZ, {[1, 0]: {"v": 0, "s": 1}}), [2, 1], [1, 1], sira(1, 0, 4), [[3], [4], [2], [1], [3]], 50]
	return [DUZ, [2, 1], [1, 1], UCLU, GELEN, 30]


static func _ornek_sayfasi(id, lv):
	var q = _ornek_bilgisi(id)
	var at = q.get("at", 1)
	var s = [null, null, null, null, null]
	s[at] = id
	for k in q.get("w", {}):
		s[k] = q.w[k]
	var g = ZINCIR
	if not q.has("ch"):
		# Ürün satan çıraklarda tezgâh, eşleşme o ürünle olsun diye boyanır.
		g = _ornek_sahnesi(q.get("sc", "")).front().duplicate(true)
		var kay = q.get("col", 0)
		for satir in g:
			for c in range(satir.size()):
				if satir[c] is Dictionary:
					if satir[c].has("v"):
						satir[c]["v"] = (satir[c].v + kay) % 5
				else:
					satir[c] = (satir[c] + kay) % 5
	return {"g": g, "s": s, "sev": {at: lv}}


static func _ornek_oyna(a, id, lv):
	var q = _ornek_bilgisi(id)
	var h = {"p": 0, "m": 1.0}
	await a.bekle(350)
	if q.has("note"):
		a.bagir(Dil.t("guide.n_" + q.note))
		await a.bekle(900)
	if q.has("ch"):
		await a.kaydir([3, 3], [2, 3])
		h.p = 30
		_ornek_hesap(a, h)
		if q.on.has(1):
			await _calis(a, q, lv, 1, h)
		await a.patlat(sira(2, 1, 3), [null, [3], [0], [4]])
		await _halka(a, h, 2)
		if q.on.has(2):
			await _calis(a, q, lv, 2, h)
		await a.patlat(sira(2, 0, 2), [[4], [4], [4]] if q.ch > 2 else [[0], [2], [1]])
		if q.ch > 2:
			await _halka(a, h, 3)
			await _calis(a, q, lv, 3, h)
			await a.patlat(sira(0, 0, 2), [[0], [2], [1]])
	else:
		var s = _ornek_sahnesi(q.get("sc", ""))
		var kareler = s[3]
		var yeni = s[4]
		await a.kaydir(s[1], s[2])
		h.p = s[5]
		_ornek_hesap(a, h)
		a.toplam(s[5])
		await a.bekle(350)
		if q.has("made"):
			a.cevir(1, 2, 1)
			Ses.cal("yapildi")
			await a.bekle(400)
			kareler = kareler.filter(func(k): return k[1] != 2)
			yeni = [[3], [4], null, [1]]
		var patla = q.get("sc", "") == "patla"
		if patla:
			h.m = 2.0
			_ornek_hesap(a, h)
			Ses.cal("supur")
		await _calis(a, q, lv, 1, h)
		await a.patlat(kareler, yeni, patla)
	await a.bekle(1300)


static func _ornek_hesap(a, h):
	a.hesap(int(h.p), Dil.ondalik(h.m))


static func _halka(a, h, n):
	h.p += 30
	h.m += 1
	_ornek_hesap(a, h)
	a.bagir(Dil.t("guide.chain", {"n": n}))
	await a.bekle(500)


## Çırak çalışır. Yanındakiler susmuyorsa önce onlar sayılır. k: zincirin kaçıncı adımı.
static func _calis(a, q, lv, k, h):
	for c in q.get("w", {}):
		if not q.get("mute", false) and c < 3:
			a.tetik(c)
			h.m += 1
			_ornek_hesap(a, h)
			await a.bekle(380)
	var v = q.v[1] + q.v[2] * lv
	if q.get("kat", false):
		v *= k
	if q.get("rnd", false):
		v *= randi_range(1, 6)
	var at = q.get("at", 1)
	a.isik(at)
	a.tetik(at)
	match q.v[0]:
		"p":
			h.p += v
		"m":
			h.m += v
		"x":
			h.m *= v
	_ornek_hesap(a, h)
	a.toplam(Dil.para(round(h.p * h.m)))
	await a.bekle(900)
