class_name Defter
extends Control
## Kombo defteri: bulunan kombolar çıraklarıyla ve kazancıyla, bulunmayanlar soru işaretiyle durur.
## Liste pencereye sığmadığı için kendi içinde kayar; başlık ve Tamam düğmesi yerinde kalır.
## Ölçüler prototipteki index.html (.book) ile aynıdır.

var bulunan = {}
var satirlar = []
var icerik = 0.0
var kay = 0.0
var hiz = 0.0
var tutuldu = false
var bas_y = 0.0
var son_y = 0.0
var son_an = 0.0
var sn = 0.0


## Kombonun ne kazandırdığı.
static func kazanc(k):
	return Dil.t("ui.bm", {"n": k.m}) if k.m > 0 else Dil.t("ui.bp", {"n": k.pt})


## o: oyun.gd
static func ac(o):
	var en = minf(440.0, o.yer.en - 28) - 36
	var d = Defter.new()
	d.bulunan = o.hazine.combos
	d.olc(en)
	var ust = Dil.t("ui.bookP", {"n": d.bulunan.size(), "t": Motor.COMBO.size()})
	var kalan = minf(640.0, o.yer.boy * 0.92) - 145.2 - Cizim.satirlar(ust, Gorunum.boy(16, 19), en).size() * Gorunum.boy(16, 19) * 1.3
	d.size = Vector2(en, minf(d.icerik, kalan))
	o.pencere_ac([["baslik", Dil.t("ui.book")], ["metin", ust, 2, 8], ["sahne", d, d.size.y, 8, 12], ["sira", ["kapat", Dil.t("ui.ok"), 1]]])
	o.pencere["sahne"] = d
	o.add_child(d)


func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	visible = false


func yerles(taban, y):
	position = taban * Vector2(-size.x / 2.0, y)
	scale = taban.get_scale()
	visible = true


## Her kombonun yazılarını satırlara böler. Bir sıradaki kutular en uzununun boyunu alır.
func olc(en):
	var w = (en - 14) / 3.0
	satirlar = []
	icerik = 0.0
	for i in range(0, Motor.COMBO.size(), 3):
		var kutular = []
		var h = 0.0
		for k in Motor.COMBO.slice(i, i + 3):
			var var_mi = bulunan.has(k.id)
			var alt = Dil.t("ui.unknown")
			if var_mi:
				alt = kazanc(k)
			elif k.city >= 0:
				alt = Dil.t("city." + Motor.CITY[k.city].id)
			var ad = KartParca.baslik_satirlari(Dil.t("combo." + k.id) if var_mi else "???", w - 12, Gorunum.boy(13, 15))
			var yazi = 18 + 38 + 2 + ad.size() * Gorunum.boy(14.3, 16.5) + 2 + Cizim.satirlar(alt, Gorunum.boy(12, 14.5), w - 12).size() * Gorunum.boy(12, 14.5) * 1.1
			kutular.append({"k": k, "var": var_mi, "ad": ad, "alt": alt})
			h = maxf(h, yazi)
		satirlar.append({"y": icerik, "h": h, "kutular": kutular, "w": w})
		icerik += h + 7
	icerik -= 7


# ---- kaydırma ----
func _sinirla(v):
	return clampf(v, 0.0, maxf(0.0, icerik - size.y))


func dokun(p):
	tutuldu = Rect2(position, size * scale).has_point(p)
	hiz = 0.0
	bas_y = p.y
	son_y = p.y
	son_an = sn


## Kaydırma başladıysa true verir.
func surukle(p):
	if not tutuldu or (absf(p.y - bas_y) < 6 and son_y == bas_y):
		return false
	var d = p.y - son_y
	kay = _sinirla(kay - d)
	hiz = d / maxf(0.008, sn - son_an) / 60.0
	son_y = p.y
	son_an = sn
	return true


func birak(_p):
	if sn - son_an > 0.06:
		hiz = 0.0
	tutuldu = false


func _process(d):
	sn += d
	if not tutuldu and absf(hiz) > 0:
		kay = _sinirla(kay - hiz * d * 60)
		hiz *= pow(0.94, d * 60)
		if absf(hiz) < 0.4:
			hiz = 0.0
	queue_redraw()


func _draw():
	Cizim.taban = Transform2D()
	for s in satirlar:
		var y = s.y - kay
		if y > size.y or y + s.h < 0:
			continue
		for i in range(s.kutular.size()):
			var q = s.kutular[i]
			var x = i * (s.w + 7)
			var m = x + s.w / 2.0
			Cizim.kutu(self, Rect2(x, y, s.w, s.h), Cizim.BEYAZ if q["var"] else Color("e9ddc3"), 13, 3)
			if q["var"]:
				var sehir = maxi(0, q.k.city)
				Cizim.resim(self, Cirak.resim(q.k.p[0], sehir), m - 19, y + 28, 38)
				Cizim.resim(self, Cirak.resim(q.k.p[1], sehir), m + 19, y + 28, 38)
			else:
				Cizim.yazi(self, "?", m - 16, y + 28, 24, Color("a8977a"))
				Cizim.yazi(self, "?", m + 16, y + 28, 24, Color("a8977a"))
			var ty = y + 49
			for l in q.ad:
				Cizim.yazi(self, l, m, ty + Gorunum.boy(7.15, 8.25), Cizim.sigan(l, Gorunum.boy(13, 15), s.w - 12), Cizim.INK)
				ty += Gorunum.boy(14.3, 16.5)
			Cizim.paragraf(self, q.alt, m, ty + 2, Gorunum.boy(12, 14.5), s.w - 12, Cizim.INK, 1.1)
