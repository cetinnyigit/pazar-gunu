class_name Efekt
extends RefCounted
## Parçacıklar, uçan yazılar, kombo sözü. Sayılar prototipteki fx.js ile aynıdır; oradaki kare başına değerler 60 kareye göredir.

static var parca = []
static var ucan = []
static var soz = null
static var isinlar = []
## Telefon yetişemezse kendiliğinden azalır: 0 tam, 1 yarım, 2 az.
static var hafif = 0
static var yavas = 0.0

const RENK = {2: "ffffff", 3: "ffe04a", 4: "ff9d2e", 5: "ff6b6b", 6: "c99bff", 7: "5ff0d0"}
const BOY = {2: 44, 3: 50, 4: 58, 5: 64, 6: 70, 7: 76}


static func kademe(n):
	return clampi(n, 0, 7)


static func ara(a, b):
	return a + randf() * (b - a)


static func az(n):
	return int(ceil(n * [1.0, 0.5, 0.25][hafif]))


static func koy(o):
	if Gorunum.sakin or parca.size() >= [420, 200, 90][hafif]:
		return
	var p = {"k": "nokta", "l": 1.0, "dl": 0.019, "g": 0.3, "r": 4.0, "a": 0.0, "va": 0.0, "vx": 0.0, "vy": 0.0, "q": 0.0, "c": "ffffff"}
	for k in o:
		p[k] = o[k]
	p.c = Color(p.c)
	parca.append(p)


static func patlat(x, y, renkler, n, guc = 1.0):
	for i in range(az(n)):
		var a = ara(0, TAU)
		var v = ara(1.5, 6) * guc
		koy({"x": x, "y": y, "vx": cos(a) * v, "vy": sin(a) * v - 2.2 * guc, "r": ara(2, 6), "c": renkler[i % renkler.size()]})


static func halka(x, y, renk, r = 60.0):
	koy({"k": "halka", "x": x, "y": y, "g": 0.0, "r": r, "c": renk, "dl": 0.045})


static func konfeti(w, n):
	var c = ["ffcf33", "ff5d73", "35c4d8", "63bf3a", "b07af0", "ffffff"]
	for i in range(az(n)):
		koy({"k": "konfeti", "x": ara(0, w), "y": -10 - ara(0, 160), "vx": ara(-1.5, 1.5), "vy": ara(2, 6), "g": 0.05, "r": ara(5, 9), "a": ara(0, 6), "va": ara(-0.25, 0.25), "dl": 0.0062, "c": c[i % 6]})


static func yagmur(w, n):
	for i in range(az(n)):
		koy({"k": "urun", "i": i % 5, "x": ara(0, w), "y": -40 - ara(0, 320), "vx": ara(-1, 1), "vy": ara(4, 8), "g": 0.16, "r": ara(15, 26), "a": ara(0, 6), "va": ara(-0.12, 0.12), "dl": 0.0066})


## Bir yerden ötekine kavis çizerek giden ışık topu.
static func top(x, y, tx, ty, renk, gecikme = 0.0):
	koy({"k": "top", "x": x, "y": y, "sx": x, "sy": y, "tx": tx, "ty": ty, "bx": (x + tx) / 2.0 + ara(-70, 70), "by": minf(y, ty) + ara(-20, 60), "q": -gecikme, "r": 5.0, "c": renk})


static func paralar(x, y, tx, ty, n):
	for i in range(n):
		koy({"k": "top", "para": true, "x": x, "y": y, "sx": x, "sy": y, "tx": tx, "ty": ty, "bx": x + ara(-110, 110), "by": y + ara(-120, 40), "q": -i * 0.07, "r": 13.0})


static func fisek(w, h):
	var x = ara(w * 0.15, w * 0.85)
	var y = ara(h * 0.12, h * 0.5)
	var c = ["ffcf33", "ff5d73", "5ff0d0", "c99bff"][randi() % 4]
	halka(x, y, c, 90.0)
	var m = az(34)
	for i in range(m):
		var a = i / float(m) * TAU
		var v = ara(4, 7.5)
		koy({"x": x, "y": y, "vx": cos(a) * v, "vy": sin(a) * v, "g": 0.1, "r": ara(2.5, 5), "c": c if i % 3 else "ffffff", "dl": 0.014})


