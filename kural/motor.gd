class_name Motor
extends RefCounted
## Oyun kuralları. Ekrandan ve dilden bağımsızdır.
## Web prototipindeki engine.js'in karşılığıdır; test/esitlik.gd ikisinin aynı sonucu verdiğini denetler.
## Bir kare tek sayıdır: renk | özel << 4 | engel << 8 | can << 12
## renk 0-4 ürün, 9 sepet (her rengi toplar), 15 ürün yok (kasa, çürük).

const W = 6
const H = 7
const NC = 5
const Q = 6
const SATIR = 1
const SUTUN = 2
const BOMBA = 3
const SEPET = 4
const BUZ = 1
const KASA = 2
const ORTU = 3
const SINEK = 4
const CURUK = 5
const OBS = ["", "buz", "kasa", "ortu", "sinek", "curuk", "camur"]
const D4 = [[-1, 0], [1, 0], [0, -1], [0, 1]]

const CITY = [
	{"id": "istanbul", "rule": ""}, {"id": "marakes", "rule": "gunun"}, {"id": "meksiko", "rule": "dortlu"},
	{"id": "bangkok", "rule": "akinti"}, {"id": "tokyo", "rule": "acik"}, {"id": "provence", "rule": "ruzgar"},
]
## Ekip bir yolculuk (trip) boyunca bozulmaz; yeni yolculuğa CARRY çırak götürülür.
const SEMT = [
	{"city": 0, "need": 0, "trip": 0, "len": 9, "rules": ["yasak", "muhur", "erken"]},
	{"city": 0, "need": 18, "trip": 0, "len": 9, "rules": ["perde", "yasak", "muhur"]},
	{"city": 0, "need": 36, "trip": 0, "len": 9, "rules": ["erken", "zincir", "yasak"]},
	{"city": 1, "need": 53, "trip": 1, "len": 9, "rules": ["yasak", "perde", "muhur"]},
	{"city": 1, "need": 70, "trip": 1, "len": 9, "rules": ["muhur", "erken", "zincir"]},
	{"city": 2, "need": 87, "trip": 2, "len": 9, "rules": ["perde", "yasak", "erken"]},
	{"city": 2, "need": 104, "trip": 2, "len": 9, "rules": ["zincir", "muhur", "yasak"]},
	{"city": 3, "need": 121, "trip": 3, "len": 9, "rules": ["erken", "perde", "muhur"]},
	{"city": 3, "need": 138, "trip": 3, "len": 9, "rules": ["yasak", "zincir", "perde"]},
	{"city": 4, "need": 155, "trip": 4, "len": 9, "rules": ["muhur", "erken", "zincir"]},
	{"city": 5, "need": 172, "trip": 4, "len": 10, "rules": ["yasak", "perde", "muhur", "zincir"]},
]
const CARRY = 3
const LIVES = 3
const STAR = [1.0, 2.0, 3.5]
const MAX_BAG = 3
const MAX_USE = 2
const START_COIN = 100
const POWER = {
	"kepce": {"price": 40, "aim": true}, "eldiven": {"price": 50, "aim": true},
	"simit": {"price": 70, "aim": false, "moves": 3, "secs": 12}, "karpuz": {"price": 80, "aim": true},
}
const MORE = {"price": 100, "moves": 5, "secs": 20}
const CHARS = {
	"cemile": {"city": 0, "moves": 2}, "rifat": {"city": 0, "mult": 2}, "nur": {"city": 0, "active": true},
	"salma": {"city": 1, "bomb": 1}, "mateo": {"city": 2, "chain": 1}, "niran": {"city": 3, "gift": 2},
	"haru": {"city": 4, "last_x": 2}, "colette": {"city": 5, "lv_up": 1},
}
## Çırak rozetinin rengi: p puan, m çarpan, x katlama.
const KIND = {
	1: "m", 2: "m", 3: "m", 4: "m", 5: "m", 6: "p", 7: "m", 8: "p", 9: "m", 10: "x",
	11: "m", 12: "x", 13: "m", 14: "m", 15: "m", 16: "x", 17: "p", 18: "m", 19: "m", 20: "x",
	21: "m", 22: "x", 23: "p", 24: "m", 25: "m", 26: "p", 27: "m", 28: "m", 29: "m", 30: "m",
	31: "m", 32: "m", 33: "x", 34: "m", 35: "x", 36: "m", 37: "m", 38: "m", 39: "p", 40: "m",
}
const NJ = 40
## Gizli kombolar: city -1 her yerde, değilse yalnız o şehirde.
const COMBO = [
	{"id": "menemen", "p": [1, 3], "m": 3, "pt": 0, "city": 0}, {"id": "karniyarik", "p": [1, 4], "m": 3, "pt": 0, "city": 0},
	{"id": "meydansuyu", "p": [1, 5], "m": 3, "pt": 0, "city": 1}, {"id": "nanelicay", "p": [2, 3], "m": 3, "pt": 0, "city": 1},
	{"id": "guacamole", "p": [1, 3], "m": 3, "pt": 0, "city": 2}, {"id": "esquites", "p": [1, 2], "m": 3, "pt": 0, "city": 2},
	{"id": "mangolupirinc", "p": [2, 3], "m": 3, "pt": 0, "city": 3}, {"id": "meyvetabagi", "p": [1, 4], "m": 3, "pt": 0, "city": 3},
	{"id": "sonbahar", "p": [4, 5], "m": 3, "pt": 0, "city": 4}, {"id": "yaz", "p": [1, 5], "m": 3, "pt": 0, "city": 5},
	{"id": "recel", "p": [1, 4], "m": 3, "pt": 0, "city": 5}, {"id": "zincirleme", "p": [11, 12], "m": 4, "pt": 0, "city": -1},
	{"id": "toptan", "p": [9, 10], "m": 4, "pt": 0, "city": -1}, {"id": "vatandas", "p": [7, 40], "m": 3, "pt": 0, "city": -1},
	{"id": "sabahaksam", "p": [15, 16], "m": 4, "pt": 0, "city": -1}, {"id": "ustaeli", "p": [21, 22], "m": 5, "pt": 0, "city": -1},
	{"id": "temizlik", "p": [23, 24], "m": 4, "pt": 0, "city": -1}, {"id": "karagun", "p": [17, 32], "m": 0, "pt": 60, "city": -1},
	{"id": "tamkilo", "p": [6, 8], "m": 0, "pt": 60, "city": -1}, {"id": "yanki", "p": [14, 37], "m": 4, "pt": 0, "city": -1},
	{"id": "kahvemolasi", "p": [35, 39], "m": 4, "pt": 0, "city": -1}, {"id": "ciftalti", "p": [36, 28], "m": 4, "pt": 0, "city": -1},
	{"id": "gokdelen", "p": [13, 30], "m": 4, "pt": 0, "city": -1}, {"id": "mahalle", "p": [25, 26], "m": 4, "pt": 0, "city": -1},
	{"id": "inatlasma", "p": [34, 18], "m": 4, "pt": 0, "city": -1}, {"id": "asure", "p": [33, 38], "m": 4, "pt": 0, "city": -1},
	{"id": "dipnot", "p": [29, 31], "m": 4, "pt": 0, "city": -1},
]

