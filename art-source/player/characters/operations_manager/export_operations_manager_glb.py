"""Export operations_manager.blend to the player .glb in a background Blender.

Usage (from the repo root):
  blender -b art-source/player/characters/operations_manager/operations_manager.blend \
          --python art-source/player/characters/operations_manager/export_operations_manager_glb.py

Writes features/player/assets/characters/player/operations_manager.glb and a
small JSON check report next to this script.
"""
import json
import os
import struct
import sys

import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
GLB = os.path.join(ROOT, "features", "player", "assets", "characters", "player", "operations_manager.glb")
REPORT = os.path.join(HERE, "export_report.json")
NAMES = ("operations_manager", "operations_manager_cutout", "operations_manager_contact_shadow")

# "--" args: "sampled" bakes every frame instead of keeping stepped keys;
# "mode=NLA_TRACKS|ACTIONS|ACTIVE_ACTIONS" picks how animations are gathered;
# "keep_preview" keeps the preview scene (it is dropped by default: Blender 5.3
# crashed in depsgraph evaluation while exporting with it present).
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sampled = "sampled" in ARGS
MODE = next((a.split("=", 1)[1] for a in ARGS if a.startswith("mode=")), "NLA_TRACKS")
if "keep_preview" not in ARGS:
    for sc in [sc for sc in bpy.data.scenes if sc.name != "operations_manager"]:
        bpy.data.scenes.remove(sc)

missing = [img.name for img in bpy.data.images
           if img.source == "FILE" and not os.path.exists(bpy.path.abspath(img.filepath))]
if missing:
    raise SystemExit("missing textures, not exporting: " + ", ".join(missing))

scene = bpy.data.scenes["operations_manager"]
vl = scene.view_layers[0]
for ob in scene.objects:
    ob.select_set(ob.name in NAMES, view_layer=vl)
vl.objects.active = bpy.data.objects["operations_manager"]

with bpy.context.temp_override(scene=scene, view_layer=vl):
    bpy.ops.export_scene.gltf(
        filepath=GLB, export_format="GLB", use_selection=True, export_yup=True, export_apply=False,
        export_cameras=False, export_lights=False, export_materials="EXPORT", export_image_format="AUTO",
        export_animations=True, export_animation_mode=MODE, export_force_sampling=sampled,
        export_skins=True, export_extras=False, export_anim_slide_to_zero=True)



def force_step(path):
    """Mark every animation sampler STEP. Blender bakes armature channels to one
    sample per frame with LINEAR blending; the poses are held, so STEP gives the
    same poses with a hard snap between them (true stop-motion timing)."""
    raw = open(path, "rb").read()
    jlen = struct.unpack("<I", raw[12:16])[0]
    doc = json.loads(raw[20:20 + jlen])
    rest = raw[20 + jlen:]                       # BIN chunk, untouched
    for anim in doc.get("animations", []):
        for smp in anim["samplers"]:
            smp["interpolation"] = "STEP"
    js = json.dumps(doc, separators=(",", ":")).encode("utf-8")
    js += b" " * ((4 - len(js) % 4) % 4)
    out = struct.pack("<II", len(js), 0x4E4F534A) + js + rest
    out = struct.pack("<4sII", b"glTF", 2, 12 + len(out)) + out
    open(path, "wb").write(out)


force_step(GLB)
data = open(GLB, "rb").read()
clen = struct.unpack("<I", data[12:16])[0]
j = json.loads(data[20:20 + clen])
anims = []
for a in j.get("animations", []):
    anims.append({
        "name": a["name"],
        "channels": len(a["channels"]),
        "interpolation": sorted({s["interpolation"] for s in a["samplers"]}),
        "start_s": round(min(j["accessors"][s["input"]]["min"][0] for s in a["samplers"]), 4),
        "length_s": round(max(j["accessors"][s["input"]]["max"][0] for s in a["samplers"]), 4),
        "keys": max(j["accessors"][s["input"]]["count"] for s in a["samplers"]),
    })
pos = [j["accessors"][p["attributes"]["POSITION"]] for m in j["meshes"] for p in m["primitives"]]
report = {
    "glb": GLB, "bytes": len(data), "sampled": sampled, "mode": MODE,
    "nodes": [n.get("name") for n in j["nodes"]],
    "joints": [j["nodes"][i]["name"] for i in j["skins"][0]["joints"]] if j.get("skins") else [],
    "animations": anims,
    "materials": len(j["materials"]),
    "alpha_modes": sorted({m.get("alphaMode", "OPAQUE") for m in j["materials"]}),
    "double_sided": sorted({m.get("doubleSided", False) for m in j["materials"]}),
    "images": len(j.get("images", [])),
    "cameras": len(j.get("cameras", [])),
    "lights": "KHR_lights_punctual" in j.get("extensionsUsed", []),
    "bounds_min_yup": [round(min(a["min"][i] for a in pos), 3) for i in range(3)],
    "bounds_max_yup": [round(max(a["max"][i] for a in pos), 3) for i in range(3)],
}
json.dump(report, open(REPORT, "w"), indent=1)
print("EXPORT_OK")
