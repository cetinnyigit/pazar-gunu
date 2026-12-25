extends Control
## Oyun ekranının bir çizim katmanı. Asıl çizim oyun.gd içindedir.

var ad = ""
var sahip = null


func _draw():
	sahip.call("ciz_" + ad, self)
