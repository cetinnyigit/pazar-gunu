class_name Cizim
extends RefCounted
## Bütün ekranların ortak çizim araçları: resim, kutu, yazı. Ölçüler prototipteki piksel ölçüleriyle aynıdır (390 birim genişlik).
## ci: çizimi yapan CanvasItem. Bu fonksiyonlar yalnız onun _draw anında çağrılır.

static var INK = Color("2b1a2f")
static var KAGIT = Color("fff8e6")
static var SARI = Color("ffcf33")
static var KIRMIZI = Color("e0301e")
static var MAVI = Color("2563c9")
static var MOR = Color("7a2fc0")
static var YESIL = Color("3da32d")
static var BEYAZ = Color("ffffff")

## Yazı çerçevesinin kalınlık katsayısı. Çerçeveler prototipten ince ya da kalın görünürse yalnız bu sayı değişir.
const KONTUR = 2.0

static var resimler = {}
static var kutular = {}
static var titan = null
static var baloo = null
static var ince = null
## Titan One yazının dikey ortası, boyuna oranla. Yedek yazı tipi bağlanınca Godot ölçüyü büyüttüğü için önceden alınır.
static var titan_orta = 0.0
static var renkler = []
## Sarsıntı ve büyüme gibi, çizilen her şeye uygulanan ortak dönüşüm.
static var taban = Transform2D()


static func kur():
	titan = load("res://font/TitanOne.ttf")
	baloo = load("res://font/Baloo2-Bold.ttf")
	ince = load("res://font/Baloo2-Medium.ttf")
	titan.fallbacks = []
	titan_orta = (titan.get_ascent(100) - titan.get_descent(100)) / 200.0
	titan.fallbacks = [baloo]
	renkler = JSON.parse_string(FileAccess.get_file_as_string("res://veri/renkler.json"))


static func urun_adi(sehir, i):
	return renkler[sehir][i]["ad"]


## Ürünün parçacık renkleri.
static func su(sehir, i):
	return renkler[sehir][i]["su"]


static func doku(ad):
	if not resimler.has(ad):
		resimler[ad] = load("res://gorsel/" + ad + (".jpg" if ad == "sahne" or ad == "giris/zemin" else ".png"))
	return resimler[ad]


# ---- dönüşüm ----
static func donustur(ci, x, y, aci = 0.0, ox = 1.0, oy = 1.0):
	ci.draw_set_transform_matrix(taban * Transform2D(aci, Vector2(ox, oy), 0.0, Vector2(x, y)))


static func duzelt(ci):
	ci.draw_set_transform_matrix(taban)


# ---- resim ----
## Resmi ortası (x, y) olacak şekilde gen genişliğinde çizer.
static func resim(ci, ad, x, y, gen, olcek = 1.0, aci = 0.0, saydam = 1.0, ton = null):
	var d = doku(ad)
	var yuk = gen * d.get_height() / float(d.get_width())
	var renk = ton if ton != null else BEYAZ
	renk = Color(renk.r, renk.g, renk.b, renk.a * saydam)
	if olcek == 1.0 and aci == 0.0:
		ci.draw_texture_rect(d, Rect2(x - gen / 2.0, y - yuk / 2.0, gen, yuk), false, renk)
		return
	if olcek <= 0.001:
		return
	donustur(ci, x, y, aci, olcek, olcek)
	ci.draw_texture_rect(d, Rect2(-gen / 2.0, -yuk / 2.0, gen, yuk), false, renk)
	duzelt(ci)


## Resmi, önceden kurulmuş dönüşümün içinde çizer.
static func resim_yerel(ci, ad, x, y, gen):
	var d = doku(ad)
	var yuk = gen * d.get_height() / float(d.get_width())
	ci.draw_texture_rect(d, Rect2(x - gen / 2.0, y - yuk / 2.0, gen, yuk), false)


# ---- kutu ----
static func _stil(renk, yaricap, kenar, kenar_renk, alt_yari):
	var ad = renk.to_html() + "/" + str(yaricap) + "/" + str(kenar) + "/" + kenar_renk.to_html() + "/" + str(alt_yari)
	if kutular.has(ad):
		return kutular[ad]
	var s = StyleBoxFlat.new()
	s.bg_color = renk
	s.draw_center = renk.a > 0
	s.border_color = kenar_renk
	s.set_border_width_all(int(kenar))
	s.corner_radius_top_left = int(yaricap)
	s.corner_radius_top_right = int(yaricap)
	s.corner_radius_bottom_left = int(alt_yari)
	s.corner_radius_bottom_right = int(alt_yari)
	kutular[ad] = s
	return s


