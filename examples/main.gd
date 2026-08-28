extends Node2D

const TITLE_PHRASES := [
	"LIVE WALLPAPER",
	"Behind your icons",
	"Blazium",
]

var _elapsed := 0.0
var _shapes: Array[Dictionary] = []
var _banners: Array[Dictionary] = []
var _title: Label
var _subtitle: Label
var _fill: ColorRect

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.08, 0.22, 0.42))
	_fill = ColorRect.new()
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill.color = Color(0.12, 0.38, 0.72)
	add_child(_fill)
	_title = Label.new()
	_title.text = TITLE_PHRASES[0]
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 72)
	_title.add_theme_color_override("font_color", Color.WHITE)
	_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	_title.add_theme_constant_override("shadow_offset_x", 3)
	_title.add_theme_constant_override("shadow_offset_y", 3)
	add_child(_title)
	_subtitle = Label.new()
	_subtitle.text = TITLE_PHRASES[1]
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.add_theme_font_size_override("font_size", 36)
	_subtitle.add_theme_color_override("font_color", Color(1, 0.92, 0.45))
	add_child(_subtitle)
	_rebuild_actors()

func _canvas_size() -> Vector2:
	var canvas := get_viewport_rect().size
	var win := DisplayServer.window_get_size()
	if win.x > canvas.x:
		canvas.x = float(win.x)
	if win.y > canvas.y:
		canvas.y = float(win.y)
	return canvas

func _rebuild_actors() -> void:
	_shapes.clear()
	var canvas := _canvas_size()
	if canvas.x < 8.0 or canvas.y < 8.0:
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in 42:
		_shapes.append({
			"pos": Vector2(rng.randf() * canvas.x, rng.randf() * canvas.y),
			"vel": Vector2(rng.randf_range(-70.0, 70.0), rng.randf_range(90.0, 240.0)),
			"spin": rng.randf_range(-2.8, 2.8),
			"rot": rng.randf() * TAU,
			"kind": i % 3,
			"radius": rng.randf_range(16.0, 54.0),
			"hue": rng.randf(),
		})
	_banners = [
		{"text": TITLE_PHRASES[0], "y": 0.36, "speed": 140.0, "size": 0.085},
		{"text": TITLE_PHRASES[1], "y": 0.50, "speed": -90.0, "size": 0.042},
		{"text": TITLE_PHRASES[2], "y": 0.64, "speed": 70.0, "size": 0.038},
	]

func _process(delta: float) -> void:
	_elapsed += delta
	var canvas := _canvas_size()
	if canvas.x < 8.0 or canvas.y < 8.0:
		return
	if _shapes.is_empty():
		_rebuild_actors()
	for shape in _shapes:
		shape.pos += shape.vel * delta
		shape.rot += shape.spin * delta
		if shape.pos.y > canvas.y + shape.radius:
			shape.pos.y = -shape.radius
			shape.pos.x = randf() * canvas.x
		if shape.pos.x < -shape.radius:
			shape.pos.x = canvas.x + shape.radius
		elif shape.pos.x > canvas.x + shape.radius:
			shape.pos.x = -shape.radius
	if _fill:
		_fill.size = canvas
		_fill.position = Vector2.ZERO
		_fill.color = Color.from_hsv(fmod(0.58 + _elapsed * 0.04, 1.0), 0.55, 0.42)
	if _title:
		_title.process_mode = Node.PROCESS_MODE_ALWAYS
		_title.size = Vector2(canvas.x, 96)
		_title.position = Vector2(sin(_elapsed * 0.7) * canvas.x * 0.12, canvas.y * 0.34 + sin(_elapsed * 1.3) * 36.0)
	if _subtitle:
		_subtitle.process_mode = Node.PROCESS_MODE_ALWAYS
		_subtitle.size = Vector2(canvas.x, 56)
		_subtitle.position = Vector2(cos(_elapsed * 0.55) * canvas.x * 0.08, canvas.y * 0.50 + cos(_elapsed * 1.1) * 24.0)
	queue_redraw()

func _draw() -> void:
	var canvas := _canvas_size()
	if canvas.x < 8.0 or canvas.y < 8.0:
		return
	_draw_backdrop(canvas)
	for shape in _shapes:
		_draw_shape(shape)
	_draw_banners(canvas)

func _draw_backdrop(canvas: Vector2) -> void:
	const BANDS := 28
	var band_h := canvas.y / float(BANDS) + 1.0
	for i in BANDS:
		var t := float(i) / float(BANDS)
		var hue := fmod(0.58 + _elapsed * 0.025 + t * 0.12, 1.0)
		draw_rect(Rect2(0.0, canvas.y * t, canvas.x, band_h), Color.from_hsv(hue, 0.58, 0.28 + t * 0.22))

func _draw_shape(shape: Dictionary) -> void:
	var color := Color.from_hsv(fmod(float(shape.hue) + _elapsed * 0.06, 1.0), 0.72, 1.0, 0.9)
	var pos: Vector2 = shape.pos
	var radius: float = shape.radius
	var rot: float = shape.rot
	match int(shape.kind):
		0:
			draw_circle(pos, radius, color)
			draw_circle(pos, radius * 0.38, Color(1, 1, 1, 0.22))
		1:
			var pts := PackedVector2Array()
			for i in 4:
				var angle := rot + TAU * 0.25 * float(i)
				pts.append(pos + Vector2(cos(angle), sin(angle)) * radius)
			draw_colored_polygon(pts, color)
		_:
			var pts := PackedVector2Array()
			for i in 3:
				var angle := rot + TAU / 3.0 * float(i) - PI * 0.5
				pts.append(pos + Vector2(cos(angle), sin(angle)) * radius)
			draw_colored_polygon(pts, color)

func _draw_banners(canvas: Vector2) -> void:
	var font := ThemeDB.fallback_font
	for banner in _banners:
		var font_size := clampi(int(canvas.y * float(banner.size)), 28, 110)
		var text: String = banner.text
		var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var travel := canvas.x + text_size.x + 120.0
		var speed: float = banner.speed
		var x := 0.0
		if speed >= 0.0:
			x = fposmod(_elapsed * speed, travel) - text_size.x
		else:
			x = canvas.x - fposmod(_elapsed * absf(speed), travel)
		var y := canvas.y * float(banner.y) + sin(_elapsed * 1.35 + float(banner.y) * 9.0) * canvas.y * 0.035
		draw_string(font, Vector2(x + 3.0, y + 3.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.02, 0.04, 0.08, 0.55))
		draw_string(font, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1, 1, 1, 0.94))
