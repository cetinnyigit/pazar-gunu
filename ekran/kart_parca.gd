class_name KartParca
extends RefCounted
## Harita pencerelerinin parçaları: hedef şeridi, yıldız sınırları, engeller, sipariş, uyarı kutusu, yeni pazarcı.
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


## Parçanın yüksekliği, üst ve alt boşluğu.
static func boy(p, en):
	match p[0]:
		"tur":
			return [42, 7, 3]
		"uzun_baslik":
			return [_baslik_satir(p[1], en).size() * 25.2, 0, 2]
		"metin":
			return [Cizim.satirlar(p[1], 16, en).size() * 20.8, p[2], p[3]]
		"sinirlar":
			return [60.7, 10, 10]
		"engeller":
			return [_engel_satir(p[1], en).size() * 40 - 12, 8, 8]
		"istek":
			return [36, 0, 0]
		"uyari":
			return [Cizim.satirlar(p[1], 15, en - (30 if p[2] else 24)).size() * 18.75 + (22 if p[2] else 16), 8, 8]
		"urunler":
			return [48, 0, 2]
		"yeni":
			return [98, 6, 10]
		"yazi_altin":
			return [_altin_satir(p, en)[0].size() * 20.8 + 6, 6, 10]
	return [0, 0, 0]


static func ciz(ci, p, y, en):
	match p[0]:
		"tur":
			var ad = Dil.t("goal." + p[1])[0]
			var g = 30 + 7 + Cizim.gen(ad, 19) + 30
			Cizim.kutu(ci, Rect2(-g / 2.0, y, g, 42), Color(TUR_RENK[p[1]]), 14, 3)
			Cizim.resim(ci, simge(p[1]), -g / 2.0 + 27, y + 21, 30)
			Cizim.yazi(ci, ad, -g / 2.0 + 49, y + 21, 19, Cizim.BEYAZ, -1)
		"uzun_baslik":
			var l = _baslik_satir(p[1], en)
			for i in range(l.size()):
				Cizim.yazi(ci, l[i], 0, y + 12.6 + i * 25.2, 24, Cizim.INK)
		"metin":
			Cizim.paragraf(ci, p[1], 0, y, 16, en, Cizim.INK)
		"sinirlar":
			var w = (en - 14) / 3.0
			for i in range(3):
				var x = -en / 2.0 + i * (w + 7) + w / 2.0
				var f = Dil.para(p[1] * Motor.STAR[i])
				Cizim.kutu(ci, Rect2(x - w / 2.0, y, w, 60.7), Cizim.BEYAZ, 13, 3)
				Cizim.resim(ci, "simge/yildiz1", x, y + 19.5, 21)
				Cizim.yazi(ci, f, x, y + 42.3, Cizim.sigan(f, 17, w - 10), Cizim.INK)
		"engeller":
			var satir = _engel_satir(p[1], en)
			for i in range(satir.size()):
				var x = -satir[i][0] / 2.0
				for ad in satir[i][1]:
					Cizim.resim(ci, "engel/" + ad, x + 14, y + i * 40 + 14, 28)
					x += 33 + Cizim.yazi(ci, Dil.t("obs." + ad), x + 33, y + i * 40 + 14, 15, Cizim.INK, -1, 0.0, Cizim.baloo) + 12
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
			Cizim.paragraf(ci, p[1], 0, y + (11 if p[2] else 8), 15, en - (30 if p[2] else 24), Cizim.INK if p[2] else Cizim.BEYAZ, 1.25)
		"urunler":
			for i in range(5):
				Cizim.resim(ci, "urun/" + str(p[1]) + "_" + str(i), (i - 2) * 53, y + 24, 48)
		"yeni":
			Cizim.resim(ci, "kisi/" + p[1] + "_happy", -en / 2.0 + 42, y + 49, 84)
			var h = Cizim.satirlar(p[2], 16, en - 94).size() * 20.8
			Cizim.paragraf(ci, p[2], -en / 2.0 + 94, y + 49 - h / 2.0, 16, en - 94, Cizim.INK, 1.3, -1)
		"yazi_altin":
			_ciz_altin(ci, p, y, en)


## Başlık sığmazsa küçülmez, alt satıra geçer.
static func _baslik_satir(metin, en):
	var o = [""]
	for k in metin.split(" "):
		var deneme = k if o[-1] == "" else o[-1] + " " + k
		if o[-1] != "" and Cizim.gen(deneme, 24) > en:
			o.append(k)
		else:
			o[-1] = deneme
	return o


## Engeller sığmazsa alt satıra geçer. Her satır: [genişlik, adlar]
static func _engel_satir(adlar, en):
	var o = []
	for ad in adlar:
		var g = 33 + Cizim.gen(Dil.t("obs." + ad), 15, Cizim.baloo)
		if o.is_empty() or o[-1][0] + 12 + g > en:
			o.append([g, [ad]])
		else:
			o[-1][0] += 12 + g
			o[-1][1].append(ad)
	return o


## Sonu para ile biten yazı: ["yazi_altin", metin, sayı, "+" ya da ""]. Para son satıra sığmazsa alta iner.
static func _altin_satir(p, en):
	var g = 30 + Cizim.gen(p[3] + Dil.para(p[2]), 19)
	var l = Cizim.satirlar(p[1], 16, en)
	var bos = Cizim.kelime_gen(" ", 16, Cizim.ince)
	if l[-1].gen + bos + g > en:
		l.append({"gen": 0.0, "s": []})
	return [l, g, bos]


static func _ciz_altin(ci, p, y, en):
	var q = _altin_satir(p, en)
	var l = q[0]
	for i in range(l.size()):
		var son = i == l.size() - 1
		var x = -(l[i].gen + (q[1] + (q[2] if l[i].gen > 0 else 0.0) if son else 0.0)) / 2.0
		var sy = y + 20.8 * (i + 0.5) + (3 if son else 0)
		for k in l[i].s:
			Cizim.yazi(ci, k[0], x, sy, 16, Cizim.INK, -1, 0.0, Cizim.baloo if k[1] else Cizim.ince)
			x += k[2] + q[2]
		if son:
			Cizim.resim(ci, "simge/altin", x + 13, sy, 26)
			Cizim.yazi(ci, p[3] + Dil.para(p[2]), x + 30, sy, 19, Cizim.INK, -1)