## 0 ise gerçek rastgelelik. Test, prototiple aynı sayıları üretmek için tohum verir.
static var tohum = 0


static func rnd():
	if tohum == 0:
		return randf()
	tohum = (tohum * 16807) % 2147483647
	return tohum / 2147483647.0


static func ri(k):
	return mini(int(rnd() * k), k - 1)


# ---- kare ----
static func renk(v):
	return v & 15


static func ozel(v):
	return (v >> 4) & 7


static func engel(v):
	return (v >> 8) & 15


static func can(v):
	return (v >> 12) & 3


static func mk(c, s = 0, o = 0, h = 0):
	return c | (s << 4) | (o << 8) | (h << 12)


static func inb(y, x):
	return y >= 0 and x >= 0 and y < H and x < W


static func izgara(deger):
	var g = []
	for y in range(H):
		var r = []
		for x in range(W):
			r.append(deger)
		g.append(r)
	return g


## Eşleşebilen renk, yoksa -1.
static func kind(v):
	var o = engel(v)
	if renk(v) < NC and o != ORTU and o != SINEK:
		return renk(v)
	return -1


static func oz(s, ad):
	return CHARS[s.char].get(ad, 0)


# ---- eşleşme ----
## {"m": eşleşen kareler, "v": dikey eşleşenler}; eşleşme yoksa null.
static func matches(b):
	var m = izgara(false)
	var v = izgara(false)
	var var_mi = false
	for y in range(H):
		for x in range(W):
			var c = kind(b[y][x])
			if c < 0:
				continue
			if x + 2 < W and kind(b[y][x + 1]) == c and kind(b[y][x + 2]) == c:
				var_mi = true
				for k in range(3):
					m[y][x + k] = true
			if y + 2 < H and kind(b[y + 1][x]) == c and kind(b[y + 2][x]) == c:
				var_mi = true
				for k in range(3):
					m[y + k][x] = true
					v[y + k][x] = true
	if var_mi:
		return {"m": m, "v": v}
	return null


static func groups(b, hit):
	var seen = izgara(false)
	var out = []
	for y in range(H):
		for x in range(W):
			if not hit.m[y][x] or seen[y][x]:
				continue
			var color = renk(b[y][x])
			var cells = []
			var st = [[y, x]]
			var vert = false
			seen[y][x] = true
			while st.size() > 0:
				var q = st.pop_back()
				cells.append(q)
				vert = vert or hit.v[q[0]][q[1]]
				for d in D4:
					var e = q[0] + d[0]
					var f = q[1] + d[1]
					if inb(e, f) and hit.m[e][f] and not seen[e][f] and renk(b[e][f]) == color:
						seen[e][f] = true
						st.append([e, f])
			out.append({"color": color, "cells": cells, "vert": vert})
	return out


static func seri(cells, dy, dx):
	var s = {}
	for q in cells:
		s[q[0] * 100 + q[1]] = true
	var best = 0
	for q in cells:
		if q[0] - dy >= 0 and q[1] - dx >= 0 and s.has((q[0] - dy) * 100 + q[1] - dx):
			continue
		var k = 0
		while s.has((q[0] + dy * k) * 100 + q[1] + dx * k):
			k += 1
		best = maxi(best, k)
	return best


## 4'lü sıra süpürür, L ve T bomba olur, düz 5'li sepete dönüşür.
static func shape(cells):
	if cells.size() < 4:
		return 0
	var h = seri(cells, 0, 1)
	var v = seri(cells, 1, 0)
	if h >= 5 or v >= 5:
		return SEPET
	if h >= 3 and v >= 3:
		return BOMBA
	if h >= 4:
		return SATIR
	if v >= 4:
		return SUTUN
	return 0


static func area(y, x, r = 1):
	var o = []
	for a in range(y - r, y + r + 1):
		for c in range(x - r, x + r + 1):
			if inb(a, c):
				o.append([a, c])
	return o


static func reach(y, x, s):
	var o = []
	if s == SATIR:
		for k in range(W):
			o.append([y, k])
	elif s == SUTUN:
		for k in range(H):
			o.append([k, x])
	elif s == BOMBA:
		return area(y, x)
	return o


