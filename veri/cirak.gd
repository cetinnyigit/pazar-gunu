class_name Cirak
extends RefCounted
## Çırakların adı, açıklaması ve rozet yazısı.

## Seviye başına artan sayı. Türü (toplama ya da katlama) Motor.KIND söyler.
const ARTIS = {
	1: 2, 2: 2, 3: 2, 4: 2, 5: 2, 6: 20, 7: 1, 8: 15, 9: 3, 10: 1, 11: 2, 12: 1, 13: 3, 15: 4, 16: 0.5, 17: 3, 18: 0.5,
	19: 4, 20: 0.5, 21: 3, 22: 0.5, 23: 30, 24: 3, 25: 2, 26: 10, 27: 1, 28: 4, 29: 3, 30: 4, 31: 1, 32: 1, 33: 0.5,
	34: 3, 35: 1, 36: 1, 38: 1, 39: 8, 40: 4, 14: 1, 37: 1,
}


## Rozetteki kısa yazı. "<" ve ">" ekranda ok olarak çizilir.
static func rozet(id, lv, buyume = 0, isi = 0.0):
	match id:
		14:
			return "<"
		37:
			return ">"
		17:
			return "+" + Dil.ondalik(buyume + 3 * lv)
		18:
			return "+" + Dil.ondalik(isi + 0.5 * lv)
		36:
			return "+?"
		38:
			return "+" + Dil.ondalik(buyume)
	if Motor.KIND[id] == "x":
		return "×" + Dil.ondalik(1 + ARTIS[id] * lv)
	return "+" + Dil.ondalik(ARTIS[id] * lv)


static func ad(id, sehir):
	if id <= 5:
		return Dil.t("seller." + Cizim.urun_adi(sehir, id - 1))
	return Dil.t("cirak." + str(id))[0]


static func aciklama(id, lv, sehir):
	var n = ARTIS[id] * lv
	if Motor.KIND[id] == "x":
		n = 1 + n
	var yer = {"n": Dil.ondalik(n), "m": Dil.ondalik(6 * lv)}
	if id <= 5:
		yer["v"] = Dil.t("prod." + Cizim.urun_adi(sehir, id - 1))
		return Dil.doldur(Dil.t("cirak.satan")[1], yer)
	return Dil.doldur(Dil.t("cirak." + str(id))[1], yer)


static func resim(id, sehir):
	return "cirak/" + (str(sehir) + "_" + str(id) if id <= 5 else str(id))
