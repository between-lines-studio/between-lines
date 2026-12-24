extends SceneTree

## Exports the office modular library's collections to GLB files by running
## Blender in the background, so every module uses the same glTF settings.
##
## Usage:
##   godot --headless --path . --script res://tools/export_office_modular_library.gd -- [options]
##
## Options:
##   --blender <path>     Blender executable (default: BLENDER env var, then PATH)
##   --modules <a> <b>    module names to export (default: all)
##   --out <dir>          output folder (default: the office modules folder)
##
## Module names come from the collections under OfficeModularLibrary:
##   Shared_<Name>          -> <name>.glb                    (Shared_WallsB1 -> walls_b1)
##   Decor_<Name>           -> decor/decor_<name>.glb        (module decor_<name>)
##   Shared_WindowBackdrop  -> window_backdrop_model.glb     (module window_backdrop),
##                             written to the backgrounds folder unless --out is given
##
## Exit codes: 0 done, 1 bad arguments or Blender missing, 2 unknown module or
## export error reported by Blender, other values come from Blender itself.

const OFFICE_DIR := "res://features/world/assets/environments/office"
const LIBRARY := OFFICE_DIR + "/source/office_modular_library.blend"
const MODULES_DIR := OFFICE_DIR + "/modules"
const BACKDROP_DIR := "res://features/world/assets/environments/backgrounds"

## Runs inside Blender. Kept free of double quotes and backslashes so it passes
## through the command line unchanged.
const EXPORT_SNIPPET := """
import bpy, os, sys
argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
out_dir = ''
backdrop_dir = ''
wanted = []
mode = ''
for a in argv:
    if a in ('--out', '--backdrop-out', '--modules'):
        mode = a
        continue
    if mode == '--out':
        out_dir = a
    elif mode == '--backdrop-out':
        backdrop_dir = a
    elif mode == '--modules':
        wanted.append(a)

def snake(name):
    s = ''
    for i, c in enumerate(name):
        if c.isupper() and i > 0 and (name[i - 1].islower() or name[i - 1].isdigit()):
            s += '_'
        s += c.lower()
    return s

root = bpy.data.collections.get('OfficeModularLibrary')
if root is None:
    print('EXPORT_ERROR: no OfficeModularLibrary collection in the library')
    sys.exit(2)
targets = {}
for col in root.children:
    n = col.name
    if n == 'Shared_WindowBackdrop':
        targets['window_backdrop'] = (col, os.path.join(backdrop_dir, 'window_backdrop_model.glb'))
    elif n.startswith('Shared_'):
        key = snake(n[len('Shared_'):])
        targets[key] = (col, os.path.join(out_dir, key + '.glb'))
    elif n.startswith('Decor_'):
        key = 'decor_' + snake(n[len('Decor_'):])
        targets[key] = (col, os.path.join(out_dir, 'decor', key + '.glb'))

unknown = [m for m in wanted if m not in targets]
if unknown:
    print('EXPORT_ERROR: unknown module(s): ' + ' '.join(unknown))
    print('EXPORT_KNOWN: ' + ' '.join(sorted(targets)))
    sys.exit(2)

for key in (wanted or sorted(targets)):
    col, path = targets[key]
    os.makedirs(os.path.dirname(path), exist_ok=True)
    animated = any(o.animation_data and o.animation_data.action for o in col.all_objects)
    try:
        bpy.ops.export_scene.gltf(
            filepath=path,
            collection=col.name,
            collection_center_mode='WORLD_ORIGIN',
            export_format='GLB',
            export_image_format='AUTO',
            export_yup=True,
            export_apply=True,
            export_materials='EXPORT',
            export_texcoords=True,
            export_normals=True,
            export_animations=animated,
            export_cameras=False,
            export_lights=False,
            export_extras=False,
        )
    except Exception as e:
        print('EXPORT_ERROR: ' + key + ': ' + str(e))
        sys.exit(2)
    print('EXPORTED ' + key + ' -> ' + path)
"""


func _init() -> void:
	quit(_run())


func _run() -> int:
	var blender := ""
	var out_dir := ""
	var modules: PackedStringArray = []
	var mode := ""
	for arg in OS.get_cmdline_user_args():
		if arg in ["--blender", "--modules", "--out"]:
			mode = arg
			continue
		match mode:
			"--blender":
				blender = arg
				mode = ""
			"--out":
				out_dir = arg
				mode = ""
			"--modules":
				modules.append(arg)
			_:
				push_error("export_office_modular_library: unexpected argument '%s'" % arg)
				return 1

	blender = _find_blender(blender)
	if blender.is_empty():
		push_error(
			(
				"export_office_modular_library: Blender not found."
				+ " Pass --blender <path>, set BLENDER, or put blender on PATH."
			)
		)
		return 1

	var library := ProjectSettings.globalize_path(LIBRARY)
	if not FileAccess.file_exists(library):
		push_error("export_office_modular_library: library not found: %s" % library)
		return 1

	var backdrop_dir := ProjectSettings.globalize_path(BACKDROP_DIR)
	if out_dir.is_empty():
		out_dir = ProjectSettings.globalize_path(MODULES_DIR)
	else:
		out_dir = ProjectSettings.globalize_path(out_dir)
		backdrop_dir = out_dir

	var args: PackedStringArray = [
		"--background",
		library,
		"--python-exit-code",
		"2",
		"--python-expr",
		EXPORT_SNIPPET,
		"--",
		"--out",
		out_dir,
		"--backdrop-out",
		backdrop_dir,
	]
	if not modules.is_empty():
		args.append("--modules")
		args.append_array(modules)

	print("Blender: ", blender)
	var output: Array = []
	var code := OS.execute(blender, args, output, true)
	var text := "\n".join(PackedStringArray(output))
	for line in text.split("\n"):
		if line.begins_with("EXPORTED ") or line.begins_with("EXPORT_"):
			print(line.strip_edges())
	if code != 0:
		push_error("export_office_modular_library: Blender failed with exit code %d" % code)
		if not text.contains("EXPORT_ERROR"):
			print(text)
		return code if code > 0 else 1
	return 0


func _find_blender(explicit: String) -> String:
	if not explicit.is_empty():
		return explicit if FileAccess.file_exists(explicit) else ""
	var from_env := OS.get_environment("BLENDER")
	if not from_env.is_empty() and FileAccess.file_exists(from_env):
		return from_env
	var names: PackedStringArray = ["blender"]
	if OS.get_name() == "Windows":
		names = ["blender.exe"]
	var separator := ";" if OS.get_name() == "Windows" else ":"
	for folder in OS.get_environment("PATH").split(separator, false):
		for exe_name in names:
			var candidate := folder.path_join(exe_name)
			if FileAccess.file_exists(candidate):
				return candidate
	return ""