static func of_color(b, c):
	var o = []
	for y in range(H):
		for x in range(W):
			if renk(b[y][x]) == c:
				o.append([y, x])
	return o


static func fusable(a, b):
	if engel(a) or engel(b):
		return false
	if ozel(a) and ozel(b):
		return true
	return (ozel(a) == SEPET and renk(b) < NC) or (ozel(b) == SEPET and renk(a) < NC)


## İki özel ürün birleşirse ya da sepet bir ürünle değişirse ne olur. Birleşme yoksa null.
static func fuse(b, p, q):
	var a = b[p[0]][p[1]]
	var e = b[q[0]][q[1]]
	if not fusable(a, e):
		return null
	var s = ozel(a)
	var t = ozel(e)
	var y = q[0]
	var x = q[1]
	var all = []
	if s == SEPET and t == SEPET:
		for i in range(H):
			for k in range(W):
				all.append([i, k])
		return {"name": "bosalt", "cells": all, "turn": 0}
	if s == SEPET or t == SEPET:
		var o = e if s == SEPET else a
		return {"name": "firtina" if ozel(o) else "topla", "cells": of_color(b, renk(o)), "turn": ozel(o)}
	if s < BOMBA and t < BOMBA:
		all.append_array(reach(y, x, SATIR))
		all.append_array(reach(y, x, SUTUN))
		return {"name": "capraz", "cells": all, "turn": 0}
	if s == BOMBA and t == BOMBA:
		return {"name": "kocabomba", "cells": area(y, x, 2), "turn": 0}
	for i in range(-1, 2):
		for k in range(W):
			if inb(y + i, k):
				all.append([y + i, k])
		for k in range(H):
			if inb(k, x + i):
				all.append([k, x + i])
	return {"name": "devsupurge", "cells": all, "turn": 0}


# ---- çıraklar ----
static func dolu(s, c):
	return c >= 0 and c < W and s.slots[c] != null


static func near(s, c):
	return int(dolu(s, c - 1)) + int(dolu(s, c + 1))


static func full(s):
	var k = 0
	for q in s.slots:
		if q != null:
			k += 1
	return k


static func left(s):
	return int(floor(s.clock / 5.0)) if s.timed else s.moves


static func city(s):
	return CITY[SEMT[s.semt].city]


static func lv(s):
	return s.semt * 9 + s.day


static func level(s):
	return Leveller.LV[lv(s)]


static func target(s):
	return level(s).t


## Yan yana duran çıraklardan doğan gizli kombolar.
static func pairs(s):
	var o = []
	var ct = SEMT[s.semt].city
	for c in range(W - 1):
		var a = s.slots[c]
		var b = s.slots[c + 1]
		if a == null or b == null or s.sealed == c or s.sealed == c + 1:
			continue
		for k in COMBO:
			if k.city != -1 and k.city != ct:
				continue
			if (k.p[0] == a.id and k.p[1] == b.id) or (k.p[1] == a.id and k.p[0] == b.id):
				o.append({"id": k.id, "m": k.m, "pt": k.pt, "at": c})
				break
	return o


## Bir çırak tetiklenince ne ekler: [tür, değer]; tetiklenmezse [].
static func etki(s, x, c):
	var q = s.slots[c]
	var L = q.lv
	match q.id:
		1, 2, 3, 4, 5:
			return ["m", 2 * L] if x.color == q.id - 1 else []
		6:
			return ["p", 20 * L]
		7:
			return ["m", L]
		8:
			return ["p", 15 * L * x.in_col]
		9:
			return ["m", 3 * L] if x.adet >= 4 else []
		10:
			return ["x", 1 + L] if x.adet >= 5 else []
		11:
			return ["m", 2 * L] if x.step >= 2 else []
		12:
			return ["x", 1 + L] if x.step >= 3 else []
		13:
			return ["m", 3 * L] if x.vert else []
		15:
			return ["m", 4 * L] if x.first else []
		16:
			return ["x", 1 + 0.5 * L] if x.last else []
		17:
			q.grow += 3 * L
			return ["p", q.grow]
		18:
			s.heat[c] += 0.5 * L
			return ["m", s.heat[c]]
		19:
			return ["m", 4 * L] if near(s, c) == 0 else []
		20:
			return ["x", 1 + 0.5 * L] if c == 0 or c == W - 1 else []
		21:
			return ["m", 3 * L] if x.boom > 0 else []
		22:
			return ["x", 1 + 0.5 * L] if x.made > 0 else []
		23:
			return ["p", 30 * L * x.hits] if x.hits > 0 else []
		24:
			return ["m", 3 * L] if x.hits > 0 else []
		25:
			return ["m", 2 * L * near(s, c)] if near(s, c) > 0 else []
		26:
			return ["p", 10 * L * full(s)]
		27:
			return ["m", L * (W - full(s))] if full(s) < W else []
		28:
			return ["m", 4 * L] if x.many else []
		29:
			return ["m", 3 * L] if x.low else []
		30:
			return ["m", 4 * L] if x.high else []
		31:
			return ["m", L * mini(8, left(s))] if left(s) > 0 else []
		32:
			return ["m", L * mini(5, int(floor(s.purse / 100.0)))] if s.purse >= 100 else []
		33:
			return ["x", 1 + 0.5 * L] if x.kinds >= 3 else []
		34:
			return ["m", 3 * L] if s.prev.has(x.color) else []
		35:
			return ["x", 1 + L] if x.third else []
		36:
			return ["m", L * (1 + ri(6))]
		38:
			if x.step == 3:
				q.grow += L
			return ["m", q.grow] if q.grow > 0 else []
		39:
			var t = 0
			for z in s.slots:
				if z != null:
					t += z.lv
			return ["p", 8 * L * t]
		40:
			return ["m", 4 * L] if s.total >= target(s) else []
	return []


