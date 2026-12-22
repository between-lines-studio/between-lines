@tool
class_name CoworkerComposer
extends RefCounted

## Turns a CoworkerLook into flat cutout meshes: it joins the SVG parts one bone at a time,
## swaps the colour tokens, and draws the result to a cropped texture. Recolouring the SVG
## text keeps the ink outline, kraft edge and eye whites exactly as drawn.

const CANVAS_SIZE := Vector2i(192, 256)
## The canvas point that lies on the floor between the feet: the rig's origin.
const CANVAS_ORIGIN := Vector2(96.0, 249.0)
const METRES_PER_UNIT := 0.00515625
const PIXELS_PER_UNIT := 4

## Back to front. Each bone lists its parts in this order.
const DRAW_ORDER: Array[String] = [
	"shirt", "trousers", "shoes", "base", "face", "hair", "accessory"
]
const LAYER_TAGS: Dictionary[String, String] = {
	"backing":
	(
		'<g transform="translate(5 4)" stroke="#4A2A14" stroke-width="5" '
		+ 'stroke-linecap="round" stroke-linejoin="round" fill="#B98A52">'
	),
	"art": '<g stroke="#4A2A14" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">',
}

const SHADE := 0.15
const LIGHT := 0.18
## Token colours in the part files, by colour channel and variant ("" is the plain colour).
const TOKENS: Dictionary[String, Dictionary] = {
	"skin": {"": "E8B48E"},
	"hair": {"": "6B4226", "light": "8A5A34"},
	"eye": {"": "7A5230"},
	"shirt": {"": "1F8C8A", "shade": "17696A", "light": "4FB0AB"},
	"trousers": {"": "5A6478", "shade": "454D5E"},
	"shoes": {"": "4A3A32", "light": "6A5548"},
	"accent": {"": "C8463C", "shade": "9E352E"},
}

## Finished meshes by their SVG text, so equal pieces are drawn once and an edited SVG is never
## mistaken for its old self. Weak references let unused textures go.
static var _meshes: Dictionary[String, WeakRef] = {}


## Returns "<view>/<layer>/<bone>" -> Mesh for every piece that has something to show. The
## meshes lie in the rig's rest pose, facing +Z, with the origin between the feet.
static func compose(catalogue: CoworkerCatalogue, look: CoworkerLook) -> Dictionary[String, Mesh]:
	var swaps := colour_swaps(catalogue, look)
	var pieces: Dictionary[String, Mesh] = {}
	for view: String in ["front", "back"]:
		var drawings := join_parts(_read_parts(catalogue, look, view))
		for piece: String in drawings:
			var mesh := _mesh_for(_styled(piece, recolour(drawings[piece], swaps)))
			if mesh != null:
				pieces["%s/%s" % [view, piece]] = mesh
	return pieces


## Returns token hex -> chosen hex, both as six uppercase digits.
static func colour_swaps(
	catalogue: CoworkerCatalogue, look: CoworkerLook
) -> Dictionary[String, String]:
	var swaps: Dictionary[String, String] = {}
	for channel: String in TOKENS:
		var colours := catalogue.colours_for(channel)
		var chosen: String = look.picks.get(channel + CoworkerLook.COLOUR_SUFFIX, "")
		if not colours.has(chosen):
			continue
		var colour := colours[chosen]
		for variant: String in TOKENS[channel]:
			var token: String = TOKENS[channel][variant]
			match variant:
				"shade":
					swaps[token] = colour.darkened(SHADE).to_html(false).to_upper()
				"light":
					swaps[token] = colour.lightened(LIGHT).to_html(false).to_upper()
				_:
					swaps[token] = colour.to_html(false).to_upper()
	return swaps


## Swaps every token in one pass. Replacing them one by one could swap a colour twice, as
## some palette colours are also the token of another channel.
static func recolour(svg: String, swaps: Dictionary[String, String]) -> String:
	var pieces := svg.split("#")
	for i: int in range(1, pieces.size()):
		var token := pieces[i].left(6).to_upper()
		if swaps.has(token):
			pieces[i] = swaps[token] + pieces[i].substr(6)
	return "#".join(pieces)


