extends Control
## Level ekranı: tahta, dokunma, zincir gösterisi, görevler, çırak seçimi ve bitiş pencereleri.
## Kurallar Motor'dadır. Bu dosya Motor'un verdiği adımları sırayla oynatır ve çizer.
## Süreler ve ölçüler prototipteki game.js ve index.html ile aynıdır.

const DUSME = [0.35, 0.05, 0.5, 1.18]
const ZIP = [0.3, 1.5, 0.5, 1.0]
const ISARET = [0.47, 0.7, 0.92]
const SARTLI = [19, 20, 14, 37, 25]
const TUR_RENK = {"hasilat": "3da32d", "siparis": "7a3fc4", "sure": "f2551f", "kasa": "b9713a", "temizlik": "1f9fb8"}

# ---- oyunun durumu ----
var S = null
## Ekranda görünen durum: zincir oynarken Motor'un bitmiş hâlinin gerisinden gelir.
var gor = null
var hazine = {"coins": 100, "bag": {"kepce": 1, "eldiven": 1, "simit": 1, "karpuz": 1}, "stars": {}, "combos": {}, "games": 0, "open": 0, "kit": {}, "gorulen": {}}
## Bölge bittiğinde ya da baştan başladığında sıradaki oyun; pencere kapanınca S'nin yerine geçer.
var sirada = null
var taslak = null
## Karttan sütuna sürüklenen çırak: {"id": çırak, "p": parmağın yeri}
var tasima = null
## Son dokunuş. Oyuncu çırak seçiminde duraksarsa gösteren el çıkar.
var dokunma_an = 0.0
## Rehberin tezgâhı ve defterin listesi ayrı bir düğümdür; pencere kapanınca ya da değişince silinir.
var pencere = null:
	set(yeni):
		if pencere != null and pencere.has("sahne"):
			pencere.sahne.queue_free()
		pencere = yeni
var kart = null
var tutulan = []

# ---- ekranın durumu ----
## "giris", "harita" ya da "level"
var ekran = "giris"
var giris = null
var harita = null
## Eski bir level tekrar oynanırken kenarda bekleyen asıl oyun.
var bekleyen = null
var titresim = true
var sn = 0.0
var mesgul = false
var hizli = false
var atla = false
var finalde = false
var taslar = []
var camur = {}
var tas_no = 0
var secili = null
var bas_kare = null
var bas_yer = Vector2()
var basili = ""
var dugmeler = []
var nisan = ""
var renk_sec = false
var ipucu = ""
var ipucu_bitis = 0.0
var hal = "calm"
var hal_bitis = 0.0
var sicak = 0
var puan = 0
var carpan = 1.0
var kasa = {"v": 0.0, "dolu": 0.0}
var biten = {}
var animler = []
var vurus = {}
var tasinan = []
## Çırak seçiminde büyük yazının ne kadar kısıldığı: [hangi seçim, kısma]
var taslak_kis = [null, 0.0, 0.0]
var dusen = []
var yigin = {"x": 0.0, "y": 0.0, "o": 1.0}
var sarsinti = [0.0, 0.0, 0.0]
var flas = [0.0, 0.0]
var pal = null
var oneri_an = 0.0
var oneri = []
var oneri_t = -9.0
## Patlayıp küçülen ya da kayıp giden taşlar.
var kaybolan = []
var sinekler = []
var ruzgar_t = -9.0
var istek = []
var yer = {}
var katmanlar = {}


# ---- açılış ----
func _ready():
	Cizim.kur()
	Dil.yukle()
	for ad in ["alt", "tahta", "ust"]:
		var k = Control.new()
		k.set_script(load("res://ekran/katman.gd"))
		k.ad = ad
		k.sahip = self
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.clip_contents = ad == "tahta"
		add_child(k)
		katmanlar[ad] = k
	giris = Control.new()
	giris.set_script(load("res://ekran/giris.gd"))
	giris.sahip = self
	add_child(giris)
	harita = Control.new()
	harita.set_script(load("res://ekran/harita.gd"))
	harita.sahip = self
	harita.visible = false
	add_child(harita)
	yukle()
	olc()
	get_viewport().size_changed.connect(olc)
	giris_ac()
	if Kayit.okunamadi:
		pencere_ac([["baslik", Dil.t("ui.saveBadT")], ["yazi", Dil.t("ui.saveBadP")], ["dugme", "kapat", Dil.t("ui.ok"), -1]])


# ---- ekran geçişi ----
func giris_ac():
	asil_oyun()
	_ekran_sec("giris")
	giris.ac()


## gelinen: yeni geçilen level; verilirse pazarcı haritada oradan yürür. Yarım kalan çırak seçimi varsa önce o biter.
func haritaya(gelinen = -1):
	asil_oyun()
	if taslak != null and not taslak.pre:
		gir()
		return
	taslak = null
	_ekran_sec("harita")
	harita.ac(gelinen)


## Bölge sonunda hazırlanan ya da tekrar oynarken bekleyen oyuna döner.
func asil_oyun():
	if sirada != null:
		S = sirada
		sirada = null
	if S != null and S.get("replay", false):
		S = bekleyen
		bekleyen = null


func _ekran_sec(ad):
	ekran = ad
	kart = null
	pencere = null
	basili = ""
	giris.visible = ad == "giris"
	if ad != "harita":
		harita.kapa()
	for k in katmanlar:
		katmanlar[k].visible = ad == "level"
	Ses.muzik(ad != "level", Motor.CITY[Motor.SEMT[S.semt].city if S != null else 0].id)


## Geçilmiş leveli yeniden oynar. Can gitmez, yalnız yeni yıldız para verir.
func tekrar_oyna(n):
	var asil = bekleyen if S.get("replay", false) else S
	var yeni = Motor.tekrar(asil, n, hazine.kit)
	bekleyen = asil
	S = yeni
	taslak = null
	gir()


func _notification(ne):
	if ne == NOTIFICATION_WM_GO_BACK_REQUEST:
		geri()
	elif ne == NOTIFICATION_APPLICATION_PAUSED or ne == NOTIFICATION_APPLICATION_FOCUS_OUT or ne == NOTIFICATION_WM_CLOSE_REQUEST:
		if S != null and not mesgul:
			kaydet()


## Android'in geri tuşu: önce açık pencereyi kapatır, sonra bir önceki ekrana döner, girişte oyundan çıkar.
## Karar bekleyen pencerelerde (hamle bitti, çırak seçimi) bir şey yapmaz; oyuncu yanlışlıkla can kaybetmesin.
func geri():
	if mesgul:
		return
	basili = ""
	if pencere != null and pencere.has("rehber"):
		bas("rehber_bitir")
	elif pencere != null:
		var adlar = []
		for p in pencere.parca:
			if p[0] == "dugme":
				adlar.append(p[1])
			elif p[0] == "sira":
				for q in p.slice(1):
					adlar.append(q[0])
		if adlar.has("kapat"):
			bas("kapat")
		elif adlar.has("harita"):
			bas("harita")
		elif adlar.has("yola"):
			if ekran == "harita":
				pencere = null
			else:
				haritaya()
	elif ekran == "giris":
		if S != null:
			kaydet()
		get_tree().quit()
	elif ekran == "harita":
		giris_ac()
	elif kart != null:
		kart_kapat()
	elif nisan != "" or renk_sec:
		nisan = ""
		renk_sec = false
		ipucu = ""
	elif taslak == null or taslak.pre:
		kaydet()
		haritaya()


func kaydet():
	Kayit.yaz({"bekleyen": bekleyen, "S": sirada if sirada != null else S, "hazine": hazine, "taslak": taslak, "ses": Ses.efekt_acik, "soz": Ses.soz_acik, "muzik": Ses.muzik_acik, "titresim": titresim, "gorunum": Gorunum.kayit()})


func yukle():
	var d = Kayit.oku()
	# Altıncı sürüme kadar görünüm ayarları yoktu.
	Gorunum.oku(d.get("gorunum", {}) if d != null else {})
	if d == null:
		return
	S = d["S"]
	hazine = d["hazine"]
	taslak = d["taslak"]
	Ses.efekt_acik = d["ses"]
	Ses.soz_acik = d["soz"]
	# Birinci sürümde müzik ayarı ve varılan bölge yoktu.
	Ses.muzik_acik = d.get("muzik", true)
	titresim = d.get("titresim", true)
	# Harita gelmeden önce bölgeler yıldızsız açılıyordu; o kayıtlarda varılan bölge açık kalır.
	var varilan = S.semt if S != null and (d.surum < 3 or S.day > 0 or S.live) and not S.get("replay", false) else 0
	hazine["open"] = maxi(hazine.get("open", 0), varilan)
	if not hazine.has("kit"):
		hazine["kit"] = {}
	# Beşinci sürüme kadar rehber yoktu; gösterilen sayfalar o yüzden boş başlar.
	if not hazine.has("gorulen"):
		hazine["gorulen"] = {}
	bekleyen = d.get("bekleyen")
	asil_oyun()


func yeni_bolge(semt, kim, ekip = []):
	sirada = Motor.create(kim, semt, ekip)
	sirada.live = false
	taslak = null
	hazine.games += 1


## Bölge, bölgeye girerken eldeki ekiple baştan başlar.
func bolge_bastan(kim):
	yeni_bolge(S.semt, kim, S["from"] if S.choose > 0 else S.start)
	kaydet()
	haritaya()


## Ekran boyuna göre her parçanın yeri.
func olc():
	var olcegi = Gorunum.ekran_olcegi(Vector2(get_window().size))
	if not is_equal_approx(get_window().content_scale_factor, olcegi):
		get_window().content_scale_factor = olcegi
	var b = get_viewport_rect().size
	Gorunum.ekran_boyu = b.y
	var ust = 8.0
	var alt = 8.0
	if OS.has_feature("mobile"):
		var g = DisplayServer.get_display_safe_area()
		var e = DisplayServer.screen_get_size()
		if e.y > 0 and g.size.y > 0:
			ust = maxf(8.0, g.position.y * b.y / e.y)
			alt = maxf(8.0, (e.y - g.position.y - g.size.y) * b.y / e.y)
	var en = minf(b.x, 520.0)
	var c = maxf(33.0, floor(minf(minf((en - 42) / 6.0, (b.y - ust - alt - 208) / 9.25), 72.0)))
	var w = maxf(c * 6 + 20, minf(en - 20, 350.0))
	var x = (b.x - w) / 2.0
	var tente = c * 1.3
	var kasa_y = tente - c * 0.34
	var ondeki = c * 1.12 + 6
	var tezgah = 3 + ondeki + 6 + c * 7 + 10
	var toplam = 76 + 6 + 46 + 6 + kasa_y + tezgah + 11 + 52
	# Sığmayan birkaç birimi prototipteki gibi satırlar paylaşır: önce hesap ve alt sıra, sonra üst panel daralır.
	var fazla = clampf(toplam + 6 - (b.y - ust - alt), 0.0, 12.0)
	var alt_h = 52 - minf(4.0, fazla * 0.5)
	var hesap_h = 46 - minf(6.0, fazla - (52 - alt_h))
	var hud_h = 76 - (fazla - (52 - alt_h) - (46 - hesap_h))
	toplam -= fazla
	var y = ust + maxf(0.0, (b.y - ust - alt - toplam - 6) / 2.0)
	var kx = (b.x - (c * 6 + 20)) / 2.0
	var ky = y + hud_h + hesap_h + 12
	yer = {
		"c": c, "w": w, "x": x, "en": b.x, "boy": b.y, "ust_pay": ust, "alt_pay": alt,
		"hud": Rect2(x, y, w, hud_h), "hesap": Rect2(x, y + hud_h + 6, w, hesap_h),
		"kx": kx, "tente": ky, "kasa": Rect2(kx, ky + kasa_y, c * 6 + 20, tezgah),
		"sira": Rect2(kx + 10, ky + kasa_y + 3, c * 6, ondeki),
		"tahta": Rect2(kx + 10, ky + kasa_y + 9 + ondeki, c * 6, c * 7),
		"alt": Rect2(x, ky + kasa_y + tezgah + 11, w, alt_h),
	}
	for ad in ["alt", "ust"]:
		katmanlar[ad].position = Vector2()
		katmanlar[ad].size = b
	katmanlar["tahta"].size = yer.tahta.size
	katmanlar["tahta"].pivot_offset = Vector2()
	if ekran == "giris":
		giris.olc()
	elif ekran == "harita":
		harita.olc()


# ---- zaman ----
func bekle(s):
	await get_tree().create_timer(maxf(0.001, s)).timeout


## Bir sözlüğün alanını zamanla değiştirir.
func oynat(o, k, hedef, sure, egri = [], gecikme = 0.0):
	animler.append({"o": o, "k": k, "a": null, "b": hedef, "t": -gecikme, "sure": maxf(0.001, sure), "e": egri})


func vur(ad, k = 1.25):
	vurus[ad] = [sn, k]


func olcek(ad):
	if Gorunum.sakin or not vurus.has(ad):
		return 1.0
	var u = (sn - vurus[ad][0]) / 0.22
	if u >= 1:
		return 1.0
	return 1.0 + (vurus[ad][1] - 1.0) * (1.0 - absf(2 * u - 1))


## Gidip gelen yumuşak dalga: 0 ile 1 arası. Sakin efektlerde durgun değerinde kalır; 0,25 parıltıların olağan boyudur.
func dalga(sure, durgun = 0.25):
	if Gorunum.sakin:
		return durgun
	return 0.5 - 0.5 * cos(sn * PI / sure)


func _process(d):
	d = minf(d, 0.5)
	sn += d
	if pencere != null:
		pencere.t += d
	if ekran != "level":
		return
	var kalan = []
	for q in animler:
		q.t += d
		if q.t >= 0:
			if q.a == null:
				q.a = q.o[q.k]
			q.o[q.k] = lerpf(q.a, q.b, Cizim.egri(q.e, q.t / q.sure))
		if q.t < q.sure:
			kalan.append(q)
	animler = kalan
	Efekt.ilerle(d)
	_tasi(d)
	saat(d)
	if hal_bitis > 0 and sn > hal_bitis:
		hal = "calm"
		hal_bitis = 0.0
	if ipucu_bitis > 0 and sn > ipucu_bitis:
		ipucu = ""
		ipucu_bitis = 0.0
	if kart != null:
		kart.t += d
		if kart.gidis >= 0:
			kart.gidis += d
			if kart.gidis > 0.3:
				kart_bitti()
		elif kart.sure > 0 and kart.t > kart.sure:
			kart_kapat()
	oneri_bak()
	var sx = 0.0
	var sy = 0.0
	if sarsinti[1] > 0:
		var u = (sn - sarsinti[0]) / sarsinti[1]
		if u < 1:
			var i = int(u * 5)
			var a = sarsinti[2] * (1 - i / 6.0)
			sx = a * (1 if i % 2 else -1)
			sy = a * 0.7 * (i % 3 - 1)
	yigin.x = sx
	yigin.y = sy
	var t = katmanlar["tahta"]
	var m = Vector2(yer.en / 2.0, yer.kasa.get_center().y)
	t.scale = Vector2(yigin.o, yigin.o)
	t.position = m + (yer.tahta.position - m) * yigin.o + Vector2(sx, sy)
	for k in katmanlar:
		katmanlar[k].queue_redraw()


func _tasi(d):
	var kalan = []
	for q in tasinan:
		q.t += d
		if q.t >= 0.52:
			vur("gorev" + str(q.i), 1.18)
			Ses.cal("adim" + str(q.n % 8))
		else:
			kalan.append(q)
	tasinan = kalan
	kalan = []
	for q in dusen:
		q.t += d
		if q.t < q.sure:
			kalan.append(q)
	dusen = kalan


## Süreli levelde saat yalnız oyuncu düşünürken akar.
func saat(d):
	if S == null or not S.timed or not S.live or mesgul or taslak != null or pencere != null or kart != null or S.clock <= 0:
		return
	var once = ceil(S.clock)
	S.clock = maxf(0.0, S.clock - d)
	var sonra = ceil(S.clock)
	if once != sonra and sonra <= 8 and sonra > 0:
		Ses.cal("tik")
		vur("kalan", 1.12)
	if S.clock <= 0:
		secili = null
		bas_kare = null
		yerles()


func sars(k):
	if Gorunum.sakin:
		return
	sarsinti = [sn, 0.24 + k * 0.03, 3 + k * 1.6]