## Bir çırağı çalıştırır. owner: rozeti yanan sütun (Taklitçi ve Mıknatıs kendi sütununda yanar).
static func trigger(s, x, c, owner, out, dir = 0, depth = 0):
	if not dolu(s, c) or s.sealed == c:
		return
	var q = s.slots[c]
	if q.id == 14 or q.id == 37:
		var d = -1 if q.id == 14 else 1
		if (dir != 0 and dir != d) or depth > 4 or c + d < 0 or c + d >= W:
			return
		for i in range(q.lv):
			trigger(s, x, c + d, owner, out, d, depth + 1)
		return
	if KIND[q.id] == "x" and x.fired.has(owner):
		return
	var r = etki(s, x, c)
	if r.is_empty():
		return
	if r[0] == "x":
		x.fired[owner] = true
	out.append({"col": owner, "kind": r[0], "v": r[1], "p": 0, "m": 0})


static func is_last(s):
	return s.clock <= 8 if s.timed else s.moves == 0


# ---- hamle ----
static func _say(s, k, y, c, col):
	k.sold[col] = true
	if k.step == 1:
		k.first_sold.append(col)
	s.sold[col] += 1
	if s.mud[y][c]:
		s.mud[y][c] = 0
		s.got.camur += 1
		k.hits.append({"y": y, "x": c, "o": "camur", "gone": true, "v": 0})
		return 0
	if col == s.banned:
		return 0
	return 20 if col == s.star else 10


static func _hasar(s, k, y, c):
	if k.done[y][c]:
		return
	var b = s.board
	var v = b[y][c]
	var ob = engel(v)
	if ob == 0:
		return
	k.done[y][c] = true
	if ob == KASA and can(v) > 1:
		b[y][c] = mk(15, 0, KASA, 1)
		k.hits.append({"y": y, "x": c, "o": "kasa", "gone": false, "v": b[y][c]})
		return
	k.hits.append({"y": y, "x": c, "o": OBS[ob], "gone": true, "v": v & 0xff})
	if ob == KASA:
		k.mask[y][c] = true
		s.got.kasa += 1
		k.p += 50
	elif ob == CURUK:
		k.mask[y][c] = true
		k.rot = true
	else:
		b[y][c] = v & 0x7f


static func _patlat(s, k, y, c, list):
	var v = s.board[y][c]
	if k.mask[y][c]:
		return
	if engel(v):
		_hasar(s, k, y, c)
		return
	k.mask[y][c] = true
	if renk(v) < NC:
		list.append([y, c, renk(v)])
		k.p += _say(s, k, y, c, renk(v))
	if ozel(v):
		k.queue.append([y, c, ozel(v)])


static func _icinde(cells, q):
	for k in cells:
		if k[0] == q[0] and k[1] == q[1]:
			return true
	return false


static func _yer(s, k, g, sold_n, o):
	var uygun = []
	for q in g.cells:
		if k.mask[q[0]][q[1]] and not ozel(s.board[q[0]][q[1]]):
			uygun.append(q)
	if k.step == 1 and o.has("swap"):
		for q in [o.swap[1], o.swap[0]]:
			if _icinde(uygun, q):
				return q
	if uygun.is_empty():
		return null
	var i = sold_n >> 1
	return uygun[i] if i < uygun.size() else uygun[0]


