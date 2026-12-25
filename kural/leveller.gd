class_name Leveller
extends RefCounted
## 100 level. Prototipteki levels.js dosyasından üretildi (arac/leveller-aktar.js).
## m hamle, t hasılat hedefi, g ek hedef, n sipariş adedi ya da süre, two iki ürünlü sipariş, o engeller tür:yer:adet

const LV = [
	{"m": 5, "t": 470},  # 1
	{"m": 5, "t": 745},  # 2
	{"m": 8, "g": "siparis", "n": 8, "t": 1350},  # 3
	{"m": 5, "t": 1150},  # 4
	{"m": 5, "t": 1400},  # 5
	{"m": 7, "g": "siparis", "n": 9, "t": 1900},  # 6
	{"m": 5, "t": 2200},  # 7
	{"m": 8, "g": "siparis", "n": 9, "t": 4150},  # 8
	{"m": 5, "t": 2850},  # 9
	{"m": 8, "g": "siparis", "n": 3, "o": ["buz:orta:4"], "t": 2300},  # 10
	{"m": 5, "o": ["buz:sira:6"], "t": 2850},  # 11
	{"m": 5, "o": ["buz:kose:6"], "t": 3700},  # 12
	{"m": 5, "g": "sure", "n": 30, "o": ["buz:rast:5"], "t": 3500},  # 13
	{"m": 10, "g": "siparis", "n": 7, "o": ["buz:orta:6"], "t": 3900},  # 14
	{"m": 5, "o": ["buz:sira:8"], "t": 3150},  # 15
	{"m": 5, "o": ["buz:rast:7"], "t": 3700},  # 16
	{"m": 5, "g": "sure", "n": 30, "o": ["buz:yan:6"], "t": 5700},  # 17
	{"m": 9, "g": "siparis", "n": 8, "o": ["buz:orta:9"], "t": 3150},  # 18
	{"m": 9, "g": "kasa", "o": ["kasa:alt:2"], "t": 4850},  # 19
	{"m": 5, "o": ["buz:orta:6"], "t": 3700},  # 20
	{"m": 8, "g": "siparis", "n": 7, "o": ["kasa:rast:2", "buz:rast:4"], "t": 4100},  # 21
	{"m": 8, "g": "kasa", "o": ["kasa:alt:2"], "t": 5250},  # 22
	{"m": 5, "g": "sure", "n": 30, "t": 6850},  # 23
	{"m": 5, "o": ["kasa:orta:3"], "t": 6000},  # 24
	{"m": 9, "g": "kasa", "o": ["kasa:rast:4"], "t": 7900},  # 25
	{"m": 8, "g": "siparis", "n": 7, "o": ["buz:sira:8"], "t": 3150},  # 26
	{"m": 5, "o": ["kasa:alt:4", "buz:rast:4"], "t": 4500},  # 27
	{"m": 5, "o": ["ortu:orta:4"], "t": 1100},  # 28
	{"m": 9, "g": "siparis", "n": 6, "two": 1, "o": ["ortu:sira:6"], "t": 3500},  # 29
	{"m": 9, "g": "kasa", "o": ["kasa:alt:2", "ortu:rast:4"], "t": 5000},  # 30
	{"m": 5, "g": "sure", "n": 30, "o": ["ortu:kose:6"], "t": 5700},  # 31
	{"m": 5, "o": ["ortu:orta:8"], "t": 3000},  # 32
	{"m": 9, "g": "kasa", "o": ["kasa:alt:2", "ortu:orta:4"], "t": 10000},  # 33
	{"m": 9, "g": "siparis", "n": 9, "o": ["ortu:yan:6", "buz:rast:4"], "t": 7250},  # 34
	{"m": 5, "o": ["ortu:rast:9"], "t": 5050},  # 35
	{"m": 8, "g": "kasa", "o": ["kasa:alt:2", "ortu:sira:5"], "t": 5750},  # 36
	{"m": 9, "g": "siparis", "n": 7, "o": ["sinek:orta:2"], "t": 5850},  # 37
	{"m": 6, "o": ["sinek:rast:3"], "t": 5050},  # 38
	{"m": 11, "g": "kasa", "o": ["kasa:alt:4", "sinek:orta:2"], "t": 9300},  # 39
	{"m": 6, "o": ["sinek:rast:3", "ortu:rast:4"], "t": 5150},  # 40
	{"m": 5, "g": "sure", "n": 30, "o": ["sinek:rast:3"], "t": 6700},  # 41
	{"m": 8, "g": "siparis", "n": 7, "two": 1, "o": ["sinek:orta:3", "buz:rast:4"], "t": 4200},  # 42
	{"m": 10, "g": "kasa", "o": ["kasa:alt:4", "sinek:rast:3"], "t": 9100},  # 43
	{"m": 6, "o": ["sinek:rast:4"], "t": 7850},  # 44
	{"m": 9, "g": "siparis", "n": 11, "o": ["sinek:rast:4", "ortu:orta:5"], "t": 7950},  # 45
	{"m": 9, "g": "temizlik", "o": ["camur:orta:7"], "t": 1500},  # 46
	{"m": 6, "o": ["camur:orta:9"], "t": 3050},  # 47
	{"m": 8, "g": "siparis", "n": 9, "o": ["camur:alt:9", "buz:rast:4"], "t": 3500},  # 48
	{"m": 8, "g": "temizlik", "o": ["camur:orta:9"], "t": 3300},  # 49
	{"m": 11, "g": "kasa", "o": ["kasa:alt:3", "camur:sira:6"], "t": 15000},  # 50
	{"m": 6, "o": ["camur:dama:12"], "t": 5700},  # 51
	{"m": 8, "g": "temizlik", "o": ["camur:orta:9"], "t": 6700},  # 52
	{"m": 5, "g": "sure", "n": 30, "o": ["camur:rast:9", "sinek:rast:2"], "t": 9350},  # 53
	{"m": 11, "g": "kasa", "o": ["kasa:alt:4", "camur:orta:8"], "t": 12000},  # 54
	{"m": 6, "o": ["curuk:kose:2"], "t": 5700},  # 55
	{"m": 9, "g": "siparis", "n": 7, "two": 1, "o": ["curuk:kose:3"], "t": 7450},  # 56
	{"m": 6, "o": ["curuk:alt:3", "buz:rast:4"], "t": 6150},  # 57
	{"m": 9, "g": "kasa", "o": ["kasa:alt:2", "curuk:kose:2"], "t": 7500},  # 58
	{"m": 9, "g": "temizlik", "o": ["camur:orta:9", "curuk:kose:2"], "t": 7400},  # 59
	{"m": 8, "g": "siparis", "n": 7, "two": 1, "o": ["curuk:rast:3"], "t": 6850},  # 60
	{"m": 5, "g": "sure", "n": 30, "o": ["curuk:kose:3"], "t": 8400},  # 61
	{"m": 8, "g": "temizlik", "o": ["camur:orta:9", "curuk:kose:2"], "t": 7200},  # 62
	{"m": 12, "g": "kasa", "o": ["kasa:alt:2", "kilitli:rast:2", "curuk:kose:3"], "t": 7750},  # 63
	{"m": 6, "o": ["ortu:sira:6"], "t": 2800},  # 64
	{"m": 10, "g": "temizlik", "o": ["camur:orta:9", "ortu:rast:4"], "t": 5150},  # 65
	{"m": 9, "g": "siparis", "n": 10, "o": ["sinek:rast:3", "buz:rast:4"], "t": 6750},  # 66
	{"m": 10, "g": "kasa", "o": ["kasa:alt:2", "kilitli:rast:2", "ortu:orta:4"], "t": 8300},  # 67
	{"m": 6, "o": ["curuk:kose:3"], "t": 8500},  # 68
	{"m": 7, "g": "temizlik", "o": ["camur:orta:9", "sinek:rast:2"], "t": 7900},  # 69
	{"m": 5, "g": "sure", "n": 30, "o": ["buz:rast:8"], "t": 7800},  # 70
	{"m": 8, "g": "siparis", "n": 7, "two": 1, "o": ["ortu:rast:8"], "t": 8800},  # 71
	{"m": 6, "o": ["curuk:kose:3", "buz:orta:6"], "t": 6150},  # 72
	{"m": 9, "g": "siparis", "n": 7, "o": ["buz:orta:8"], "t": 4800},  # 73
	{"m": 9, "g": "kasa", "o": ["kasa:alt:5", "sinek:rast:2"], "t": 10000},  # 74
	{"m": 6, "o": ["ortu:dama:9"], "t": 5800},  # 75
	{"m": 9, "g": "temizlik", "o": ["camur:orta:9", "buz:rast:4"], "t": 5850},  # 76
	{"m": 5, "g": "sure", "n": 30, "o": ["sinek:rast:4"], "t": 9850},  # 77
	{"m": 8, "g": "siparis", "n": 8, "two": 1, "o": ["curuk:kose:3", "ortu:rast:4"], "t": 6950},  # 78
	{"m": 6, "o": ["kasa:orta:3", "buz:rast:6"], "t": 8500},  # 79
	{"m": 10, "g": "kasa", "o": ["kasa:alt:4", "kilitli:rast:2"], "t": 17000},  # 80
	{"m": 8, "g": "temizlik", "o": ["camur:orta:9", "curuk:kose:2"], "t": 7750},  # 81
	{"m": 6, "o": ["kasa:orta:3"], "t": 3150},  # 82
	{"m": 9, "g": "siparis", "n": 6, "two": 1, "o": ["ortu:orta:8"], "t": 3550},  # 83
	{"m": 8, "g": "temizlik", "o": ["camur:orta:9", "kasa:alt:3"], "t": 4650},  # 84
	{"m": 8, "g": "kasa", "o": ["kilitli:orta:3", "curuk:kose:2"], "t": 6550},  # 85
	{"m": 5, "g": "sure", "n": 30, "o": ["buz:sira:9"], "t": 5650},  # 86
	{"m": 6, "o": ["sinek:rast:4", "ortu:rast:5"], "t": 7000},  # 87
	{"m": 8, "g": "temizlik", "o": ["camur:orta:9"], "t": 5550},  # 88
	{"m": 10, "g": "siparis", "n": 8, "two": 1, "o": ["curuk:kose:3", "buz:rast:6"], "t": 9600},  # 89
	{"m": 10, "g": "kasa", "o": ["kasa:alt:2", "kilitli:rast:2", "sinek:rast:2"], "t": 12500},  # 90
	{"m": 13, "g": "kasa", "o": ["kasa:alt:2", "ortu:rast:4"], "t": 10500},  # 91
	{"m": 10, "g": "siparis", "n": 5, "two": 1, "o": ["buz:orta:9"], "t": 3550},  # 92
	{"m": 6, "o": ["curuk:kose:4"], "t": 7000},  # 93
	{"m": 8, "g": "temizlik", "o": ["camur:orta:9", "sinek:rast:2"], "t": 4400},  # 94
	{"m": 5, "g": "sure", "n": 30, "o": ["kasa:rast:3", "buz:rast:5"], "t": 6950},  # 95
	{"m": 12, "g": "kasa", "o": ["kasa:alt:2", "kilitli:rast:2", "curuk:kose:2"], "t": 12500},  # 96
	{"m": 6, "o": ["ortu:dama:10", "buz:rast:4"], "t": 5950},  # 97
	{"m": 8, "g": "temizlik", "o": ["camur:orta:9", "ortu:rast:4"], "t": 7550},  # 98
	{"m": 10, "g": "siparis", "n": 13, "o": ["sinek:rast:4", "curuk:kose:2"], "t": 9150},  # 99
	{"m": 6, "o": ["kasa:alt:4", "ortu:orta:4", "buz:rast:5"], "t": 5950},  # 100
]