func parla(k):
	if Gorunum.sakin:
		return
	flas = [sn, k]


func yuz(ne, sure = 0.0):
	hal = ne
	hal_bitis = sn + sure if sure > 0 else 0.0


func de(metin, sure = 0.0):
	ipucu = metin
	ipucu_bitis = sn + sure if sure > 0 else 0.0


func titre(ms):
	if titresim:
		Input.vibrate_handheld(ms)


# ---- yerler ----
func sehir():
	return Motor.SEMT[S.semt].city


func kare(y, x):
	return Vector2(yer.tahta.position.x + (x + 0.5) * yer.c, yer.tahta.position.y + (y + 0.5) * yer.c)


func orta():
	return kare(3, 2.5)


func puan_yeri():
	return Vector2(yer.hesap.end.x - 127, yer.hesap.get_center().y)


func carpan_yeri():
	return Vector2(yer.hesap.end.x - 34, yer.hesap.get_center().y)


func sutun_yeri(i):
	return Vector2(yer.kx + 10 + (i + 0.5) * yer.c, yer.tente + yer.c * 0.6)


func bar_yeri():
	return Rect2(yer.hud.position.x + 81, yer.hud.position.y + 26, yer.hud.size.x - 162, 25)


func yildiz_yeri(i):
	var b = bar_yeri()
	return Vector2(b.position.x + b.size.x * ISARET[i], b.get_center().y - 0.5)


func gorev_kutulari(n):
	var h = yer.hesap
	var en = h.size.x - 178
	if n == 1:
		return [Rect2(h.position.x, h.position.y, minf(150.0, en), h.size.y)]
	if S.timed:
		# Dar ekranda para hedefi, puanın solundaki boşluktan biraz yer alır.
		var w = minf(150.0, en - 48 + (6 if en < 138 else 0))
		return [Rect2(h.position.x, h.position.y, 42, h.size.y), Rect2(h.position.x + 48, h.position.y, w, h.size.y)]
	var g = (en - 6) / 2.0
	return [Rect2(h.position.x, h.position.y, g, h.size.y), Rect2(h.position.x + g + 6, h.position.y, g, h.size.y)]


# ---- taşlar ----
func yeni_tas(v, y, x):
	tas_no += 1
	return {"no": tas_no, "v": v, "x": float(x), "y": float(y), "k": 1.0, "don": 0.0, "yan": false}


func boya():
	gor = S
	taslar = []
	for y in range(Motor.H):
		var r = []
		for x in range(Motor.W):
			r.append(yeni_tas(S.board[y][x], y, x))
		taslar.append(r)
	camur_kur(S.mud)
	animler = []
	biten = {}
	nisan = ""
	renk_sec = false
	ipucu = ""
	hal = "calm"
	sicak = 0
	secili = null
	kasa.v = float(S.total)
	kasa.dolu = doluluk(S.total)
	hesap_kur()
	oneri_sonra()


func camur_kur(m):
	camur = {}
	for y in range(Motor.H):
		for x in range(Motor.W):
			if m[y][x]:
				camur[y * 10 + x] = 1.0


func hesap_kur():
	puan = 0
	carpan = 1.0 + Motor.oz(S, "mult")
	for k in Motor.pairs(S):
		puan += k.pt
		carpan += k.m


func doluluk(v):
	var t = float(Motor.target(S))
	var a = [0.0, t, t * Motor.STAR[1], t * Motor.STAR[2]]
	var b = [0.0, ISARET[0], ISARET[1], ISARET[2]]
	for i in range(1, 4):
		if v < a[i]:
			return b[i - 1] + (b[i] - b[i - 1]) * (v - a[i - 1]) / (a[i] - a[i - 1])
	return 1.0


func para_yildizi(toplam):
	var k = 0
	for z in Motor.STAR:
		if toplam >= Motor.target(S) * z:
			k += 1
	return k


## Görev kartları: [resim, yapılan, istenen]. İstenen 0 ise kart yalnız simgedir.
func gorevler(acilis = false):
	var g = Motor.goal(gor)
	var t = Motor.target(S)
	var o = []
	if g.want.size() > 0:
		for w in g.want:
			o.append(["urun/" + str(sehir()) + "_" + str(w.c), w.got, w.n])
	elif g.n > 0:
		o.append(["engel/kasa" if g.k == "kasa" else "engel/camur", mini(g.n, g.got), g.n])
	else:
		o.append(["simge/altin", mini(gor.total, t), t])
	if (g.want.size() > 0 or g.n > 0) and not acilis and gor.total < t:
		var tamam = true
		for q in o:
			if q[1] < q[2]:
				tamam = false
		if tamam:
			o = [[o[0][0], 1, 1], ["simge/altin", gor.total, t]]
	if S.timed:
		o.push_front(["simge/sure", 0, 0])
	return o


## Yeni biten görevi kutlar.
func gorev_bak():
	var o = gorevler()
	var r = gorev_kutulari(o.size())
	for i in range(o.size()):
		if o[i][2] == 0 or o[i][1] < o[i][2] or o[i][0] == "simge/altin" or biten.has(o[i][0]):
			continue
		biten[o[i][0]] = true
		var m = r[i].get_center()
		Ses.cal("yildiz1")
		Efekt.halka(m.x, m.y, "6fe04a", 70.0)
		Efekt.patlat(m.x, m.y, ["6fe04a", "ffffff", "ffcf33"], 26, 1.2)
		vur("gorev" + str(i), 1.4)
		if not finalde and Motor.goal_ok(gor):
			var p = orta()
			Efekt.yaz(p.x, p.y - yer.c * 2.4, Dil.t("ui.taskOk", {"g": Dil.t("goal." + Motor.goal(gor).k)[0]}), "buyuk", "8ff06a", yer.w)


func istenenler():
	var o = []
	for w in Motor.goal(gor).want:
		if w.got < w.n:
			o.append(w.c)
	return o


# ---- ipucu ----
func oneri_sonra():
	oneri_an = sn + (5.0 if S.timed else 8.0)


func oneri_bak():
	if sn < oneri_an or S == null or not S.live:
		return
	oneri_sonra()
	if mesgul or taslak != null or pencere != null or kart != null:
		return
	var m = Motor.moves(S.board)
	if m.size() > 0:
		oneri = m[randi() % m.size()]
		oneri_t = sn


# ---- level akışı ----
func gir():
	if sirada != null:
		S = sirada
		sirada = null
	if not S.live and S.choose > 0:
		takim_sec()
		return
	if ekran != "level":
		_ekran_sec("level")
	pencere = null
	Efekt.temizle()
	S.purse = hazine.coins
	if taslak != null:
		boya()
		taslak_tanit()
		return
	if not S.live:
		Motor.start_day(S)
		if S.day == 0 and S.picks > 0:
			taslak = {"pre": true, "o": Motor.offer(S), "on": -1, "re": 1}
			boya()
			kaydet()
			taslak_tanit()
			return
		S.live = true
	boya()
	kaydet()
	if Motor.over(S):
		yerles()
		return
	tanit()


## Levelde ilk kez karşılaşılan şeyi rehber anlatır, sonra level kartı açılır. Her tur bir kez gösterilir.
func tanit():
	var n = Motor.lv(S)
	var L = Motor.level(S)
	var turlar = [["temel", ["swap", "mult", "zincir"]]]
	if n > 0:
		turlar.append(["ozel", ["dort", "bomba", "sepet", "birles"]])
	if L.get("g", "") == "siparis":
		turlar.append(["siparis", ["siparis"]])
	if S.timed:
		turlar.append(["sure", ["sure"]])
	for q in L.get("o", []):
		var ad = q.split(":")[0].replace("kilitli", "kasa")
		turlar.append(["o_" + ad, [ad]])
	if n > 1:
		turlar.append(["guc", ["kepce", "eldiven", "simit", "karpuz"]])
	for t in turlar:
		if Rehber.tanit(self, t[0], t[1], tanit):
			return
	kart_ac()


## İlk çırak seçiminde çırakları, ekip iki kişiyi geçince kombo defterini anlatır.
func taslak_tanit():
	if Rehber.tanit(self, "cirak", ["cirak"], taslak_tanit):
		return
	if Motor.full(S) > 1:
		Rehber.tanit(self, "defter", ["defter"], taslak_tanit)


func kart_ac():
	if S.used > 0 and not S.timed:
		return
	var tur = "sure" if S.timed else Motor.goal(S).k
	var n = int(ceil(S.clock)) if S.timed else S.moves
	var uyari = ""
	if S.rule != "":
		uyari = Dil.t("ui.zabita", {"r": kural_yazisi(true)})
		Ses.cal("duduk")
	else:
		Ses.cal("tik" if S.timed else "dokun")
	if S.used == 0 and not S.get("replay", false):
		Ses.soyle(S.char, "start")
	var sure = 0.0
	if not S.timed:
		sure = (1.5 if tur == "hasilat" else 2.3) + (1.3 if uyari != "" else 0.0)
	kart = {"t": 0.0, "gidis": -1.0, "sure": sure, "tur": tur, "yazi": Dil.t("ui.b_" + tur, {"n": n}), "uyari": uyari}


func kart_kapat():
	if kart != null and kart.gidis < 0:
		kart.gidis = 0.3 if Gorunum.sakin else 0.0


func kart_bitti():
	kart = null
	for i in range(gorevler().size()):
		vur("gorev" + str(i), 1.45)
	Ses.cal("yildiz0")
	if S.timed:
		Ses.cal("duduk")
		vur("kalan", 1.5)
	oneri_sonra()


func kural_yazisi(uzun):
	var r = S.rules[Motor.boss_no(S.day)]
	var ad = r.id
	if ad == "muhur" and not uzun and S.sealed < 0:
		ad = "muhur0"
	return Dil.doldur(Dil.t("rule." + ad)[1 if uzun else 0], {"v": Dil.t("prod." + Cizim.urun_adi(sehir(), r.veg)), "n": S.sealed + 1})


func bilgi_yazisi():
	var t = Motor.target(S)
	var k = para_yildizi(gor.total)
	if S.rule != "":
		return Dil.t("ui.zabitaR", {"r": kural_yazisi(false)})
	if k > 0 and not Motor.passed(gor):
		return Dil.t("ui.goalLeft")
	if k > 0 and k < 3:
		return Dil.t("ui.starNext", {"n": k + 1, "t": Dil.para(t * Motor.STAR[k])})
	if k > 0:
		return Dil.t("ui.star3")
	var r = Motor.CITY[sehir()].rule
	if r == "gunun":
		return Dil.t("cityrule.gunun")[0] + ": " + Dil.t("prod." + Cizim.urun_adi(sehir(), S.star)) + " ×2"
	if r != "":
		return Dil.t("semt")[S.semt] + ", " + Dil.t("cityrule." + r)[0]
	return Dil.t("semt")[S.semt]


# ---- dokunma ----
func _input(e):
	# Defterin listesi parmakla kayar; kayarken düğmeye basılmış sayılmaz.
	if pencere != null and pencere.get("sahne") is Defter:
		if e is InputEventScreenTouch and e.index == 0:
			if e.pressed:
				pencere.sahne.dokun(e.position)
			else:
				pencere.sahne.birak(e.position)
		elif e is InputEventScreenDrag and e.index == 0 and pencere.sahne.surukle(e.position):
			basili = ""
	if ekran != "level":
		var acik = giris if ekran == "giris" else harita
		if e is InputEventScreenTouch and e.index == 0:
			if e.pressed:
				acik.dokun(e.position)
			else:
				acik.birak(e.position)
		elif e is InputEventScreenDrag and e.index == 0:
			acik.surukle(e.position)
		return
	if e is InputEventScreenTouch and e.index == 0:
		if e.pressed:
			dokun(e.position)
		else:
			birak(e.position)
	elif e is InputEventScreenDrag and e.index == 0:
		surukle(e.position)
	elif e is InputEventKey and e.pressed and not e.echo and OS.is_debug_build():
		dene(e.keycode)


## Yalnız geliştirirken: N leveli bitirir, K kaybettirir, sağ ve sol ok level değiştirir, C pazarcıyı değiştirir.
func dene(tus):
	if mesgul or taslak != null:
		return
	if tus == KEY_N:
		kart = null
		pencere = null
		S.total = int(Motor.target(S) * 2)
		for w in Motor.goal(S).want:
			S.sold[w.c] = w.n
		S.got = {"kasa": 99, "camur": 99}
		kazandi()
	elif tus == KEY_K:
		kart = null
		S.moves = 0
		S.clock = 0.0
		yerles()
	elif tus == KEY_RIGHT or tus == KEY_LEFT:
		var n = clampi(Motor.lv(S) + (1 if tus == KEY_RIGHT else -1), 0, Leveller.LV.size() - 1)
		level_ac(n, S.char)
	elif tus == KEY_C:
		var l = Motor.CHARS.keys()
		level_ac(Motor.lv(S), l[(l.find(S.char) + 1) % l.size()])


func level_ac(n, kim):
	var semt = mini(n / 9, Motor.SEMT.size() - 1)
	var ekip = Motor.copy(S.slots)
	S = Motor.create(kim, semt)
	S.slots = ekip
	S.start = Motor.copy(ekip)
	S.picks = 0
	S.day = n - semt * 9
	kart = null
	pencere = null
	gir()


func dugme_koy(ad, r):
	dugmeler.append([ad, r])


func _hangi(p):
	for i in range(dugmeler.size() - 1, -1, -1):
		if dugmeler[i][1].has_point(p):
			return dugmeler[i][0]
	return ""


func dokun(p):
	dokunma_an = sn
	bas_yer = p
	tasima = null
	if mesgul:
		if finalde:
			hizli = true
		else:
			atla = true
		return
	if kart != null:
		Ses.cal("dokun")
		kart_kapat()
		return
	basili = _hangi(p)
	if basili != "" or pencere != null or taslak != null:
		return
	if not yer.tahta.has_point(p):
		return
	var q = [int((p.y - yer.tahta.position.y) / yer.c), int((p.x - yer.tahta.position.x) / yer.c)]
	if not Motor.inb(q[0], q[1]):
		return
	if nisan == "kepce" or nisan == "karpuz":
		vurma(q)
		return
	if not Motor.can_move(S.board[q[0]][q[1]]):
		secili = null
		takildi(q)
		return
	if secili != null and absi(secili[0] - q[0]) + absi(secili[1] - q[1]) == 1:
		var a = secili
		secili = null
		hamle(a, q)
		return
	bas_kare = q
	bas_yer = p
	secili = q


func surukle(p):
	if taslak != null and pencere == null and not mesgul:
		_cirak_surukle(p)
		return
	if bas_kare == null or mesgul:
		return
	var d = p - bas_yer
	if maxf(absf(d.x), absf(d.y)) < yer.c * 0.38:
		return
	var a = bas_kare
	var q = [a[0], a[1] + (1 if d.x > 0 else -1)] if absf(d.x) > absf(d.y) else [a[0] + (1 if d.y > 0 else -1), a[1]]
	bas_kare = null
	secili = null
	if Motor.inb(q[0], q[1]):
		hamle(a, q)


func birak(p):
	bas_kare = null
	if tasima != null:
		_cirak_birak(p)
		return
	var b = basili
	basili = ""
	if b != "" and _hangi(p) == b:
		bas(b)


func takildi(q):
	Ses.cal("olmaz")
	titre(20)
	var t = taslar[q[0]][q[1]]
	oynat(t, "x", q[1] + 0.09, 0.066)
	oynat(t, "x", q[1] - 0.09, 0.066, [], 0.067)
	oynat(t, "x", float(q[1]), 0.066, [], 0.134)


func hamle(a, b):
	if mesgul or Motor.over(S) or not S.live:
		return
	if not Motor.can_move(S.board[b[0]][b[1]]):
		takildi(b)
		return
	var bedava = nisan == "eldiven"
	mesgul = true
	renk_sec = false
	var ta = taslar[a[0]][a[1]]
	var tb = taslar[b[0]][b[1]]
	_kaydir(ta, b, 0.15)
	_kaydir(tb, a, 0.15)
	Ses.cal("kaydir")
	await bekle(0.16)
	var birlesir = Motor.fusable(S.board[a[0]][a[1]], S.board[b[0]][b[1]])
	Motor.swap(S.board, a, b)
	var oldu = birlesir or Motor.matches(S.board) != null
	if not oldu and not bedava:
		Motor.swap(S.board, a, b)
		_kaydir(ta, a, 0.15)
		_kaydir(tb, b, 0.15)
		Ses.cal("olmaz")
		await bekle(0.16)
		mesgul = false
		oneri_sonra()
		return
	taslar[a[0]][a[1]] = tb
	taslar[b[0]][b[1]] = ta
	if bedava:
		harca("eldiven")
	elif not S.timed:
		S.moves -= 1
	S.purse = hazine.coins
	if oldu:
		await goster({"swap": [a, b], "free": bedava})
	if not bedava:
		S.used += 1
	yerles()


