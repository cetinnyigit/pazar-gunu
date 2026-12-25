class_name KartParca
extends RefCounted
## Harita, dükkân ve ayar pencerelerinin parçaları: satırlar, hedef şeridi, yıldız sınırları, engeller, sipariş, uyarı kutusu, yeni pazarcı.
## Pencereyi oyun.gd çizer, tanımadığı parçayı buraya sorar. Ölçüler prototipteki #box stillerinden.

const TUR_RENK = {"hasilat": "3da32d", "siparis": "7a3fc4", "sure": "f2551f", "kasa": "b9713a", "temizlik": "1f9fb8"}


## Hedefin simgesi.
static func simge(tur):
	match tur:
		"kasa":
			return "engel/kasa"
		"temizlik":
			return "engel/camur"
		"sure", "siparis":
			return "simge/" + tur
	return "simge/altin"


## Uyarı kutusunda yazıya kalan en.
static func _uyari_eni(p, en):
	return en - (20 if Gorunum.kisa(700) else 24) - (6 if p[2] else 0)


## Parçanın yüksekliği, üst ve alt boşluğu.
static func boy(p, en):
	match p[0]:
		"tur":
			return [42, 7, 3]
		"uzun_baslik":
			return [baslik_satirlari(p[1], en).size() * 25.2, 0, 2]
		"metin":
			return [Cizim.satirlar(p[1], _p(), en).size() * _p() * 1.3, p[2], p[3]]
		"sinirlar":
			return [60.7, 6, 6] if Gorunum.kisa(700) else [60.7, 10, 10]
		"engeller":
			return [_engel_satir(p[1], en).size() * 40 - 12, 8, 8]
		"istek":
			return [36, 0, 0]
		"uyari":
			var k = Gorunum.kisa(700)
			var ic = (6 if k else 8) + (3 if p[2] else 0)
			var by = Gorunum.boy(14 if k else 15, 18)
			var pay = 5 if k else 8
			return [Cizim.satirlar(p[1], by, _uyari_eni(p, en)).size() * by * 1.25 + ic * 2, pay, pay]
		"urunler":
			return [48, 0, 2]
		"yeni":
			return [maxf(98, Cizim.satirlar(p[2], _p(), en - 94).size() * _p() * 1.3) if Gorunum.buyuk else 98.0, 6, 10]
		"dukkan_baslik":
			return [34, 0, 2]
		"satirlar":
			var h = -7.0
			for q in p[1]:
				h += _satir_boyu(q, en) + 7
			return [h, p[2], 20]
		"surum":
			return [16, 12, 0]
		"kurt":
			return [((en - 8) / 2.0 - 22) / 3.0 + 41, 4, 8]
		"yazi_altin":
			return [_altin_satir(p, en)[0].size() * _p() * 1.3 + 6, 6, 10]
	return [0, 0, 0]


## Pencerelerdeki düz yazının boyu.
static func _p():
	return Gorunum.boy(16, 19)