## Yuvarlak köşeli kutu. golge: altındaki koyu kalınlık.
static func kutu(ci, r, renk, yaricap, kenar = 3, golge = 0, kenar_renk = null, alt_yari = -1):
	var k = kenar_renk if kenar_renk != null else INK
	var alt = yaricap if alt_yari < 0 else alt_yari
	if golge > 0:
		ci.draw_style_box(_stil(k, yaricap, 0, k, alt), Rect2(r.position.x, r.position.y + golge, r.size.x, r.size.y))
	ci.draw_style_box(_stil(renk, yaricap, kenar, k, alt), r)


## Yukarıdan aşağı renk geçişli yuvarlak kutu; kenarı ayrıca kutu() ile çizilir.
static func gecis(ci, r, ust, alt, yari_ust, yari_alt = -1.0):
	var a = yari_ust
	var b = yari_ust if yari_alt < 0 else yari_alt
	var n = PackedVector2Array()
	var c = PackedColorArray()
	var x0 = r.position.x
	var y0 = r.position.y
	var x1 = x0 + r.size.x
	var y1 = y0 + r.size.y
	for kose in [[x0 + a, y0 + a, a, PI], [x1 - a, y0 + a, a, PI * 1.5], [x1 - b, y1 - b, b, 0.0], [x0 + b, y1 - b, b, PI * 0.5]]:
		var adim = 1 if kose[2] < 0.5 else 8
		for i in range(adim):
			var u = kose[3] + PI * 0.5 * i / maxi(1, adim - 1)
			var px = kose[0] + cos(u) * kose[2]
			var py = kose[1] + sin(u) * kose[2]
			n.append(Vector2(px, py))
			c.append(ust.lerp(alt, clampf((py - y0) / r.size.y, 0.0, 1.0)))
	# Dışbükey olduğu için yelpaze gibi üçgenlenir; draw_polygon üst üste gelen köşelerde hata verebiliyor.
	var ucgen = PackedInt32Array()
	for i in range(1, n.size() - 1):
		ucgen.append(0)
		ucgen.append(i)
		ucgen.append(i + 1)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), ucgen, n, c)


# ---- yazı ----
static func gen(metin, boy, font = null):
	var f = font if font != null else titan
	return f.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(boy))).x


## Kelime genişliği. Godot genişliği yukarı yuvarlar; satırda birikmesin diye 8 kat büyük ölçülüp bölünür.
static func kelime_gen(metin, boy, font):
	return gen(metin, int(round(boy)) * 8, font) / 8.0


## Sığana kadar küçültür, bulduğu boyu verir.
static func sigan(metin, boy, en, font = null):
	var b = boy
	while b > 8 and gen(metin, b, font) > en:
		b -= 1
	return b


## hiza: 0 ortalı, -1 x'ten sağa, 1 x'e kadar. (x, y) yazının dikey ortasıdır. kontur: çerçevenin toplam kalınlığı.
static func yazi(ci, metin, x, y, boy, renk, hiza = 0, kontur = 0.0, font = null, kontur_renk = null):
	var f = font if font != null else titan
	var b = int(round(boy))
	var g = f.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x
	var sol = x - g / 2.0
	if hiza < 0:
		sol = x
	elif hiza > 0:
		sol = x - g
	var orta = titan_orta * b if f == titan else (f.get_ascent(b) - f.get_descent(b)) / 2.0
	var p = Vector2(sol, y + orta)
	if kontur > 0:
		var k = kontur_renk if kontur_renk != null else Color(INK.r, INK.g, INK.b, renk.a)
		ci.draw_string_outline(f, p, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, b, int(round(kontur * KONTUR)), k)
	ci.draw_string(f, p, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, b, renk)
	return g


