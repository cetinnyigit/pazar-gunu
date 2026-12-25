class_name Kayit
extends RefCounted
## Oyunun kaydını telefonda tutar. Oyuncunun yapacağı bir şey yoktur.
## Kayıt önce yeni bir dosyaya yazılır, geri okunup doğrulanır, ancak sonra asıl dosyanın yerine geçer.
## Böylece yazarken telefon kapansa bile elde her zaman okunabilen bir kayıt kalır. Bir önceki kayıt yedekte durur.
## Dosya: 4 harf işaret, 32 bayt özet (SHA-256), sonra verinin kendisi. Sürüm 3 ve öncesinde yalnız veri vardı.

const ASIL = ".dat"
const YENI = ".yeni"
const YEDEK = ".yedek"
## Okunamayan kayıt silinmez, buraya alınır.
const BOZUK = ".bozuk"
const SURUM = 6
const ISARET = "PZR1"
## Yedek en çok bu kadar saniyede bir yenilenir; art arda iki yazma aynı anda bozulursa eskisi sağlam kalsın diye.
const YEDEK_ARASI = 60

## Dosyaların ortak adı. Test bunu değiştirir ki oyuncunun kaydına dokunmasın.
static var kok = "user://kayit"
## Bir kayıt vardı ama hiçbiri okunamadı.
static var okunamadi = false
## Diskteki asıl dosyanın sağlam olduğu biliniyor mu? Bozuk dosya yedeğin üstüne geçmez.
static var saglam = false


static func yaz(d):
	d["surum"] = SURUM
	var veri = var_to_bytes(d)
	var hepsi = ISARET.to_ascii_buffer() + _ozet(veri) + veri
	var f = FileAccess.open(kok + YENI, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(hepsi)
	f.close()
	if FileAccess.get_file_as_bytes(kok + YENI) != hepsi:
		return false
	if saglam and FileAccess.file_exists(kok + ASIL):
		var yas = absf(Time.get_unix_time_from_system() - FileAccess.get_modified_time(kok + YEDEK)) if FileAccess.file_exists(kok + YEDEK) else INF
		if yas > YEDEK_ARASI:
			_tasi(ASIL, YEDEK)
	saglam = _tasi(YENI, ASIL)
	return saglam


## Okunabilen en yeni kaydı verir; yoksa null.
static func oku():
	okunamadi = false
	saglam = false
	var vardi = false
	for yol in [ASIL, YENI, YEDEK]:
		if not FileAccess.file_exists(kok + yol):
			continue
		vardi = true
		var d = _coz(FileAccess.get_file_as_bytes(kok + yol))
		if d == null:
			if yol == ASIL:
				_tasi(ASIL, BOZUK)
			continue
		if yol == YENI:
			_tasi(YENI, ASIL)
		saglam = yol != YEDEK
		return d
	okunamadi = vardi
	return null


static func _coz(b):
	var veri = null
	if b.size() > 36 and b.slice(0, 4) == ISARET.to_ascii_buffer():
		veri = b.slice(36)
		if _ozet(veri) != b.slice(4, 36):
			return null
	elif b.size() > 8 and b.decode_u32(0) == b.size() - 4:
		veri = b.slice(4)
	else:
		return null
	var d = bytes_to_var(veri)
	if not d is Dictionary or not d.get("surum", 0) in range(1, SURUM + 1):
		return null
	if not d.has_all(["S", "hazine", "taslak", "ses", "soz"]) or not d.hazine is Dictionary:
		return null
	return d


static func _ozet(veri):
	var h = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(veri)
	return h.finish()


static func _tasi(a, b):
	return DirAccess.rename_absolute(kok + a, kok + b) == OK
