class_name Senaryo
extends RefCounted
## Prototipte ve burada aynı rastgele sayılarla oynanan sınav oyunu. Her satır, bir işten sonraki durumun özetidir.


static func duzle(t):
	var o = []
	for r in t:
		o.append_array(r)
	return o


static func ozet(s, adim):
	var a = []
	for e in adim:
		if e.t == "zincir":
			var tr = 0
			for g in e.groups:
				tr += g.trigs.size()
			a.append([e.step, e.p, e.m, e.p0, e.m0, tr, e.hits.size(), e.made.size(), e.blasts.size(), duzle(e.board)])
		elif e.t == "bonus":
			a.append([e.why, e.p, e.m])
		else:
			a.append([e.t, duzle(e.board)])
	var h = Motor.goal(s)
	var ist = []
	for w in h.want:
		ist.append([w.c, w.n, w.got])
	var ekip = []
	for q in s.slots:
		ekip.append([q.id, q.lv, q.grow] if q != null else [])
	return [s.total, s.moves, s.clock, duzle(s.board), duzle(s.queue), duzle(s.mud), s.sold.duplicate(), [s.got.kasa, s.got.camur], s.prev.duplicate(), s.heat.duplicate(),
		[s.banned, s.sealed, s.star], [h.n, h.got], ist, ekip, Motor.stars(s), Motor.moves(s.board).size(), Motor.pairs(s).size(), a]


static func oyna(tohum, semt, chr):
	var out = []
	Motor.tohum = tohum
	var team = []
	for i in range(6):
		var id = 1 + Motor.ri(40)
		var var_mi = Motor.ri(5) == 0
		for q in team:
			if q != null and q.id == id:
				var_mi = true
		team.append(null if var_mi else {"id": id, "lv": 1 + Motor.ri(3), "grow": Motor.ri(9)})
	var s = Motor.create(chr, semt, team)
	if s.choose:
		var ilk = []
		for i in range(6):
			if s["from"][i] != null and ilk.size() < 3:
				ilk.append(i)
		Motor.carry(s, ilk)
	if Motor.ri(2):
		s.slots = Motor.copy(team)
	s.purse = Motor.ri(700)
	out.append(ozet(s, []))
	for tur in range(3):
		s.day = Motor.ri(Motor.SEMT[semt].len)
		Motor.start_day(s)
		out.append(ozet(s, []))
		for h in range(9):
			var adim = []
			var tip = Motor.ri(8)
			if tip == 0:
				var y = Motor.ri(7)
				var x = Motor.ri(6)
				adim = Motor.resolve(s, {"smash": Motor.area(y, x) if Motor.ri(2) else [[y, x]]})
			else:
				var m = Motor.moves(s.board)
				if m.is_empty():
					Motor.deal(s, true)
					m = Motor.moves(s.board)
				if m.is_empty():
					break
				var q = m[Motor.ri(m.size())]
				Motor.swap(s.board, q[0], q[1])
				if tip == 1:
					adim = Motor.resolve(s, {"swap": q, "free": true})
				else:
					if s.timed:
						s.clock -= 3.5
					else:
						s.moves -= 1
					adim = Motor.resolve(s, {"swap": q})
					s.used += 1
			out.append(ozet(s, adim))
		if Motor.ri(3) == 0:
			Motor.retry(s)
			out.append(ozet(s, []))
		var o = Motor.offer(s)
		var c = Motor.ri(6)
		var f = Motor.fits(s, o[0], c)
		out.append([o, -1 if f == null else int(f), Motor.sparks(s, o[0], c)])
		Motor.place(s, o[0], c)
	return out