## Joins the bone groups of several part files. Returns "<layer>/<bone>" -> SVG fragment.
static func join_parts(part_svgs: Array[PackedByteArray]) -> Dictionary[String, String]:
	var joined: Dictionary[String, String] = {}
	for part_svg: PackedByteArray in part_svgs:
		var groups := extract_groups(part_svg)
		for piece: String in groups:
			joined[piece] = (joined.get(piece, "") as String) + groups[piece]
	return joined


## Finds the bone groups in one part file: the <g id="bone"> elements directly inside the
## "backing" and "art" groups. Anything else in the file is ignored.
static func extract_groups(svg: PackedByteArray) -> Dictionary[String, String]:
	var groups: Dictionary[String, String] = {}
	var parser := XMLParser.new()
	if svg.is_empty() or parser.open_buffer(svg) != OK:
		return groups
	var depth := 0
	var layer := ""
	var bone := ""
	var bone_start := 0
	while parser.read() == OK:
		match parser.get_node_type():
			XMLParser.NODE_ELEMENT:
				if parser.is_empty():
					continue
				var id := parser.get_named_attribute_value_safe("id")
				if depth == 1:
					layer = id if LAYER_TAGS.has(id) else ""
				elif depth == 2 and layer != "" and parser.get_node_name() == "g":
					bone = id
					bone_start = parser.get_node_offset()
				depth += 1
			XMLParser.NODE_ELEMENT_END:
				depth -= 1
				if depth == 2 and bone != "":
					var inside := svg.slice(bone_start, parser.get_node_offset())
					groups["%s/%s" % [layer, bone]] = inside.get_string_from_utf8() + "</g>"
					bone = ""
	return groups


static func _read_parts(
	catalogue: CoworkerCatalogue, look: CoworkerLook, view: String
) -> Array[PackedByteArray]:
	var worn := look.styles(catalogue)
	var svgs: Array[PackedByteArray] = []
	for slot: String in DRAW_ORDER:
		for style: CoworkerStyle in catalogue.styles_in(slot):
			if not worn.has(style):
				continue
			var path := catalogue.part_path(style, view)
			if FileAccess.file_exists(path):
				svgs.append(FileAccess.get_file_as_bytes(path))
			elif view == "front":
				push_error("Coworker part is missing: %s" % path)
	return svgs


## Puts a fragment back inside its layer, which sets the line width and colours.
static func _styled(piece: String, fragment: String) -> String:
	return LAYER_TAGS[piece.get_slice("/", 0)] + fragment + "</g>"


static func _mesh_for(drawing: String) -> Mesh:
	if _meshes.has(drawing):
		var known := _meshes[drawing].get_ref() as Mesh
		if known != null:
			return known
	var mesh := _draw(drawing)
	if mesh != null:
		_forget_unused_meshes()
		_meshes[drawing] = weakref(mesh)
	return mesh


static func _forget_unused_meshes() -> void:
	for drawing: String in _meshes.keys():
		if _meshes[drawing].get_ref() == null:
			_meshes.erase(drawing)


static func _draw(drawing: String) -> Mesh:
	# Drawing the whole canvas at full size would be mostly empty and slow, so a small draft
	# finds the part to draw. The extra unit keeps the border transparent.
	var draft := _rasterise(drawing, Rect2i(Vector2i.ZERO, CANVAS_SIZE), 1)
	var area := draft.get_used_rect().grow(1)
	if draft.is_invisible():
		return null
	var image := _rasterise(drawing, area, PIXELS_PER_UNIT)
	image.generate_mipmaps()

	# The same settings as the imported character models.
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.alpha_scissor_threshold = 0.5
	material.texture_repeat = false

	var centre := Rect2(area).get_center() - CANVAS_ORIGIN
	var quad := QuadMesh.new()
	quad.size = Vector2(area.size) * METRES_PER_UNIT
	quad.center_offset = Vector3(centre.x, -centre.y, 0.0) * METRES_PER_UNIT
	quad.material = material
	return quad


static func _rasterise(drawing: String, area: Rect2i, pixels_per_unit: int) -> Image:
	var size := area.size
	var document := (
		'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%d %d %d %d">'
		% [size.x, size.y, area.position.x, area.position.y, size.x, size.y]
	)
	var image := Image.new()
	if image.load_svg_from_string(document + drawing + "</svg>", pixels_per_unit) != OK:
		push_error("A coworker drawing is not valid SVG: %s" % drawing.left(200))
		return Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	return image