static func ciz(ci, p, y, en):
	match p[0]:
		"tur":
			var ad = Dil.t("goal." + p[1])[0]
			var g = 30 + 7 + Cizim.gen(ad, 19) + 30
			Cizim.kutu(ci, Rect2(-g / 2.0, y, g, 42), Color(TUR_RENK[p[1]]), 14, 3)
			Cizim.resim(ci, simge(p[1]), -g / 2.0 + 27, y + 21, 30)
			Cizim.yazi(ci, ad, -g / 2.0 + 49, y + 21, 19, Cizim.BEYAZ, -1)
		"uzun_baslik":
			var l = baslik_satirlari(p[1], en)
			for i in range(l.size()):
				Cizim.yazi(ci, l[i], 0, y + 12.6 + i * 25.2, 24, Cizim.INK)
		"metin":
			Cizim.paragraf(ci, p[1], 0, y, _p(), en, Cizim.INK)
		"sinirlar":
			var w = (en - 14) / 3.0
			for i in range(3):
				var x = -en / 2.0 + i * (w + 7) + w / 2.0
				var f = Dil.para(p[1] * Motor.STAR[i])
				Cizim.kutu(ci, Rect2(x - w / 2.0, y, w, 60.7), Cizim.BEYAZ, 13, 3)
				Cizim.resim(ci, "simge/yildiz1", x, y + 19.5, 21)
				Cizim.yazi(ci, f, x, y + 42.3, Cizim.sigan(f, Gorunum.boy(17, 19), w - 10), Cizim.INK)
		"engeller":
			var satir = _engel_satir(p[1], en)
			for i in range(satir.size()):
				var x = -satir[i][0] / 2.0
				for ad in satir[i][1]:
					Cizim.resim(ci, "engel/" + ad, x + 14, y + i * 40 + 14, 28)
					x += 33 + Cizim.yazi(ci, Dil.t("obs." + ad), x + 33, y + i * 40 + 14, Gorunum.boy(15, 18), Cizim.INK, -1, 0.0, Cizim.baloo) + 12
		"istek":
			var top = 18.0 * (p[1].size() - 1)
			for q in p[1]:
				top += Cizim.gen(q[1], 19) + (41 if q[0] != "" else 0)
			var x = -top / 2.0
			for q in p[1]:
				if q[0] != "":
					Cizim.resim(ci, q[0], x + 18, y + 18, 36)
					x += 41
				x += Cizim.yazi(ci, q[1], x, y + 18, 19, Cizim.INK, -1) + 18
		"uyari":
			var h = boy(p, en)[0]
			Cizim.kutu(ci, Rect2(-en / 2.0, y, en, h), Cizim.BEYAZ if p[2] else Color("22386b"), 13, 3 if p[2] else 0)
			Cizim.paragraf(ci, p[1], 0, y + (6 if Gorunum.kisa(700) else 8) + (3 if p[2] else 0), Gorunum.boy(14 if Gorunum.kisa(700) else 15, 18), _uyari_eni(p, en), Cizim.INK if p[2] else Cizim.BEYAZ, 1.25)
		"urunler":
			for i in range(5):
				Cizim.resim(ci, "urun/" + str(p[1]) + "_" + str(i), (i - 2) * 53, y + 24, 48)
		"yeni":
			Cizim.resim(ci, "kisi/" + p[1] + "_happy", -en / 2.0 + 42, y + boy(p, en)[0] / 2.0, 84)
			var h = Cizim.satirlar(p[2], _p(), en - 94).size() * _p() * 1.3
			Cizim.paragraf(ci, p[2], -en / 2.0 + 94, y + boy(p, en)[0] / 2.0 - h / 2.0, _p(), en - 94, Cizim.INK, 1.3, -1)
		"dukkan_baslik":
			var f = Dil.para(p[2])
			var bos = Cizim.gen(" ", 24)
			var g = Cizim.gen(p[1], 24) + bos + 44 + Cizim.gen(f, 19)
			var x = -g / 2.0 + Cizim.yazi(ci, p[1], -g / 2.0, y + 17, 24, Cizim.INK, -1) + bos
			Cizim.resim(ci, "simge/altin", x + 17, y + 17, 34)
			Cizim.yazi(ci, f, x + 44, y + 17, 19, Cizim.INK, -1)
		"surum":
			Cizim.yazi(ci, p[1], 0, y + 8, Gorunum.boy(13, 16), Color(Cizim.INK, 0.6), 0, 0.0, Cizim.ince)
		"kurt":
			for i in range(2):
				_ciz_kurt(ci, p[1], p[2], Rect2(-en / 2.0 + i * ((en - 8) / 2.0 + 8), y, (en - 8) / 2.0, boy(p, en)[0]), i == 0)
		"yazi_altin":
			_ciz_altin(ci, p, y, en)


## Kurt yalnızken çalışır, yanında çırak varken susar. Kazancı seviyesine göredir (prototipte hep +4 yazar).
static func _ciz_kurt(ci, sehir, lv, r, calisir):
	Cizim.kutu(ci, r, Cizim.BEYAZ, 13, 3)
	var g = (r.size.x - 22) / 3.0
	for k in range(3):
		var a = Rect2(r.position.x + 8 + k * (g + 3), r.position.y + 10, g, g).grow(-1)
		var kose = [a.position, Vector2(a.end.x, a.position.y), a.end, Vector2(a.position.x, a.end.y)]
		for i in range(4):
			ci.draw_dashed_line(kose[i], kose[(i + 1) % 4], Color("b9a98c"), 2.0, 5.0)
		var m = a.get_center()
		if k == 0 and not calisir:
			Cizim.resim(ci, Cirak.resim(7, sehir), m.x, m.y, (g - 4) * 0.92)
		elif k == 1:
			Cizim.resim(ci, Cirak.resim(19, sehir), m.x, m.y, (g - 4) * 0.92, 1.0, 0.0, 1.0 if calisir else 0.55, null if calisir else Color(0.62, 0.62, 0.62))
	var metin = Cirak.rozet(19, lv) if calisir else Dil.t("ui.mute")
	Cizim.yazi(ci, metin, r.get_center().x, r.end.y - 19, Cizim.sigan(metin, 15, r.size.x - 12), Color("2f7a22") if calisir else Color("a3231a"))


## Başlık sığmazsa küçülmez, alt satıra geçer.
static func baslik_satirlari(metin, en, boy = 24):
	var o = [""]
	for k in metin.split(" "):
		var deneme = k if o[-1] == "" else o[-1] + " " + k
		if o[-1] != "" and Cizim.gen(deneme, boy) > en:
			o.append(k)
		else:
			o[-1] = deneme
	return o


