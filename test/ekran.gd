extends SceneTree
## iPhone boylarında çentik, Dynamic Island ve alt çubuk paylarıyla yerleşimi dener. Gerçek telefon yerine geçmez.
## godot --path . -s res://test/ekran.gd            ölçer
## godot --path . -s res://test/ekran.gd -- <klasör> ekran görüntülerini de yazar
## Pencere açar. Oyuncunun kaydına dokunmaz; kendi dosyasını kullanır ve sonunda siler.

## ad, en, boy, üst pay, alt pay (Apple'ın nokta birimi, dik tutuş)
const TELEFON = [
	["SE1", 320, 568, 0, 0], ["SE3", 375, 667, 0, 0], ["13mini", 375, 812, 50, 34], ["14", 390, 844, 47, 34],
	["16", 393, 852, 59, 34], ["16Pro", 402, 874, 62, 34], ["Air", 420, 912, 68, 34], ["16Plus", 430, 932, 59, 34], ["16ProMax", 440, 956, 62, 34],
]
var say = 0
var hata = 0


func _initialize():
	calis.call_deferred()


func ol(ad, dogru):
	say += 1
	if not dogru:
		hata += 1
		print("HATA ", ad)


func bekle(n):
	for i in range(n):
		await process_frame


func resim(klasor, ad):
	if klasor != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(klasor.path_join(ad + ".png"))


func calis():
	var kayit = load("res://veri/kayit.gd")
	kayit.kok = "user://ekran_sinavi"
	var gorunum = load("res://ekran/gorunum.gd")
	gorunum.yogunluk = 1.0
	var arg = OS.get_cmdline_user_args()
	var klasor = arg[0] if arg.size() > 0 else ""
	var o = load("res://ekran/oyun.tscn").instantiate()
	root.add_child(o)
	await bekle(3)
	for t in TELEFON:
		root.size = Vector2i(t[1], t[2])
		gorunum.pay = Vector2(t[3], t[4]) / t[2]
		await bekle(3)
		o.olc()
		var y = o.yer
		var ust = maxf(8, t[3]) - 0.01
		var alt = t[2] - maxf(8, t[4]) + 0.01
		ol("%s pencere boyu %s" % [t[0], root.size], root.size == Vector2i(t[1], t[2]))
		ol("%s bir birim bir nokta" % t[0], is_equal_approx(root.content_scale_factor, 1.0) and is_equal_approx(y.en, t[1]))
		ol("%s üst panel çentiğin altında (%.1f)" % [t[0], y.hud.position.y], y.hud.position.y >= ust)
		ol("%s alt sıra çubuğun üstünde (%.1f)" % [t[0], y.alt.end.y], y.alt.end.y <= alt)
		ol("%s tahta yanlardan taşmıyor" % t[0], y.kasa.position.x >= 0 and y.kasa.end.x <= t[1])
		ol("%s sıra bozulmuyor" % t[0], y.hud.end.y <= y.hesap.position.y and y.hesap.end.y <= y.kasa.position.y and y.kasa.end.y <= y.alt.position.y)
		if klasor != "":
			o.giris_ac()
			await bekle(40)
			await resim(klasor, t[0] + "_1giris")
			o.yeni_bolge(0, "ayse" if Motor.CHARS.has("ayse") else Motor.CHARS.keys()[0])
			o.haritaya()
			await bekle(40)
			await resim(klasor, t[0] + "_2harita")
			o.gir()
			await bekle(60)
			await resim(klasor, t[0] + "_3level")
	o.queue_free()
	await bekle(2)
	for u in [kayit.ASIL, kayit.YENI, kayit.YEDEK, kayit.BOZUK]:
		if FileAccess.file_exists(kayit.kok + u):
			DirAccess.remove_absolute(kayit.kok + u)
	print("ekran ", say, ", hata ", hata)
	quit(1 if hata > 0 else 0)