func _kaydir(t, q, sure):
	oynat(t, "y", float(q[0]), sure, DUSME)
	oynat(t, "x", float(q[1]), sure, DUSME)


# ---- kombo gösterisi ----
func _hiz(n):
	if hizli:
		return 0.16
	if finalde:
		return 0.42
	if atla:
		return 0.3
	return maxf(0.9, 1.04 - 0.03 * n)


func bagir(n):
	var t = Efekt.kademe(n)
	var renk = Efekt.RENK[t]
	var m = orta()
	var w = yer.en
	Efekt.soyle(Dil.t("chars." + S.char + ".lines.c" + str(t)), renk, Efekt.BOY[t], Dil.t("ui.chain", {"n": n}), t >= 4, 1.0 + t * 0.31, yer.w)
	Ses.cal("kombo" + str(t))
	sicak = t
	titre(18 + t * 6 if t < 4 else 60 + t * 12)
	if t >= 3:
		Efekt.halka(m.x, m.y, renk, 90.0 + t * 22)
		Efekt.patlat(m.x, m.y, [renk, "ffffff"], 14 + t * 5, 1 + t * 0.18)
		parla(0.16 + t * 0.06)
		sars(t)
	if t >= 4:
		Efekt.konfeti(w, 26 + t * 9)
		yuz("happy")
	if t == 4 or t >= 6:
		pal_gel()
	if t >= 5:
		Efekt.yagmur(w, 12 + t * 3)
	if t >= 6:
		_fisekler(t, 0.2)


func _fisekler(n, ara):
	for i in range(n):
		Efekt.fisek(yer.en, yer.boy)
		await bekle(ara)


func pal_gel():
	if Gorunum.sakin:
		return
	pal = {"t": sn, "sag": randf() < 0.5}


func isin_at(y, x, yatay):
	var c = yer.c
	var m = kare(y, x)
	if yatay:
		Efekt.isin(Rect2(yer.tahta.position.x, m.y - c * 0.36, c * 6, c * 0.72), true)
	else:
		Efekt.isin(Rect2(m.x - c * 0.36, yer.tahta.position.y, c * 0.72, c * 7), false)


func patlama(b, k):
	var p = kare(b.y, b.x)
	var ct = sehir()
	if b.name != "" and b.name != "guc":
		var m = orta()
		Efekt.yaz(m.x, m.y - yer.c * 1.9, Dil.t("fuse." + b.name), "buyuk", "ffe04a", yer.w)
		parla(0.35)
		sars(5)
		titre(90)
		if b.turn:
			for q in b.cells:
				var t = taslar[q[0]][q[1]]
				if t != null and Motor.ozel(t.v) == 0:
					t.v = t.v | ((Motor.BOMBA if b.turn == Motor.BOMBA else 1 + (q[0] + q[1]) % 2) << 4)
	if b.s == Motor.SATIR or b.s == Motor.SUTUN or b.name == "capraz" or b.name == "devsupurge":
		Ses.cal("supur")
		if b.s != Motor.SUTUN:
			isin_at(b.y, b.x, true)
		if b.s != Motor.SATIR:
			isin_at(b.y, b.x, false)
		if b.name == "devsupurge":
			for d in [-1, 1]:
				if b.y + d >= 0 and b.y + d < Motor.H:
					isin_at(b.y + d, b.x, true)
				if b.x + d >= 0 and b.x + d < Motor.W:
					isin_at(b.y, b.x + d, false)
	elif b.s == Motor.BOMBA or b.name == "kocabomba":
		Ses.cal("bomba")
		Efekt.halka(p.x, p.y, "ffcf33", yer.c * (3.4 if b.name != "" else 2.2))
		Efekt.patlat(p.x, p.y, ["ffcf33", "ff6b6b", "ffffff"], 30, 1.7)
		sars(6 if b.name != "" else 3)
	elif b.s == Motor.SEPET or b.name == "topla" or b.name == "firtina" or b.name == "bosalt":
		Ses.cal("topla")
		var n = 0
		for q in b.cells:
			var h = kare(q[0], q[1])
			Efekt.top(p.x, p.y, h.x, h.y, Cizim.su(ct, q[2])[0], n * 0.02)
			n += 1
		await bekle(0.26 * k)
	for q in b.cells:
		if taslar[q[0]][q[1]] != null:
			taslar[q[0]][q[1]].yan = true
	if b.cells.size() > 0 and b.name != "guc":
		Efekt.yaz(p.x, p.y, "+" + str(b.cells.size() * 10), "", "ffe9a8")
	await bekle(0.17 * k)


## Motor'un çözdüğü hamleyi adım adım oynatır.
func goster(o):
	var ct = sehir()
	var basta = S.total
	var onceki = para_yildizi(basta)
	var gucle = o.has("smash")
	var py = puan_yeri()
	var n = 0
	atla = false
	gor = S.duplicate(true)
	hesap_kur()
	if gucle:
		puan = 0
		carpan = 1.0
	var adimlar = Motor.resolve(S, o)
	for st in adimlar:
		var k = _hiz(n)
		if st.t == "bonus":
			var m = orta()
			var h = carpan_yeri()
			Efekt.yaz(m.x, m.y - yer.c, Dil.t("ui.x2" + st.why), "buyuk", "dcb0ff", yer.w)
			Ses.cal("katla")
			puan = st.p
			carpan = st.m
			vur("carpan", 1.8)
			Efekt.patlat(h.x, h.y, ["dcb0ff", "ffffff"], 22, 1.0)
			await bekle(0.62 * k)
			continue
		if st.t != "zincir":
			await sonrasi(st, k)
			_yetis(st)
			continue
		n = st.step
		var t = Efekt.kademe(n)
		carpan = st.m0
		if n > 1:
			vur("carpan", 1.35)
			if not finalde:
				bagir(n)
		if n >= 3 and not finalde:
			if not Gorunum.sakin:
				oynat(yigin, "o", 1.025, 0.12)
			await bekle((0.11 + t * 0.034) * k)
		for g in st.groups:
			for q in g.cells:
				if taslar[q[0]][q[1]] != null:
					taslar[q[0]][q[1]].yan = true
		var ti = 0
		for g in st.groups:
			Ses.pop(n, g.cells.size() > 3)
			var ob = g.cells[g.cells.size() >> 1]
			var p0 = kare(ob[0], ob[1])
			if g.sold.size() > 0 and (not finalde or not hizli):
				Efekt.yaz(p0.x, p0.y, Dil.t("ui.banned") if g.banned else "+" + str(g.base), "", "ff9a8a" if g.banned else "bfe0ff")
			if g.cells.size() >= 5 and not finalde:
				Efekt.yaz(p0.x, p0.y - yer.c * 0.7, Dil.t("ui.bulk"), "", "ffe04a")
			if not g.banned:
				vur("puan")
				var i = 0
				for q in g.sold:
					var h = kare(q[0], q[1])
					Efekt.top(h.x, h.y, py.x, py.y, Cizim.su(ct, g.color)[0], i * 0.05)
					i += 1
			await bekle(0.16 * k)
			for q in g.trigs:
				var h = carpan_yeri()
				if q.col >= 0:
					h = sutun_yeri(q.col)
					vurus["cirak" + str(q.col)] = [sn, 1.32]
				var tr = {"p": "9fd0ff", "m": "ffb0a0", "x": "dcb0ff"}[q.kind]
				Efekt.yaz(h.x, h.y - yer.c * 0.3, ("×" if q.kind == "x" else "+") + Dil.ondalik(q.v), "", tr)
				if q.kind == "x":
					Ses.cal("katla")
				else:
					Ses.cal("tetik" + str(mini(9, ti)))
				ti += 1
				puan = q.p
				carpan = q.m
				var cip = "puan" if q.kind == "p" else "carpan"
				var cy = puan_yeri() if q.kind == "p" else carpan_yeri()
				vur(cip, 1.7 if q.kind == "x" else 1.3)
				Efekt.patlat(cy.x, cy.y, [tr, "ffffff"], 16 if q.kind == "x" else 5, 0.7)
				await bekle(0.125 * k)
		for b in st.blasts:
			if finalde and b.name == "guc":
				for q in b.cells:
					if taslar[q[0]][q[1]] != null:
						taslar[q[0]][q[1]].yan = true
			else:
				await patlama(b, k)
		puan = st.p
		carpan = st.m
		_engel_vur(st, py)
		for q in st.made:
			var p = kare(q.y, q.x)
			var y2 = yeni_tas(Motor.mk(9 if q.s == Motor.SEPET else q.color, q.s), q.y, q.x)
			taslar[q.y][q.x] = y2
			vur("t" + str(y2.no), 1.9)
			Ses.cal("yapildi")
			Efekt.halka(p.x, p.y, "ffcf33", yer.c * 1.5)
			Efekt.patlat(p.x, p.y, ["ffcf33", "ffffff", Cizim.su(ct, q.color)[0]], 22, 1.2)
			titre(35)
		if st.made.size() > 0:
			await bekle(0.24 * k)
		var gidenler = _temizle(st, t, n)
		oynat(yigin, "o", 1.0, 0.12)
		var uctu = topla(st)
		_yetis(st)
		if not uctu:
			gorev_bak()
		await bekle(0.15 * k)
		for g in gidenler:
			g.bitti = true
		var ms = 0.3 * k
		_dusur(st.board, ms)
		await bekle(ms + 0.035)
		gorev_bak()
	await _kapanis(basta, onceki, n, gucle)


## Zincir adımından sonraki ürün sırası, görev sayıları ve çamur.
func _yetis(st):
	gor.queue = st.queue_after
	gor.sold = st.sold_after
	gor.got = st.got_after


func _engel_vur(st, py):
	var ses = {"buz": "buz", "kasa": "tahta", "ortu": "kaydir", "sinek": "sinek", "curuk": "vicik", "camur": "vicik"}
	var toz = {
		"buz": ["a9e6fb", "ffffff"], "kasa": ["c98544", "f0bd80", "ffcf33"], "ortu": ["c0392b", "ffd98a"],
		"sinek": ["4d5a78", "dff4ff"], "curuk": ["6b5a3a", "9fc26a"], "camur": ["7a4d2a", "b98556"],
	}
	var duyulan = {}
	for h in st.hits:
		var p = kare(h.y, h.x)
		if not duyulan.has(h.o):
			Ses.cal(ses[h.o])
			duyulan[h.o] = true
		Efekt.patlat(p.x, p.y, toz[h.o], 12, 1.1)
		if h.o == "kasa" and h.gone:
			Efekt.yaz(p.x, p.y, "+50", "", "ffe04a")
			Efekt.paralar(p.x, p.y, py.x, py.y, 2)
		if h.o == "camur":
			camur.erase(h.y * 10 + h.x)
		elif not st.mask[h.y][h.x] and taslar[h.y][h.x] != null:
			var t = taslar[h.y][h.x]
			t.v = h.v
			vur("t" + str(t.no), 1.3)
	if st.hits.size() > 0 and not finalde:
		titre(25)


## Satılan taşları patlatıp tahtadan alır.
func _temizle(st, t, n):
	var renk = {}
	for g in st.groups:
		for q in g.cells:
			renk[q[0] * 10 + q[1]] = g.color
	for b in st.blasts:
		for q in b.cells:
			renk[q[0] * 10 + q[1]] = q[2]
	var o = []
	for y in range(Motor.H):
		for x in range(Motor.W):
			if not st.mask[y][x] or taslar[y][x] == null:
				continue
			var a = taslar[y][x]
			taslar[y][x] = null
			a["bitti"] = false
			oynat(a, "k", 0.0, 0.16, [0.42, 0, 1, 1])
			oynat(a, "don", 0.7, 0.16)
			o.append(a)
			if renk.has(y * 10 + x) and renk[y * 10 + x] < Motor.NC:
				var p = kare(y, x)
				Efekt.patlat(p.x, p.y, Cizim.su(sehir(), renk[y * 10 + x]), 4 if finalde else 6 + t, 0.8 + n * 0.1)
	kaybolan = o
	return o


func _dusur(b, sure):
	for x in range(Motor.W):
		var w = Motor.H - 1
		for y in range(Motor.H - 1, -1, -1):
			if taslar[y][x] != null:
				var t = taslar[y][x]
				t.yan = false
				taslar[y][x] = null
				taslar[w][x] = t
				if t.y != float(w):
					oynat(t, "y", float(w), sure, DUSME)
				w -= 1
		var i = 1
		while w >= 0:
			var t = yeni_tas(b[w][x], -i, x)
			taslar[w][x] = t
			oynat(t, "y", float(w), sure, DUSME)
			w -= 1
			i += 1


## Toplanan ürün tahtadan görev kartına uçar.
func topla(st):
	if finalde or hizli:
		return false
	var g = Motor.goal(gor)
	var kutular = gorev_kutulari(gorevler().size())
	var bir = false
	var kay = 1 if S.timed else 0
	for i in range(g.want.size()):
		var w = g.want[i]
		if w.got >= w.n or i + kay >= kutular.size():
			continue
		var l = []
		for q in st.groups:
			if q.color == w.c:
				l.append_array(q.sold)
		for b in st.blasts:
			for q in b.cells:
				if q[2] == w.c:
					l.append(q)
		bir = _ucur(l, "urun/" + str(sehir()) + "_" + str(w.c), i + kay, kutular) or bir
	if g.n > 0:
		var l = []
		for h in st.hits:
			if h.gone and h.o == ("kasa" if g.k == "kasa" else "camur"):
				l.append([h.y, h.x])
		bir = _ucur(l, "engel/kasa" if g.k == "kasa" else "engel/camur", kay, kutular) or bir
	return bir


func _ucur(l, ad, i, kutular):
	var h = kutular[mini(i, kutular.size() - 1)].get_center()
	for n in range(mini(7, l.size())):
		var p = kare(l[n][0], l[n][1])
		tasinan.append({"ad": ad, "x0": p.x, "y0": p.y, "x1": h.x, "y1": h.y, "t": (0.5 if Gorunum.sakin else 0.0) - n * 0.045, "i": i, "n": n})
	return l.size() > 0


## Hamle bitti: kazanç kasaya sayılır, yeni yıldızlar yanar.
func _kapanis(basta, onceki, n, gucle):
	var kazanc = S.total - basta
	var simdi = para_yildizi(S.total)
	var t = Efekt.kademe(n)
	var m = orta()
	gor = S
	if kazanc > 0:
		if not finalde:
			if n >= 2 and not gucle:
				Ses.soyle(S.char, "c" + str(t))
			if n >= 3:
				Efekt.soyle(Dil.t("chars." + S.char + ".lines.c" + str(t)), Efekt.RENK[t], Efekt.BOY[t], Dil.t("ui.comboTotal", {"n": n}), t >= 4, 1.0 + t * 0.31, yer.w)
			Efekt.yaz(m.x, m.y + yer.c * (1.9 if n >= 2 else 0.0), "+" + Dil.para(kazanc), "uzun" if n >= 3 else "buyuk", "", yer.w)
			Ses.cal("kasa_sesi")
			if kazanc > Motor.target(S) * 0.6:
				yuz("happy")
				var b = bar_yeri().get_center()
				Efekt.paralar(m.x, m.y, b.x, b.y, mini(14, 4 + n * 2))
			S.best = maxi(S.best, kazanc)
		oynat(kasa, "v", float(S.total), 0.16 if finalde else 0.42 + t * 0.06)
		oynat(kasa, "dolu", doluluk(S.total), 0.5, [0.2, 0.8, 0.3, 1])
		await bekle(0.06 if finalde else (0.2 if atla else 0.47 + (0.22 + t * 0.09 if n >= 3 else 0.0)))
	for i in range(onceki, simdi):
		Ses.cal("yildiz" + str(i))
		var p = yildiz_yeri(i)
		Efekt.halka(p.x, p.y, "ffcf33", 60.0)
		Efekt.patlat(p.x, p.y, ["ffcf33", "ffffff"], 22, 1.1)
		vur("yildiz" + str(i), 1.8)
		if i == 0 and not finalde and Motor.goal_ok(S):
			Efekt.yaz(m.x, m.y - yer.c * 1.6, Dil.t("ui.done"), "buyuk", "8ff06a", yer.w)
		await bekle(0.04 if hizli or atla else 0.26)
	gorev_bak()
	sicak = 0
	if not finalde:
		hal_bitis = sn + 1.6


