class_name Dil
extends RefCounted
## Bütün yazılar veri/tr.json dosyasındadır; o dosya prototipten aktarılır. Yalnız bu oyunda olan yazılar tr_ek.json içindedir. Yeni dil için aynı yapıda başka bir dosya yüklenir.

static var yazi = {}


static func yukle(yol = "res://veri/tr.json"):
	yazi = JSON.parse_string(FileAccess.get_file_as_string(yol))
	var ek = JSON.parse_string(FileAccess.get_file_as_string(yol.replace(".json", "_ek.json")))
	for k in ek:
		yazi[k].merge(ek[k], true)


## "ui.level" gibi noktalı adla yazıyı verir, {n} gibi yerleri doldurur.
static func t(ad, yer = {}):
	var v = yazi
	for k in ad.split("."):
		if v is Array:
			v = v[int(k)]
		elif v.has(k):
			v = v[k]
		else:
			return ad
	return doldur(v, yer)


static func doldur(v, yer):
	if v is String:
		for k in yer:
			v = v.replace("{" + k + "}", str(yer[k]))
	return v


## 102870 -> 102.870
static func para(n):
	var s = str(int(n))
	var o = ""
	for i in range(len(s)):
		if i > 0 and (len(s) - i) % 3 == 0:
			o += "."
		o += s[i]
	return o


## 1.5 -> 1,5 ve 3.0 -> 3
static func ondalik(n):
	var k = int(floor(n * 10 + 0.5))
	if k % 10 == 0:
		return para(k / 10)
	return para(k / 10) + "," + str(k % 10)
