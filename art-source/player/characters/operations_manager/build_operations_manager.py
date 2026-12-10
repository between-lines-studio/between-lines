"""Build the BETWEEN LINES Operations Manager (player) paper-doll puppet.

Run inside Blender (Scripting tab > Open > Run, or exec over MCP). Safe to re-run:
it rebuilds the puppet from the piece PNGs in ./pieces, saves the .blend
next to this script and exports the .glb into the player feature.

Puppet: head, body, badge, two arms and two legs as flat cardboard cards
(art + kraft backing, front and back), all skinned to one small rig.
Animations (stepped, held on 3s for a stop-motion feel at 24 fps):
  walk - 8 poses x 3 frames = 1.0 s loop
  idle - 2 poses x 24 frames = 2.0 s loop, nearly still
Side naming follows the character's own left/right.
"""
import json
import math
import os

import bmesh
import bpy

ROOT = r"D:\GitHub\between-lines"
SRC = os.path.join(ROOT, "art-source", "player", "characters", "operations_manager")
PIECES = os.path.join(SRC, "pieces")
BLEND = os.path.join(SRC, "operations_manager.blend")
GLB = os.path.join(ROOT, "features", "player", "assets", "characters", "player", "operations_manager.glb")

S = 1.32 / 256.0   # metres per canvas px: the 192x256 canvas is 1.32 m tall
BASE = 249         # feet baseline (canvas px)
AXIS = 96          # body centre line (canvas px)
LAYER_STEP = 0.0006
FPS, HOLD = 24, 3

# bone: (joint in front-view canvas px, parent)
JOINTS = {
    "root": ((96, 249), None),
    "body": ((96, 178), "root"),
    "head": ((96, 114), "body"),
    "arm_r": ((66, 120), "body"),
    "arm_l": ((126, 120), "body"),
    "leg_r": ((89, 180), "root"),
    "leg_l": ((116, 180), "root"),
}
# draw order, deepest first; every backing sits behind every art piece
LAYERS = [("backing", p) for p in ("leg_r", "leg_l", "body", "arm_r", "arm_l", "head")] + \
         [("art", p) for p in ("leg_r", "leg_l", "body", "arm_r", "arm_l", "badge", "head")]
BONE_OF = {"badge": "body"}


def wx(px, side):
    return (px - AXIS) * S if side == "front" else (AXIS - px) * S


def wz(py):
    return (BASE - py) * S


def ctx_override(obj):
    win = bpy.context.window_manager.windows[0]
    return bpy.context.temp_override(window=win, active_object=obj, object=obj,
                                     selected_objects=[obj], view_layer=bpy.context.view_layer)


def piece_material(name, path):
    old = bpy.data.materials.get(name)
    if old:
        bpy.data.materials.remove(old)
    img = bpy.data.images.get(os.path.basename(path))
    if img:
        img.filepath = path
        img.reload()
    else:
        img = bpy.data.images.load(path)
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    out.location = (500, 0)
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.location = (200, 0)
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.location = (-300, 0)
    tex.image = img
    tex.extension = "CLIP"
    cut = nt.nodes.new("ShaderNodeMath")
    cut.location = (-20, -220)
    cut.operation = "GREATER_THAN"
    cut.inputs[1].default_value = 0.5
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(tex.outputs["Alpha"], cut.inputs[0])
    nt.links.new(cut.outputs[0], bsdf.inputs["Alpha"])
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    bsdf.inputs["Roughness"].default_value = 1.0
    for key in ("Specular IOR Level", "Specular"):
        if key in bsdf.inputs:
            bsdf.inputs[key].default_value = 0.0
    m.use_backface_culling = True
    try:
        m.surface_render_method = "DITHERED"
    except AttributeError:
        pass
    return m


def shadow_material(path):
    name = "mat_operations_manager_contact_shadow"
    old = bpy.data.materials.get(name)
    if old:
        bpy.data.materials.remove(old)
    img = bpy.data.images.get(os.path.basename(path)) or bpy.data.images.load(path)
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(tex.outputs["Alpha"], bsdf.inputs["Alpha"])
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    bsdf.inputs["Roughness"].default_value = 1.0
    try:
        m.surface_render_method = "BLENDED"
    except AttributeError:
        pass
    return m


def clean_previous(scene):
    for name in ("operations_manager", "operations_manager_cutout", "operations_manager_contact_shadow"):
        ob = bpy.data.objects.get(name)
        if ob:
            data = ob.data
            bpy.data.objects.remove(ob)
            if data is not None and data.users == 0:
                if isinstance(data, bpy.types.Mesh):
                    bpy.data.meshes.remove(data)
                elif isinstance(data, bpy.types.Armature):
                    bpy.data.armatures.remove(data)
    for act in ("operations_manager_walk", "operations_manager_idle"):
        a = bpy.data.actions.get(act)
        if a:
            bpy.data.actions.remove(a)