## Dükkân ve ayar satırı: solda resim, ortada başlık ve açıklama, sağda sarı değer kutusu.
static func _deger_gen(q):
	if q.deger == "":
		return 0.0
	return Cizim.gen(q.deger, 15) + 18 + (23 if q.altin else 0)


static func _satir_yazi_eni(q, en):
	var d = _deger_gen(q)
	return en - 22 - 46 - 9 - (d + 9 if d > 0 else 0.0)


## Satırdaki açıklamanın boyu.
static func _aciklama_boyu(q, en):
	return Cizim.satirlar(q.yazi, Gorunum.boy(13, 16), en).size() * Gorunum.boy(16.2, 19.2) if q.yazi != "" else 0.0


static func _satir_boyu(q, en):
	return maxf(46.0, _aciklama_boyu(q, _satir_yazi_eni(q, en)) + Gorunum.boy(17.6, 20.9)) + 18


## Her satırın yeri: [[satır, Rect2], ...]
static func satir_yerleri(p, y, en):
	var o = []
	for q in p[1]:
		var h = _satir_boyu(q, en)
		o.append([q, Rect2(-en / 2.0, y, en, h)])
		y += h + 7
	return o


static func ciz_satir(ci, q, r, basili):
	var s = 1.0 if q.acik else 0.5
	var ink = Cizim.KAGIT.lerp(Cizim.INK, s)
	r.position.y += 2 if basili else 0
	Cizim.kutu(ci, r, Cizim.KAGIT.lerp(Cizim.BEYAZ, s), 14, 3, 1 if basili else 3, ink)
	var m = r.get_center().y
	var x = r.position.x + 11
	Cizim.resim(ci, q.resim, x + 23, m, 46, 1.0, 0.0, s)
	x += 55
	var en = _satir_yazi_eni(q, r.size.x)
	var bh = Gorunum.boy(17.6, 20.9)
	var yh = r.size.y - 18 if r.size.y > 64 else bh + _aciklama_boyu(q, en)
	Cizim.yazi(ci, q.baslik, x, m - yh / 2.0 + bh / 2.0, Cizim.sigan(q.baslik, Gorunum.boy(16, 19), en), ink, -1)
	if q.yazi != "":
		Cizim.paragraf(ci, q.yazi, x, m - yh / 2.0 + bh, Gorunum.boy(13, 16), en, ink, Gorunum.boy(16.2, 19.2) / Gorunum.boy(13, 16), -1)
	var g = _deger_gen(q)
	if g > 0:
		var h = 31.0 if q.altin else 27.0
		x = r.end.x - 11 - g
		Cizim.kutu(ci, Rect2(x, m - h / 2.0, g, h), Cizim.KAGIT.lerp(Cizim.SARI, s), 10, 2, 0, ink)
		if q.altin:
			Cizim.resim(ci, "simge/altin", x + 18.5, m, 19, 1.0, 0.0, s)
		Cizim.yazi(ci, q.deger, x + g - 9, m, 15, ink, 1)


## Engeller sığmazsa alt satıra geçer. Her satır: [genişlik, adlar]
static func _engel_satir(adlar, en):
	var o = []
	for ad in adlar:
		var g = 33 + Cizim.gen(Dil.t("obs." + ad), Gorunum.boy(15, 18), Cizim.baloo)
		if o.is_empty() or o[-1][0] + 12 + g > en:
			o.append([g, [ad]])
		else:
			o[-1][0] += 12 + g
			o[-1][1].append(ad)
	return o


## Sonu para ile biten yazı: ["yazi_altin", metin, sayı, "+" ya da ""]. Para son satıra sığmazsa alta iner.
static func _altin_satir(p, en):
	var g = 30 + Cizim.gen(p[3] + Dil.para(p[2]), 19)
	var l = Cizim.satirlar(p[1], _p(), en)
	var bos = Cizim.kelime_gen(" ", _p(), Cizim.ince)
	if l[-1].gen + bos + g > en:
		l.append({"gen": 0.0, "s": []})
	return [l, g, bos]


static func _ciz_altin(ci, p, y, en):
	var q = _altin_satir(p, en)
	var l = q[0]
	for i in range(l.size()):
		var son = i == l.size() - 1
		var x = -(l[i].gen + (q[1] + (q[2] if l[i].gen > 0 else 0.0) if son else 0.0)) / 2.0
		var sy = y + _p() * 1.3 * (i + 0.5) + (3 if son else 0)
		for k in l[i].s:
			Cizim.yazi(ci, k[0], x, sy, _p(), Cizim.INK, -1, 0.0, Cizim.baloo if k[1] else Cizim.ince)
			x += k[2] + q[2]
		if son:
			Cizim.resim(ci, "simge/altin", x + 13, sy, 26)
			Cizim.yazi(ci, p[3] + Dil.para(p[2]), x + 30, sy, 19, Cizim.INK, -1)
