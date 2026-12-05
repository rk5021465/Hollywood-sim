extends Control
## Full-screen System pop-ups in the style of the NEXA interface art:
## awaken (System Awakening), level_up, quest (New Quest Received),
## mission (Mission Completed / Rewards Obtained).
## Tap to close; closes by itself after a few seconds so it can never block play.

signal finished

var main
var box: VBoxContainer
var closing := false
var can_close := true
const CYAN := Color("6fd6ff")
const GOLD := Color("f5c542")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
		close()


func close() -> void:
	if closing:
		return
	closing = true
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, Settings.anim(0.25))
	var _end := func():
		finished.emit()
		queue_free()
	tw.tween_callback(_end)


func _l(t: String, size: int, c: Color = Color.WHITE) -> Label:
	var l := UI.label(t, size, c)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _emblem(h: int) -> void:
	if not ResourceLoader.exists("res://assets/ui/system_emblem.jpg"):
		return
	var tr := TextureRect.new()
	tr.texture = load("res://assets/ui/system_emblem.jpg")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(0, h)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	tr.material = mat
	box.add_child(tr)
	tr.pivot_offset = Vector2(310, h * 0.5)
	tr.scale = Vector2(0.6, 0.6)
	tr.create_tween().tween_property(tr, "scale", Vector2.ONE, Settings.anim(0.5)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _frame(border: Color) -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.02, 0.08, 0.78)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.full(shade)
	add_child(shade)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.full(cc)
	add_child(cc)
	var p := UI.panel(Color(0.03, 0.07, 0.17, 0.96), 6, border, 2, 24)
	p.custom_minimum_size = Vector2(640, 0)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(p)
	box = UI.vbox(10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(box)
	box.add_child(_l(UI.SYS_NAME, 16, CYAN))
	p.pivot_offset = Vector2(320, 300)
	p.scale = Vector2(0.92, 0.92)
	modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, Settings.anim(0.25))
	tw.tween_property(p, "scale", Vector2.ONE, Settings.anim(0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _reward_tiles(r: Dictionary) -> void:
	var g := UI.grid(3)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(g)
	var tiles: Array = []
	if int(r.get("exp", 0)) > 0:
		tiles.append(["EXP", "+%d" % int(r.exp), CYAN])
	if int(r.get("coins", 0)) > 0:
		tiles.append(["NEXA COINS", "+%d" % int(r.coins), GOLD])
	if int(r.get("stat_points", 0)) > 0:
		tiles.append(["STAT POINTS", "+%d" % int(r.stat_points), Color("c9a8ff")])
	for it in r.get("items", {}).keys():
		tiles.append([str(Data.items.get(it, {}).get("name", it)).to_upper(), "×%d" % int(r.items[it]), Color("7fe7ff")])
	for c in r.get("cards", []):
		tiles.append(["CARD", str(Data.card(str(c)).get("name", c)), Color("ff9de2")])
	if r.has("title"):
		tiles.append(["TITLE", str(Data.titles.get(str(r.title), {}).get("name", r.title)), GOLD])
	for i in tiles.size():
		var t: Array = tiles[i]
		var cell := UI.panel(Color(0.02, 0.05, 0.12, 0.95), 6, t[2], 2, 8)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var v := UI.vbox(2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(v)
		v.add_child(_l(str(t[1]), 22, t[2]))
		v.add_child(_l(str(t[0]), 13, Color("cfe7ff")))
		g.add_child(cell)
		cell.modulate.a = 0.0
		var tw := cell.create_tween()
		tw.tween_interval(Settings.anim(0.15 + 0.12 * i))
		tw.tween_property(cell, "modulate:a", 1.0, Settings.anim(0.25))


func play(kind: String, data: Dictionary) -> void:
	match kind:
		"awaken":
			_frame(CYAN)
			_emblem(260)
			box.add_child(_l("SYSTEM INITIALIZATION // AWAKENING", 16, Color("8fd8ff")))
			box.add_child(_l("[ THE TRANSCENDENT SYSTEM HAS AWAKENED ]", 30, Color.WHITE))
			box.add_child(_l("SYNCHRONIZATION COMPLETE • INITIALIZATION GRANTED", 16, Color("8fd8ff")))
			box.add_child(_l("USER: %s     SYSTEM STATUS: ACTIVE [AWAKENED]" % Game.player_name().to_upper(), 18, GOLD))
			var sync := UI.bar(0, 100, CYAN, 12)
			box.add_child(sync)
			sync.create_tween().tween_property(sync, "value", 100.0, Settings.anim(1.4))
			box.add_child(_l("TRANSCENDENT PROTOCOL CONFIRMED.\nTHE NEXA SYSTEM HAS MERGED WITH USER BIOMETRICS.", 17, Color("dfe9ff")))
			box.add_child(_l("[ TAP TO ENTER THE SYSTEM ]", 20, CYAN))
			_auto(6.0)
		"level_up":
			_frame(GOLD)
			var lu := _l("LEVEL UP!", 76, GOLD)
			lu.add_theme_color_override("font_outline_color", Color(0.4, 0.25, 0.0))
			lu.add_theme_constant_override("outline_size", 8)
			box.add_child(lu)
			var lv := int(data.get("level", Game.s.level))
			box.add_child(_l("LEVEL %d  ➜  LEVEL %d" % [lv - 1, lv], 32, Color.WHITE))
			box.add_child(_l("ASCENSION PROGRESS • RANK: %s" % Game.rank_name().to_upper(), 16, Color("8fd8ff")))
			box.add_child(_l("COMBAT POWER: %d" % Game.power_score(), 26, GOLD))
			_reward_tiles({"stat_points": 3})
			box.add_child(_l("+1 SKILL POINT  •  HP & ENERGY GROWTH", 17, Color("cfe7ff")))
			box.add_child(_l("[ TAP TO CONFIRM & CONTINUE ]", 18, CYAN))
			_auto(3.5)
		"quest":
			_frame(CYAN)
			box.add_child(_l("SYSTEM ALERT // NEW MISSION AVAILABLE", 16, Color("8fd8ff")))
			box.add_child(_l("[ NEW QUEST RECEIVED ]", 34, GOLD))
			box.add_child(_l(str(data.get("label", "QUEST")) + ": " + str(data.get("name", "")).to_upper(), 24, Color.WHITE))
			box.add_child(_l("◆ [ DIFFICULTY: %s-RANK ] ◆" % str(data.get("difficulty", "E")), 18, GOLD))
			var objs: Array = data.get("objectives", [])
			if objs.size() > 0:
				box.add_child(_l("OBJECTIVE:", 17, CYAN))
				for o in objs:
					var ol := UI.label("•  " + str(o.get("text", "")), 18, Color("e6f2ff"))
					ol.mouse_filter = Control.MOUSE_FILTER_IGNORE
					box.add_child(ol)
			var r: Dictionary = data.get("rewards", {})
			if not r.is_empty():
				box.add_child(_l("QUEST REWARDS:", 17, CYAN))
				_reward_tiles(r)
			box.add_child(_l("[ TAP TO ACCEPT ]", 18, CYAN))
			_auto(4.5)
		"mission":
			_frame(GOLD)
			box.add_child(_l("MISSION COMPLETED", 48, GOLD))
			box.add_child(_l("REWARDS OBTAINED", 22, Color.WHITE))
			box.add_child(_l("[ QUEST CLEAR ] " + str(data.get("name", "")).to_upper(), 17, Color("8fd8ff")))
			_reward_tiles(data.get("rewards", {}))
			box.add_child(_l("USER: %s  •  LV. %d" % [Game.player_name().to_upper(), int(Game.s.level)], 17, Color("cfe7ff")))
			box.add_child(_l("[ CLAIM ALL REWARDS ]  — tap anywhere", 18, CYAN))
			_auto(4.0)
		_:
			finished.emit()
			queue_free()


func _auto(sec: float) -> void:
	var t := get_tree().create_timer(sec)
	t.timeout.connect(close)
