class_name UI
extends RefCounted
## Small helper library that builds touch-friendly Control nodes in code.
## All screens use these so the look stays consistent and theme settings apply.

const HOLO_BG := Color("0a0f24")
const HOLO_BLUE := Color("3fa9ff")
const HOLO_PURPLE := Color("9b5cff")
const HOLO_GOLD := Color("f5c542")


static func bg() -> Color:
	return Color("0d1226") if Settings.is_dark() else Color("eef1f8")


static func panel_col() -> Color:
	return Color("161d38") if Settings.is_dark() else Color("ffffff")


static func ink() -> Color:
	return Settings.text_color()


static func muted() -> Color:
	return Color("97a3c4") if Settings.is_dark() else Color("5b647d")


static func box(color: Color, radius: int = 14, border: Color = Color(0, 0, 0, 0), bw: int = 0, pad: int = 14) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	return sb


const HOLO_CYAN := Color("6fd6ff")
const HOLO_NAVY := Color(0.035, 0.07, 0.16, 0.92)
const HOLO_TXT := Color("e6f2ff")
const SYS_NAME := "NEXA — THE TRANSCENDENT SYSTEM"


static func holo_box(border: Color = HOLO_CYAN, fill: Color = HOLO_NAVY, bw: int = 2, pad: int = 12, glow: float = 0.28) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(5)
	sb.set_content_margin_all(pad)
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.shadow_color = Color(border.r, border.g, border.b, glow)
	sb.shadow_size = 6
	sb.anti_aliasing = true
	return sb


static func make_theme() -> Theme:
	var th := Theme.new()
	var f := Settings.custom_font()
	if f:
		th.default_font = f
	th.default_font_size = Settings.font_size(24)
	var acc := HOLO_CYAN
	th.set_stylebox("normal", "Button", holo_box(acc.darkened(0.15), Color(0.04, 0.09, 0.2, 0.9), 2, 12, 0.18))
	th.set_stylebox("hover", "Button", holo_box(acc, Color(0.07, 0.15, 0.3, 0.95), 2, 12, 0.35))
	th.set_stylebox("pressed", "Button", holo_box(acc.lightened(0.3), Color(0.12, 0.3, 0.5, 0.95), 2, 12, 0.5))
	th.set_stylebox("disabled", "Button", holo_box(Color(0.35, 0.4, 0.5, 0.6), Color(0.03, 0.05, 0.1, 0.8), 1, 12, 0.0))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", HOLO_TXT)
	th.set_color("font_hover_color", "Button", Color.WHITE)
	th.set_color("font_pressed_color", "Button", Color.WHITE)
	th.set_color("font_disabled_color", "Button", Color("6f7c99"))
	th.set_color("font_color", "Label", HOLO_TXT)
	th.set_color("default_color", "RichTextLabel", HOLO_TXT)
	th.set_stylebox("panel", "PanelContainer", holo_box())
	th.set_stylebox("normal", "LineEdit", holo_box(acc, Color(0.02, 0.05, 0.12, 0.95), 2, 10, 0.2))
	th.set_color("font_color", "LineEdit", HOLO_TXT)
	th.set_stylebox("background", "ProgressBar", holo_box(Color(0.3, 0.6, 0.9, 0.35), Color(0.01, 0.03, 0.08, 0.9), 1, 0, 0.0))
	th.set_stylebox("fill", "ProgressBar", box(acc, 3, Color(0, 0, 0, 0), 0, 0))
	th.set_stylebox("slider", "HSlider", box(Color(0.3, 0.5, 0.8, 0.4), 3, Color(0, 0, 0, 0), 0, 4))
	th.set_stylebox("grabber_area", "HSlider", box(acc, 3, Color(0, 0, 0, 0), 0, 4))
	th.set_stylebox("grabber_area_highlight", "HSlider", box(acc.lightened(0.2), 3, Color(0, 0, 0, 0), 0, 4))
	th.set_constant("separation", "VBoxContainer", 10)
	th.set_constant("separation", "HBoxContainer", 10)
	th.set_constant("h_separation", "GridContainer", 10)
	th.set_constant("v_separation", "GridContainer", 10)
	th.set_stylebox("tab_selected", "TabBar", holo_box(Color("f5c542"), Color(0.1, 0.12, 0.2, 0.95), 2, 10, 0.3))
	th.set_stylebox("tab_unselected", "TabBar", holo_box(acc.darkened(0.3), HOLO_NAVY, 1, 10, 0.0))
	th.set_color("font_color", "CheckBox", HOLO_TXT)
	return th


