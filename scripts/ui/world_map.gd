extends Control
## World Map: planet selection across the 100 worlds (plus story planets).
## Shows each planet's tier, status and unlock requirement, with a Teleport button.

var main
var list: VBoxContainer
var detail: VBoxContainer
var preview: BackgroundView
var tier_filter := 0   # 0 = all unlocked tiers
var selected := ""


func setup(_args: Dictionary) -> void:
	UI.screen_bg(self, Color("070a1c"))
	Audio.play_music("training")
	var root := UI.vbox(10)
	add_child(UI.margin(root, 16))
	root.add_child(UI.header("World Map — The Hundred Worlds", func(): main.pop(), UI.HOLO_PURPLE))
	root.add_child(UI.label("Liberated: %d / 100   •   Teleport: %s" % [Game.planets_cleared(), "ready" if Game.has_flag("can_teleport") else "locked (story)"], 19, Color("cdd8f5")))
	var tsc := ScrollContainer.new()
	tsc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tsc.custom_minimum_size = Vector2(0, 64)
	root.add_child(tsc)
	var tabs := UI.hbox(6)
	tsc.add_child(tabs)
	for t in range(0, 11):
		var tb := UI.holo_btn("All" if t == 0 else "Tier %d" % t, _set_tier.bind(t), UI.HOLO_GOLD if t == tier_filter else UI.HOLO_BLUE, 56)
		tb.custom_minimum_size = Vector2(120, 56)
		tb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		tabs.add_child(tb)
	var dp := UI.panel(Color(0.03, 0.04, 0.12, 0.92), 14, UI.HOLO_PURPLE, 2, 12)
	dp.custom_minimum_size = Vector2(0, 430)
	root.add_child(dp)
	var dstack := Control.new()
	dstack.custom_minimum_size = Vector2(0, 400)
	dp.add_child(dstack)
	preview = BackgroundView.new()
	preview.drift = false
	UI.full(preview)
	dstack.add_child(preview)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.full(shade)
	dstack.add_child(shade)
	detail = UI.vbox(6)
	dstack.add_child(UI.margin(detail, 12))
	list = UI.vbox(8)
	root.add_child(UI.scroll(list))
	for pid in Data.planet_order:
		if Game.planet_unlocked(str(pid)):
			selected = str(pid)
	if selected == "" and Data.planet_order.size() > 0:
		selected = str(Data.planet_order[0])
	refresh()


func _set_tier(t: int) -> void:
	tier_filter = t
	refresh()


func refresh() -> void:
	UI.clear(list)
	for pid in Data.planet_order:
		var p: Dictionary = Data.planets.get(str(pid), {})
		var tier := int(p.get("tier", 0))
		if tier_filter != 0 and tier != tier_filter:
			continue
		var unlocked := Game.planet_unlocked(str(pid))
		if bool(p.get("special", false)) and not unlocked:
			continue   # secret story planets stay hidden until found
		var cleared: bool = bool(Game.s.planets.bosses.get(str(pid), false))
		var mark := "✓ " if cleared else ("● " if unlocked else "🔒 ")
		var t := "%s#%d %s   [%s]" % [mark, int(p.get("n", 0)), p.get("name", pid), ("Tier %d" % tier) if tier > 0 else "Story"]
		var col := UI.HOLO_GOLD if str(pid) == selected else (Color("3ddc97") if cleared else (UI.HOLO_BLUE if unlocked else Color("667089")))
		var b := UI.holo_btn(t, _select.bind(str(pid)), col, 60)
		b.add_theme_font_size_override("font_size", Settings.font_size(19))
		list.add_child(b)
	_show_detail()


func _select(pid: String) -> void:
	selected = pid
	refresh()


func _show_detail() -> void:
	UI.clear(detail)
	var p: Dictionary = Data.planets.get(selected, {})
	if p.is_empty():
		return
	preview.set_bg(str(p.get("image", "")))
	var unlocked := Game.planet_unlocked(selected)
	detail.add_child(UI.label(str(p.get("name", selected)), 30, Color.WHITE))
	detail.add_child(UI.label(str(p.get("desc", "")), 18, Color("dfe6ff")))
	if not bool(p.get("special", false)):
		detail.add_child(UI.label("Civilisation: %s\nTraining focus: %s   •   Resource: %s" % [p.get("civ", ""), Game.STAT_NAMES.get(str(p.get("stat", "")), p.get("stat", "")), Data.items.get(str(p.get("resource", "")), {}).get("name", "")], 17, Color("cdd8f5")))
		var e: Dictionary = Data.enemies.get(str(p.get("enemy", "")), {})
		var bo: Dictionary = Data.enemies.get(str(p.get("boss", "")), {})
		var hunts := int(Game.s.planets.hunts.get(selected, 0))
		detail.add_child(UI.label("Threat: %s (HP %d)\nBoss: %s (HP %d) — unlocks after 2 hunts (%d done)" % [e.get("name", "?"), int(e.get("hp", 0)), bo.get("name", "?"), int(bo.get("hp", 0)), hunts], 17, Color("ffb3c1")))
		detail.add_child(UI.label("Status: " + ("LIBERATED" if bool(Game.s.planets.bosses.get(selected, false)) else ("open" if unlocked else "locked")), 18, UI.HOLO_GOLD))
	if not unlocked:
		var tier := int(p.get("tier", 1))
		detail.add_child(UI.label("Requirement: progress the main story to unlock Tier %d worlds." % tier, 18, Color("ff9aa8")))
		return
	var tp := UI.holo_btn("TELEPORT", _teleport, UI.HOLO_PURPLE, 72)
	tp.disabled = not Game.has_flag("can_teleport")
	detail.add_child(tp)


func _teleport() -> void:
	var loc_id := "pl_" + selected
	if not Data.locations.has(loc_id):
		return
	Game.unlock_planet(selected)
	Game.s.planets.visited[selected] = true
	Game.s.location = loc_id
	Audio.play_sfx("system")
	var flash := ColorRect.new()
	flash.color = Color(0.8, 0.9, 1.0, 0.0)
	UI.full(flash)
	add_child(flash)
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 1.0, Settings.anim(0.35))
	tw.tween_callback(func(): main.go("hub"))