## Hamleden sonra olanlar: sinek, çürük, tekne, akıntı, rüzgâr.
func sonrasi(e, k):
	if e.t == "sinek":
		Ses.cal("sinek")
		for h in e.hops:
			var a = taslar[h[0][0]][h[0][1]]
			a.v = a.v & 0xff
			sinekler.append({"x": float(h[0][1]), "y": float(h[0][0])})
			oynat(sinekler[-1], "x", float(h[1][1]), 0.34)
			oynat(sinekler[-1], "y", float(h[1][0]), 0.34)
		await bekle(0.35 * k)
		sinekler = []
		for h in e.hops:
			for q in h:
				taslar[q[0]][q[1]].v = e.board[q[0]][q[1]]
	elif e.t == "curuk":
		var p = kare(e.at[0], e.at[1])
		_degis(e.at, e.board)
		Ses.cal("vicik")
		Efekt.patlat(p.x, p.y, ["6b5a3a", "9fc26a"], 14, 1.0)
		Efekt.yaz(p.x, p.y, Dil.t("ui.rot"), "", "c9e89a")
		await bekle(0.3 * k)
	elif e.t == "hediye":
		var p = kare(e.at[0], e.at[1])
		_degis(e.at, e.board)
		Ses.cal("su")
		Efekt.halka(p.x, p.y, "5ff0d0", yer.c * 1.4)
		Efekt.yaz(p.x, p.y, Dil.t("ui.gift"), "", "5ff0d0")
		await bekle(0.32 * k)
	elif e.t == "ruzgar":
		Ses.cal("kaydir")
		gor.queue = e.queue_after
		ruzgar_t = sn
		await bekle(0.16 * k)
	elif e.t == "akinti":
		Ses.cal("su")
		var y = Motor.H - 1
		var son = taslar[y].pop_back()
		oynat(son, "x", float(Motor.W), 0.26, DUSME)
		son["bitti"] = false
		kaybolan = [son]
		var ilk = yeni_tas(e.board[y][0], y, -1)
		taslar[y].push_front(ilk)
		for x in range(Motor.W):
			oynat(taslar[y][x], "x", float(x), 0.28, DUSME)
		await bekle(0.3 * k)
		son.bitti = true


func _degis(q, b):
	var t = taslar[q[0]][q[1]]
	t.v = b[q[0]][q[1]]
	vur("t" + str(t.no), 1.3)


## Hamle ya da güç bittikten sonra: level bitti mi, hamle kaldı mı.
func yerles():
	mesgul = true
	if Motor.over(S):
		await bekle(0.2)
		mesgul = false
		if Motor.passed(S):
			kazandi()
		else:
			kaybetti()
		return
	if Motor.moves(S.board).is_empty():
		Motor.deal(S, true)
		if Motor.moves(S.board).is_empty():
			Motor.deal(S)
		boya()
		var m = orta()
		Efekt.yaz(m.x, m.y, Dil.t("ui.shuffle"), "buyuk", "ffffff", yer.w)
	mesgul = false
	hesap_kur()
	kaydet()
	oneri_sonra()
	bitir_anlat()


# ---- güçler ----
func harca(k):
	hazine.bag[k] -= 1
	S.uses -= 1
	nisan = ""
	ipucu = ""


func guc_bas(k):
	renk_sec = false
	secili = null
	if S.uses < 1:
		Ses.cal("olmaz")
		de(Dil.t("ui.uses"), 1.5)
		return
	if hazine.bag[k] < 1:
		Dukkan.ac(self)
		return
	if k == "simit":
		harca(k)
		var g = Motor.POWER.simit
		if S.timed:
			S.clock += g.secs
			S.span = maxf(S.span, S.clock)
		else:
			S.moves += g.moves
		ek_yazisi(g)
		var q = yer.hud
		Efekt.patlat(q.end.x - 41, q.get_center().y, ["eb9a3c", "fff3c9"], 30, 1.2)
		Ses.cal("yildiz1")
		kaydet()
		return
	nisan = "" if nisan == k else k
	Ses.cal("dokun")
	de(Dil.t("power." + k)[2] if nisan != "" else "")


func ek_yazisi(g):
	var m = orta()
	vur("kalan", 1.5)
	Efekt.yaz(m.x, m.y, Dil.t("ui.plusSecs" if S.timed else "ui.plusMoves", {"n": g.secs if S.timed else g.moves}), "buyuk", "", yer.w)


func alet_dusur(p, k):
	var m = kare(p[0], p[1])
	var sure = 0.06 if hizli else 0.25
	dusen.append({"ad": "guc/" + k, "x": m.x, "y": m.y, "t": 0.0, "sure": sure})
	await bekle(sure)
	if k == "karpuz":
		Ses.cal("bomba")
		Efekt.halka(m.x, m.y, "ff6b6b", yer.c * 2.2)
		Efekt.patlat(m.x, m.y, ["ff4d5e", "3fa53a", "ffffff", "2b1a2f"], 26, 1.7)
		sars(2 if finalde else 4)
		if not finalde:
			titre(50)
	else:
		Ses.pop(1, false)
		Efekt.halka(m.x, m.y, "ffffff", yer.c)


func vurma(p):
	var k = nisan
	mesgul = true
	harca(k)
	await alet_dusur(p, k)
	await goster({"smash": Motor.area(p[0], p[1]) if k == "karpuz" else [p]})
	yerles()


func renk_bas(i):
	for q in S.queue:
		q[0] = i
	S.power = false
	renk_sec = false
	Ses.cal("kasa_sesi")
	yuz("happy", 1.1)
	kaydet()


# ---- bitiş ----
## Level şimdi biterse çırak seçiminde kaç yenileme olur. Tekrar oynarken ve bölgenin son levelinde çırak seçilmez.
func yenileme_hakki():
	if S.get("replay", false) or S.day == Motor.SEMT[S.semt].len - 1:
		return 0
	return mini(3, Motor.left(S))


## Hedefe ilk kez erken ulaşınca bitirmenin ve devam etmenin ne kazandırdığını bir kez anlatır.
func bitir_anlat():
	var n = yenileme_hakki()
	if n < 1 or not S.live or not Motor.passed(S) or hazine.gorulen.has("bitir"):
		return
	hazine.gorulen["bitir"] = true
	kaydet()
	var y = Dil.t("ui.bitirPs") if S.timed else Dil.t("ui.bitirP", {"n": S.moves})
	var parca = [["baslik", Dil.t("ui.done")], ["yazi", y + "<br>" + Dil.t("ui.bitirRe", {"n": n})]]
	if Motor.stars(S) < 3:
		parca.append(["yazi", Dil.t("ui.bitirYa")])
	parca.append(["sira", ["kapat", Dil.t("ui.resume"), 0], ["bitir", Dil.t("ui.closeUp"), 1]])
	pencere_ac(parca)


func kazandi():
	mesgul = true
	kart = null
	nisan = ""
	ipucu = ""
	yuz("happy")
	var kalan = Motor.left(S)
	var artan = kalan
	if S.timed:
		kalan = mini(6, kalan)
	if kalan > 0:
		finalde = true
		Efekt.soyle(Dil.t("chars." + S.char + ".lines.aksam"), "ffcf33", 60, Dil.t("ui.eveningS"), true, 1.9, yer.w)
		Ses.soyle(S.char, "aksam")
		Ses.cal("kombo5")
		parla(0.4)
		Efekt.konfeti(yer.en, 50)
		pal_gel()
		await bekle(1.25)
		de(Dil.t("ui.speed"))
		while kalan > 0:
			kalan -= 1
			if S.timed:
				S.clock = kalan * 5.0
			else:
				S.moves = kalan
			vur("kalan", 1.3)
			var p = [randi() % Motor.H, randi() % Motor.W]
			await alet_dusur(p, "karpuz")
			await goster({"smash": Motor.area(p[0], p[1])})
		finalde = false
		hizli = false
		ipucu = ""
	S.moves = 0
	S.clock = 0.0
	var n = Motor.lv(S)
	var k = Motor.stars(S)
	var eski = hazine.stars.get(n, 0)
	var son = S.day == Motor.SEMT[S.semt].len - 1
	var tekrar = S.get("replay", false)
	var odul = 15 * maxi(0, k - eski)
	if not tekrar:
		odul += 10 + (10 if S.rule != "" else 0) + (100 if son else 0)
	hazine.stars[n] = maxi(eski, k)
	hazine.coins += odul
	S.live = false
	yuz("happy")
	Ses.cal("kazandi")
	titre(200)
	Efekt.konfeti(yer.en, 90)
	_fisekler(2 + k, 0.17)
	await bekle(0.8)
	Ses.soyle(S.char, "win")
	mesgul = false
	var parca = []
	var kim = S.char
	if tekrar:
		parca = [["baslik", Dil.t("ui.level", {"n": n + 1})], ["yildiz", k]]
		if k > eski:
			parca.append(["yazi_altin", Dil.t("ui.newStars", {"n": k - eski, "g": ""}).strip_edges(), odul, "+"])
		else:
			parca.append(["yazi", Dil.t("ui.noStars")])
		parca.append(["sira", ["tekrar", Dil.t("ui.again"), 0], ["harita", Dil.t("ui.map"), 1]])
		pencere_ac(parca)
	elif son:
		var semt = S.semt
		var ad = Dil.t("semt")[semt]
		var bitti = semt == Motor.SEMT.size() - 1
		var rozetler = []
		for q in S.slots:
			if q != null:
				rozetler.append(Cirak.resim(q.id, sehir()))
		parca = [["kisi", kim, "happy"], ["baslik", Dil.t("ui.allDone") if bitti else Dil.t("ui.yours", {"s": ad})], ["yildiz", k], ["yazi", Dil.t("ui.sum", {"n": Dil.para(S.total)}) + "<br>" + Dil.t("ui.best", {"n": Dil.para(S.best)})]]
		if rozetler.size() > 0:
			parca.append(["rozetler", rozetler])
		if not bitti:
			parca.append(["yazi", "<b>" + Dil.t("ui.teamStays" if Motor.same(semt + 1) else "ui.teamPick", {"n": Motor.CARRY}) + "</b>"])
		parca.append(["altin", odul])
		parca.append(["dugme", "harita", Dil.t("ui.toMap"), -1])
		pencere_ac(parca)
		hazine.kit[semt] = {"char": kim, "slots": Motor.copy(S.slots)}
		yeni_bolge(mini(Motor.SEMT.size() - 1, semt + 1), kim, S.slots)
	else:
		taslak = {"pre": false, "o": Motor.offer(S), "on": -1, "re": mini(3, artan)}
		parca = [["baslik", Dil.t("ui.cleared", {"n": n + 1})], ["yildiz", k], ["yazi", Dil.t("ui.sum", {"n": Dil.para(S.total)})], ["altin", odul]]
		if taslak.re > 0:
			parca.append(["yazi", Dil.t("ui.erken", {"n": taslak.re})])
		parca.append(["dugme", "kapat", Dil.t("ui.pickCirak"), -1])
		pencere_ac(parca)
	kaydet()
	for i in range(k):
		await bekle(0.28)
		Ses.cal("yildiz" + str(i))


func kaybetti():
	yuz("sad")
	if not S.more:
		can_yak()
		return
	var eksik = Motor.target(S) - S.total
	Ses.cal("kaybetti")
	titre(160)
	kaydet()
	var y = ""
	if eksik > 0:
		y = Dil.t("ui.miss", {"n": Dil.para(eksik)})
	if not Motor.goal_ok(S):
		y += ("<br>" if y != "" else "") + Dil.t("ui.missGoal", {"g": Dil.t("goal." + Motor.goal(S).k)[0]})
	pencere_ac([
		["kisi", S.char, "sad"], ["baslik", Dil.t("ui.outT" if S.timed else "ui.out")], ["yazi", y],
		["dugme", "ek", Dil.t("ui.plusSecs" if S.timed else "ui.plusMoves", {"n": Motor.MORE.secs if S.timed else Motor.MORE.moves}), Motor.MORE.price],
		["yazi", Dil.t("ui.moreP", {"n": Dil.para(hazine.coins)}) + "<br>" + (Dil.t("ui.leaveR") if S.get("replay", false) else Dil.t("ui.leaveL", {"n": S.lives})), 14],
		["sira", ["birak", Dil.t("ui.leave"), 0]],
	])


## Bir can yakar. sessiz: oyuncu ayarlardan kendisi istedi, can kaldıysa pencere açılmadan başlar. Can kaldıysa aynı level aynı çıraklarla yeniden başlar, kalmadıysa bölge baştan.
func can_yak(sessiz = false):
	if S.get("replay", false):
		yuz("sad")
		pencere_ac([["kisi", S.char, "sad"], ["baslik", Dil.t("ui.noStar")], ["yazi", Dil.t("ui.noStarP")], ["sira", ["harita", Dil.t("ui.map"), 0], ["tekrar", Dil.t("ui.retry"), 1]]])
		return
	S.lives -= 1
	Ses.cal("kaybetti")
	Ses.soyle(S.char, "yandi")
	var kim = S.char
	var semt = S.semt
	if S.lives < 1:
		var bas_ekip = S["from"] if S.choose > 0 else S.start
		var en_iyi = S.best
		yeni_bolge(semt, kim, bas_ekip)
		kaydet()
		pencere_ac([["kisi", kim, "sad"], ["baslik", Dil.t("ui.lost0")], ["yazi", Dil.t("ui.lost0P", {"s": Dil.t("semt")[semt]})], ["yazi", Dil.t("ui.best", {"n": Dil.para(en_iyi)})], ["sira", ["harita", Dil.t("ui.map"), 0], ["devam", Dil.t("ui.retry"), 1]]])
		return
	hazine.games += 1
	Motor.retry(S)
	S.live = false
	if sessiz:
		kaydet()
		gir()
		return
	boya()
	yuz("sad")
	kaydet()
	var y = Dil.t("ui.lost1P", {"n": Motor.lv(S) + 1})
	if S.lives == 1:
		y += "<br>" + Dil.t("ui.last")
	pencere_ac([["kisi", kim, "sad"], ["baslik", Dil.t("ui.lost1")], ["kalpler", S.lives], ["yazi", y], ["sira", ["harita", Dil.t("ui.map"), 0], ["devam", Dil.t("ui.retry"), 1]]])


## Yeni yolculuk: eski ekipten 3 çırak seçilir.
func takim_sec():
	tutulan = []
	if ekran == "level":
		boya()
	pencere_ac([["baslik", Dil.t("ui.teamT")], ["yazi", Dil.t("ui.teamP", {"c": Dil.t("city." + Motor.CITY[sehir()].id), "n": S.choose})], ["takim"], ["dugme", "yola", Dil.t("ui.teamGo", {"n": 0, "t": S.choose}), -1]])


func takim_bas(i):
	Ses.cal("dokun")
	if tutulan.has(i):
		tutulan.erase(i)
	else:
		if tutulan.size() >= S.choose:
			tutulan.pop_front()
		tutulan.append(i)
	var q = S["from"][i]
	pencere.parca[1][1] = "<b>" + Cirak.ad(q.id, sehir()) + ":</b> " + Cirak.aciklama(q.id, q.lv, sehir())
	pencere.parca[3][2] = Dil.t("ui.teamGo", {"n": tutulan.size(), "t": S.choose})


# ---- çırak seçimi ----
func secilen():
	return taslak.o[taslak.on] if taslak.on >= 0 else 0


func bende(id):
	for q in S.slots:
		if q != null and q.id == id:
			return q
	return null


## Yalnız Kurt'un yanındaki boş sütun: oraya çırak konursa Kurt susar.
func susturur(c):
	if S.slots[c] != null:
		return false
	for k in [c - 1, c + 1]:
		if Motor.dolu(S, k) and S.slots[k].id == 19 and Motor.near(S, k) == 0:
			return true
	return false