static func bracket(text: String) -> String:
	## PDF style: "[ ACCEPT QUEST ]" for short single-line button captions.
	var t := text.strip_edges()
	if t == "" or t.begins_with("[") or "\n" in t or t.length() > 26 or t.begins_with("‹"):
		return text
	return "[ " + t.to_upper() + " ]"


static func deco(c: Control, col: Color) -> void:
	## Draws corner brackets and tick marks like the System interface frames.
	var r := Rect2(Vector2.ZERO, c.size)
	if r.size.x < 40 or r.size.y < 30:
		return
	var L: float = min(26.0, r.size.x * 0.12)
	var w := 3.0
	var cc := Color(col.r, col.g, col.b, 0.95)
	for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var o := Vector2(r.size.x * corner.x, r.size.y * corner.y)
		var dx := -1.0 if corner.x > 0 else 1.0
		var dy := -1.0 if corner.y > 0 else 1.0
		c.draw_line(o + Vector2(0, dy * 1.5), o + Vector2(dx * L, dy * 1.5), cc, w)
		c.draw_line(o + Vector2(dx * 1.5, 0), o + Vector2(dx * 1.5, dy * L), cc, w)
	# small diamond on the top edge
	var mx := r.size.x * 0.5
	c.draw_colored_polygon(PackedVector2Array([Vector2(mx - 6, 0), Vector2(mx, -5), Vector2(mx + 6, 0), Vector2(mx, 5)]), Color(cc.r, cc.g, cc.b, 0.7))


static func full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


static func btn(text: String, cb: Callable = Callable(), min_h: int = 72, font: int = 24) -> Button:
	var b := Button.new()
	b.text = bracket(text)
	b.custom_minimum_size = Vector2(0, min_h)
	b.add_theme_font_size_override("font_size", Settings.font_size(font))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func(): Audio.ui("click"))
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


