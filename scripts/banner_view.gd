extends Control
class_name BannerView

## Bannière de guilde dessinée à partir de ses données :
## - kind "pattern" : motif + palette + emblème optionnel (illustration du projet)
## - kind "custom" : image importée par le joueur (chemin user://)

const PATTERN_NAMES: Array = ["Uni", "Bandes", "Croix", "Écartelé", "Chevron", "Soleil"]
const PALETTE_NAMES: Array = ["Rouge & or", "Bleu & argent", "Vert & blanc", "Violet & noir", "Noir & rouge"]
const PALETTES: Array = [
	[Color(0.55, 0.08, 0.10), Color(0.95, 0.78, 0.30)],
	[Color(0.10, 0.25, 0.55), Color(0.82, 0.85, 0.92)],
	[Color(0.12, 0.45, 0.22), Color(0.96, 0.96, 0.92)],
	[Color(0.35, 0.12, 0.48), Color(0.10, 0.08, 0.12)],
	[Color(0.08, 0.07, 0.07), Color(0.70, 0.12, 0.12)],
]
const BORDER_COLOR := Color(0.75, 0.60, 0.30, 1.0)

var _data: Dictionary = {}
var _texture: Texture2D = null
var _emblem: Texture2D = null


func set_banner(data: Dictionary) -> void:
	_data = data.duplicate(true)
	_texture = null
	_emblem = null
	if str(_data.get("kind", "pattern")) == "custom":
		var path: String = str(_data.get("path", ""))
		if not path.is_empty() and FileAccess.file_exists(path):
			var img: Image = Image.load_from_file(path)
			if img != null:
				_texture = ImageTexture.create_from_image(img)
	else:
		var emblem_path: String = str(_data.get("emblem", ""))
		if not emblem_path.is_empty() and ResourceLoader.exists(emblem_path):
			_emblem = load(emblem_path) as Texture2D
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if _texture != null:
		draw_texture_rect(_texture, rect, false)
		draw_rect(rect, BORDER_COLOR, false, 2.0)
		return

	var pattern: int = clampi(int(_data.get("pattern", 0)), 0, PATTERN_NAMES.size() - 1)
	var palette: int = clampi(int(_data.get("palette", 0)), 0, PALETTES.size() - 1)
	var c1: Color = PALETTES[palette][0]
	var c2: Color = PALETTES[palette][1]
	draw_rect(rect, c1)
	match pattern:
		1:
			for i: int in range(4):
				if i % 2 == 1:
					draw_rect(Rect2(0.0, size.y * float(i) / 4.0, size.x, size.y / 4.0), c2)
		2:
			draw_rect(Rect2(size.x * 0.4, 0.0, size.x * 0.2, size.y), c2)
			draw_rect(Rect2(0.0, size.y * 0.4, size.x, size.y * 0.2), c2)
		3:
			draw_rect(Rect2(size.x * 0.5, 0.0, size.x * 0.5, size.y * 0.5), c2)
			draw_rect(Rect2(0.0, size.y * 0.5, size.x * 0.5, size.y * 0.5), c2)
		4:
			var points := PackedVector2Array([
				Vector2(0.0, size.y * 0.70),
				Vector2(size.x * 0.5, size.y * 0.15),
				Vector2(size.x, size.y * 0.70),
				Vector2(size.x, size.y),
				Vector2(size.x * 0.5, size.y * 0.45),
				Vector2(0.0, size.y),
			])
			draw_colored_polygon(points, c2)
		5:
			draw_circle(size * 0.5, minf(size.x, size.y) * 0.32, c2)

	if _emblem != null:
		var box := Rect2(size * 0.2, size * 0.6)
		var tw: float = float(_emblem.get_width())
		var th: float = float(_emblem.get_height())
		var scale_factor: float = minf(box.size.x / tw, box.size.y / th)
		var draw_size := Vector2(tw, th) * scale_factor
		var pos: Vector2 = box.position + (box.size - draw_size) * 0.5
		draw_texture_rect(_emblem, Rect2(pos, draw_size), false)

	draw_rect(rect, BORDER_COLOR, false, 2.0)
