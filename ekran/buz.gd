class_name Buz
extends RefCounted
## Buz tutmuş kare. Prototipteki tek parça mavi cam ürünü örtüp seçilmez yapıyordu; burada zemin ürünün arkasında,
## ince kenar, sarkıtlar ve kırağı önündedir, ürünün üstü açık kalır. Arada üstünden ışık geçer, köşede bir parıltı yanar.
## Pencerelerdeki küçük simge hâlâ gorsel/engel/buz.png. x, y: karenin ortası, gen: buzun eni, o: büyüme.

const ZEMIN = Color(0.64, 0.87, 0.98, 0.85)
const KENAR = Color("4a9fcb")
## Işığın iki geçişi arası ve geçiş süresi.
const ARA = 3.4
const GECIS = 0.75
## Sarkıtlar: [yeri, yarı eni, boyu]
const SARKIT = [[-18.0, 5.0, 14.0], [-11.0, 4.0, 8.0], [-4.0, 4.0, 5.0], [4.0, 4.0, 4.5], [11.0, 4.0, 7.0], [18.0, 5.0, 11.0]]


static var hazir = {}


static func arka(ci, x, y, gen, o = 1.0):
	Cizim.donustur(ci, x, y, 0.0, o, o)
	Cizim.kutu(ci, Rect2(-gen / 2.0, -gen / 2.0, gen, gen), ZEMIN, gen * 0.2, 0)
	Cizim.duzelt(ci)


static func on(ci, x, y, gen, sn, o = 1.0):
	Cizim.donustur(ci, x, y, 0.0, o, o)
	var b = gen / 2.0
	var k = gen / 56.0
	# Işık tahtada köşeden köşeye dalga gibi ilerler: her kare komşusundan biraz sonra parlar.
	# Sakin efektlerde ne ışık geçer ne parıltı yanar.
	var an = INF if Gorunum.sakin else fposmod(sn - (x + y) / gen * 0.09, ARA)
	var u = an / GECIS
	if u < 1.0:
		var i = b - 3 * k
		var m = lerpf(-2.6, 2.6, u) * i
		_serit(ci, i, m, 13 * k, 0.5)
		_serit(ci, i, m + 17 * k, 4 * k, 0.4)
	var q = _kiragi(gen)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), q[0], q[1], q[2])
	Cizim.kutu(ci, Rect2(-b, -b, gen, gen), Color(1, 1, 1, 0), gen * 0.2, 3 * k, 0, KENAR)
	Cizim.kutu(ci, Rect2(-b, -b, gen, gen).grow(-3 * k), Color(1, 1, 1, 0), gen * 0.15, 2 * k, 0, Color(1, 1, 1, 0.8))
	# Işığın ardından sağ altta küçük parıltı
	var p = (an - 0.45) / 0.7
	if p > 0 and p < 1:
		_yildiz(ci, Vector2(b - 11 * k, b - 12 * k), 9 * k * sin(p * PI))
	Cizim.duzelt(ci)


## Sarkıtlar ve alt köşedeki kırağı: [üçgenler, noktalar, renkler]. Her boy için bir kez hazırlanır, tek seferde çizilir.
static func _kiragi(gen):
	if hazir.has(gen):
		return hazir[gen]
	var b = gen / 2.0
	var k = gen / 56.0
	var sekiller = []
	# Sarkıtlar iki yanda uzun, ortada kısa kalır ki ürünün üstü açık olsun.
	var ust = -b + 2.5 * k
	for q in SARKIT:
		var x0 = q[0] * k
		var w = q[1] * k
		sekiller.append([
			Vector2(x0 - w, ust), Vector2(x0 + w, ust), Vector2(x0 + w * 0.45, ust + q[2] * k * 0.55), Vector2(x0, ust + q[2] * k), Vector2(x0 - w * 0.45, ust + q[2] * k * 0.55),
		])
	var d = b - 3 * k
	sekiller.append([
		Vector2(-d, d - 15 * k), Vector2(-d + 4.5 * k, d - 8 * k), Vector2(-d + 7 * k, d - 7 * k), Vector2(-d + 8 * k, d - 4.5 * k),
		Vector2(-d + 15 * k, d), Vector2(-d + 4 * k, d - 1.5 * k), Vector2(-d + 1.5 * k, d - 4 * k),
	])
	var ucgen = PackedInt32Array()
	var nokta = PackedVector2Array()
	var renk = PackedColorArray()
	for n in sekiller:
		var bas = nokta.size()
		for i in Geometry2D.triangulate_polygon(PackedVector2Array(n)):
			ucgen.append(bas + i)
		for p in n:
			nokta.append(p)
			renk.append(Color(0.97, 0.99, 1.0, 0.93))
	hazir[gen] = [ucgen, nokta, renk]
	return hazir[gen]


## Kareyi çaprazlama kesen ışık şeridi. m: ortasının yeri (x + y), kalin: eni.
static func _serit(ci, i, m, kalin, saydam):
	var kare = PackedVector2Array([Vector2(-i, -i), Vector2(i, -i), Vector2(i, i), Vector2(-i, i)])
	var a = m - kalin
	var z = m + kalin
	var s = PackedVector2Array([Vector2(a + 3 * i, -3 * i), Vector2(z + 3 * i, -3 * i), Vector2(z - 3 * i, 3 * i), Vector2(a - 3 * i, 3 * i)])
	for n in Geometry2D.intersect_polygons(kare, s):
		ci.draw_colored_polygon(n, Color(1, 1, 1, saydam))


static func _yildiz(ci, m, r):
	if r < 0.5:
		return
	var n = PackedVector2Array()
	for i in range(8):
		n.append(m + Vector2.from_angle(i * PI / 4.0) * (r if i % 2 == 0 else r * 0.3))
	ci.draw_colored_polygon(n, Cizim.BEYAZ)
