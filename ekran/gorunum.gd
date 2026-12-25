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


## Yazı boyu: büyük yazı açıksa ikincisi.
static func boy(olagan, iri):
	return lerpf(iri, olagan, kis) if buyuk else float(olagan)


## Durmadan yinelenen hareketlerin saati; sakin modda verilen anda durur.
static func saat(sn, durgun = 0.0):
	return durgun if sakin else sn