## Hamleyi çözer ve ekranın sırayla oynatacağı adımları verir.
## o.swap: [a, b] kaydırılan iki kare (tahtada zaten değiştirilmiş olmalı). o.smash: bir güçle patlayan kareler. o.free: hamle sayılmaz.
## Her adım, düşme bittikten sonraki tahtanın, sıranın ve çamurun kopyasını taşır.
static func resolve(s, o = {}):
	var adim = []
	var b = s.board
	var ct = city(s).rule
	var pre = o.has("smash")
	var real = not pre and not o.get("free", false)
	var x = {
		"step": 0, "first": real and s.used == 0, "last": real and is_last(s), "third": real and s.used % 3 == 2,
		"fired": {}, "boom": 0, "made": 0, "hits": 0, "many": false, "kinds": 0,
		"color": 0, "adet": 0, "vert": false, "low": false, "high": false, "in_col": 0,
	}
	var k = {
		"p": 0, "m": 1.0 + oz(s, "mult"), "rot": false, "sold": {}, "first_sold": [], "step": 0,
		"mask": [], "done": [], "queue": [], "hits": [],
	}
	var after = false
	var hit = matches(b)
	var blast = null
	if not pre:
		for z in pairs(s):
			k.m += z.m
			k.p += z.pt
	if pre:
		blast = {"name": "guc", "cells": o.smash, "turn": 0, "own": [], "at": o.smash[0]}
	elif o.has("swap"):
		blast = fuse(b, o.swap[0], o.swap[1])
		if blast != null:
			blast["own"] = o.swap
			blast["at"] = o.swap[1]
	while (hit != null or blast != null) and x.step < 40:
		x.step += 1
		k.step = x.step
		if x.step > 1 and s.rule != "zincir":
			k.m += 1 + oz(s, "chain")
		var p0 = k.p
		var m0 = k.m
		k.mask = izgara(false)
		k.done = izgara(false)
		k.queue = []
		k.hits = []
		var blasts = []
		var made = []
		var evs = []
		var gs = groups(b, hit) if hit != null else []
		for g in gs:
			var e = {"color": g.color, "cells": g.cells, "vert": g.vert, "banned": g.color == s.banned, "base": 0, "trigs": [], "sold": []}
			for q in g.cells:
				var v = b[q[0]][q[1]]
				if engel(v) == BUZ:
					_hasar(s, k, q[0], q[1])
					continue
				k.mask[q[0]][q[1]] = true
				e.sold.append(q)
				e.base += _say(s, k, q[0], q[1], g.color)
				if ozel(v):
					k.queue.append([q[0], q[1], ozel(v)])
			var t = shape(g.cells)
			if t and not e.banned:
				var at = _yer(s, k, g, e.sold.size(), o)
				if at != null:
					made.append({"y": at[0], "x": at[1], "s": t, "color": g.color})
			evs.append(e)
		if blast != null:
			var list = []
			for q in blast.own:
				if ozel(b[q[0]][q[1]]) == SEPET:
					b[q[0]][q[1]] = 9
					k.mask[q[0]][q[1]] = true
				elif not blast.turn:
					b[q[0]][q[1]] = b[q[0]][q[1]] & 15
			if blast.turn:
				for q in blast.cells:
					var v = b[q[0]][q[1]]
					if not engel(v) and not ozel(v):
						var yeni = BOMBA if blast.turn == BOMBA else 1 + ri(2)
						b[q[0]][q[1]] = v | (yeni << 4)
			for q in blast.cells:
				_patlat(s, k, q[0], q[1], list)
			blasts.append({"y": blast.at[0], "x": blast.at[1], "s": 0, "name": blast.name, "cells": list, "turn": blast.turn})
			if not pre:
				k.m += 2
				x.boom += 1
		var boom = 0
		while k.queue.size() > 0:
			var q = k.queue.pop_front()
			var list = []
			var cells = reach(q[0], q[1], q[2])
			if q[2] == SEPET:
				var en = -1
				var col = 0
				for c in range(NC):
					var say = 0
					for z in of_color(b, c):
						if not k.mask[z[0]][z[1]]:
							say += 1
					if say > en:
						en = say
						col = c
				cells = of_color(b, col)
			for z in cells:
				_patlat(s, k, z[0], z[1], list)
			boom += 1
			k.m += 1
			blasts.append({"y": q[0], "x": q[1], "s": q[2], "name": "", "cells": list, "turn": 0})
		for e in evs:
			for q in e.sold:
				for d in D4:
					var a = q[0] + d[0]
					var c = q[1] + d[1]
					if inb(a, c) and not k.mask[a][c] and engel(b[a][c]) > BUZ:
						_hasar(s, k, a, c)
		x.boom += boom
		x.made = made.size()
		x.hits = k.hits.size()
		x.many = gs.size() > 1
		x.kinds = k.sold.size()
		for e in evs:
			k.p += e.base
			if e.banned or e.sold.is_empty():
				continue
			var inc = [0, 0, 0, 0, 0, 0]
			for q in e.sold:
				inc[q[1]] += 1
			x.color = e.color
			x.adet = e.cells.size()
			x.vert = e.vert
			x.low = false
			x.high = false
			for q in e.cells:
				if q[0] == H - 1:
					x.low = true
				if q[0] < 2:
					x.high = true
			for c in range(W):
				if inc[c]:
					x.in_col = inc[c]
					trigger(s, x, c, c, e.trigs)
			if ct == "dortlu" and e.cells.size() >= 4:
				e.trigs.append({"col": -1, "kind": "m", "v": 2, "p": 0, "m": 0})
			for t in e.trigs:
				if t.kind == "p":
					k.p += t.v
				elif t.kind == "m":
					k.m += t.v
				else:
					k.m *= t.v
				t.p = k.p
				t.m = k.m
		for q in made:
			k.mask[q.y][q.x] = false
			b[q.y][q.x] = mk(9 if q.s == SEPET else q.color, q.s)
		drop(s, k.mask)
		s.top = maxi(s.top, x.step)
		adim.append(_kopya(s, {
			"t": "zincir", "step": x.step, "smash": pre and x.step == 1, "groups": evs, "blasts": blasts, "hits": k.hits,
			"made": made, "mask": k.mask, "p0": p0, "m0": m0, "p": k.p, "m": k.m,
		}))
		x.boom = boom
		blast = null
		hit = matches(b)
		if hit == null and real and not after:
			after = true
			tail(s, k.rot, adim)
			hit = matches(b)
	if real and x.step == 0:
		tail(s, k.rot, adim)
	if real:
		s.prev = []
		for c in k.first_sold:
			if not s.prev.has(c):
				s.prev.append(c)
		var son = s.clock <= 10 if s.timed else s.moves <= 1
		if oz(s, "last_x") and son and k.p:
			k.m *= 2
			adim.append({"t": "bonus", "why": "haru", "p": k.p, "m": k.m})
		if ct == "acik" and x.third and k.p:
			k.m *= 2
			adim.append({"t": "bonus", "why": "acik", "p": k.p, "m": k.m})
	s.total += int(floor(k.p * k.m + 0.5))
	return adim


static func _kopya(s, e):
	e["board"] = s.board.duplicate(true)
	e["queue_after"] = s.queue.duplicate(true)
	e["mud"] = s.mud.duplicate(true)
	e["sold_after"] = s.sold.duplicate()
	e["got_after"] = s.got.duplicate()
	return e


static func duz(v):
	return renk(v) < NC and not ozel(v) and not engel(v)


static func _hepsi(b, tur):
	var o = []
	for y in range(H):
		for x in range(W):
			var v = b[y][x]
			if (tur == "duz" and duz(v)) or (tur == "sinek" and engel(v) == SINEK) or (tur == "curuk" and engel(v) == CURUK):
				o.append([y, x])
	return o