def build():
    scene = bpy.data.scenes.get("operations_manager") or bpy.data.scenes.new("operations_manager")
    bpy.context.window.scene = scene
    scene.render.fps = FPS
    scene.unit_settings.system = "METRIC"
    clean_previous(scene)
    coll = bpy.data.collections.get("operations_manager") or bpy.data.collections.new("operations_manager")
    if coll.name not in scene.collection.children:
        scene.collection.children.link(coll)

    # ---- rig: every bone points along +Y with zero roll, so its local axes equal world axes
    arm = bpy.data.armatures.new("operations_manager_rig")
    rig = bpy.data.objects.new("operations_manager", arm)
    coll.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    with ctx_override(rig):
        bpy.ops.object.mode_set(mode="EDIT")
    for name, ((px, py), parent) in JOINTS.items():
        eb = arm.edit_bones.new(name)
        x, z = wx(px, "front"), wz(py)
        eb.head = (x, 0.0, z)
        eb.tail = (x, 0.08, z)
        eb.roll = 0.0
        if parent:
            eb.parent = arm.edit_bones[parent]
    with ctx_override(rig):
        bpy.ops.object.mode_set(mode="OBJECT")

    # ---- cards
    place = json.load(open(os.path.join(PIECES, "parts.json"), encoding="utf-8"))
    me = bpy.data.meshes.new("operations_manager_cutout")
    cut = bpy.data.objects.new("operations_manager_cutout", me)
    coll.objects.link(cut)
    groups = {b: cut.vertex_groups.new(name=b).index for b in JOINTS}
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    dl = bm.verts.layers.deform.verify()
    mats = []
    for side, sign in (("front", -1.0), ("back", 1.0)):
        for i, (layer, part) in enumerate(LAYERS):
            key = f"om_{part}_{layer}_{side}"
            if key not in place:
                continue  # badge has no back or backing
            p = place[key]
            y = sign * (0.001 + i * LAYER_STEP)
            xa, xb = wx(p["x"], side), wx(p["x"] + p["w"], side)
            z0, z1 = wz(p["y"] + p["h"]), wz(p["y"])
            # image left edge -> xa, right edge -> xb; bottom -> z0, top -> z1
            corners = [((xa, z0), (0, 0)), ((xb, z0), (1, 0)), ((xb, z1), (1, 1)), ((xa, z1), (0, 1))]
            verts = [bm.verts.new((c[0], y, c[1])) for c, _ in corners]
            g = groups[BONE_OF.get(part, part)]
            for v in verts:
                v[dl][g] = 1.0
            face = bm.faces.new(verts)
            face.normal_update()
            if (face.normal.y > 0) != (sign > 0):
                face.normal_flip()
            for loop in face.loops:
                idx = verts.index(loop.vert)
                loop[uv].uv = corners[idx][1]
            mats.append(piece_material(f"mat_{key}", os.path.join(PIECES, key + ".png")))
            face.material_index = len(mats) - 1
    bm.to_mesh(me)
    bm.free()
    for m in mats:  # append only: clearing slots would reset every face to slot 0
        me.materials.append(m)
    cut.parent = rig
    mod = cut.modifiers.new("Armature", "ARMATURE")
    mod.object = rig

    # ---- contact shadow, stays on the floor (parented to the rig object, not a bone)
    sme = bpy.data.meshes.new("operations_manager_contact_shadow")
    sbm = bmesh.new()
    suv = sbm.loops.layers.uv.new("UVMap")
    w, d, z = 0.62, 0.30, 0.004
    sv = [sbm.verts.new(c) for c in ((-w / 2, -d / 2, z), (w / 2, -d / 2, z), (w / 2, d / 2, z), (-w / 2, d / 2, z))]
    sf = sbm.faces.new(sv)
    for loop, c in zip(sf.loops, ((0, 0), (1, 0), (1, 1), (0, 1))):
        loop[suv].uv = c
    sbm.to_mesh(sme)
    sbm.free()
    sme.materials.append(shadow_material(os.path.join(SRC, "operations_manager_contact_shadow.png")))
    shadow = bpy.data.objects.new("operations_manager_contact_shadow", sme)
    coll.objects.link(shadow)
    shadow.parent = rig
    return scene, rig, cut, shadow