func taslak_yazisi():
	var id = secilen()
	if id == 0:
		return Dil.t("ui.ask1").split(",")[0] + "."
	if bende(id) != null:
		return ""
	for c in range(Motor.W):
		if Motor.sparks(S, id, c) != "":
			return Dil.t("ui.askS")
	if Motor.full(S) == Motor.W:
		return Dil.t("ui.ask2")
	if SARTLI.has(id):
		return Dil.t("ui.ask" + str(id))
	for c in range(Motor.W):
		if susturur(c):
			return Dil.t("ui.askW")
	return Dil.t("ui.ask")


## Kart parmakla da sütuna taşınabilir; başka yere bırakılırsa seçili kalır.
func _cirak_surukle(p):
	if tasima == null:
		if not basili.begins_with("kart:") or p.distance_to(bas_yer) < yer.c * 0.25:
			return
		taslak.on = int(basili.split(":")[1])
		tasima = {"id": secilen(), "p": p}
		basili = ""
		Ses.cal("dokun")
	tasima.p = p
	dokunma_an = sn


func _cirak_birak(p):
	var id = tasima.id
	tasima = null
	var c = sutun_bul(p)
	if c >= 0:
		cirak_koy(c)
	elif bende(id) != null:
		taslak.on = -1


## Parmağın altındaki sütun, yoksa -1. Üstü ve altı biraz paylı.
func sutun_bul(p):
	if p.y < yer.tente - yer.c * 0.5 or p.y > yer.tente + yer.c * 1.6:
		return -1
	var i = int(floor((p.x - yer.kx - 10) / yer.c))
	return i if i >= 0 and i < Motor.W else -1


func kart_bas(i):
	taslak.on = i
	if bende(taslak.o[i]) != null:
		cirak_koy(0)
	else:
		Ses.cal("dokun")


func cirak_koy(c):
	var id = secilen()
	var pre = taslak.pre
	if bende(id) == null:
		hazine.gorulen["koy"] = hazine.gorulen.get("koy", 0) + 1
	Motor.place(S, id, c)
	taslak = null
	mesgul = true
	S.sealed = -1
	var k = 0
	for i in range(Motor.W):
		if S.slots[i] != null and S.slots[i].id == id:
			k = i
	var p = sutun_yeri(k)
	vurus["cirak" + str(k)] = [sn, 1.32]
	Ses.cal("kombo3")
	titre(30)
	Efekt.patlat(p.x, p.y, ["ffcf33", "ffffff", "ff6a3d"], 40, 1.4)
	await bekle(0.52)
	mesgul = false
	for q in Motor.pairs(S):
		if hazine.combos.has(q.id):
			continue
		hazine.combos[q.id] = true
		Ses.cal("kombo6")
		Ses.soyle(S.char, "c5")
		Efekt.konfeti(yer.en, 80)
		_fisekler(4, 0.22)
		titre(160)
		var b = Defter.kazanc(q)
		pencere_ac([["mor", Dil.t("ui.found")], ["ikili", Cirak.resim(S.slots[q.at].id, sehir()), Cirak.resim(S.slots[q.at + 1].id, sehir())], ["baslik", Dil.t("combo." + q.id)], ["yazi", Dil.t("ui.foundP", {"b": "<b>" + b + "</b>"}) + "<br>" + Dil.t("ui.foundN", {"n": hazine.combos.size(), "t": Motor.COMBO.size()})], ["dugme", "sonraki_pre" if pre else "sonraki", Dil.t("ui.wow"), -1]])
		return
	sonraki(pre)


## Çırak seçildi: ilk seçimlerde aynı level başlar, level sonunda sıradaki levele geçilir.
func sonraki(pre):
	taslak = null
	pencere = null
	if pre:
		S.picks -= 1
	else:
		S.day += 1
	S.live = false
	if pre:
		gir()
	else:
		haritaya(Motor.lv(S) - 1)


# ---- düğmeler ----
func pencere_ac(parca):
	pencere = {"t": 0.0, "parca": parca}


func bas(ad):
	if mesgul:
		return
	var p = ad.split(":")
	if p[0] == "guc":
		guc_bas(p[1])
		return
	if p[0] == "renk":
		renk_bas(int(p[1]))
		return
	if p[0] == "kart":
		kart_bas(int(p[1]))
		return
	if p[0] == "takim":
		takim_bas(int(p[1]))
		return
	if p[0] == "sutun":
		if taslak != null and secilen() > 0:
			cirak_koy(int(p[1]))
		elif taslak == null:
			sutun_bilgi(int(p[1]))
		return
	if Rehber.bas(self, p):
		return
	Ses.cal("dokun")
	if Ayarlar.bas(self, p[0]):
		return
	match p[0]:
		"menu":
			Ayarlar.ac(self)
		"defter":
			Defter.ac(self)
		"kapat":
			pencere = null
			if taslak != null and ekran == "level":
				taslak_tanit()
		"urun_sec":
			renk_sec = not renk_sec
		"bitir":
			pencere = null
			kazandi()
		"devam":
			gir()
		"yola":
			if tutulan.size() >= S.choose:
				Motor.carry(S, tutulan)
				Ses.cal("kombo4")
				gir()
		"bos_gec":
			sonraki(taslak.pre)
		"yenile":
			if taslak.re > 0:
				taslak.re -= 1
				taslak.o = Motor.offer(S)
				taslak.on = -1
				kaydet()
			else:
				de(Dil.t("ui.reYok"), 2.5)
		"sonraki":
			sonraki(false)
		"sonraki_pre":
			sonraki(true)
		"harita":
			haritaya()
		"tekrar":
			tekrar_oyna(Motor.lv(S))
		"birak":
			pencere = null
			can_yak()
		"dukkan":
			Dukkan.ac(self)
		"al":
			Dukkan.al(self, p[1])
		"ek":
			if hazine.coins < Motor.MORE.price:
				Ses.cal("olmaz")
				return
			hazine.coins -= Motor.MORE.price
			S.more = false
			if S.timed:
				S.clock += Motor.MORE.secs
				S.span = maxf(S.span, S.clock)
			else:
				S.moves += Motor.MORE.moves
			pencere = null
			Ses.cal("yildiz2")
			ek_yazisi(Motor.MORE)
			yuz("happy", 1.6)
			kaydet()
			oneri_sonra()


func sutun_bilgi(i):
	Ses.cal("dokun")
	var q = S.slots[i]
	if q == null:
		pencere_ac([["baslik", Dil.t("ui.colEmpty", {"n": i + 1})], ["yazi", Dil.t("ui.colEmptyP")], ["dugme", "kapat", Dil.t("ui.ok"), -1]])
		return
	var ad = Cirak.ad(q.id, sehir())
	var y = Cirak.aciklama(q.id, q.lv, sehir()) + "<br>" + (Dil.t("ui.sealed") if S.sealed == i else Dil.t("ui.works", {"n": i + 1}))
	var f = Motor.fits(S, q.id, i)
	if f != null:
		y += "<br>" + Dil.t("ui.fitY" if f else "ui.fitN")
	var parca = [["resim", Cirak.resim(q.id, sehir()), 84], ["baslik", Dil.t("ui.lv", {"n": ad, "l": q.lv}) if q.lv > 1 else ad], ["yazi", y]]
	if q.id == 19:
		parca.append(["kurt", sehir(), q.lv])
	for k in Motor.pairs(S):
		if k.at == i or k.at == i - 1:
			parca.append(["uyari", "<b>" + Dil.t("combo." + k.id) + "</b> " + Defter.kazanc(k), true])
	parca.append(["sira", ["ornek:%d:%d" % [q.id, q.lv], Dil.t("ui.example"), 0], ["kapat", Dil.t("ui.ok"), 1]])
	pencere_ac(parca)


# ================= ÇİZİM =================
## Tezgâhın sarsıntı ve büyüme dönüşümü.
func _yigin_donusumu():
	var m = Vector2(yer.en / 2.0, yer.kasa.get_center().y)
	return Transform2D(0.0, Vector2(yigin.o, yigin.o), 0.0, m - m * yigin.o + Vector2(yigin.x, yigin.y))


## Katmanlar sırayla çizilir: alt, tahta, ust. Düğme listesi her çizimde baştan kurulur, dokunma en son listeye bakar.
func ciz_alt(ci):
	dugmeler = []
	Cizim.taban = Transform2D()
	Cizim.duzelt(ci)
	var o = maxf(yer.en / 9.0, yer.boy / 16.0)
	Cizim.resim(ci, "sahne", yer.en / 2.0, yer.boy / 2.0, o * 9)
	if sicak >= 5:
		ci.draw_rect(Rect2(0, 0, yer.en, yer.boy), Color(0.11, 0.06, 0.14, 0.42))
	_ciz_hud(ci)
	_ciz_hesap(ci)
	Cizim.taban = _yigin_donusumu()
	Cizim.duzelt(ci)
	_ciz_kasa(ci)
	Cizim.taban = Transform2D()
	Cizim.duzelt(ci)


func _ciz_hud(ci):
	var h = yer.hud
	var x = h.position.x
	var y = h.position.y
	Cizim.kutu(ci, h, Color("ffe3c2") if S.timed else Cizim.KAGIT, 18, 3, 4)
	Cizim.kutu(ci, Rect2(x + 10, y + 9, 62, 58), Color("7cd3cf"), 12, 3)
	Cizim.resim(ci, "yuz/" + S.char + "_" + hal, x + 41, y + 38, 56)
	var b = bar_yeri()
	var t = Motor.target(S)
	var hedef = Dil.t("ui.target", {"n": Dil.para(t)})
	var ad = Dil.t("ui.level", {"n": Motor.lv(S) + 1})
	var kalp = 0 if S.get("replay", false) else Motor.LIVES
	var kg = clampf(yer.en * 0.033, 10.0, 14.0)
	var boy = Gorunum.boy(clampf(yer.en * 0.0355, 11.5, 14.0), clampf(yer.en * 0.037, 12.0, 16.0))
	boy = Cizim.sigan(ad + hedef, boy, b.size.x - 16 - kalp * (kg + 1), Cizim.baloo)
	Cizim.yazi(ci, ad, b.position.x, y + 16, boy, Cizim.INK, -1, 0.0, Cizim.baloo)
	var kx = b.position.x + Cizim.gen(ad, boy, Cizim.baloo) + 4 + kg / 2.0
	for i in range(kalp):
		Cizim.resim(ci, "simge/kalp" + str(1 if i < S.lives else 0), kx + i * (kg + 1), y + 16, kg)
	Cizim.yazi(ci, hedef, b.end.x, y + 16, boy, Cizim.INK, 1, 0.0, Cizim.baloo)
	Cizim.kutu(ci, b, Color("e4d3ae"), 13, 0)
	var en = maxf(0.0, kasa.dolu * (b.size.x - 6))
	if en > 1:
		var gecti = kasa.v >= t
		var r = Rect2(b.position.x + 3, b.position.y + 3, maxf(en, 6.0), 19)
		var y1 = minf(9.5, r.size.x / 2.0)
		Cizim.gecis(ci, r, Color("ffe06a") if gecti else Color("7bd84f"), Color("ffb51f") if gecti else Color("3da32d"), y1)
	Cizim.kutu(ci, b, Color(1, 1, 1, 0), 13, 3)
	Cizim.yazi(ci, Dil.para(kasa.v), b.position.x + 3 + (b.size.x - 6) * 0.24, b.get_center().y, 15, Cizim.INK)
	var k = para_yildizi(int(kasa.v + 0.5))
	for i in range(3):
		var p = yildiz_yeri(i)
		Cizim.resim(ci, "simge/yildiz" + str(1 if k > i else 0), p.x, p.y, 22, olcek("yildiz" + str(i)))
	var bilgi = bilgi_yazisi()
	var renk = Color("c01d12") if S.rule != "" else Cizim.INK
	var yt = Cizim.baloo if S.rule != "" else Cizim.ince
	Cizim.yazi(ci, bilgi, b.position.x, y + 60, Cizim.sigan(bilgi, Gorunum.boy(13, 16), b.size.x, yt), renk, -1, 0.0, yt)
	_ciz_kalan(ci, Vector2(h.end.x - 41, y + 38))


func _ciz_kalan(ci, m):
	var o = olcek("kalan")
	Cizim.donustur(ci, m.x, m.y, 0.0, o, o)
	if S.timed:
		var n = int(maxf(0.0, ceil(S.clock)))
		var az = S.clock <= 8 and not Motor.passed(S)
		ci.draw_circle(Vector2(), 31, Cizim.INK)
		ci.draw_circle(Vector2(), 28, Color.WHITE if az else Color("7d2015"))
		var u = clampf(S.clock / maxf(1.0, S.span), 0.0, 1.0)
		if u > 0.001:
			ci.draw_arc(Vector2(), 25, -PI / 2, -PI / 2 + TAU * u, 48, Color("ff3b22") if az else Cizim.SARI, 6, true)
		ci.draw_circle(Vector2(), 22, Color("c01d12") if az else Cizim.INK)
		Cizim.duzelt(ci)
		Cizim.donustur(ci, m.x, m.y, 0.0, o, o)
		Cizim.yazi(ci, str(n), 0, -4, 22, Cizim.BEYAZ)
		Cizim.yazi(ci, Dil.t("ui.secsW"), 0, 11, Cizim.sigan(Dil.t("ui.secsW"), 15, 35, Cizim.baloo) if Gorunum.buyuk else 9.5, Cizim.BEYAZ, 0, 0.0, Cizim.baloo)
	else:
		var az = S.moves <= 1 and not Motor.passed(S)
		var renk = Color("ff7a2f") if az and fmod(Gorunum.saat(sn), 1.4) > 0.7 else Cizim.KIRMIZI
		Cizim.kutu(ci, Rect2(-31, -29, 62, 58), renk, 12, 3)
		Cizim.yazi(ci, str(S.moves), 0, -7, 26, Cizim.BEYAZ)
		Cizim.yazi(ci, Dil.t("ui.movesW"), 0, 13, Gorunum.boy(13, 15), Cizim.BEYAZ, 0, 0.0, Cizim.baloo)
	Cizim.duzelt(ci)


func _ciz_cip(ci, m, metin, renk, o, aci = 0.0):
	var g = maxf(68.0, Cizim.gen(metin, 20) + 22)
	Cizim.donustur(ci, m.x, m.y, aci, o, o)
	Cizim.kutu(ci, Rect2(34 - g, -18.5, g, 37), renk, 12, 3)
	Cizim.yazi(ci, metin, 34 - g / 2.0, 0, 20, Cizim.BEYAZ)
	Cizim.duzelt(ci)


func _ciz_hesap(ci):
	var o = gorevler()
	var r = gorev_kutulari(o.size())
	var gecti = S.live and Motor.passed(gor) and not Motor.over(S) and not finalde
	if gecti and not mesgul:
		var b = Rect2(yer.hesap.position.x, yer.hesap.position.y + 1, 132, yer.hesap.size.y - 2)
		var n = yenileme_hakki()
		dugme_ciz(ci, "bitir", b, "" if n > 0 else Dil.t("ui.closeUp"), 18, Cizim.SARI if fmod(Gorunum.saat(sn), 1.2) < 0.6 else Color("fff0a0"))
		if n > 0:
			# İkinci satır erken bitirmenin çırak seçimine ne kattığını söyler.
			var y = b.position.y + (4 if basili == "bitir" else 0)
			Cizim.yazi(ci, Dil.t("ui.closeUp"), b.get_center().x, y + 15.5, Cizim.sigan(Dil.t("ui.closeUp"), 17, 118), Cizim.INK)
			var re = Dil.t("ui.closeRe", {"n": n})
			Cizim.yazi(ci, re, b.get_center().x, y + 32, Cizim.sigan(re, Gorunum.boy(13, 15), 122, Cizim.baloo), Cizim.YESIL.darkened(0.25), 0, 0.0, Cizim.baloo)
	else:
		for i in range(o.size()):
			_ciz_gorev(ci, r[i], o[i], i, o.size() > 1)
	var p = puan_yeri()
	var c = carpan_yeri()
	var sicakmi = carpan >= 8
	var om = olcek("carpan") * (1.0 + 0.1 * dalga(0.16, 0.0) if sicakmi else 1.0)
	_ciz_cip(ci, p, Dil.para(puan), Cizim.MAVI, olcek("puan"))
	_ciz_cip(ci, c, Dil.ondalik(carpan), Color("f2551f") if sicakmi else Cizim.KIRMIZI, om)
	Cizim.yazi(ci, "×", c.x - 46.5, p.y, 24, Cizim.BEYAZ, 0, 5.0)


