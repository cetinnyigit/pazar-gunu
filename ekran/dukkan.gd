class_name Dukkan
extends RefCounted
## Dükkân penceresi: güçler oyun içi altınla alınır. Haritadaki keseden ya da levelde biten güce dokununca açılır.
## Altın paketleri mağaza içi satın alma bağlanınca buraya eklenecek. Fiyatı o zaman mağaza verir, koda yazılmaz.
## o: oyun.gd


static func ac(o):
	o.pencere_ac(_parca(o))


static func _parca(o):
	var l = []
	for k in Motor.POWER:
		var n = o.hazine.bag[k]
		var dolu = n >= Motor.MAX_BAG
		var p = Dil.t("power." + k)
		var fiyat = Motor.POWER[k].price
		l.append({
			"ad": "al:" + k, "resim": "guc/" + k, "baslik": p[0] + " " + str(n) + "/" + str(Motor.MAX_BAG), "yazi": p[1],
			"deger": Dil.t("ui.full") if dolu else Dil.para(fiyat), "altin": not dolu, "acik": not dolu and o.hazine.coins >= fiyat,
		})
	return [["dukkan_baslik", Dil.t("ui.shop"), o.hazine.coins], ["satirlar", l, 8], ["sira", ["kapat", Dil.t("ui.ok"), 1]]]


static func al(o, k):
	var fiyat = Motor.POWER[k].price
	if o.hazine.coins < fiyat or o.hazine.bag[k] >= Motor.MAX_BAG:
		Ses.cal("olmaz")
		return
	o.hazine.coins -= fiyat
	o.hazine.bag[k] += 1
	Ses.cal("kasa_sesi")
	o.kaydet()
	o.pencere.parca = _parca(o)
