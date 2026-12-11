extends GutTest

const CATALOGUE := preload("res://features/world/resources/characters/coworker_catalogue.tres")
const PART := """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 192 256">
  <metadata><g id="head"><path d="M9 9"/></g></metadata>
  <g id="backing" stroke="#4A2A14"/>
  <g id="art" stroke="#4A2A14">
    <!-- <g id="body"> -->
    <g id="head"><path d="M1 1" fill="#E8B48E"/><g><path d="M2 2"/></g></g>
    <g id="arm_l"/>
  </g>
</svg>"""


func test_only_bone_groups_are_extracted() -> void:
	var groups := CoworkerComposer.extract_groups(PART.to_utf8_buffer())
	assert_eq(groups.keys(), ["art/head"])
	assert_eq(
		groups["art/head"],
		'<g id="head"><path d="M1 1" fill="#E8B48E"/><g><path d="M2 2"/></g></g>'
	)


func test_broken_or_empty_files_give_nothing() -> void:
	for text: String in ["", "not svg", '<svg><g id="art"><g id="head"><path']:
		assert_eq(CoworkerComposer.extract_groups(text.to_utf8_buffer()).size(), 0, text)


func test_parts_are_joined_in_order() -> void:
	var first := '<svg><g id="art"><g id="head"><path d="A"/></g></g></svg>'.to_utf8_buffer()
	var second := '<svg><g id="art"><g id="head"><path d="B"/></g></g></svg>'.to_utf8_buffer()
	var joined := CoworkerComposer.join_parts([first, second])
	assert_lt(joined["art/head"].find('"A"'), joined["art/head"].find('"B"'))


func test_tokens_become_the_chosen_colour_and_its_shades() -> void:
	var look := CoworkerLook.new()
	look.picks = {"shirt_colour": "Denim", "shoes_colour": "Black"}
	var swaps := CoworkerComposer.colour_swaps(CATALOGUE, look)
	var denim := Color("4F7CA8")
	assert_eq(swaps["1F8C8A"], "4F7CA8")
	assert_eq(swaps["17696A"], denim.darkened(0.15).to_html(false).to_upper())
	assert_eq(swaps["4FB0AB"], denim.lightened(0.18).to_html(false).to_upper())
	assert_eq(swaps["4A3A32"], "2B2A2E")
	assert_false(swaps.has("E8B48E"), "an open colour keeps its token")


func test_recolouring_leaves_other_colours_alone() -> void:
	var swaps: Dictionary[String, String] = {"E8B48E": "7A4A2E"}
	assert_eq(
		CoworkerComposer.recolour('fill="#E8B48E" stroke="#4A2A14" fill="#e8b48e"', swaps),
		'fill="#7A4A2E" stroke="#4A2A14" fill="#7A4A2E"'
	)


func test_a_new_colour_is_not_swapped_again() -> void:
	# A palette colour can equal another channel's token, like slate and red do.
	var swaps: Dictionary[String, String] = {"1F8C8A": "C8463C", "C8463C": "35507F"}
	assert_eq(CoworkerComposer.recolour("#1F8C8A #C8463C", swaps), "#C8463C #35507F")


func test_the_whole_catalogue_can_be_drawn() -> void:
	assert_eq(CATALOGUE.find_problems(), PackedStringArray())
	for style: CoworkerStyle in CATALOGUE.styles:
		for view: String in ["front", "back"]:
			var path := CATALOGUE.part_path(style, view)
			if not FileAccess.file_exists(path):
				assert_eq(view, "back", "only back files are optional")
				continue
			var svg := FileAccess.get_file_as_bytes(path)
			assert_gt(CoworkerComposer.extract_groups(svg).size(), 0, path)


func test_a_full_look_has_every_bone() -> void:
	var request := CoworkerLook.new()
	request.picks = {"shirt": "button_up", "accessory_1": "tie"}
	var look := CoworkerPicker.cast(CATALOGUE, [request], [])[0]
	var pieces := CoworkerComposer.compose(CATALOGUE, look)
	for view: String in ["front", "back"]:
		for bone: String in ["head", "body", "arm_r", "arm_l", "leg_r", "leg_l"]:
			assert_true(pieces.has("%s/backing/%s" % [view, bone]))
			assert_true(pieces.has("%s/art/%s" % [view, bone]))
	assert_true(pieces.has("front/art/chest"))
	assert_false(pieces.has("back/art/chest"))


func test_equal_pieces_share_one_mesh() -> void:
	var look := CoworkerPicker.cast(CATALOGUE, [CoworkerLook.new()], [])[0]
	var first := CoworkerComposer.compose(CATALOGUE, look)
	var second := CoworkerComposer.compose(CATALOGUE, look)
	assert_eq(first["front/art/head"], second["front/art/head"])