def walk_pose(i):
    """Pose i of 8. 0 and 4 are contacts, 2 lifts the right leg, 6 lifts the left."""
    ph = i * math.pi / 4.0
    s = math.sin(ph)
    bob = 0.012 * abs(s)                      # small rise on the passing poses
    lift_r = 0.060 if s > 0.5 else (0.025 if s > 0.1 else 0.0)
    lift_l = 0.060 if s < -0.5 else (0.025 if s < -0.1 else 0.0)
    return {
        "root": (0.0, bob),
        "body": (4.0 * s, 0.0),                  # lean over the planted leg
        "head": (-2.0 * s, 0.0),                 # small counter-tilt keeps the face steady
        "leg_r": (8.0 * max(0.0, s), lift_r - bob),  # planted leg cancels the bob
        "leg_l": (-8.0 * max(0.0, -s), lift_l - bob),
        "arm_r": (16.0 * max(0.0, -s), 0.0),     # arms swing out opposite the lifted leg
        "arm_l": (-16.0 * max(0.0, s), 0.0),
    }


def idle_pose(i):
    return {"root": (0.0, 0.004 * i), "body": (0.0, 0.0), "head": (0.8 * i, 0.0),
            "leg_r": (0.0, -0.004 * i), "leg_l": (0.0, -0.004 * i), "arm_r": (0.0, 0.0), "arm_l": (0.0, 0.0)}


def action_fcurves(act):
    """All F-curves of an action, for both layered (Blender 4.4+) and legacy actions."""
    layers = getattr(act, "layers", None)
    if layers:
        for layer in layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    yield from bag.fcurves
    else:
        yield from act.fcurves


def key_action(rig, name, poses, hold):
    ad = rig.animation_data or rig.animation_data_create()
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    ad.action = act
    prefs = bpy.context.preferences.edit
    old_interp = prefs.keyframe_new_interpolation_type
    prefs.keyframe_new_interpolation_type = "CONSTANT"
    try:
        frames = [1 + k * hold for k in range(len(poses))] + [1 + len(poses) * hold]
        for k, frame in enumerate(frames):
            pose = poses[k % len(poses)]   # final key repeats pose 0 so the loop closes
            for bone, (rot_deg, loc_z) in pose.items():
                pb = rig.pose.bones[bone]
                pb.rotation_mode = "XYZ"
                pb.rotation_euler = (0.0, math.radians(rot_deg), 0.0)
                pb.location = (0.0, 0.0, loc_z)
                pb.keyframe_insert("rotation_euler", frame=frame)
                pb.keyframe_insert("location", frame=frame)
    finally:
        prefs.keyframe_new_interpolation_type = old_interp
    # The preference above is not always honoured by scripted keying, so set
    # every key to CONSTANT explicitly: poses must hold, then snap (stop motion).
    for fc in action_fcurves(act):
        for kp in fc.keyframe_points:
            kp.interpolation = "CONSTANT"
    track = ad.nla_tracks.new()
    track.name = name
    track.strips.new(name, 1, act)
    ad.action = None
    return act, frames[-1]


def animate(rig):
    walk, walk_end = key_action(rig, "operations_manager_walk", [walk_pose(i) for i in range(8)], HOLD)
    idle, idle_end = key_action(rig, "operations_manager_idle", [idle_pose(0), idle_pose(1)], 24)
    for pb in rig.pose.bones:   # leave the rest pose neutral
        pb.rotation_euler = (0, 0, 0)
        pb.location = (0, 0, 0)
    return {"walk_end": walk_end, "idle_end": idle_end}


def export(scene, objs):
    vl = scene.view_layers[0]
    for o in scene.objects:
        o.select_set(o in objs, view_layer=vl)
    vl.objects.active = objs[0]
    win = bpy.context.window_manager.windows[0]
    with bpy.context.temp_override(window=win, scene=scene, view_layer=vl):
        bpy.ops.export_scene.gltf(
            filepath=GLB, export_format="GLB", use_selection=True, export_yup=True, export_apply=False,
            export_cameras=False, export_lights=False, export_materials="EXPORT", export_image_format="AUTO",
            export_animations=True, export_animation_mode="ACTIONS", export_force_sampling=False,
            export_skins=True, export_extras=False)


def save():
    # Point every texture at its real file with an absolute path; Blender turns
    # them into paths relative to the .blend while saving (relative_remap).
    # Making them relative by hand before the first save resolves against the
    # Temp folder and breaks the links.
    for img in bpy.data.images:
        for folder in (PIECES, SRC):
            candidate = os.path.join(folder, img.name)
            if os.path.exists(candidate):
                img.filepath = candidate
                break
    win = bpy.context.window_manager.windows[0]
    with bpy.context.temp_override(window=win):
        bpy.ops.wm.save_as_mainfile(filepath=BLEND, check_existing=False, relative_remap=True)


def run(do_export=True):
    scene, rig, cut, shadow = build()
    info = animate(rig)
    save()
    if do_export:
        export(scene, [rig, cut, shadow])
        save()
    return info


if __name__ == "__main__":
    run()