func _ciz_gorev(ci, r, g, i, iki):
	var m = r.get_center()
	var o = olcek("gorev" + str(i))
	var w = r.size.x
	var bitti = g[2] > 0 and g[1] >= g[2]
	var renk = Cizim.SARI
	if g[2] == 0:
		renk = Color("ff8a5c")
	elif bitti:
		renk = Color("7fdc55")
	Cizim.donustur(ci, m.x, m.y, 0.0, o, o)
	Cizim.kutu(ci, Rect2(-w / 2.0, -r.size.y / 2.0, w, r.size.y), renk, 14, 3, 3)
	Cizim.duzelt(ci)
	var rs = 31.0 if iki else 36.0
	if g[2] == 0:
		Cizim.resim(ci, g[0], m.x, m.y - 1, 34, o)
		return
	Cizim.donustur(ci, m.x, m.y, 0.0, o, o)
	var pay = clampf(g[1] / float(g[2]), 0.0, 1.0)
	if pay > 0.03:
		Cizim.kutu(ci, Rect2(-w / 2.0 + 5, r.size.y / 2.0 - 9, (w - 10) * pay, 6), Cizim.YESIL, 3, 0)
	Cizim.duzelt(ci)
	var boy = 21 if iki else 25
	var metin = Dil.para(maxi(0, g[2] - g[1]))
	var ek = Dil.t("ui.leftW") if not iki and not bitti and g[2] < 100 else ""
	var yg = 28.0 if bitti else Cizim.gen(metin, boy)
	var eg = Cizim.gen(ek, 14, Cizim.baloo) + 5 if ek != "" else 0.0
	var ara = 2 if iki else 5
	var top = rs + ara + yg + eg
	if top > w - 10 and not bitti:
		# Dar kutuda önce simge küçülür, sayı okunur kalsın diye yazı ondan sonra.
		rs = maxf(20.0, w - 10 - ara - yg - eg)
		boy = Cizim.sigan(metin, boy, w - 10 - rs - ara - eg)
		yg = Cizim.gen(metin, boy)
		top = rs + ara + yg + eg
	var x0 = m.x - top / 2.0
	Cizim.resim(ci, g[0], x0 + rs / 2.0, m.y - 2.5, rs, o)
	if bitti:
		Cizim.resim(ci, "simge/tik", x0 + rs + ara + 14, m.y - 2.5, 28, o)
	else:
		Cizim.yazi(ci, metin, x0 + rs + ara, m.y - 2.5, boy, Cizim.INK, -1)
		if ek != "":
			Cizim.yazi(ci, ek, x0 + rs + ara + yg + 5, m.y - 1, 14, Cizim.INK, -1, 0.0, Cizim.baloo)


func _ciz_kasa(ci):
	var r = yer.kasa
	var c = yer.c
	if sicak >= 3:
		var renk = Color(["ffe04a", "ff9d2e", "ff6b6b", "c99bff", "c99bff"][sicak - 3])
		for i in range(6):
			Cizim.kutu(ci, r.grow(4.0 + i * (2 + sicak)), Color(renk.r, renk.g, renk.b, 0.16), 20 + i * 6, 0)
	Cizim.kutu(ci, Rect2(r.position.x, r.position.y + 6, r.size.x, r.size.y), Cizim.INK, 16, 0)
	Cizim.gecis(ci, r.grow(-1.5), Color("f2662f") if S.timed else Color("b9713a"), Color("b32a16") if S.timed else Color("8a4c22"), 14.5)
	Cizim.kutu(ci, r, Color(1, 1, 1, 0), 16, 3)
	var q = yer.sira
	if S.rule == "perde" and S.live:
		Cizim.gecis(ci, q, Color("2f6fc4"), Color("4d8fe0"), 0.0, 10.0)
		return
	Cizim.gecis(ci, q, Color("d9a866"), Color("f3d5a0"), 0.0, 10.0)
	var kay = 1.0 if Gorunum.sakin else clampf((sn - ruzgar_t) / 0.26, 0.0, 1.0)
	var y0 = q.position.y + c * 0.4
	for x in range(Motor.W):
		var px = q.position.x + (x + 0.5) * c + 16 * (1 - kay)
		var on = "urun/" + str(sehir()) + "_"
		Cizim.resim(ci, on + str(gor.queue[x][1]), px, y0 + c * 0.16, c * 0.32, 1.0, 0.0, 0.62)
		Cizim.resim(ci, on + str(gor.queue[x][0]), px, y0 + c * 0.53, c * 0.4)


# ---- tahta ----
func ciz_tahta(ci):
	Cizim.taban = Transform2D()
	var c = yer.c
	istek = istenenler()
	ci.draw_texture_rect(Cizim.doku("ekran/tezgah"), Rect2(0, 0, c * 6, c * 7), false)
	for k in camur:
		Cizim.resim(ci, "engel/camur", (k % 10 + 0.5) * c, (k / 10 + 0.5) * c, c * 0.96)
	for t in kaybolan:
		if not t.bitti:
			_ciz_tas(ci, t)
	var ustte = null
	for r in taslar:
		for t in r:
			if t == null:
				continue
			if secili != null and t.no == taslar[secili[0]][secili[1]].no:
				ustte = t
			else:
				_ciz_tas(ci, t)
	if ustte != null:
		_ciz_tas(ci, ustte)
	for f in sinekler:
		_ciz_sinek(ci, (f.x + 0.5) * c, (f.y + 0.5) * c)


func _ciz_sinek(ci, x, y):
	Cizim.resim(ci, "engel/sinek", x + yer.c * 0.14, y - yer.c * 0.17, yer.c * 0.72 * (1.0 + 0.05 * sin(Gorunum.saat(sn) * 40)))


func _ciz_tas(ci, t):
	var c = yer.c
	var x = (t.x + 0.5) * c
	var y = (t.y + 0.5) * c
	if t.y < -0.99 or t.k <= 0.01:
		return
	var v = t.v
	var ob = Motor.engel(v)
	var renk = Motor.renk(v)
	var o = t.k * olcek("t" + str(t.no))
	if ob == Motor.KASA:
		Cizim.resim(ci, "engel/kilitli" if Motor.can(v) > 1 else "engel/kasa", x, y, c * 0.97, o, t.don)
		return
	if ob == Motor.CURUK:
		Cizim.resim(ci, "engel/curuk", x, y, c * 0.97, o, t.don)
		return
	if ob == Motor.ORTU:
		Cizim.resim(ci, "engel/ortu", x, y, c * 0.97, o, t.don)
		return
	if istek.has(renk):
		Cizim.kutu(ci, Rect2(x - c * 0.47, y - c * 0.47, c * 0.94, c * 0.94), Color(1, 0.84, 0.2, 0.42), 13, 3, 0, Color("ffb300"))
	if renk == S.star:
		Cizim.resim(ci, "ekran/gunun", x, y, c * 0.9, 0.97 + 0.12 * dalga(1.0))
	if t.yan:
		Cizim.resim(ci, "ekran/parla", x, y, c * 1.12)
		o *= 1.2
	var aci = t.don
	if secili != null and taslar[secili[0]][secili[1]].no == t.no:
		# Sakin efektlerde sallanmaz ama seçildiği belli olsun diye büyük durur.
		var d = dalga(0.4, 1.0)
		o *= 1.0 + 0.16 * d
		aci += 0.087 * d
	var u = sn - oneri_t
	if u < 1.4 and _onerilen(t):
		var d = 1.0 if Gorunum.sakin else 0.5 - 0.5 * cos(u * PI / 0.35)
		o *= 1.0 + 0.08 * d
		aci += 0.21 * d
	var s = Motor.ozel(v)
	var buzlu = ob == Motor.BUZ
	# İstenen ürünün altın çerçevesi buzun çevresinde görünür kalır.
	var buz_gen = c * (0.84 if istek.has(renk) else 0.94)
	if buzlu:
		Buz.arka(ci, x, y, buz_gen, o)
	if s == Motor.SEPET:
		var d = dalga(0.8, 0.5)
		Cizim.resim(ci, "ozel/4", x, y, c * 0.88, o * (1.0 + 0.06 * d), aci - 0.07 + 0.14 * d)
	else:
		Cizim.resim(ci, "urun/" + str(sehir()) + "_" + str(renk), x, y, c * (0.8 if buzlu else 0.88), o, aci, 0.45 if renk == S.banned else 1.0)
	if s == Motor.BOMBA:
		Cizim.resim(ci, "ozel/3", x, y, c * 0.97, o, Gorunum.saat(sn) * TAU / 5.0)
	elif s == Motor.SATIR or s == Motor.SUTUN:
		Cizim.resim(ci, "ozel/" + str(s), x, y, c * 0.97, o * (0.97 + 0.12 * dalga(0.7)))
	if buzlu:
		Buz.on(ci, x, y, buz_gen, sn, o)
	elif ob == Motor.SINEK:
		_ciz_sinek(ci, x, y)
	var isaretli = Gorunum.isaret and renk < Motor.NC
	if isaretli:
		Cizim.resim(ci, "isaret/" + str(renk), x + c * 0.28 * o, y + c * 0.28 * o, c * 0.38, o, t.don)
	if renk == S.banned:
		# Köşede renk körü işareti varsa yasak öteki köşeye geçer.
		_ciz_yasak(ci, x + c * (-0.29 if isaretli else 0.29) * o, y + c * 0.29 * o, c * 0.3 * o)


## Zabıtanın yasakladığı ürünün köşesindeki küçük işaret. Prototipteki kalın kırmızı bant gözü yorduğu için ürün saydamlaşır, işaret küçülür.
func _ciz_yasak(ci, x, y, gen):
	Cizim.kutu(ci, Rect2(x - gen / 2.0, y - gen / 2.0, gen, gen), Color("d8503f"), gen / 2.0, 1.5, 0, Cizim.BEYAZ)
	Cizim.kutu(ci, Rect2(x - gen * 0.25, y - gen * 0.08, gen * 0.5, gen * 0.16), Cizim.BEYAZ, gen * 0.08, 0)


func _onerilen(t):
	if mesgul:
		return false
	for q in oneri:
		if taslar[q[0]][q[1]] != null and taslar[q[0]][q[1]].no == t.no:
			return true
	return false


# ---- üst katman ----
func dugme_ciz(ci, ad, r, metin, boy, renk = null, saydam = 1.0, altin = -1):
	Cizim.dugme(ci, r, metin, boy, renk, basili == ad, saydam, altin)
	dugme_koy(ad, r)


func ciz_ust(ci):
	Cizim.taban = _yigin_donusumu()
	Cizim.duzelt(ci)
	_ciz_tente(ci)
	Cizim.taban = Transform2D()
	Cizim.duzelt(ci)
	_ciz_alt_sira(ci)
	Efekt.ciz_isinlar(ci)
	_ciz_tasinan(ci)
	Efekt.ciz_parca(ci, sehir())
	Efekt.ciz_ucan(ci)
	for q in dusen:
		var u = 0.0 if Gorunum.sakin else 1.0 - pow(q.t / q.sure, 1.7)
		Cizim.resim(ci, q.ad, q.x, q.y - 260 * u, 74, 1.0, -2.8 * u)
	_ciz_pal(ci)
	var fu = (sn - flas[0]) / 0.42
	if flas[1] > 0 and fu < 1:
		ci.draw_texture_rect(Cizim.doku("ekran/flas"), Rect2(-yer.en * 0.4, -yer.boy * 0.1, yer.en * 1.8, yer.boy * 1.3), false, Color(1, 1, 1, flas[1] * (1 - fu)))
	if S.timed and S.live and S.clock <= 8 and S.clock > 0 and not Motor.passed(S):
		var a = 0.15 + 0.6 * dalga(0.5, 1.0)
		_ciz_kizil_kenar(ci, a)
	Efekt.ciz_soz(ci, yer.en / 2.0, yer.boy * 0.54, sn)
	if ipucu != "":
		_ciz_ipucu(ci)
	if kart != null:
		dugmeler = []
		_ciz_kart(ci)
	elif pencere != null:
		dugmeler = []
		_ciz_pencere(ci)
	elif taslak != null:
		_ciz_taslak(ci)


## Süre biterken ekranın dört kenarından içeri solan kızıllık.
func _ciz_kizil_kenar(ci, saydam):
	var dis = [Vector2(), Vector2(yer.en, 0), Vector2(yer.en, yer.boy), Vector2(0, yer.boy)]
	var ic = [Vector2(36, 36), Vector2(yer.en - 36, 36), Vector2(yer.en - 36, yer.boy - 36), Vector2(36, yer.boy - 36)]
	var koyu = Color(1, 0.16, 0.07, saydam)
	var acik = Color(1, 0.16, 0.07, 0)
	for i in range(4):
		var j = (i + 1) % 4
		ci.draw_polygon([dis[i], dis[j], ic[j], ic[i]], [koyu, koyu, acik, acik])


## Büyük yazıda satıra sığmayan ipucu alt satıra geçer; kutu yukarı doğru uzar.
func _ciz_ipucu(ci):
	var boy = Gorunum.boy(15, 18)
	var metin = "<b>" + ipucu + "</b>"
	var l = Cizim.satirlar(metin, boy, yer.en * 0.94 - 28 if Gorunum.buyuk else INF)
	var g = 0.0
	for q in l:
		g = maxf(g, q.gen)
	var h = l.size() * boy * 1.35 + 12 if Gorunum.buyuk else 32.0
	var r = Rect2(yer.en / 2.0 - g / 2.0 - 14, yer.alt.position.y - 6 - h, g + 28, h)
	Cizim.kutu(ci, r, Cizim.INK, 12, 0)
	Cizim.paragraf(ci, metin, yer.en / 2.0, r.get_center().y - l.size() * boy * 0.675, boy, yer.en * 0.94 - 28 if Gorunum.buyuk else INF, Cizim.BEYAZ, 1.35)


func _ciz_tente(ci):
	var c = yer.c
	var x0 = yer.kx + 10
	var y0 = yer.tente
	var h = c * 1.3
	var bagli = {}
	for k in Motor.pairs(S):
		bagli[k.at] = true
	var id = secilen() if taslak != null else 0
	var secim = id > 0 and bende(id) == null
	for i in range(Motor.W):
		var dy = 5.0 * dalga(0.55, 0.0) if secim else 0.0
		var r = Rect2(x0 + i * c, y0 + dy, c, h)
		var yari = c * 0.42
		Cizim.kutu(ci, Rect2(r.position.x, r.position.y + 4, c, h), Color(0.17, 0.1, 0.18, 0.4), 0, 0, 0, null, yari)
		if i % 2:
			Cizim.gecis(ci, r, Color("dfd8c6"), Color("ffffff"), 0.0, yari)
		else:
			Cizim.gecis(ci, r, Color("c9271a"), Color("ef4a34"), 0.0, yari)
		Cizim.kutu(ci, r, Color(1, 1, 1, 0), 0, 2, 0, null, yari)
		_ciz_sutun(ci, i, r)
		if secim:
			if gor.slots[i] == null:
				var n = Vector2(r.get_center().x, r.position.y + c * 0.72)
				ci.draw_circle(n, c * (0.21 + 0.04 * dalga(0.55)), Cizim.SARI, true, -1.0, true)
				Cizim.yazi(ci, "+", n.x, n.y, 20, Cizim.INK)
			if tasima != null and sutun_bul(tasima.p) == i:
				Cizim.kutu(ci, r, Color(1, 0.81, 0.2, 0.35), 0, 4, 0, Cizim.SARI, yari)
			_ciz_uygun(ci, i, r, id)
		if taslak != null or pencere == null and kart == null:
			dugme_koy("sutun:" + str(i), r)
	for i in bagli:
		Cizim.resim(ci, "simge/yildiz1", x0 + (i + 1) * c, y0 + c * 0.64, 24, 0.97 + 0.12 * dalga(0.8))
	Cizim.kutu(ci, Rect2(yer.kx, y0 - 5, c * 6 + 20, 17), Color("8a4c22"), 7, 3)
	if S.timed:
		var b = Rect2(yer.kx - 2, y0 - 10, c * 6 + 24, 20)
		var az = S.clock <= 8
		Cizim.kutu(ci, b, Color("5b1a12"), 10, 3)
		var en = (b.size.x - 6) * clampf(S.clock / maxf(1.0, S.span), 0.0, 1.0)
		if en > 2:
			Cizim.gecis(ci, Rect2(b.position.x + 3, b.position.y + 3, en, 14), Color("ff8a6b") if az else Color("ffe04a"), Color("e0301e") if az else Color("ff9d1e"), minf(7.0, en / 2.0))


