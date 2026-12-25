class_name Gorunum
extends RefCounted
## Görünüm ayarları: renk körü işaretleri, büyük yazı, sakin efektler. Bütün ekranlar buradan okur, penceresi ayarlar.gd içindedir.
## Ölçüler prototipteki index.html (.big ve .calm) ile aynıdır.
## Sakin modda sarsıntı, parlama, parçacık, zıplama ve durmadan yinelenen hareketler durur. Taşlar yine kayarak
## yer değiştirir: prototipte birden atlıyorlardı, hamlenin ne yaptığı izlenmiyordu.

## Her ürüne ayrı bir şekil koyar.
static var isaret = false
static var buyuk = false
static var sakin = false
## Oyuncunun kendi seçimi; seçmediyse null, telefonun "hareketi azalt" ayarı geçerli olur.
static var sakin_secimi = null
## Büyük yazı ekrana sığmayan pencerede kısılır: 0 tam büyük, 1 olağan boy.
static var kis = 0.0
## Ekranın birim cinsinden boyu; kısa ekran ölçüleri buna bakar.
static var ekran_boyu = 844.0
## Ekranda bir birime düşen piksel. 0 ise telefona sorulur.
static var yogunluk = 0.0
## Çentik ve alt çubuk payı, ekran boyuna oranla: x üstte, y altta.
static var pay = Vector2()
## Yerleşim bundan dar ya da kısa ekrana sığmaz; öyle ekranda her şey birlikte küçülür.
const EN_KUCUK = Vector2(320, 568)


static func kayit():
	return {"isaret": isaret, "buyuk": buyuk, "sakin": sakin_secimi}


static func oku(d):
	isaret = d.get("isaret", false)
	buyuk = d.get("buyuk", false)
	sakin_secimi = d.get("sakin")
	sakin = sakin_secimi if sakin_secimi != null else DisplayServer.accessibility_should_reduce_animation() == 1


static func sakin_sec(v):
	sakin = v
	sakin_secimi = v


## Bir birim prototipteki bir piksel, telefonda bir dp'dir: düğmeler her telefonda aynı boyda kalır, yer daralınca tahta küçülür.
static func ekran_olcegi(piksel):
	if yogunluk <= 0:
		# Android'de ekran ölçeği yuvarlanmış gelir (2,75 yerine 2), doğrusu nokta yoğunluğundan bulunur.
		yogunluk = DisplayServer.screen_get_dpi() / 160.0 if OS.get_name() == "Android" else DisplayServer.screen_get_scale()
	return maxf(0.1, minf(yogunluk, minf(piksel.x / EN_KUCUK.x, piksel.y / EN_KUCUK.y)))


## Telefonun çentik ve alt çubuk payını okur; değiştiyse true verir. Bilgisayarda pay yoktur.
static func pay_olc():
	if not OS.has_feature("mobile"):
		return false
	var g = DisplayServer.get_display_safe_area()
	var e = DisplayServer.screen_get_size()
	if e.y <= 0 or g.size.y <= 0:
		return false
	var yeni = Vector2(g.position.y, e.y - g.position.y - g.size.y) / e.y
	if yeni.is_equal_approx(pay):
		return false
	pay = yeni
	return true


## Prototipteki max-height kuralları.
static func kisa(sinir):
	return ekran_boyu <= sinir


## Yazı boyu: büyük yazı açıksa ikincisi.
static func boy(olagan, iri):
	return lerpf(iri, olagan, kis) if buyuk else float(olagan)


## Durmadan yinelenen hareketlerin saati; sakin modda verilen anda durur.
static func saat(sn, durgun = 0.0):
	return durgun if sakin else sn
