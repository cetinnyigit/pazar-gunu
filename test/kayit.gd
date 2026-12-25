extends SceneTree
## Kaydın her durumda okunabildiğini dener: yarım yazma, bozuk dosya, yedekten dönme, eski sürümler.
## godot --headless --path . -s res://test/kayit.gd
## Oyuncunun kaydına dokunmaz; kendi dosyalarını kullanır ve sonunda siler.

var say = 0
var hata = 0


func ol(ad, dogru):
	say += 1
	if not dogru:
		hata += 1
		print("HATA ", ad)


func ornek(n):
	return {"S": {"no": n}, "hazine": {"coins": n}, "taslak": null, "ses": true, "soz": true, "muzik": true}


func koy(uzanti, b):
	var f = FileAccess.open(Kayit.kok + uzanti, FileAccess.WRITE)
	f.store_buffer(b)
	f.close()


func ham(uzanti):
	return FileAccess.get_file_as_bytes(Kayit.kok + uzanti)


func var_mi(uzanti):
	return FileAccess.file_exists(Kayit.kok + uzanti)


func sil():
	for u in [Kayit.ASIL, Kayit.YENI, Kayit.YEDEK, Kayit.BOZUK]:
		if var_mi(u):
			DirAccess.remove_absolute(Kayit.kok + u)


func no():
	var d = Kayit.oku()
	return d.S.no if d != null else -1


func yedek_no():
	return Kayit._coz(ham(Kayit.YEDEK)).S.no


func _initialize():
	Kayit.kok = "user://deneme_kayit"
	sil()
	ol("kayıt yoksa null, uyarı yok", Kayit.oku() == null and not Kayit.okunamadi)
	ol("yazılan okunur", Kayit.yaz(ornek(1)) and no() == 1)
	ol("geçici dosya kalmaz", not var_mi(Kayit.YENI))
	Kayit.yaz(ornek(2))
	ol("bir önceki yedekte", no() == 2 and yedek_no() == 1)
	Kayit.yaz(ornek(3))
	ol("yedek dakikada bir yenilenir", no() == 3 and yedek_no() == 1)
	var tam = ham(Kayit.ASIL)
	var kacan = 0
	for i in range(tam.size()):
		if Kayit._coz(tam.slice(0, i)) != null:
			kacan += 1
		var b = tam.duplicate()
		b[i] ^= 0x10
		if Kayit._coz(b) != null:
			kacan += 1
	ol("yarım ya da bozuk dosya kabul edilmez", kacan == 0)
	koy(Kayit.ASIL, tam.slice(0, 50))
	ol("asıl bozuksa yedek açılır", no() == 1 and not Kayit.okunamadi)
	ol("bozuk dosya saklanır", var_mi(Kayit.BOZUK) and not var_mi(Kayit.ASIL))
	ol("sonra yazınca yedek sağ kalır", Kayit.yaz(ornek(4)) and no() == 4 and yedek_no() == 1)
	DirAccess.rename_absolute(Kayit.kok + Kayit.ASIL, Kayit.kok + Kayit.YENI)
	ol("iki taşıma arasında kapanırsa yenisi açılır", no() == 4 and var_mi(Kayit.ASIL))
	koy(Kayit.YENI, tam.slice(0, 40))
	ol("yazarken kapanırsa asıl açılır", no() == 4)
	ol("yarım geçici dosya engel olmaz", Kayit.yaz(ornek(5)) and no() == 5)
	koy(Kayit.ASIL, PackedByteArray())
	koy(Kayit.YEDEK, tam.slice(0, 9))
	ol("hepsi bozuksa uyarır", Kayit.oku() == null and Kayit.okunamadi)
	ol("uyarıdan sonra yeniden kaydeder", Kayit.yaz(ornek(6)) and no() == 6 and not Kayit.okunamadi)
	for s in [1, 2, 3]:
		sil()
		var d = ornek(s)
		d["surum"] = s
		var f = FileAccess.open(Kayit.kok + Kayit.ASIL, FileAccess.WRITE)
		f.store_var(d)
		f.close()
		ol("eski sürüm " + str(s), no() == s)
	Gorunum.oku({})
	ol("eski kayıtta görünüm olağan", not Gorunum.isaret and not Gorunum.buyuk and Gorunum.sakin_secimi == null)
	Gorunum.isaret = true
	Gorunum.sakin_sec(false)
	var g = ornek(7)
	g["gorunum"] = Gorunum.kayit()
	Kayit.yaz(g)
	Gorunum.oku({})
	Gorunum.oku(Kayit.oku().gorunum)
	ol("görünüm ayarları geri gelir", Gorunum.isaret and not Gorunum.buyuk and Gorunum.sakin_secimi == false)
	sil()
	print("kayit ", say, ", hata ", hata)
	quit(1 if hata > 0 else 0)
