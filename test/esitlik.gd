extends SceneTree
## Kuralların prototiple aynı sonucu verdiğini Godot içinde denetler:
##   godot --headless --path . -s res://test/esitlik.gd
## Beklenen sonuçlar test/uret.js ile prototipten üretilir.


func _init():
	var beklenen = JSON.parse_string(FileAccess.get_file_as_string("res://test/beklenen.json"))
	var durum = 0
	var fark = 0
	for o in beklenen:
		var r = Senaryo.oyna(int(o.tohum), int(o.semt), o.chr)
		if r.size() != o.satir.size():
			fark += 1
		for i in range(mini(r.size(), o.satir.size())):
			durum += 1
			if not ayni(r[i], o.satir[i]):
				fark += 1
				print("FARK bölge ", o.semt, " ", o.chr, " satır ", i)
				break
	print("durum ", durum, ", fark ", fark)
	quit(0 if fark == 0 else 1)


func ayni(a, b):
	if a is Array:
		if not (b is Array) or a.size() != b.size():
			return false
		for i in range(a.size()):
			if not ayni(a[i], b[i]):
				return false
		return true
	if a is String or b is String:
		return str(a) == str(b)
	if a == null or b == null:
		return a == null and b == null
	return absf(float(a) - float(b)) <= 0.000001 * maxf(1.0, absf(float(b)))