## Uçan yazı. tur: "" küçük, "buyuk", "uzun" (büyük ve daha uzun kalan).
static func yaz(x, y, metin, tur = "", renk = "", en = 390.0):
	var buyuk = tur != ""
	var boy = minf(40.0, en * 1.28 / maxi(1, len(metin))) if buyuk else Gorunum.boy(21, 25)
	if renk == "":
		renk = "ffcf33" if buyuk else "ffffff"
	var sure = 2.0 if tur == "uzun" else (1.7 if buyuk else 1.15)
	if Gorunum.sakin:
		sure = 1.4
	ucan.append({"x": x, "y": y, "m": metin, "boy": boy, "t": 0.0, "sure": sure, "c": Color(renk), "k": 9.0 if buyuk else 5.0})


## Kombo sözü: ekranda uzun kalır, sonraki söz gelirse yerini ona bırakır.
static func soyle(metin, renk, boy, alt = "", isik = false, sure = 0.9, en = 390.0):
	var uzun = 1
	for k in metin.split(" "):
		uzun = maxi(uzun, len(k))
	soz = {"m": metin, "c": Color(renk), "boy": minf(boy, en / (uzun * 0.82)), "alt": alt, "isik": isik and hafif < 2, "t": 0.0, "sure": sure}


static func isin(r, yatay):
	if Gorunum.sakin:
		return
	isinlar.append({"r": r, "yatay": yatay, "t": 0.0})


static func temizle():
	parca = []
	ucan = []
	soz = null
	isinlar = []


static func ilerle(d):
	if d > 0.026 and d < 0.4:
		yavas += 1
		if yavas > 24 and hafif < 2:
			hafif += 1
			yavas = 0.0
	else:
		yavas = maxf(0.0, yavas - 0.25)
	var f = minf(3.0, d * 60)
	var kalan = []
	for b in parca:
		if b.k == "top":
			b.q += 0.036 * f
			if b.q >= 1:
				continue
			if b.q > 0:
				var q = b.q * b.q * (3 - 2 * b.q)
				var u = 1 - q
				b.x = u * u * b.sx + 2 * u * q * b.bx + q * q * b.tx
				b.y = u * u * b.sy + 2 * u * q * b.by + q * q * b.ty
			kalan.append(b)
			continue
		b.l -= b.dl * f
		b.x += b.vx * f
		b.y += b.vy * f
		b.vy += b.g * f
		b.a += b.va * f
		if b.l > 0:
			kalan.append(b)
	parca = kalan
	ucan = _yasat(ucan, d)
	isinlar = _yasat2(isinlar, d, 0.6)
	if soz != null:
		soz.t += d
		if soz.t > soz.sure:
			soz = null


static func _yasat(l, d):
	var o = []
	for b in l:
		b.t += d
		if b.t < b.sure:
			o.append(b)
	return o


static func _yasat2(l, d, sure):
	var o = []
	for b in l:
		b.t += d
		if b.t < sure:
			o.append(b)
	return o


static func ciz_isinlar(ci):
	for b in isinlar:
		var u = b.t / 0.6
		var ac = clampf(u / 0.35, 0.05, 1.0)
		var ince = 1.0 if u < 0.35 else lerpf(1.0, 0.1, (u - 0.35) / 0.65)
		var s = 1.0 if u < 0.35 else 1.0 - (u - 0.35) / 0.65
		var m = b.r.get_center()
		var w = b.r.size.x * (ac if b.yatay else ince)
		var h = b.r.size.y * (ince if b.yatay else ac)
		for k in [[1.0, "fff096", 0.45], [0.62, "fff096", 0.7], [0.28, "ffffff", 1.0]]:
			var kw = w if b.yatay else w * k[0]
			var kh = h * k[0] if b.yatay else h
			var c = Color(k[1])
			ci.draw_rect(Rect2(m.x - kw / 2.0, m.y - kh / 2.0, kw, kh), Color(c.r, c.g, c.b, k[2] * s))


static func ciz_parca(ci, sehir):
	for b in parca:
		if b.q < 0:
			continue
		var s = minf(1.0, b.l * 2.4)
		var c = Color(b.c.r, b.c.g, b.c.b, s)
		match b.k:
			"halka":
				ci.draw_arc(Vector2(b.x, b.y), b.r * (1.15 - b.l), 0, TAU, 40, c, maxf(0.5, 9 * b.l), true)
			"konfeti":
				Cizim.donustur(ci, b.x, b.y, b.a, 1.0, maxf(0.05, absf(cos(b.a * 2))))
				ci.draw_rect(Rect2(-b.r / 2.0, -b.r / 3.0, b.r, b.r * 0.66), c)
				Cizim.duzelt(ci)
			"urun":
				Cizim.resim(ci, "urun/" + str(sehir) + "_" + str(b.i), b.x, b.y, b.r * 2, 1.0, b.a, s)
			"top":
				if b.has("para"):
					Cizim.resim(ci, "simge/altin", b.x, b.y, b.r * 2)
				else:
					ci.draw_circle(Vector2(b.x, b.y), b.r * 2, Color(c.r, c.g, c.b, 0.35))
					ci.draw_circle(Vector2(b.x, b.y), b.r, c)
			_:
				ci.draw_circle(Vector2(b.x, b.y), b.r * (0.4 + 0.6 * b.l), c)


