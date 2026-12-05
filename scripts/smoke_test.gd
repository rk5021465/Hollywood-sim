extends Node
## Automated smoke test, only runs with:  godot --headless -- --smoke
## Opens every screen and plays through key systems, printing SMOKE lines.

var main


func _wait(frames: int = 20) -> void:
	for i in frames:
		await get_tree().process_frame


func run() -> void:
	print("SMOKE start")
	main.go("creator")
	await _wait()
	Game.new_game({"hair_style": 1, "hair_color": 2, "eye_color": 1, "skin": 2, "beard": 0, "outfit": 1, "shoes": 0, "accessory": 1})
	# play the first story scenes (auto-advance by calling _advance repeatedly)
	main.go("story", {"scene": "c0_intro"})
	for n in 400:
		await _wait(3)
		var top: Control = main.stack.back()
		var nm: String = main.top_name()
		if nm == "story":
			if top.system_popup != null:
				top._system_pick(0, top.lines[top.idx - 1])
			elif top.waiting_choice and top.choice_box.get_child_count() > 0:
				top.choice_box.get_child(0).pressed.emit()
			else:
				top.typing = false
				top._advance()
		elif nm == "competition":
			if top.round_i < 3:
				top._play("steady")
			else:
				top._done(5)
		elif nm == "combat":
			if top.over:
				top._done(false)
			else:
				top._attack()
		elif nm == "hub":
			break
		for r in main.overlay_layer.get_children():
			if r.has_method("play") and r.can_close:
				r._gui_input(_click())
	print("SMOKE story reached: ", main.top_name(), " next=", Story.next_id())
	main.go("hub")
	await _wait()
	# give the System + some content
	Game.set_flag("system_active")
	Game.grant_rewards({"exp": 500, "coins": 50000, "cards": ["boxing_mastery", "ultra_instinct", "arise", "white_lantern"], "items": {"potion_small": 2, "sofa": 1, "shadow_blade": 1}}, "smoke")
	await _wait(5)
	for r in main.overlay_layer.get_children():
		if r.has_method("play"):
			r.queue_free()
	main.reveal_queue.clear()
	main.reveal_busy = false
	Game.s.ring.unlocked = true
	Game.add_shadow("kael")
	Quests.offer("daily_train")
	Quests.generate_dailies()
	for tab in ["status", "quests", "cards", "skills", "inventory", "achievements", "titles", "shop", "notifications", "history", "shadows", "lantern"]:
		main.push("system", {"tab": tab})
		await _wait()
		print("SMOKE system tab ok: ", tab)
		main.pop()
	var sm: Control = main.push("system", {"tab": "cards"})
	await _wait()
	sm._card_detail("boxing_mastery")
	await _wait()
	main.pop()
	for app in ["", "messages", "contacts", "calls", "social", "news", "bank", "calendar", "jobs", "gallery", "notifications"]:
		main.push("phone", {"app": app})
		await _wait()
		print("SMOKE phone app ok: ", app)
		main.pop()
	for scr in [["map", {}], ["shop", {"shop": "pet_shop"}], ["shop", {"shop": "realty"}], ["shop", {"shop": "costume_shop"}], ["housing", {}],
			["job", {"job": "shop_assistant"}], ["job", {"job": "class", "class_subject": "mathematics"}], ["gallery", {"tab": "characters"}],
			["gallery", {"tab": "cards"}], ["gallery", {"tab": "scenes"}], ["settings", {}], ["saves", {"mode": "save"}], ["credits", {}]]:
		main.push(scr[0], scr[1])
		await _wait()
		print("SMOKE screen ok: ", scr[0])
		main.pop()
	var j: Control = main.push("job", {"job": "class", "class_subject": "science"})
	await _wait()
	for k in 3:
		j._answer(0)
		await _wait(3)
	main.pop()
	var c: Control = main.push("combat", {"enemy": "training_dummy", "story": false})
	for k in 30:
		await _wait(40)
		if c.over:
			break
		c._attack()
	print("SMOKE combat over: ", c.over)
	c._done(true)
	var cp: Control = main.push("competition", {"id": "school_speed"})
	await _wait()
	cp._begin()
	for k in 3:
		cp._play("smart")
		await _wait(3)
	cp._done(1)
	await _wait()
	var h: Control = main.stack.back()
	for loc_id in Data.locations.keys():
		Game.s.location = loc_id
		h.refresh()
		await _wait(2)
	print("SMOKE all locations ok")
	await _expansion(h)
	Game.sleep()
	await _wait()
	print("SMOKE save: ", SaveManager.save(5))
	print("SMOKE load: ", SaveManager.load_slot(5))
	SaveManager.delete_slot(5)
	main.go("story", {"scene": "c8_ring", "replay": true})
	await _wait(30)
	main.go("hub")
	await _wait()
	print("SMOKE DONE")
	get_tree().quit()