static func _komsu_duz(b, q):
	var o = []
	for d in D4:
		var a = q[0] + d[0]
		var c = q[1] + d[1]
		if inb(a, c) and duz(b[a][c]):
			o.append([a, c])
	return o


## Hamle bitince olanlar: sinek konar, çürük yayılır, Niran'ın teknesi gelir, akıntı ya da rüzgâr kayar.
static func tail(s, rot, adim):
	var b = s.board
	var ct = city(s).rule
	var flies = _hepsi(b, "sinek")
	if flies.size() > 0:
		var hops = []
		for f in flies:
			var to = _komsu_duz(b, f)
			if to.is_empty():
				continue
			var q = to[ri(to.size())]
			b[f[0]][f[1]] = b[f[0]][f[1]] & 0x7f
			b[q[0]][q[1]] = b[q[0]][q[1]] | (SINEK << 8)
			hops.append([f, q])
		if hops.size() > 0:
			adim.append(_kopya(s, {"t": "sinek", "hops": hops}))
	var bad = _hepsi(b, "curuk")
	if bad.size() > 0 and not rot and bad.size() < 12:
		var o = []
		for z in bad:
			o.append_array(_komsu_duz(b, z))
		if o.size() > 0:
			var q = o[ri(o.size())]
			b[q[0]][q[1]] = mk(15, 0, CURUK, 1)
			adim.append(_kopya(s, {"t": "curuk", "at": q}))
	var gift = oz(s, "gift")
	if gift and (s.used + 1) % gift == 0:
		var o = _hepsi(b, "duz")
		if o.size() > 0:
			var q = o[ri(o.size())]
			var tur = 1 + ri(2)
			b[q[0]][q[1]] = b[q[0]][q[1]] | (tur << 4)
			adim.append(_kopya(s, {"t": "hediye", "at": q, "s": tur}))
	if ct == "akinti":
		b[H - 1].push_front(b[H - 1].pop_back())
		adim.append(_kopya(s, {"t": "akinti"}))
	if ct == "ruzgar":
		s.queue.append(s.queue.pop_front())
		adim.append(_kopya(s, {"t": "ruzgar"}))


static func drop(s, m):
	for x in range(W):
		var w = H - 1
		for y in range(H - 1, -1, -1):
			if not m[y][x]:
				s.board[w][x] = s.board[y][x]
				w -= 1
		while w >= 0:
			s.board[w][x] = s.queue[x].pop_front()
			s.queue[x].append(ri(NC))
			w -= 1


static func swap(b, p, q):
	var t = b[p[0]][p[1]]
	b[p[0]][p[1]] = b[q[0]][q[1]]
	b[q[0]][q[1]] = t


static func can_move(v):
	return renk(v) != 15 and (engel(v) == 0 or engel(v) == SINEK)


static func moves(b):
	var out = []
	for y in range(H):
		for x in range(W):
			if not can_move(b[y][x]):
				continue
			for q in [[y, x + 1], [y + 1, x]]:
				if q[0] >= H or q[1] >= W or b[y][x] == b[q[0]][q[1]] or not can_move(b[q[0]][q[1]]):
					continue
				if fusable(b[y][x], b[q[0]][q[1]]):
					out.append([[y, x], q])
					continue
				swap(b, [y, x], q)
				if matches(b) != null:
					out.append([[y, x], q])
				swap(b, [y, x], q)
	return out


# ---- tahta kurma ----
static func _place(where, y, x):
	match where:
		"alt":
			return -y * 10 + absf(x - 2.5)
		"ust":
			return y * 10 + absf(x - 2.5)
		"orta":
			return sqrt((y - 3) * (y - 3) + (x - 2.5) * (x - 2.5))
		"yan":
			return -absf(x - 2.5) * 10 + absf(y - 3)
		"kose":
			return -absf(x - 2.5) - absf(y - 3)
		"dama":
			return (y + x) % 2 * 100 + sqrt((y - 3) * (y - 3) + (x - 2.5) * (x - 2.5))
		"sira":
			return absf(y - 3) * 10 + absf(x - 2.5)
	return rnd()


static func _kare(s, plan, y, x, keep):
	if keep:
		var v = s.board[y][x]
		return (v & ~15) | ri(NC) if renk(v) < NC else v
	var o = plan[y][x]
	if o == KASA:
		return mk(15, 0, KASA, 1)
	if o == 9:
		return mk(15, 0, KASA, 2)
	if o == CURUK:
		return mk(15, 0, CURUK, 1)
	return mk(ri(NC), 0, o, 1 if o else 0)


static func deal(s, keep = false):
	var plan = izgara(0)
	if not keep:
		s.mud = izgara(0)
		for t in level(s).get("o", []):
			var a = t.split(":")
			var camur = a[0] == "camur"
			var adet = int(a[2])
			var cells = []
			for y in range(H):
				for x in range(W):
					if (s.mud[y][x] if camur else plan[y][x]) == 0:
						var puan = _place(a[1], y, x)
						cells.append([puan + rnd() * 0.01, y, x])
			for i in range(mini(adet, cells.size())):
				var en = 0
				for j in range(1, cells.size()):
					if cells[j][0] < cells[en][0]:
						en = j
				var q = cells.pop_at(en)
				if camur:
					s.mud[q[1]][q[2]] = 1
				else:
					plan[q[1]][q[2]] = 9 if a[0] == "kilitli" else OBS.find(a[0])
	var b = []
	var i = 0
	while true:
		b = []
		for y in range(H):
			var r = []
			for x in range(W):
				r.append(_kare(s, plan, y, x, keep))
			b.append(r)
		i += 1
		if i >= 400:
			break
		if matches(b) == null and moves(b).size() >= (3 if i < 200 else 1):
			break
	s.board = b
	if keep:
		return
	s.queue = []
	for x in range(W):
		var r = []
		for k in range(Q):
			r.append(ri(NC))
		s.queue.append(r)
	if oz(s, "bomb"):
		var o = []
		for y in range(H):
			for x in range(W):
				if renk(b[y][x]) < NC and not engel(b[y][x]):
					o.append([y, x])
		var q = o[ri(o.size())]
		b[q[0]][q[1]] = b[q[0]][q[1]] | (BOMBA << 4)