func _ciz_sutun(ci, i, r):
	var c = yer.c
	var m = r.get_center().x
	var q = gor.slots[i]
	if q == null:
		var n = Vector2(m, r.position.y + c * 0.72)
		for k in range(10):
			var a = k * TAU / 10
			ci.draw_arc(n, c * 0.21, a, a + TAU / 17, 4, Color(0.17, 0.1, 0.18, 0.35), 3)
		return
	var susan = Motor.fits(gor, q.id, i) == false
	var muhur = S.sealed == i
	var ad = "cirak" + str(i)
	var o = 1.0
	var aci = 0.0
	var dy = 0.0
	if vurus.has(ad) and not Gorunum.sakin:
		var u = (sn - vurus[ad][0]) / 0.32
		if u < 1:
			var g = u / 0.4 if u < 0.4 else 1 - (u - 0.4) / 0.6
			o = 1 + 0.32 * g
			aci = -0.12 * g
			dy = -9 * g
	Cizim.resim(ci, Cirak.resim(q.id, sehir()), m, r.position.y + c * 0.593 + dy, c * 0.773, o, aci, 0.5 if susan or muhur else 1.0)
	var metin = Dil.t("ui.mute") if susan else Cirak.rozet(q.id, q.lv, q.grow, gor.heat[i])
	Cizim.etiket(ci, metin, Motor.KIND[q.id], m, r.position.y + c * 1.016, 11 if susan else 13, susan)
	if muhur:
		var y = Dil.t("ui.seal")
		var g = Cizim.gen(y, 13, Cizim.baloo) + 8
		Cizim.donustur(ci, m, r.position.y + c * 0.62, -0.21)
		Cizim.kutu(ci, Rect2(-g / 2.0, -9, g, 18), Color("22386b"), 4, 0)
		Cizim.yazi(ci, y, 0, 0, 13, Cizim.BEYAZ, 0, 0.0, Cizim.baloo)
		Cizim.duzelt(ci)


## Seçilen çırağın bu sütunda işe yarayıp yaramadığı.
func _ciz_uygun(ci, i, r, id):
	var f = Motor.fits(S, id, i)
	var kivilcim = Motor.sparks(S, id, i)
	var sus = id != 19 and susturur(i)
	if f == null and not sus and kivilcim == "":
		return
	var metin = Dil.t("ui.fok" if f else "ui.fno")
	var renk = Color("2f9a2a") if f else Color("6d6474")
	if kivilcim != "":
		metin = Dil.t("combo." + kivilcim) if hazine.combos.has(kivilcim) else Dil.t("ui.fspark")
		renk = Cizim.MOR
	elif sus:
		metin = Dil.t("ui.fwolf")
		renk = Color("6d6474")
	var boy = Cizim.sigan(metin, 12, yer.c * 1.1)
	var g = Cizim.gen(metin, boy) + 14
	Cizim.kutu(ci, Rect2(r.get_center().x - g / 2.0, r.position.y + 9, g, 21), renk, 8, 2)
	Cizim.yazi(ci, metin, r.get_center().x, r.position.y + 19.5, boy, Cizim.BEYAZ)


func _ciz_alt_sira(ci):
	var a = yer.alt
	var l = Motor.POWER.keys()
	if Motor.CHARS[S.char].has("active"):
		l.append("urun_sec")
	l.append("menu")
	var acik = kart == null and pencere == null and taslak == null
	var bos = (a.size.x - 48) / float(l.size() - 1)
	for i in range(l.size()):
		var ad = l[i]
		var r = Rect2(a.position.x + i * bos, a.get_center().y - 24, 48, 48)
		if nisan == ad:
			r.position.y += 5 * dalga(0.4, 0.0)
		var m = r.get_center()
		var bas_ad = ad if ad == "menu" or ad == "urun_sec" else "guc:" + ad
		var asagi = 4 if basili == bas_ad else 0
		var kapali = (ad == "urun_sec" and not S.power) or (Motor.POWER.has(ad) and S.uses < 1)
		var renk = Color("ffe9b0")
		if ad == "menu" or nisan == ad:
			renk = Cizim.BEYAZ
		elif ad == "urun_sec":
			renk = Color("c9a2ff")
		if nisan == ad:
			Cizim.kutu(ci, r.grow(4), Cizim.SARI, 18, 0)
		if kapali:
			renk = Color("cdc4b0")
		Cizim.kutu(ci, Rect2(r.position.x, r.position.y + asagi, 48, 48), renk, 14, 3, 5 - asagi)
		if ad == "menu":
			Cizim.resim(ci, "simge/menu", m.x, m.y + asagi, 28)
		elif ad == "urun_sec":
			var y = Dil.t("ui.pick").split("<br>")
			for k in range(y.size()):
				Cizim.yazi(ci, y[k], m.x, m.y + asagi + (k - (y.size() - 1) / 2.0) * 14, 13, Cizim.INK)
		else:
			Cizim.resim(ci, "guc/" + ad, m.x, m.y + asagi, 38, 1.0, 0.0, 0.55 if kapali else 1.0)
			var n = hazine.bag[ad]
			var p = Vector2(r.end.x - 3.5, r.position.y + 2.5)
			Cizim.kutu(ci, Rect2(p.x - 10.5, p.y - 10.5, 21, 21), Cizim.KIRMIZI if n > 0 else Cizim.YESIL, 10, 2)
			Cizim.yazi(ci, str(n) if n > 0 else "+", p.x, p.y, 12, Cizim.BEYAZ)
		if acik:
			dugme_koy(bas_ad, r)
	if renk_sec:
		var p = Rect2(yer.x, a.position.y - 76, yer.w, 66)
		Cizim.kutu(ci, p, Cizim.KAGIT, 18, 3, 5)
		for i in range(Motor.NC):
			var g = p.size.x / Motor.NC
			var r = Rect2(p.position.x + i * g, p.position.y, g, 66)
			Cizim.resim(ci, "urun/" + str(sehir()) + "_" + str(i), r.get_center().x, r.get_center().y, 50)
			dugme_koy("renk:" + str(i), r)


func _ciz_tasinan(ci):
	var c = yer.c
	for q in tasinan:
		if q.t < 0 or Gorunum.sakin:
			continue
		var u = Cizim.egri([0.4, 0, 0.7, 1], q.t / 0.52)
		var ax = (q.x0 * 2 + q.x1) / 3.0
		var ay = minf(q.y0, q.y1) + (q.y0 - q.y1) * 0.55 - 20
		if u < 0.35:
			var k = u / 0.35
			Cizim.resim(ci, q.ad, lerpf(q.x0, ax, k), lerpf(q.y0, ay, k), c * 0.8, lerpf(1.0, 1.35, k))
		else:
			var k = (u - 0.35) / 0.65
			Cizim.resim(ci, q.ad, lerpf(ax, q.x1, k), lerpf(ay, q.y1, k), c * 0.8, lerpf(1.35, 0.45, k))


## Pazarcı köşeden uzanıp sevinir.
func _ciz_pal(ci):
	if pal == null:
		return
	var u = (sn - pal.t) / 2.1
	if u >= 1:
		pal = null
		return
	var g = minf(yer.w * 0.46, 190.0)
	var k = 0.0
	if u < 0.22:
		k = 1.0 - Cizim.egri([0.2, 1.3, 0.4, 1], u / 0.22)
	elif u > 0.74:
		k = Cizim.egri([0.2, 1.3, 0.4, 1], (u - 0.74) / 0.26)
	var yon = 1 if pal.sag else -1
	var x = yer.x + yer.w - g / 2.0 if pal.sag else yer.x + g / 2.0
	Cizim.resim(ci, "kisi/" + S.char + "_happy", x + yon * k * g * 1.2, yer.alt.position.y - g * 0.58, g, 1.0, -yon * 0.05 + yon * 0.2 * k)


# ---- açılış kartı ----
func _ciz_kart(ci):
	var g = minf(330.0, yer.en - 36)
	var gecen = INF if Gorunum.sakin else kart.t
	var u = clampf(gecen / 0.18, 0.0, 1.0)
	var ub = Gorunum.boy(15, 18)
	var h = 278.0
	var uy = 0.0
	if kart.uyari != "":
		uy = Cizim.satirlar(kart.uyari, ub, g - 62).size() * ub * 1.25 + 16
		h += uy + 8
	if S.timed:
		h += 64
	var o = 1.0
	var aci = 0.0
	var m = Vector2(yer.en / 2.0, yer.boy / 2.0)
	if kart.gidis >= 0:
		var k = Cizim.egri([0.5, 0, 0.8, 0.6], kart.gidis / 0.3)
		o = lerpf(1.0, 0.18, k)
		m = m.lerp(gorev_kutulari(1)[0].get_center(), k)
		u = 1 - k
	else:
		var k = Cizim.egri([0.2, 1.7, 0.4, 1], gecen / 0.34)
		o = lerpf(0.4, 1.0, k)
		aci = lerpf(-0.1, 0.0, k)
	ci.draw_rect(Rect2(0, 0, yer.en, yer.boy), Color(0.11, 0.06, 0.14, 0.62 * u))
	Cizim.taban = Transform2D(aci, Vector2(o, o), 0.0, m)
	Cizim.duzelt(ci)
	var y = -h / 2.0
	Cizim.kutu(ci, Rect2(-g / 2.0, y, g, h), Cizim.KAGIT, 26, 5, 8)
	var ad = Dil.t("ui.level", {"n": Motor.lv(S) + 1})
	var ag = Cizim.gen(ad, 16) + 28
	Cizim.kutu(ci, Rect2(-ag / 2.0, y, ag, 27), Cizim.INK, 11, 0)
	Cizim.yazi(ci, ad, 0, y + 13.5, 16, Cizim.BEYAZ)
	ci.draw_rect(Rect2(-g / 2.0 + 5, y + 35, g - 10, 59), Cizim.INK)
	ci.draw_rect(Rect2(-g / 2.0 + 5, y + 39, g - 10, 51), Color(TUR_RENK[kart.tur]))
	var bas = Dil.t("goal." + kart.tur)[0]
	Cizim.yazi(ci, bas, 0, y + 64.5, Cizim.sigan(bas, 33, g - 34), Cizim.BEYAZ, 0, 7.0)
	var t = Motor.target(S)
	var l = []
	for q in gorevler(true):
		if q[2] == 0:
			l.append([q[0], str(int(ceil(S.clock))), 82, 38])
		elif q[0] != "simge/altin":
			l.append([q[0], Dil.para(q[2] - q[1]), 82, 38])
	if l.is_empty():
		l.append(["simge/altin", Dil.para(t), 82, 38])
	else:
		l.append(["simge/altin", Dil.para(t), 46, 24])
	var top = 0.0
	for q in l:
		q.append(maxf(float(q[2]), Cizim.gen(q[1], q[3])))
		top += q[4]
	top += 16 * (l.size() - 1)
	var x = -top / 2.0
	var ty = y + 108 + 122
	for q in l:
		Cizim.resim(ci, q[0], x + q[4] / 2.0, ty - q[3] - 2 - q[2] / 2.0, q[2])
		Cizim.yazi(ci, q[1], x + q[4] / 2.0, ty - q[3] / 2.0, q[3], Cizim.INK)
		x += q[4] + 16
	Cizim.yazi(ci, kart.yazi, 0, ty + 17, Cizim.sigan(kart.yazi, 18, g - 28, Cizim.baloo), Cizim.INK, 0, 0.0, Cizim.baloo)
	ty += 36
	if kart.uyari != "":
		Cizim.kutu(ci, Rect2(-g / 2.0 + 19, ty, g - 38, uy), Color("22386b"), 13, 0)
		Cizim.paragraf(ci, kart.uyari, 0, ty + 8, ub, g - 62, Cizim.BEYAZ, 1.25)
		ty += uy + 8
	if S.timed:
		Cizim.dugme(ci, Rect2(-g / 2.0 + 19, ty, g - 38, 52), Dil.t("ui.startT"), 22)
	Cizim.taban = Transform2D()
	Cizim.duzelt(ci)


# ---- pencere ----
## Parçanın yüksekliği ve üst, alt boşluğu.
func _parca_boyu(p, en):
	match p[0]:
		"kisi":
			return [89.6, 0, 6]
		"baslik", "mor":
			return [25.2, 0, 2]
		"yildiz":
			return [80, 2, 4]
		"yazi":
			var b = Gorunum.boy(p[2] if p.size() > 2 else 16, 19)
			return [Cizim.satirlar(p[1], b, en).size() * b * 1.3, 6, 10]
		"altin":
			return [26, 6, 10]
		"dugme":
			return [52, 10 if p[3] == -2 else 0, 9]
		"sira":
			return [52, 12, 0]
		"kalpler":
			return [52, 6, 6]
		"rozetler":
			return [44, 0, 0]
		"resim":
			return [p[2], 0, 4]
		"ikili":
			return [92, 8, 6]
		"takim":
			var n = 0
			for q in S["from"]:
				if q != null:
					n += 1
			return [ceilf(n / 3.0) * (111 + Gorunum.boy(0, 6)) - 9, 10, 14]
	var r = Rehber.boy(p, en)
	return r if r != null else KartParca.boy(p, en)


## Pencerenin boyu ve parçalarının ölçüleri.
func _pencere_boyu(en):
	var olculer = []
	var h = 36.0
	var alt = 0.0
	for p in pencere.parca:
		var b = _parca_boyu(p, en)
		h += b[0] + maxf(alt, b[1])
		alt = b[2]
		olculer.append(b)
	return [h, olculer]


func _ciz_pencere(ci):
	var g = minf(440.0, yer.en - 28)
	var en = g - 36
	var tasan = 74.0 if pencere.parca[0][0] == "kisi" else 0.0
	# Büyük yazıyla ekrana sığmayan pencerenin yazıları sığana kadar kısılır.
	if not is_same(pencere.get("kis_icin"), pencere.parca):
		pencere["kis_icin"] = pencere.parca
		pencere["kis"] = 0.0
	Gorunum.kis = pencere.kis
	var olcu = _pencere_boyu(en)
	while Gorunum.buyuk and Gorunum.kis < 1.0 and olcu[0] + tasan * 2 > yer.boy - yer.ust_pay - yer.alt_pay - 8:
		Gorunum.kis += 0.25
		olcu = _pencere_boyu(en)
	pencere["kis"] = Gorunum.kis
	var h = olcu[0]
	var olculer = olcu[1]
	var alt = 0.0
	var gecen = INF if Gorunum.sakin else pencere.t
	var u = Cizim.egri(ZIP, gecen / 0.32)
	var say = clampf(gecen / 0.16, 0.0, 1.0)
	ci.draw_rect(Rect2(0, 0, yer.en, yer.boy), Color(0.17, 0.1, 0.18, 0.45 * say))
	# Kısa ekrana sığmayan pencere bütünüyle küçülür. Prototipte bu pencereler kaydırılıyordu.
	var sig = minf(1.0, (yer.boy - yer.ust_pay - yer.alt_pay - 7) / (h + tasan))
	var m = Vector2(yer.en / 2.0, maxf(yer.boy / 2.0, yer.ust_pay + (h / 2.0 + tasan) * sig))
	m.y = minf(m.y, yer.boy - yer.alt_pay - 7 - h / 2.0 * sig)
	var ilk = dugmeler.size()
	var o = lerpf(0.94, 1.0, u) * sig
	Cizim.taban = Transform2D(0.0, Vector2(o, o), 0.0, Vector2(m.x, m.y + 46 * (1 - u)))
	Cizim.duzelt(ci)
	var y = -h / 2.0
	Cizim.kutu(ci, Rect2(-g / 2.0, y, g, h), Cizim.KAGIT, 22, 4, 7)
	y += 18
	alt = 0.0
	for i in range(pencere.parca.size()):
		y += maxf(alt, olculer[i][1])
		alt = olculer[i][2]
		_ciz_parca(ci, pencere.parca[i], y, en, m, tasan)
		y += olculer[i][0]
	if sig < 1:
		for i in range(ilk, dugmeler.size()):
			var r = dugmeler[i][1]
			dugmeler[i][1] = Rect2(m + (r.position - m) * sig, r.size * sig)
	Gorunum.kis = 0.0
	Cizim.taban = Transform2D()
	Cizim.duzelt(ci)


