class_name Ayarlar
extends RefCounted
## Ayarlar penceresi. Haritadan ve levelden açılır; leveli yeniden başlatmak yalnız levelde görünür.
## Renk körü modu, büyük yazı ve sakin efektler kendi işinde buraya eklenecek.
## o: oyun.gd


static func ac(o):
	o.pencere_ac(_parca(o))


static func _parca(o):
	var S = o.S
	var tekrar = S.get("replay", false)
	var l = [
		_satir("muzik", "cirak/14", Dil.t("ui.music"), "", Ses.muzik_acik),
		_satir("ses", "cirak/7", Dil.t("ui.sound"), "", Ses.efekt_acik),
		_satir("soz", "cirak/15", Dil.t("ui.voice"), Dil.t("ui.voiceP"), Ses.soz_acik),
		_satir("titresim", "cirak/37", Dil.t("ui.vib"), "", o.titresim),
	]
	if o.ekran == "level":
		l.append(_satir("bastan", "simge/kalp1", Dil.t("ui.again1"), Dil.t("ui.again1R") if tekrar else Dil.t("ui.again1P", {"n": S.lives})))
	if not tekrar:
		l.append(_satir("bolge", "simge/yildiz1", Dil.t("ui.again2"), Dil.t("ui.again2P")))
	var alt = ["sira", ["rehber", Dil.t("ui.guide"), 0]]
	if o.ekran == "level":
		alt.append(["harita", Dil.t("ui.map"), 0])
	alt.append(["kapat", Dil.t("ui.ok"), 1])
	return [
		["baslik", Dil.t("ui.settings")], ["satirlar", l, 12], alt,
		["surum", Dil.t("ui.version", {"v": ProjectSettings.get_setting("application/config/version")})],
	]


static func _satir(ad, resim, baslik, yazi, deger = null):
	return {"ad": ad, "resim": resim, "baslik": baslik, "yazi": yazi, "deger": "" if deger == null else Dil.t("ui.on" if deger else "ui.off"), "altin": false, "acik": true}


## Düğme bu pencerenin değilse false verir.
static func bas(o, ad):
	var S = o.S
	match ad:
		"muzik":
			Ses.muzik_acik = not Ses.muzik_acik
		"ses":
			Ses.efekt_acik = not Ses.efekt_acik
		"soz":
			Ses.soz_acik = not Ses.soz_acik
			Ses.soyle(S.char, "c3")
		"titresim":
			o.titresim = not o.titresim
			o.titre(60)
		"bastan":
			if S.get("replay", false):
				o.tekrar_oyna(Motor.lv(S))
			else:
				_emin(o, "ui.sure1", Dil.t("ui.sure1P", {"n": S.lives - 1}) if S.lives > 1 else Dil.t("ui.sure1L"), "bastan_evet")
			return true
		"bastan_evet":
			o.can_yak(true)
			return true
		"bolge":
			_emin(o, "ui.sure2", Dil.t("ui.sure2P", {"s": Dil.t("semt")[S.semt]}), "bolge_evet")
			return true
		"bolge_evet":
			o.bolge_bastan(S.char)
			return true
		_:
			return false
	o.kaydet()
	o.pencere.parca = _parca(o)
	return true


static func _emin(o, baslik, yazi, evet):
	o.pencere_ac([["baslik", Dil.t(baslik)], ["yazi", yazi], ["sira", ["kapat", Dil.t("ui.cancel"), 0], [evet, Dil.t("ui.start"), 1]]])