# ---- hedefler ----
static func goal(s):
	var L = level(s)
	var g = L.get("g", "hasilat")
	if g == "siparis":
		var want = []
		for i in range(2 if L.get("two", 0) else 1):
			var c = s.wants[s.day][i]
			want.append({"c": c, "n": L.n, "got": mini(L.n, s.sold[c])})
		return {"k": g, "want": want, "n": 0, "got": 0}
	if g == "kasa":
		return {"k": g, "want": [], "n": s.plan.kasa, "got": s.got.kasa}
	if g == "temizlik":
		return {"k": g, "want": [], "n": s.plan.camur, "got": s.got.camur}
	return {"k": g, "want": [], "n": 0, "got": 0}


static func goal_ok(s):
	var g = goal(s)
	for w in g.want:
		if w.got < w.n:
			return false
	return g.got >= g.n


static func passed(s):
	return s.total >= target(s) and goal_ok(s)


static func over(s):
	return s.clock <= 0 if s.timed else s.moves < 1


static func is_boss(d):
	return d % 3 == 2 or d == 9


static func boss_no(d):
	return 3 if d == 9 else (d - 2) / 3


static func stars(s):
	var k = 0
	if passed(s):
		for z in STAR:
			if s.total >= target(s) * z:
				k += 1
	return k


# ---- level ve bölge ----
static func start_day(s):
	var L = level(s)
	var ek = oz(s, "moves")
	s.total = 0
	s.used = 0
	s.heat = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	s.power = bool(oz(s, "active"))
	s.banned = -1
	s.sealed = -1
	s.star = -1
	s.uses = MAX_USE
	s.more = true
	s.prev = []
	s.sold = [0, 0, 0, 0, 0]
	s.got = {"kasa": 0, "camur": 0}
	s.timed = L.get("g", "") == "sure"
	s.plan = {"kasa": 0, "camur": 0}
	for t in L.get("o", []):
		var a = t.split(":")
		var q = "kasa" if a[0] == "kilitli" else a[0]
		if s.plan.has(q):
			s.plan[q] += int(a[2])
	s.snap = copy(s.slots)
	s.moves = L.m + ek
	s.clock = float(L.n + 4 * ek) if s.timed else 0.0
	s.span = s.clock
	s.rule = ""
	var r = null
	if is_boss(s.day):
		r = s.rules[boss_no(s.day)]
		s.rule = r.id
	if s.rule == "yasak":
		s.banned = r.veg
	if s.rule == "erken":
		s.moves -= 1
		if s.timed:
			s.clock -= 5
	if s.rule == "muhur":
		var f = []
		for i in range(W):
			if s.slots[i] != null:
				f.append(i)
		if f.size() > 0:
			s.sealed = f[ri(f.size())]
	if city(s).rule == "gunun":
		s.star = s.stars[s.day]
	deal(s)


static func same(i):
	return i > 0 and SEMT[i].trip == SEMT[i - 1].trip


static func copy(t):
	return t.duplicate(true)


static func _sec(s, d, k):
	var yasak = -1
	if is_boss(d) and s.rules[boss_no(d)].id == "yasak":
		yasak = s.rules[boss_no(d)].veg
	var o = []
	while o.size() < k:
		var c = ri(NC)
		if c != yasak and not o.has(c):
			o.append(c)
	return o


## Pazarcı, varılan en ileri bölgenin şehrinde ya da daha önceki bir şehirdeyse seçilebilir.
static func pazarci_acik(kim, semt):
	return CHARS[kim].city <= SEMT[semt].city


# ---- harita ----
static func semt_of(n):
	return mini(SEMT.size() - 1, n / 9)


static func yildizlar(stars):
	var o = 0
	for n in stars:
		o += stars[n]
	return o


## Sıradaki bölgenin kapısı kapalı mı?
static func kapida(s, acik):
	return s.semt > acik


## "simdi", "gecti" ya da "kilitli". Önceki bölgeler, son leveli geçildiyse açıktır.
static func level_hali(s, stars, n):
	var i = semt_of(n)
	if n == lv(s):
		return "simdi"
	if i == s.semt:
		return "gecti" if n < lv(s) else "kilitli"
	return "gecti" if stars.get(i * 9 + SEMT[i].len - 1, 0) > 0 else "kilitli"


## Yıldızı en az olan geçilmiş level; hepsi 3 yıldızsa -1.
static func en_zayif(s, stars):
	var b = -1
	for n in range(Leveller.LV.size()):
		var k = stars.get(n, 0)
		if k < 3 and level_hali(s, stars, n) == "gecti" and (b < 0 or k < stars.get(b, 0)):
			b = n
	return b


