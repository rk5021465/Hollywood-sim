extends Control
## Rebuild & Restoration board: build/upgrade Nexa's facilities and restore
## powers to the powerless citizens.

var main
var content: VBoxContainer


func setup(_args: Dictionary) -> void:
	UI.screen_bg(self, Color("0a0f22"))
	var root := UI.vbox(10)
	add_child(UI.margin(root, 16))
	root.add_child(UI.header("Rebuild Nexa", func(): main.pop(), UI.HOLO_GOLD))
	content = UI.vbox(12)
	root.add_child(UI.scroll(content))
	refresh()


func refresh() -> void:
	UI.clear(content)
	# ---- restoration
	if Game.has_flag("restoration_open"):
		var rp := UI.panel(Color(0.05, 0.08, 0.18, 0.92), 14, Color("fff4c2"), 2, 14)
		content.add_child(rp)
		var rv := UI.vbox(6)
		rp.add_child(rv)
		rv.add_child(UI.label("RESTORE POWERS", 24, Color("fff4c2")))
		rv.add_child(UI.label("Citizens restored: %d. Each session uses energy; hospitals and research labs restore more people per session." % int(Game.s.restored), 18, Color("dfe6ff")))
		var per := 100 + 60 * Game.facility_level("public_hospital") + 60 * Game.facility_level("research_lab") + Game.get_stat("energy") / 10
		if Game.has_flag("aria_six"):
			per *= 2
		rv.add_child(UI.holo_btn("Restore powers (−30 EN) → ~%d people" % per, _restore.bind(per), Color("fff4c2"), 70))
	if not Game.has_flag("rebuild_open"):
		content.add_child(UI.label("Reconstruction hasn't started yet (story).", 20, Color("8fa3cc")))
		return
	content.add_child(UI.label("FACILITIES — daily income: ◈%d" % _income(), 22, UI.HOLO_GOLD))
	for fid in Data.facilities.keys():
		var f: Dictionary = Data.facilities[fid]
		var lv := Game.facility_level(fid)
		var costs: Array = f.get("costs", [])
		var avail := Game.check_cond(f.get("if", {}))
		var p := UI.panel(Color(0.04, 0.06, 0.16, 0.9), 12, UI.HOLO_GOLD if lv > 0 else UI.HOLO_BLUE, 2, 12)
		content.add_child(p)
		var v := UI.vbox(5)
		p.add_child(v)
		v.add_child(UI.label("%s   Lv.%d/%d" % [f.get("name", fid), lv, costs.size()], 22, Color.WHITE))
		v.add_child(UI.label(str(f.get("desc", "")) + "\nBonus: " + str(f.get("bonus", "")), 17, Color("c5d0ee")))
		v.add_child(UI.bar(lv, max(1, costs.size()), UI.HOLO_GOLD, 10))
		if not avail:
			v.add_child(UI.label("Locked — continue the story.", 17, Color("ff9aa8")))
			continue
		if lv >= costs.size():
			v.add_child(UI.label("Fully upgraded.", 17, Color("3ddc97")))
			continue
		var mats: Dictionary = f.get("mats", {})
		var need: Array = []
		for m in mats.keys():
			need.append("%d× %s (have %d)" % [int(mats[m]) * (lv + 1), Data.items.get(m, {}).get("name", m), int(Game.s.inventory.get(m, 0))])
		v.add_child(UI.label("Cost: ◈%d  +  %s" % [int(costs[lv]), ", ".join(need)], 17, Color("ffd36a")))
		v.add_child(UI.holo_btn("Build" if lv == 0 else "Upgrade", _build.bind(fid, v), UI.HOLO_GOLD, 64))


func _income() -> int:
	var n := 0
	for fid in Data.facilities.keys():
		n += int(Data.facilities[fid].get("income", 0)) * Game.facility_level(fid)
	return n


func _restore(per: int) -> void:
	if not Game.use_energy(30):
		Game.notify("Not enough energy. Rest first.", "warn")
		return
	var n := int(per * randf_range(0.85, 1.15))
	Game.restore_powers(n)
	Game.add_rep("public", 1)
	Game.add_exp(40 + n / 10, "restoring powers")
	Game.notify("You restored the powers of %d citizens!" % n, "event")
	Audio.play_sfx("card_rare")
	Game.advance_slot()
	refresh()


func _build(fid: String, box: Control) -> void:
	if not Game.build_facility(fid):
		return
	# construction animation: a rising scaffold bar then a flash
	var bar := UI.bar(0, 100, Color("ffd36a"), 16)
	box.add_child(bar)
	var tw := create_tween()
	tw.tween_property(bar, "value", 100.0, Settings.anim(0.9))
	var _fin := func():
		Game.notify("Construction complete: %s Lv.%d" % [Data.facilities[fid].get("name", fid), Game.facility_level(fid)], "achievement")
		refresh()
	tw.tween_callback(_fin)