static func ciz_ucan(ci):
	for b in ucan:
		var u = b.t / b.sure
		var o = 1.0
		var dy = 0.0
		var s = 1.0
		if Gorunum.sakin:
			# Yerinde durur, sonunda solar.
			s = clampf((1.0 - u) / 0.25, 0.0, 1.0)
		elif u < 0.25:
			o = lerpf(0.5, 1.2, Cizim.egri([0, 0, 0.58, 1], u / 0.25))
			dy = lerpf(0.3, -0.1, u / 0.25)
		else:
			var q = (u - 0.25) / 0.75
			o = lerpf(1.2, 1.0, q)
			dy = lerpf(-0.1, -1.4, Cizim.egri([0, 0, 0.58, 1], q))
		if u > 0.7 and not Gorunum.sakin:
			s = 1.0 - (u - 0.7) / 0.3
		Cizim.donustur(ci, b.x, b.y + dy * b.boy, 0.0, o, o)
		Cizim.yazi(ci, b.m, 0, 0, b.boy, Color(b.c.r, b.c.g, b.c.b, s), 0, b.k)
		Cizim.duzelt(ci)


## Harfler sırayla zıplayarak gelir.
static func ciz_soz(ci, x, y, zaman):
	if soz == null:
		return
	if soz.isik and Gorunum.sakin:
		Cizim.resim(ci, "ekran/isin", x, y, 560, 1.0, 0.0, 0.35, soz.c)
	elif soz.isik:
		var o = lerpf(0.2, 1.0, clampf(soz.t / 0.3, 0.0, 1.0))
		Cizim.resim(ci, "ekran/isin", x, y, 560, o, zaman * TAU / 6.0, clampf(soz.t / 0.3, 0.0, 1.0), soz.c)
	var k = soz.m.split(" ")
	var satir = []
	var bu = ""
	for i in range(k.size()):
		var dene = k[i] if bu == "" else bu + " " + k[i]
		if bu != "" and Cizim.gen(dene, soz.boy) > 366:
			satir.append(bu)
			bu = k[i]
		else:
			bu = dene
	satir.append(bu)
	var alt = 36.0 if soz.alt != "" else 0.0
	var top_y = y - (satir.size() * soz.boy + alt) / 2.0
	var kontur = soz.boy * 0.24
	for katman in [0, 1]:
		var n = 0
		for i in range(satir.size()):
			var cy = top_y + soz.boy * (i + 0.5)
			var px = -Cizim.gen(satir[i], soz.boy) / 2.0
			for h in range(len(satir[i])):
				var harf = satir[i][h]
				var g = Cizim.gen(satir[i].substr(0, h + 1), soz.boy) - Cizim.gen(satir[i].substr(0, h), soz.boy)
				var q = Cizim.egri([0.2, 1.9, 0.4, 1], 1.0 if Gorunum.sakin else clampf((soz.t - n * 0.022) / 0.42, 0.0, 1.0))
				n += 1
				if harf != " " and q > 0.01:
					var ex = px + g / 2.0
					var aci = -0.07
					Cizim.donustur(ci, x + ex * cos(aci), cy + ex * sin(aci) + soz.boy * 0.5 * (1 - q), aci - 0.436 * (1 - q), q, q)
					if katman == 0:
						Cizim.yazi(ci, harf, 0, soz.boy * 0.1, soz.boy, Cizim.INK, 0, kontur)
						Cizim.yazi(ci, harf, 0, 0, soz.boy, Cizim.INK, 0, kontur)
					else:
						Cizim.yazi(ci, harf, 0, 0, soz.boy, soz.c)
				px += g
	Cizim.duzelt(ci)
	if soz.alt != "":
		var gy = top_y + satir.size() * soz.boy + 8 + 14
		var en = Cizim.gen(soz.alt, 20) + 24
		Cizim.kutu(ci, Rect2(x - en / 2.0, gy - 14, en, 28), Cizim.INK, 10, 0)
		Cizim.yazi(ci, soz.alt, x, gy, 20, Cizim.BEYAZ)