## Level kartında yazanlar. Oynanan bölgede sipariş ve zabıta kuralı bellidir, ötekilerde ürün gizlidir.
static func level_bilgi(s, n):
	var i = semt_of(n)
	var d = n - i * 9
	var L = Leveller.LV[n]
	var burada = i == s.semt
	var r = null
	if is_boss(d):
		r = s.rules[boss_no(d)] if burada else {"id": SEMT[i].rules[boss_no(d)], "veg": -1}
	var tur = L.get("g", "hasilat")
	var ek = oz(s, "moves")
	var sureli = tur == "sure"
	var engel = []
	var say = {"kasa": 0, "camur": 0}
	for t in L.get("o", []):
		var a = t.split(":")
		if not engel.has(a[0]):
			engel.append(a[0])
		var q = "kasa" if a[0] == "kilitli" else a[0]
		if say.has(q):
			say[q] += int(a[2])
	return {
		"semt": i, "tur": tur, "hedef": L.t, "sureli": sureli, "engel": engel, "zabita": r,
		"hamle": L.n + 4 * ek if sureli else L.m + ek - (1 if r != null and r.id == "erken" else 0),
		"adet": say.kasa if tur == "kasa" else (say.camur if tur == "temizlik" else L.get("n", 0)),
		"istek": s.wants[d].slice(0, 2 if L.get("two", 0) else 1) if burada and tur == "siparis" else [],
	}


## Geçilmiş bir leveli yeniden oynamak için ayrı bir oyun kurar; süren oyun değişmez. ekipler: bölgeyi bitiren ekipler.
static func tekrar(s, n, ekipler):
	var i = semt_of(n)
	var kim = s.char
	var ekip = s.slots
	if i != s.semt:
		if ekipler.has(i):
			kim = ekipler[i].char
			ekip = ekipler[i].slots
		else:
			ekip = []
			for id in offer({"semt": i, "slots": []}):
				ekip.append({"id": id, "lv": 1, "grow": 0})
			ekip.append_array([null, null, null])
	var r = create(kim, i)
	r.day = n - i * 9
	r.picks = 0
	r["replay"] = true
	r.slots = copy(ekip)
	if i == s.semt:
		r.rules = copy(s.rules)
		r.wants = copy(s.wants)
		r.stars = copy(s.stars)
	start_day(r)
	r.live = true
	return r


## team: bölgeye girerken eldeki ekip. choose > 0 ise yeni yolculukta eski ekipten (from) o kadar çırak seçilecek.
static func create(chr, semt = 0, team = []):
	var rules = []
	for id in SEMT[semt].rules:
		rules.append({"id": id, "veg": ri(NC)})
	var s = {
		"char": chr, "semt": semt, "day": 0, "slots": [null, null, null, null, null, null], "best": 0, "picks": 0, "choose": 0,
		"from": [], "rules": rules, "lives": LIVES, "top": 0, "purse": 0, "live": false,
	}
	var n = 0
	for q in team:
		if q != null:
			n += 1
	if n == 0:
		s.picks = 5 if semt else 0
	elif same(semt) or n <= CARRY:
		s.slots = copy(team)
	else:
		s["from"] = copy(team)
		s.choose = CARRY
	s.start = copy(s.slots)
	s.wants = []
	for d in range(SEMT[semt].len):
		s.wants.append(_sec(s, d, 2))
	s.stars = []
	for d in range(SEMT[semt].len):
		s.stars.append(_sec(s, d, 1)[0])
	start_day(s)
	return s


static func carry(s, keep):
	for i in range(W):
		s.slots[i] = s["from"][i] if keep.has(i) else null
	s.start = copy(s.slots)
	s["from"] = []
	s.choose = 0


## Yanan level aynı çıraklarla yeniden başlar; o denemede büyüyenler geri alınır.
static func retry(s):
	s.slots = copy(s.snap)
	start_day(s)


# ---- çırak seçimi ----
## Çırağın o sütunda işe yarayıp yaramadığı: true, false ya da yeri fark etmiyorsa null.
static func fits(s, id, c):
	match id:
		19:
			return near(s, c) == 0
		25:
			return near(s, c) > 0
		20:
			return c == 0 or c == W - 1
		14:
			return dolu(s, c - 1)
		37:
			return dolu(s, c + 1)
	return null


## Bu çırak c sütununa konursa doğacak gizli kombonun adı, yoksa "".
static func sparks(s, id, c):
	var eski = {}
	var muhur = s.sealed
	s.sealed = -1
	for k in pairs(s):
		eski[k.id] = true
	var once = s.slots[c]
	s.slots[c] = {"id": id, "lv": 1, "grow": 0}
	var bulunan = ""
	for k in pairs(s):
		if not eski.has(k.id):
			bulunan = k.id
			break
	s.slots[c] = once
	s.sealed = muhur
	return bulunan


static func pool(semt):
	var engelsiz = true
	for i in range(semt * 9, semt * 9 + SEMT[semt].len):
		if Leveller.LV[i].has("o"):
			engelsiz = false
	var o = []
	for i in range(1, mini(NJ, 24 + 4 * semt) + 1):
		if not (engelsiz and (i == 23 or i == 24)):
			o.append(i)
	return o


static func offer(s):
	var all = pool(s.semt)
	var o = []
	if rnd() < 0.55:
		var own = []
		for q in s.slots:
			if q != null:
				own.append(q.id)
		var ct = SEMT[s.semt].city
		var mates = []
		for k in COMBO:
			if (k.city == -1 or k.city == ct) and own.has(k.p[0]) != own.has(k.p[1]):
				for i in k.p:
					if not own.has(i) and all.has(i):
						mates.append(i)
		var c = own
		if rnd() < 0.5 and mates.size() > 0:
			c = mates
		if c.size() > 0:
			o.append(c[ri(c.size())])
	while o.size() < 3:
		var k = all[ri(all.size())]
		if not o.has(k):
			o.append(k)
	for i in range(2, 0, -1):
		var j = ri(i + 1)
		var t = o[i]
		o[i] = o[j]
		o[j] = t
	return o


static func place(s, id, c):
	for q in s.slots:
		if q != null and q.id == id:
			q.lv += 1
			return
	s.slots[c] = {"id": id, "lv": 1 + oz(s, "lv_up"), "grow": 0}
