extends Node
## Ses efektleri, pazarcı sesleri ve müzik. Proje ayarlarında "Ses" adıyla her yerden çağrılır.
## Efektler prototipin kodla ürettiği seslerin kaydıdır. Gerçek kayıt gelince yalnız aynı adlı dosya değişir.

var efekt_acik = true
var soz_acik = true
var kanal = []
var sira = 0
var soz = null
var bellek = {}


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(16):
		var k = AudioStreamPlayer.new()
		add_child(k)
		kanal.append(k)
	soz = AudioStreamPlayer.new()
	soz.volume_db = 1.2
	add_child(soz)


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


func soyle(kim, ne):
	if not soz_acik:
		return
	var s = dosya("res://ses/soz/" + kim + "_" + ne + ".mp3")
	if s == null:
		return
	soz.stream = s
	soz.play()