func _close_modals(node: Node) -> void:
	for ch in node.get_children():
		if ch is ColorRect and ch.get_child_count() > 0 and ch.get_child(0) is CenterContainer:
			ch.queue_free()


func _play_scene(scene_id: String, replay: bool, max_steps: int = 300) -> void:
	main.go("story", {"scene": scene_id, "replay": replay})
	for n in max_steps:
		await _wait(2)
		var top: Control = main.stack.back()
		var nm: String = main.top_name()
		if nm == "story":
			_close_modals(top)
			if top.system_popup != null:
				top._system_pick(0, top.lines[top.idx - 1])
			elif top.waiting_choice and top.choice_box.get_child_count() > 0:
				top.choice_box.get_child(top.choice_box.get_child_count() - 1).pressed.emit()
			else:
				top.typing = false
				top._advance()
		elif nm == "combat":
			if top.over:
				top._done(false)
			else:
				top.p_hp = 0
				top._finish(false)
		elif nm == "competition":
			top._done(5)
		else:
			break
		for r in main.overlay_layer.get_children():
			if r.has_method("play") and r.can_close:
				r._gui_input(_click())


func _expansion(h: Control) -> void:
	Game.set_flag("crew_founded")
	Game.set_flag("rebuild_open")
	Game.set_flag("restoration_open")
	Game.set_flag("planets_tier_1")
	Game.set_flag("can_teleport")
	Game.add_crew("john")
	Game.grant_rewards({"coins": 5000000, "items": {"wpn_steel_katana": 1, "ore_iron": 50, "shadow_essence": 5, "tech_chip": 10, "crystal_shard": 10, "ore_star": 10, "frost_gem": 5, "life_seed": 10, "ancient_relic": 3}}, "smoke")
	await _wait(5)
	for r in main.overlay_layer.get_children():
		if r.has_method("play"):
			r.queue_free()
	main.reveal_queue.clear()
	main.reveal_busy = false
	Game.equip("wpn_steel_katana")
	print("SMOKE weapon upgrade: ", Game.upgrade_weapon("wpn_steel_katana"))
	for tab in ["weapons", "crew", "cards", "inventory"]:
		main.push("system", {"tab": tab})
		await _wait()
		print("SMOKE system tab ok: ", tab)
		main.pop()
	for scr in [["world_map", {}], ["rebuild", {}], ["shop", {"shop": "weapon_shop"}], ["shop", {"shop": "forge"}], ["shop", {"shop": "food_court"}], ["shop", {"shop": "showroom"}], ["job", {"job": "police_officer"}], ["job", {"job": "space_explorer"}]]:
		main.push(scr[0], scr[1])
		await _wait()
		print("SMOKE screen ok: ", scr[0], " ", scr[1])
		main.pop()
	Game.s.vehicles.append("city_car")
	for tb in ["home", "pets", "garage", "props"]:
		main.push("housing", {"tab": tb})
		await _wait()
		print("SMOKE housing tab ok: ", tb)
		main.pop()
	Game.s.location = "training_center"
	h.refresh()
	await _wait()
	h._do_activity(Data.locations["training_center"].activities[0])
	await _wait()
	_close_modals(h)
	h._drive()
	await _wait()
	_close_modals(h)
	print("SMOKE gym + drive ok, map tex: ", Assets.image("maps", "map_school") != null, " pet tex: ", Assets.image("pets", "robo_pup") != null, " car tex: ", Assets.image("vehicles", "city_car") != null)
	for kind in ["awaken", "level_up", "quest", "mission"]:
		Events.system_banner.emit(kind, {"name": "Test Mission", "label": "MAIN QUEST", "difficulty": "S", "objectives": [{"text": "Do a thing"}], "rewards": {"exp": 100, "coins": 50, "items": {"ore_iron": 1}}, "level": 5})
	await _wait(30)
	for r in main.overlay_layer.get_children():
		if r.has_method("play") and "closing" in r:
			print("SMOKE banner shown")
			r.close()
	await _wait(30)
	main.push("phone", {})
	await _wait()
	var ph: Control = main.stack.back()
	for a in ["messages", "contacts", "bank", "news", "calendar", "jobs", "gallery", "notifications", "social", "calls"]:
		ph.open_app(a)
		await _wait()
	ph.open_app("")
	print("SMOKE phone home + apps ok")
	main.pop()
	await _wait()
	print("SMOKE build facility: ", Game.build_facility("government_hq"), " lvl=", Game.facility_level("government_hq"))
	Game.restore_powers(250)
	print("SMOKE restored: ", Game.s.restored)
	print("SMOKE redeem invalid: ", Game.redeem("WRONG-CODE"))
	# character menu with the four options
	Game.s.location = "school_gate"
	h.refresh()
	await _wait()
	h._npc_menu("kai")
	await _wait()
	_close_modals(h)
	h._view_stats("kai")
	await _wait()
	_close_modals(h)
	h._ask_join("kai", ColorRect.new())
	await _wait()
	while main.top_name() != "hub":
		main.pop()
		await _wait(2)
	h._fight("kai")
	await _wait()
	var fc: Control = main.stack.back()
	print("SMOKE fight top: ", main.top_name(), " enemy=", fc.get("enemy_id"))
	if main.top_name() == "combat":
		fc._weapon_skill()
		await _wait(60)
		if not fc.over:
			fc._copy_picker()
			await _wait()
			print("SMOKE copy picker opened")
			_close_modals(fc)
			fc._arise_picker()
			await _wait()
			print("SMOKE arise picker opened")
			_close_modals(fc)
			fc._finish(true)
			await _wait()
			fc._done(true)
	await _wait()
	# planets
	var wm: Control = main.push("world_map")
	await _wait()
	wm._select("emberfall")
	await _wait()
	wm._teleport()
	await _wait(40)
	print("SMOKE teleported to: ", Game.s.location, " top=", main.top_name())
	Game.record_planet_win(Data.enemies["pl_emberfall_mob"])
	Game.record_planet_win(Data.enemies["pl_emberfall_mob"])
	Game.record_planet_win(Data.enemies["pl_emberfall_boss"])
	print("SMOKE planets cleared: ", Game.planets_cleared())
	var hb: Control = main.stack.back()
	if main.top_name() == "hub":
		hb.refresh()
		await _wait()
		for a in Data.locations["pl_emberfall"].activities:
			if str(a.type) in ["gather", "train", "explore"]:
				hb._do_activity(a)
				await _wait(3)
	print("SMOKE planet activities ok")
	# play the new chapter 12 for real (combat path), then replay every new chapter
	Game.s.story.next = "c12_portal"
	await _play_scene("c12_portal", false)
	print("SMOKE c12 played, next=", Story.next_id(), " top=", main.top_name())
	var count := 0
	for ch in Data.chapters:
		if int(ch.n) >= 12:
			for sc in Data.scenes.values():
				pass
	for sid in Data.scenes.keys():
		if str(sid).begins_with("c") and str(sid).substr(1).is_valid_int() and int(str(sid).substr(1)) >= 13:
			await _play_scene(str(sid), true, 120)
			count += 1
	print("SMOKE replayed new chapters: ", count)
	main.go("hub")
	await _wait()


func _click() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	return e
