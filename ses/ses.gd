extends Node
## Ses efektleri, pazarcı sesleri ve müzik. Proje ayarlarında "Ses" adıyla her yerden çağrılır.
## Efektler prototipin kodla ürettiği seslerin kaydıdır. Gerçek kayıt gelince yalnız aynı adlı dosya değişir.

var efekt_acik = true
var soz_acik = true
var kanal = []
var sira = 0
var soz = null
var bellek = {}

## Şehirlerin menü müziği: döngüdeki vuruş sayısı ve dakikadaki vuruş. Dosyaların iki ucunda yarım saniye pay var.
const MUZIK = {"istanbul": [64, 116.0], "marakes": [64, 108.0], "meksiko": [48, 132.0], "bangkok": [64, 104.0], "tokyo": [64, 120.0], "provence": [48, 126.0]}
const MUZIK_SES = 0.34
const KISIK_SES = 0.1
var muzik_acik = true
var muzik_iste = false
var muzik_yer = "istanbul"
## Çalan parçalar: {"k": çalar, "ad": şehir, "v": ses}. Şehir değişirken eskisi kısılır, yenisi açılır.
var parcalar = []
var kisik_t = 0.0


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(16):
		var k = AudioStreamPlayer.new()
		add_child(k)
		kanal.append(k)
	soz = AudioStreamPlayer.new()
	soz.volume_db = 1.2
	add_child(soz)


func _process(d):
	kisik_t = maxf(0.0, kisik_t - d)
	var kalan = []
	for q in parcalar:
		var calsin = muzik_iste and muzik_acik and q.ad == muzik_yer
		var hedef = 0.0
		var hizi = 0.22
		if calsin:
			hedef = KISIK_SES if kisik_t > 0 else MUZIK_SES
			hizi = 0.06 if kisik_t > 0 else q.hizi
		q.v += (hedef - q.v) * (1.0 - exp(-d / hizi))
		q.k.volume_db = linear_to_db(maxf(q.v, 0.0001))
		if not calsin and q.v < 0.001:
			q.k.queue_free()
		else:
			kalan.append(q)
	parcalar = kalan


## Oyun kapanırken çalan sesler bırakılır, yoksa Godot kaynak sızıntısı bildirir.
func _exit_tree():
	for k in kanal + [soz] + parcalar.map(func(q): return q.k):
		k.stop()
		k.stream = null
	parcalar = []
	bellek = {}
	# Ses ayrı iş parçacığında çalar; bırakması için kısa bir pay.
	OS.delay_msec(80)


## Menü müziğini açar ya da kısar. Levelde müzik çalmaz.
func muzik(ac, sehir = ""):
	muzik_iste = ac
	if sehir != "":
		muzik_yer = sehir
	muzik_ayarla()


func muzik_ayarla():
	if not muzik_iste or not muzik_acik:
		return
	for q in parcalar:
		if q.ad == muzik_yer:
			q.hizi = 0.5
			return
	var s = dosya("res://ses/muzik/" + muzik_yer + ".mp3")
	if s == null:
		return
	# Godot döngüyü vuruş sayısıyla bitirir: baştaki yarım saniye de sayıldığı için hız ona göre yazılır.
	var m = MUZIK[muzik_yer]
	s.loop = true
	s.loop_offset = 0.5
	s.beat_count = m[0]
	s.bpm = m[0] * 60.0 / (0.5 + m[0] * 60.0 / m[1])
	var k = AudioStreamPlayer.new()
	k.stream = s
	k.volume_db = linear_to_db(0.0001)
	add_child(k)
	k.play(0.5)
	parcalar.append({"k": k, "ad": muzik_yer, "v": 0.0001, "hizi": 0.5})


func dosya(yol):
	if not bellek.has(yol):
		bellek[yol] = load(yol) if ResourceLoader.exists(yol) else null
		if bellek[yol] == null:
			push_warning("Ses bulunamadı: " + yol)
	return bellek[yol]


func cal(ad, db = 0.0):
	if not efekt_acik:
		return
	var s = dosya("res://ses/efekt/" + ad + ".wav")
	if s == null:
		return
	var k = kanal[sira]
	sira = (sira + 1) % kanal.size()
	k.stream = s
	k.volume_db = db
	k.play()


## n: zincirin kaçıncı adımı. Her adım bir üst nota.
func pop(n, buyuk):
	cal(("popb" if buyuk else "pop") + str(clampi(n, 1, 10)))


## Sözün süresini saniye olarak verir; söylenmediyse 0.
func soyle(kim, ne):
	if not soz_acik:
		return 0.0
	var s = dosya("res://ses/soz/" + kim + "_" + ne + ".mp3")
	if s == null:
		return 0.0
	soz.stream = s
	soz.play()
	# Pazarcı konuşurken müzik kısılır, sözü bitince geri açılır.
	kisik_t = s.get_length()
	for q in parcalar:
		q.hizi = 0.25
	return kisik_t


## Konuşmayı keser, müziği geri açar.
func sus():
	soz.stop()
	kisik_t = 0.0