static func holo_btn(text: String, cb: Callable = Callable(), color: Color = HOLO_BLUE, min_h: int = 72) -> Button:
	var b := btn(text, cb, min_h)
	b.add_theme_stylebox_override("normal", holo_box(color, Color(color.r * 0.12, color.g * 0.12 + 0.04, color.b * 0.15 + 0.1, 0.92), 2, 10, 0.25))
	b.add_theme_stylebox_override("hover", holo_box(color.lightened(0.15), Color(color.r * 0.25, color.g * 0.25 + 0.05, color.b * 0.3 + 0.12, 0.95), 2, 10, 0.45))
	b.add_theme_stylebox_override("pressed", holo_box(color.lightened(0.35), Color(color.r * 0.45, color.g * 0.45, color.b * 0.5 + 0.1, 0.95), 2, 10, 0.6))
	b.add_theme_color_override("font_color", Color("e6f2ff") if color != HOLO_GOLD else Color("ffe9a8"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	return b


static func label(text: String, size: int = 24, color: Color = Color(0, 0, 0, 0), wrap_text: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", Settings.font_size(size))
	if color.a > 0.0:
		l.add_theme_color_override("font_color", color)
	if wrap_text:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func title(text: String, size: int = 38, color: Color = Color(0, 0, 0, 0)) -> Label:
	var l := label(text, size, color)
	l.add_theme_constant_override("outline_size", 0)
	return l


static func rich(text: String, size: int = 24) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.text = text
	r.add_theme_font_size_override("normal_font_size", Settings.font_size(size))
	r.add_theme_font_size_override("bold_font_size", Settings.font_size(size))
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return r


static func vbox(sep: int = 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v


static func hbox(sep: int = 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return h


static func grid(cols: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cols
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return g


static func panel(color: Color = Color(0, 0, 0, 0), radius: int = 16, border: Color = Color(0, 0, 0, 0), bw: int = 0, pad: int = 16) -> PanelContainer:
	var p := PanelContainer.new()
	var bcol: Color = border if bw > 0 and border.a > 0 else HOLO_CYAN.darkened(0.25)
	var fill: Color = color if color.a > 0 else HOLO_NAVY
	if fill.a > 0.0 and fill.v > 0.6:
		fill = HOLO_NAVY   # keep the dark holo look even if a light colour was passed
	p.add_theme_stylebox_override("panel", holo_box(bcol, fill, max(1, bw if bw > 0 else 1), pad, 0.22 if bw > 0 else 0.1))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if bw > 0 and border.a > 0:
		p.draw.connect(func(): deco(p, bcol))
	return p


static func holo_panel(color: Color = HOLO_BLUE) -> PanelContainer:
	return panel(Color(0.04, 0.07, 0.17, 0.92), 12, color, 2, 16)


static func scroll(content: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(content)
	return sc


static func bar(value: float, max_v: float, color: Color, h: int = 18) -> ProgressBar:
	var p := ProgressBar.new()
	p.max_value = max(1.0, max_v)
	p.value = value
	p.show_percentage = false
	p.custom_minimum_size = Vector2(0, h)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(2)
	fill.shadow_color = Color(color.r, color.g, color.b, 0.45)
	fill.shadow_size = 4
	p.add_theme_stylebox_override("fill", fill)
	p.add_theme_stylebox_override("background", holo_box(Color(color.r, color.g, color.b, 0.35), Color(0.01, 0.03, 0.08, 0.9), 1, 0, 0.0))
	return p


static func header(title_text: String, back_cb: Callable, color: Color = Color(0, 0, 0, 0)) -> HBoxContainer:
	## System-style header: framed two-line title + [ BACK ] button.
	var h := hbox(10)
	var fr := panel(Color(0.03, 0.07, 0.16, 0.94), 6, HOLO_CYAN, 2, 12)
	h.add_child(fr)
	var v := vbox(0)
	fr.add_child(v)
	v.add_child(label(SYS_NAME, 16, HOLO_CYAN, false))
	var t := label(title_text.to_upper(), 30, Color.WHITE)
	v.add_child(t)
	var b := btn("[ BACK ]", back_cb, 64, 20)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.custom_minimum_size = Vector2(124, 64)
	h.add_child(b)
	return h


static func info_bar(parts: Array) -> HBoxContainer:
	## Top resource strip, e.g. ["USER: PETER", "LV. 12", "◈ 4,500"].
	var h := hbox(18)
	h.alignment = BoxContainer.ALIGNMENT_END
	for p in parts:
		var l := label(str(p), 17, Color("cfe7ff"), false)
		l.size_flags_horizontal = Control.SIZE_SHRINK_END
		h.add_child(l)
	return h


static func section(title_text: String) -> Label:
	var l := label(title_text.to_upper(), 20, HOLO_CYAN)
	return l


static func spacer(h: int = 10) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


static func clear(node: Node) -> void:
	for ch in node.get_children():
		ch.queue_free()


static func screen_bg(parent: Control, color: Color = Color(0, 0, 0, 0)) -> ColorRect:
	var r := ColorRect.new()
	r.color = color if color.a > 0 and color.v < 0.5 else Color("060b1c")
	full(r)
	parent.add_child(r)
	if ResourceLoader.exists("res://assets/ui/circuit_bg.jpg"):
		var tr := TextureRect.new()
		tr.texture = load("res://assets/ui/circuit_bg.jpg")
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.modulate = Color(1, 1, 1, 0.55)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		full(tr)
		r.add_child(tr)
	return r


static func margin(child: Control, m: int = 20, top: int = -1) -> MarginContainer:
	var mc := MarginContainer.new()
	for side in ["left", "right", "bottom"]:
		mc.add_theme_constant_override("margin_" + side, m)
	mc.add_theme_constant_override("margin_top", m if top < 0 else top)
	full(mc)
	mc.add_child(child)
	return mc


static func confirm(parent: Control, text: String, on_yes: Callable, yes_text: String = "Yes", no_text: String = "Cancel") -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	full(shade)
	parent.add_child(shade)
	var cc := CenterContainer.new()
	full(cc)
	shade.add_child(cc)
	var p := panel(Color(0.03, 0.06, 0.15, 0.97), 6, HOLO_CYAN, 2, 24)
	p.custom_minimum_size = Vector2(560, 0)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cc.add_child(p)
	var v := vbox(16)
	p.add_child(v)
	var l := label(text, 26)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var h := hbox()
	v.add_child(h)
	h.add_child(btn(no_text, func(): shade.queue_free()))
	var _cb1 := func():
		shade.queue_free()
		on_yes.call()
	h.add_child(btn(yes_text, _cb1))


static func modal(parent: Control, title_text: String, width: int = 640) -> Dictionary:
	## Opens a centered modal panel. Returns {"shade": ColorRect, "body": VBoxContainer}.
	## A Close button is added automatically.
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.65)
	full(shade)
	parent.add_child(shade)
	var cc := CenterContainer.new()
	full(cc)
	shade.add_child(cc)
	var p := panel(Color(0.03, 0.06, 0.15, 0.97), 6, HOLO_CYAN, 2, 22)
	p.custom_minimum_size = Vector2(width, 0)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cc.add_child(p)
	var v := vbox(14)
	p.add_child(v)
	v.add_child(label(SYS_NAME, 15, HOLO_CYAN, false))
	var t := label(title_text.to_upper(), 28, Color.WHITE)
	v.add_child(t)
	var body := vbox(12)
	v.add_child(body)
	v.add_child(btn("Close", func(): shade.queue_free(), 64))
	return {"shade": shade, "body": body}