func _ciz_parca(ci, p, y, en, m, tasan):
	var gecen = INF if Gorunum.sakin else pencere.t
	match p[0]:
		"kisi":
			Cizim.resim(ci, "kisi/" + p[1] + ("_" + p[2] if p[2] != "" else ""), 0, y + 89.6 - 81.8, 140)
		"baslik", "mor":
			Cizim.yazi(ci, p[1], 0, y + 12.6, Cizim.sigan(p[1], 24 if p[0] == "baslik" else 19, en), Cizim.INK if p[0] == "baslik" else Cizim.MOR)
		"yildiz":
			for i in range(3):
				var gen = 80 if i == 1 else 62
				var dolu = p[1] > i
				var o = 1.0
				var aci = 0.0
				if dolu:
					o = Cizim.egri([0.2, 1.9, 0.4, 1], (gecen - 0.28 * (i + 1)) / 0.5)
					aci = -2.1 * (1 - o)
				Cizim.resim(ci, "simge/yildiz" + str(1 if dolu else 0), (i - 1) * 75, y + 80 - gen / 2.0, gen, o, aci)
		"yazi":
			Cizim.paragraf(ci, p[1], 0, y, Gorunum.boy(p[2] if p.size() > 2 else 16, 19), en, Cizim.INK)
		"altin":
			var f = "+" + Dil.para(p[1])
			var g = 30 + Cizim.gen(f, 19)
			Cizim.resim(ci, "simge/altin", -g / 2.0 + 13, y + 13, 26)
			Cizim.yazi(ci, f, -g / 2.0 + 30, y + 13, 19, Cizim.INK, -1)
		"dugme":
			var w = en if p[3] != -1 else Cizim.gen(p[2], 19) + 42
			var soluk = 0.5 if p[1] == "yola" and tutulan.size() < S.choose or p[1] == "ek" and hazine.coins < Motor.MORE.price else 1.0
			_pencere_dugmesi(ci, p[1], Rect2(-w / 2.0, y, w, 52), p[2], 19 if p[3] != -2 else 16, Cizim.SARI if p[3] != -2 else Cizim.BEYAZ, m, soluk, p[3])
		"sira":
			var n = p.size() - 1
			var w = (en - 9 * (n - 1)) / float(n)
			for i in range(n):
				var b = p[i + 1]
				_pencere_dugmesi(ci, b[0], Rect2(-en / 2.0 + i * (w + 9), y, w, 52), b[1], 16, Cizim.SARI if b[2] else Cizim.BEYAZ, m)
		"kalpler":
			for i in range(Motor.LIVES):
				var o = 1.0
				if i == p[1]:
					o = lerpf(1.9, 1.0, Cizim.egri([0.2, 1.7, 0.4, 1], (gecen - 0.25) / 0.6))
				Cizim.resim(ci, "simge/kalp" + str(1 if i < p[1] else 0), (i - 1) * 58, y + 26, 52, o)
		"rozetler":
			var n = p[1].size()
			for i in range(n):
				Cizim.resim(ci, p[1][i], (i - (n - 1) / 2.0) * 47, y + 22, 42)
		"resim":
			Cizim.resim(ci, p[1], 0, y + p[2] / 2.0, p[2])
		"ikili":
			Cizim.resim(ci, p[1], -66, y + 46, 92)
			Cizim.yazi(ci, "+", 0, y + 46, 34, Cizim.INK)
			Cizim.resim(ci, p[2], 66, y + 46, 92)
		"takim":
			var w = (en - 18) / 3.0
			# Büyük yazıda ad ve etiket birbirine değmesin diye kart uzar.
			var ek = Gorunum.boy(0, 6)
			var n = 0
			for i in range(Motor.W):
				var q = S["from"][i]
				if q == null:
					continue
				var secti = tutulan.has(i)
				var r = Rect2(-en / 2.0 + (n % 3) * (w + 9), y + (n / 3) * (111 + ek) - (4 if secti else 0), w, 102 + ek)
				n += 1
				Cizim.kutu(ci, r, Cizim.SARI if secti else Cizim.BEYAZ, 15, 3, 8 if secti else 4)
				var x = r.get_center().x
				var ad = Cirak.ad(q.id, sehir())
				Cizim.resim(ci, Cirak.resim(q.id, sehir()), x, r.position.y + 36, 52)
				Cizim.yazi(ci, ad, x, r.position.y + 70 + ek * 0.25, Cizim.sigan(ad, Gorunum.boy(14, 17), w - 8), Cizim.INK)
				Cizim.etiket(ci, Cirak.rozet(q.id, q.lv, q.grow), Motor.KIND[q.id], x, r.position.y + 87 + ek * 0.75)
				if q.lv > 1:
					_ciz_seviye(ci, r.position.x + 6, r.position.y - 10, q.lv)
				dugme_koy("takim:" + str(i), Rect2(r.position + m, r.size))
		"satirlar":
			for q in KartParca.satir_yerleri(p, y, en):
				KartParca.ciz_satir(ci, q[0], q[1], basili == q[0].ad and q[0].acik)
				dugme_koy(q[0].ad, Rect2(q[1].position + m, q[1].size))
		_:
			if Rehber.boy(p, en) != null:
				Rehber.ciz(self, ci, p, y, en, m)
			else:
				KartParca.ciz(ci, p, y, en)


func _pencere_dugmesi(ci, ad, r, metin, boy, renk, m, soluk = 1.0, altin = -1):
	Cizim.dugme(ci, r, metin, boy, renk, basili == ad, soluk, altin if altin >= 0 else -1)
	dugme_koy(ad, Rect2(r.position + m, r.size))


func _ciz_seviye(ci, x, y, lv):
	var metin = Dil.t("ui.lvl", {"n": lv})
	var g = Cizim.gen(metin, 13, Cizim.baloo) + 16
	Cizim.kutu(ci, Rect2(x, y, g, 19), Cizim.YESIL, 8, 2)
	Cizim.yazi(ci, metin, x + g / 2.0, y + 9.5, 13, Cizim.BEYAZ, 0, 0.0, Cizim.baloo)


# ---- çırak seçimi penceresi ----
## Sorunun, kartların ve bütün pencerenin boyu.
func _taslak_boyu(soru, yazilar, en, w):
	var k6 = Gorunum.kisa(660)
	var sb = Gorunum.boy(14 if k6 else 16, 19)
	var ab = Gorunum.boy(14, 16.5) - taslak_kis[2]
	var soru_boyu = maxf(36.4 if k6 else 41.6, Cizim.satirlar(soru, sb, en).size() * sb * 1.3)
	var uzun = 0.0
	for k in yazilar:
		uzun = maxf(uzun, Cizim.satirlar(k[2], ab, w - 18).size() * ab * 1.2)
	var kart_boyu = (94 if k6 else 117) + 4 * Gorunum.boy(0, 1) + uzun + (10 if k6 else 13)
	if k6:
		return [soru_boyu, kart_boyu, 13 + 25.2 + soru_boyu + 9 + kart_boyu + 8 + 44 + 13]
	return [soru_boyu, kart_boyu, 18 + 25.2 + 3 + soru_boyu + 13 + kart_boyu + 12 + 52 + 18]


func _ciz_taslak(ci):
	var g = minf(440.0, yer.en - 20)
	var k6 = Gorunum.kisa(660)
	var ic = 15 if k6 else 18
	var en = g - ic * 2
	var x0 = (yer.en - g) / 2.0
	var y0 = yer.tente + yer.c * 1.3 + 12
	var w = (en - 16) / 3.0
	var soru = taslak_yazisi()
	var yazilar = []
	for id in taslak.o:
		var var_olan = bende(id)
		var lv = var_olan.lv + 1 if var_olan != null else 1 + Motor.oz(S, "lv_up")
		var a = Cirak.aciklama(id, lv, sehir())
		yazilar.append([id, lv, a, var_olan.grow if var_olan != null else 0])
	var anahtar = [taslak.o, yer.boy, Gorunum.buyuk]
	if taslak_kis[0] != anahtar:
		taslak_kis = [anahtar, 0.0, 0.0]
	Gorunum.kis = taslak_kis[1]
	var olcu = _taslak_boyu(soru, yazilar, en, w)
	while Gorunum.buyuk and Gorunum.kis < 1.0 and y0 + olcu[2] > yer.boy - yer.alt_pay:
		Gorunum.kis += 0.25
		olcu = _taslak_boyu(soru, yazilar, en, w)
	taslak_kis[1] = Gorunum.kis
	# En uzun açıklama dar ekranda düğmeleri aşağı iter; o zaman kart yazısı sığana kadar küçülür.
	while taslak_kis[2] < 3.0 and y0 + olcu[2] > yer.boy - yer.alt_pay:
		taslak_kis[2] += 0.5
		olcu = _taslak_boyu(soru, yazilar, en, w)
	var soru_boyu = olcu[0]
	var kart_boyu = olcu[1]
	var h = olcu[2]
	var iri = Gorunum.boy(0, 1)
	Cizim.kutu(ci, Rect2(x0, y0, g, h), Cizim.KAGIT, 22, 4, 7)
	var m = yer.en / 2.0
	var baslik = Dil.t("ui.drT0" if taslak.pre else "ui.drT")
	if secilen() > 0 and bende(secilen()) == null:
		baslik = Dil.t("ui.drYer")
	Cizim.yazi(ci, baslik, m, y0 + (25.6 if k6 else 30.6), 24, Cizim.INK)
	var sy = y0 + (38.2 if k6 else 46.0)
	Cizim.paragraf(ci, soru, m, sy, Gorunum.boy(14 if k6 else 16, 19), en, Cizim.INK)
	var ky = sy + soru_boyu + (9 if k6 else 13)
	var kisalma = 23 if k6 else 0
	for i in range(3):
		var k = yazilar[i]
		var sec = taslak.on == i
		var r = Rect2(x0 + ic + i * (w + 8), ky - (6 if sec else 0), w, kart_boyu)
		var x = r.get_center().x
		var ad = Cirak.ad(k[0], sehir())
		Cizim.kutu(ci, r, Color("ffe78a") if sec else Cizim.BEYAZ, 15, 3, 4)
		Cizim.resim(ci, Cirak.resim(k[0], sehir()), x, r.position.y + (29 if k6 else 42), 42 if k6 else 62)
		Cizim.yazi(ci, ad, x, r.position.y + 83.5 - kisalma + iri, Cizim.sigan(ad, Gorunum.boy(15, 17), w - 10), Cizim.INK)
		Cizim.etiket(ci, Cirak.rozet(k[0], k[1], k[3]), Motor.KIND[k[0]], x, r.position.y + 104.5 - kisalma + 3 * iri)
		Cizim.paragraf(ci, k[2], x, r.position.y + 117 - kisalma + 4 * iri, Gorunum.boy(14, 16.5) - taslak_kis[2], w - 18, Cizim.INK, 1.2)
		if k[1] > 1:
			_ciz_seviye(ci, r.position.x + 6, r.position.y - 10, k[1])
		dugme_koy("kart:" + str(i), r)
		# Çırağın canlı örneği. Dokunma alanı düğmeden geniştir.
		var ad_o = "ornek:%d:%d" % [k[0], k[1]]
		var q = Rect2(r.end.x - 28, r.position.y - 12, 34, 34)
		var ky2 = 2.0 if basili == ad_o else 0.0
		Cizim.kutu(ci, Rect2(q.position + Vector2(0, ky2), q.size), Cizim.MAVI, 17, 3, 3 - ky2)
		Cizim.yazi(ci, "?", q.get_center().x, q.get_center().y + ky2, 19, Cizim.BEYAZ)
		dugme_koy(ad_o, q.grow(8))
	Gorunum.kis = 0.0
	var by = ky + kart_boyu + (8 if k6 else 12)
	var bh = 44 if k6 else 52
	var bw = (en - 9) / 2.0
	dugme_ciz(ci, "bos_gec", Rect2(x0 + ic, by, bw, bh), Dil.t("ui.skip"), 16, Cizim.BEYAZ)
	dugme_ciz(ci, "yenile", Rect2(x0 + ic + 9 + bw, by, bw, bh), Dil.t("ui.re", {"n": taslak.re}), 16, Cizim.BEYAZ, 1.0 if taslak.re > 0 else 0.45)
	if tasima != null:
		_ciz_eldeki(ci, tasima.id, tasima.p - Vector2(0, yer.c * 0.35), 1.0)
	else:
		_ciz_ogret(ci, Rect2(x0 + ic, ky, w, kart_boyu), w + 8)


func _ciz_eldeki(ci, id, p, saydam):
	Cizim.resim(ci, Cirak.resim(id, sehir()), p.x, p.y + 4, yer.c * 0.95, 1.0, 0.0, 0.3 * saydam, Color(0, 0, 0))
	Cizim.resim(ci, Cirak.resim(id, sehir()), p.x, p.y, yer.c * 0.95, 1.0, 0.0, saydam)


## Gösteren el: önce kartları gezer, kart seçilince çırağı kartından sütunlara taşır.
## İlk iki yerleştirmede hemen, sonra yalnız oyuncu uzun süre duraksarsa çıkar. kart: ilk kartın yeri, adim: kartların arası.
func _ciz_ogret(ci, kart_r, adim):
	var u = sn - dokunma_an - (0.8 if hazine.gorulen.get("koy", 0) < 2 else 6.0)
	if u < 0 or mesgul:
		return
	var id = secilen()
	if id == 0:
		var n = int(u / 1.2)
		var f = fmod(u, 1.2) / 1.2
		var a = kart_r.position + Vector2(kart_r.size.x / 2.0 + adim * (maxi(0, n - 1) % 3), 52)
		var b = kart_r.position + Vector2(kart_r.size.x / 2.0 + adim * (n % 3), 52)
		var p = a.lerp(b, Cizim.egri([0.42, 0, 0.58, 1], f / 0.4))
		_ciz_el(ci, p, f > 0.5 and f < 0.72, minf(1.0, u / 0.2), (f - 0.5) / 0.4)
		return
	if bende(id) != null:
		return
	var yerler = _ogret_yerleri(id)
	var n = int(u / 2.3)
	var f = fmod(u, 2.3) / 2.3
	var bas = kart_r.position + Vector2(kart_r.size.x / 2.0 + adim * taslak.on, 46)
	var hedef = sutun_yeri(yerler[n % yerler.size()]) + Vector2(0, yer.c * 0.12)
	var p = bas.lerp(hedef, Cizim.egri([0.42, 0, 0.58, 1], (f - 0.18) / 0.42))
	var saydam = minf(clampf(f / 0.08, 0.0, 1.0), clampf((0.95 - f) / 0.12, 0.0, 1.0))
	if f > 0.12:
		_ciz_eldeki(ci, id, p, 0.85 * saydam)
	_ciz_el(ci, p, f > 0.12 and f < 0.66, saydam, (f - 0.66) / 0.25)


## Elin gösterdiği sütunlar: çırağın çalışacağı boş yerler, yoksa bütün boşlar, o da yoksa hepsi. Sırayla gezer, tek yer önermez.
func _ogret_yerleri(id):
	var bos = range(Motor.W).filter(func(c): return S.slots[c] == null)
	var iyi = bos.filter(func(c): return Motor.fits(S, id, c) != false and not (id != 19 and susturur(c)))
	return iyi if iyi.size() > 0 else (bos if bos.size() > 0 else range(Motor.W))


## p: parmak ucu. halka: dokunuş halkasının ilerleyişi, 0 ile 1 arası.
func _ciz_el(ci, p, basik, saydam, halka):
	if halka > 0 and halka < 1:
		ci.draw_arc(p, 10 + 22 * halka, 0, TAU, 32, Color(1, 1, 1, (1 - halka) * saydam), 5, true)
		ci.draw_arc(p, 10 + 22 * halka, 0, TAU, 32, Color(Cizim.SARI, (1 - halka) * saydam), 3, true)
	var g = 46.0 if basik else 52.0
	var m = p + Vector2(g * 0.22, g * 0.5)
	Cizim.resim(ci, "rehber/el", m.x, m.y + 3, g, 1.0, 0.0, 0.35 * saydam, Color(0, 0, 0))
	Cizim.resim(ci, "rehber/el", m.x, m.y, g, 1.0, 0.0, saydam)