## <b> ve <br> içeren metni satırlara böler. Her satır: {"gen": genişlik, "s": [[kelime, kalın mı, genişlik], ...]}
static func satirlar(metin, boy, en):
	var bos = kelime_gen(" ", boy, ince)
	var out = []
	var kalin = false
	for parca in metin.replace("<br>", "\n").split("\n"):
		var satir = {"gen": 0.0, "s": []}
		for ham in parca.split(" "):
			var ac = ham.contains("<b>")
			var kapa = ham.contains("</b>")
			var k = ham.replace("<b>", "").replace("</b>", "")
			if ac:
				kalin = true
			if k != "":
				var g = kelime_gen(k, boy, baloo if kalin else ince)
				if satir.s.size() > 0 and satir.gen + bos + g > en:
					out.append(satir)
					satir = {"gen": 0.0, "s": []}
				satir.gen += g + (bos if satir.s.size() > 0 else 0.0)
				satir.s.append([k, kalin, g])
			if kapa:
				kalin = false
		out.append(satir)
	return out


## Ortalı, satırlara bölünen yazı. Kapladığı yüksekliği verir.
static func paragraf(ci, metin, x, y, boy, en, renk, satir_boyu = 1.3, hiza = 0):
	var bos = kelime_gen(" ", boy, ince)
	var h = boy * satir_boyu
	var l = satirlar(metin, boy, en)
	for i in range(l.size()):
		var px = x - l[i].gen / 2.0 if hiza == 0 else x
		for k in l[i].s:
			yazi(ci, k[0], px, y + h * (i + 0.5), boy, renk, -1, 0.0, baloo if k[1] else ince)
			px += k[2] + bos
	return h * l.size()


## Altın sarısı düğme. basili: parmak üstünde. saydam 1'den küçükse kullanılamıyor demektir, rengi solar.
static func dugme(ci, r, metin, boy, renk = null, basili = false, saydam = 1.0, altin = -1):
	var z = renk if renk != null else SARI
	var dy = 4 if basili else 0
	var a = Rect2(r.position.x, r.position.y + dy, r.size.x, r.size.y)
	var ink = KAGIT.lerp(INK, saydam)
	kutu(ci, a, KAGIT.lerp(z, saydam), 16, 3, 1 if basili else 5, ink)
	var m = a.get_center()
	if altin < 0:
		yazi(ci, metin, m.x, m.y, sigan(metin, boy, r.size.x - 14), ink)
		return
	var g = gen(metin, boy)
	var f = Dil.para(altin)
	var top = g + 6 + 26 + 4 + gen(f, boy)
	var x0 = m.x - top / 2.0
	yazi(ci, metin, x0, m.y, boy, ink, -1)
	resim(ci, "simge/altin", x0 + g + 19, m.y, 26)
	yazi(ci, f, x0 + g + 36, m.y, boy, ink, -1)


## Çırak rozetindeki küçük etiket: p mavi, m kırmızı, x mor.
static func etiket(ci, metin, tur, x, y, boy = 13, susuyor = false):
	var renk = {"p": MAVI, "m": KIRMIZI, "x": MOR}[tur]
	if susuyor:
		renk = Color("6d6474")
	else:
		boy = Gorunum.boy(boy, 15)
	var h = 21.0 if susuyor else boy + 8
	var ok = metin == "<" or metin == ">"
	var g = maxf(31.0, (12.0 if ok else gen(metin, boy)) + 16)
	kutu(ci, Rect2(x - g / 2.0, y - h / 2.0, g, h), renk, 9, 2)
	if ok:
		var yon = -1 if metin == "<" else 1
		ci.draw_line(Vector2(x - 5 * yon, y), Vector2(x + 3 * yon, y), BEYAZ, 2.6)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x + 7 * yon, y), Vector2(x + 1 * yon, y - 4.6), Vector2(x + 1 * yon, y + 4.6)]), BEYAZ)
	else:
		yazi(ci, metin, x, y, boy, BEYAZ)


# ---- hareket eğrileri ----
## CSS'teki cubic-bezier ile aynı eğri: prototipteki hareketler birebir taşınsın diye.
static func egri(k, u):
	if u <= 0:
		return 0.0
	if u >= 1:
		return 1.0
	if k.is_empty():
		return u
	var s = u
	for i in range(6):
		var t = 1.0 - s
		var x = 3 * t * t * s * k[0] + 3 * t * s * s * k[2] + s * s * s - u
		var d = 3 * t * t * k[0] + 6 * t * s * (k[2] - k[0]) + 3 * s * s * (1 - k[2])
		if absf(d) < 0.0001:
			break
		s = clampf(s - x / d, 0.0, 1.0)
	var q = 1.0 - s
	return 3 * q * q * s * k[1] + 3 * q * s * s * k[3] + s * s * s
