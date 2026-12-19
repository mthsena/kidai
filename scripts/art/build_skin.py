import math
import os
import shutil
import sys
import zipfile

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.kdtree import KDTree

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RESOURCES_DIR = os.path.join(ROOT, "resources")
RAW_DIR = os.path.join(RESOURCES_DIR, "tripo", "characters")
SKIN_DIR = os.path.join(ROOT, "assets", "characters")
BLEND_DIR = os.path.join(RESOURCES_DIR, "blender", "characters")
MIXAMO_DIR = os.path.join(RESOURCES_DIR, "mixamo", "characters")

MAX_TRIANGLES = 40000
TEXTURE_SIZE = 2048
GAME_TEXTURE_SIZE = 1024
VOXEL_SIZE = 0.0035
MAX_INFLUENCES = 4
RUN_FLIGHT_FACTOR = 1.3
ANIMATIONS = ("idle", "walk", "run", "jump", "wave", "dance", "yes", "no")
IN_PLACE = ("walk", "run", "jump")
REFERENCE_SKINS = {"boy": "boy_00", "girl": "girl_00"}
BASE_DIR = os.path.join(ROOT, ".claude", "artifacts", "characters")
ROOT_BONE = "mixamorig:Hips"

SKINS = {
    "boy_00": {"height": 1.55},
    "boy_01": {"height": 1.5},
    "boy_02": {"height": 1.55},
    "boy_03": {"height": 1.55},
    "boy_04": {"height": 1.6},
    "girl_00": {"height": 1.5},
    "girl_01": {"height": 1.5},
    "girl_02": {"height": 1.55},
    "girl_03": {"height": 1.52},
    "girl_04": {"height": 1.58},
}


def skin_path(base, skin_id, suffix=""):
    sex, number = skin_id.split("_")
    path = os.path.join(base, sex, f"{number}{suffix}")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    return path


def log(event, **fields):
    details = " ".join(f"{key}={value}" for key, value in fields.items())
    print(f"build_skin {event} {details}", flush=True)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0


def triangle_count(obj):
    return sum(len(polygon.vertices) - 2 for polygon in obj.data.polygons)


def activate(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def base_color_image(material):
    nodes = material.node_tree.nodes
    shader = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    link = shader.inputs["Base Color"].links[0]
    return link.from_node.image


def load_raw(skin_id, spec):
    fbx = skin_path(RAW_DIR, skin_id, ".fbx")
    if os.path.exists(fbx):
        bpy.ops.import_scene.fbx(filepath=fbx)
    else:
        bpy.ops.import_scene.gltf(filepath=skin_path(RAW_DIR, skin_id, ".glb"))
    bpy.context.view_layer.update()
    meshes = [obj for obj in bpy.data.objects if obj.type == "MESH"]
    for obj in meshes:
        obj.data.transform(obj.matrix_world)
        obj.parent = None
        obj.matrix_world = Matrix.Identity(4)
    for obj in [obj for obj in bpy.data.objects if obj.type != "MESH"]:
        bpy.data.objects.remove(obj)
    activate(meshes[0])
    for obj in meshes:
        obj.select_set(True)
    bpy.ops.object.join()
    raw = bpy.context.view_layer.objects.active
    raw.name = f"RAW_{skin_id}"
    if "keep_x" in spec:
        low, high = spec["keep_x"]
        builder = bmesh.new()
        builder.from_mesh(raw.data)
        doomed = [vertex for vertex in builder.verts if not low <= vertex.co.x <= high]
        bmesh.ops.delete(builder, geom=doomed, context="VERTS")
        builder.to_mesh(raw.data)
        builder.free()
    orient(raw)
    normalize(raw, spec["height"])
    return raw


def orient(obj):
    low, high = bounds(obj)
    if high.y - low.y > high.x - low.x:
        obj.data.transform(Matrix.Rotation(math.radians(90.0), 4, "Z"))
    low, high = bounds(obj)
    center = (low + high) / 2.0
    feet = [vertex.co for vertex in obj.data.vertices if vertex.co.z < low.z + (high.z - low.z) * 0.03]
    if sum(point.y - center.y for point in feet) / len(feet) > 0.0:
        obj.data.transform(Matrix.Rotation(math.radians(180.0), 4, "Z"))
    obj.data.update()


def bounds(obj):
    xs = [vertex.co.x for vertex in obj.data.vertices]
    ys = [vertex.co.y for vertex in obj.data.vertices]
    zs = [vertex.co.z for vertex in obj.data.vertices]
    return Vector((min(xs), min(ys), min(zs))), Vector((max(xs), max(ys), max(zs)))


def normalize(obj, height):
    low, high = bounds(obj)
    scale = height / (high.z - low.z)
    center = Vector(((low.x + high.x) / 2.0, (low.y + high.y) / 2.0, low.z))
    obj.data.transform(Matrix.Scale(scale, 4) @ Matrix.Translation(-center))
    obj.data.update()


def setup_cycles():
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 4
    scene.render.bake.margin = 16


def emission_material(image):
    material = bpy.data.materials.new("bake_source")
    material.use_nodes = True
    nodes = material.node_tree.nodes
    nodes.clear()
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    emission = nodes.new("ShaderNodeEmission")
    output = nodes.new("ShaderNodeOutputMaterial")
    material.node_tree.links.new(texture.outputs["Color"], emission.inputs["Color"])
    material.node_tree.links.new(emission.outputs["Emission"], output.inputs["Surface"])
    return material


def skin_material(image):
    material = bpy.data.materials.new("skin")
    material.use_nodes = True
    nodes = material.node_tree.nodes
    shader = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    material.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    shader.inputs["Roughness"].default_value = 0.85
    shader.inputs["Metallic"].default_value = 0.0
    return material


def rebuild(raw, skin_id):
    source_image = base_color_image(raw.data.materials[0])
    low = raw.copy()
    low.data = raw.data.copy()
    bpy.context.scene.collection.objects.link(low)
    activate(low)
    remesh = low.modifiers.new("remesh", "REMESH")
    remesh.mode = "VOXEL"
    remesh.voxel_size = VOXEL_SIZE
    remesh.adaptivity = 0.0
    bpy.ops.object.modifier_apply(modifier=remesh.name)
    decimate = low.modifiers.new("decimate", "DECIMATE")
    decimate.ratio = MAX_TRIANGLES * 0.97 / triangle_count(low)
    bpy.ops.object.modifier_apply(modifier=decimate.name)
    low.data.materials.clear()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.003)
    bpy.ops.object.mode_set(mode="OBJECT")
    image = bpy.data.images.new(f"T_Skin_{skin_id}_BC", TEXTURE_SIZE, TEXTURE_SIZE)
    material = skin_material(image)
    low.data.materials.append(material)
    texture = next(node for node in material.node_tree.nodes if node.type == "TEX_IMAGE")
    material.node_tree.nodes.active = texture
    raw.data.materials.clear()
    raw.data.materials.append(emission_material(source_image))
    setup_cycles()
    bpy.ops.object.select_all(action="DESELECT")
    raw.select_set(True)
    low.select_set(True)
    bpy.context.view_layer.objects.active = low
    bpy.ops.object.bake(type="EMIT", use_selected_to_active=True, cage_extrusion=0.012, max_ray_distance=0.03, margin=16)
    image.pack()
    bpy.data.objects.remove(raw)
    log("rebuilt", skin=skin_id, triangles=triangle_count(low))
    return low


def prepare(raw, skin_id):
    if triangle_count(raw) > MAX_TRIANGLES:
        return rebuild(raw, skin_id)
    image = base_color_image(raw.data.materials[0])
    image.name = f"T_Skin_{skin_id}_BC"
    image.pack()
    raw.data.materials.clear()
    raw.data.materials.append(skin_material(image))
    return raw


def slice_vertices(points, z, band):
    return [point for point in points if abs(point.z - z) < band]


def centroid(points):
    total = Vector((0.0, 0.0, 0.0))
    for point in points:
        total += point
    return total / len(points)


def sample_points(body):
    builder = bmesh.new()
    builder.from_mesh(body.data)
    edges = list(builder.edges)
    average = sum(edge.calc_length() for edge in edges) / len(edges)
    cuts = min(6, int(average / 0.004))
    if cuts > 0:
        bmesh.ops.subdivide_edges(builder, edges=edges, cuts=cuts, use_grid_fill=True)
    points = [vertex.co.copy() for vertex in builder.verts]
    builder.free()
    return points


def measure(body):
    points = sample_points(body)
    height = max(point.z for point in points)
    crotch = min(point.z for point in points if abs(point.x) < 0.012 and point.z > 0.25 * height)
    necks = []
    for step in range(60):
        z = height * (0.7 + 0.25 * step / 60.0)
        ring = [point for point in slice_vertices(points, z, 0.004) if abs(point.x) < 0.2 * height]
        if ring:
            necks.append((max(abs(point.x) for point in ring), z))
    neck_z = min(necks)[1]
    waist = [point for point in slice_vertices(points, crotch + 0.1 * height, 0.01) if abs(point.x) < 0.13 * height]
    torso_half = max(abs(point.x) for point in waist)
    marks = {"height": height, "crotch": crotch, "neck": neck_z}
    for side, sign in (("Left", 1.0), ("Right", -1.0)):
        leg = [point for point in points if 0.01 < sign * point.x < 0.13 * height and crotch - 0.14 * height < point.z < crotch - 0.05 * height]
        leg_x = centroid(leg).x
        foot = [point for point in points if sign * point.x > 0.0 and point.z < 0.04 * height and abs(point.x - leg_x) < 0.08 * height]
        toe_y = min(point.y for point in foot)
        heel_y = max(point.y for point in foot)
        length = heel_y - toe_y
        marks[f"{side}UpLeg"] = Vector((leg_x, centroid(leg).y, crotch - 0.01 * height))
        marks[f"{side}Foot"] = Vector((leg_x, heel_y - 0.27 * length, 0.07 * height))
        marks[f"{side}Leg"] = (marks[f"{side}UpLeg"] + marks[f"{side}Foot"]) / 2.0 + Vector((0.0, -0.012, 0.01 * height))
        marks[f"{side}ToeBase"] = Vector((leg_x, heel_y - 0.72 * length, 0.025 * height))
        marks[f"{side}Toe_End"] = Vector((leg_x, toe_y, 0.025 * height))
        arm = [point for point in points if sign * point.x > torso_half * 1.15 and crotch - 0.15 * height < point.z < neck_z - 0.05 * height]
        center = centroid(arm)
        covariance = Matrix(((0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.0, 0.0)))
        for point in arm:
            offset = point - center
            for row in range(3):
                for column in range(3):
                    covariance[row][column] += offset[row] * offset[column]
        axis = principal_axis(covariance)
        if axis.z > 0.0:
            axis = -axis
        tip_projection = max((point - center).dot(axis) for point in arm)
        tip = center + axis * tip_projection
        shoulder_z = neck_z - 0.075 * height
        shoulder = center + axis * ((shoulder_z - center.z) / axis.z)
        shoulder.y = center.y
        tip.y = center.y
        rings = []
        for step in range(30):
            t = 0.55 + 0.3 * step / 30.0
            spot = shoulder + (tip - shoulder) * t
            ring = [point for point in arm if abs((point - spot).dot(axis)) < 0.004]
            if len(ring) > 6:
                middle = centroid(ring)
                radius = sum((point - middle).length for point in ring) / len(ring)
                rings.append((radius, t, middle))
        _, wrist_t, wrist = min(rings)
        marks[f"{side}Shoulder"] = Vector((sign * 0.025 * height, center.y, shoulder_z + 0.01 * height))
        marks[f"{side}Arm"] = shoulder
        marks[f"{side}ForeArm"] = (shoulder + wrist) / 2.0 + Vector((0.0, 0.012, 0.0))
        marks[f"{side}Hand"] = wrist
        marks[f"{side}Hand_End"] = wrist + (tip - wrist) * 0.6
    for name, z in (("Hips", crotch + 0.03 * height), ("Spine", crotch + 0.1 * height), ("Spine1", crotch + 0.18 * height), ("Spine2", crotch + 0.26 * height), ("Neck", neck_z - 0.035 * height), ("Head", neck_z + 0.015 * height)):
        ring = [point for point in slice_vertices(points, z, 0.006) if abs(point.x) < 0.08 * height]
        marks[name] = Vector((0.0, centroid(ring).y + 0.005, z))
    marks["HeadTop_End"] = Vector((0.0, marks["Head"].y, height))
    log("measured", crotch=round(crotch, 3), neck=round(neck_z, 3), torso_half=round(torso_half, 3))
    return marks


def principal_axis(covariance):
    vector = Vector((0.3, 0.3, -1.0)).normalized()
    for _ in range(60):
        vector = (covariance @ vector).normalized()
    return vector


BONES = (
    ("Hips", None, "Hips", "Spine"),
    ("Spine", "Hips", "Spine", "Spine1"),
    ("Spine1", "Spine", "Spine1", "Spine2"),
    ("Spine2", "Spine1", "Spine2", "Neck"),
    ("Neck", "Spine2", "Neck", "Head"),
    ("Head", "Neck", "Head", "HeadTop_End"),
)


def limb_bones(side):
    return (
        (f"{side}Shoulder", "Spine2", f"{side}Shoulder", f"{side}Arm"),
        (f"{side}Arm", f"{side}Shoulder", f"{side}Arm", f"{side}ForeArm"),
        (f"{side}ForeArm", f"{side}Arm", f"{side}ForeArm", f"{side}Hand"),
        (f"{side}Hand", f"{side}ForeArm", f"{side}Hand", f"{side}Hand_End"),
        (f"{side}UpLeg", "Hips", f"{side}UpLeg", f"{side}Leg"),
        (f"{side}Leg", f"{side}UpLeg", f"{side}Leg", f"{side}Foot"),
        (f"{side}Foot", f"{side}Leg", f"{side}Foot", f"{side}ToeBase"),
        (f"{side}ToeBase", f"{side}Foot", f"{side}ToeBase", f"{side}Toe_End"),
    )


def build_armature(marks):
    data = bpy.data.armatures.new("ARM_Skin")
    armature = bpy.data.objects.new("ARM_Skin", data)
    bpy.context.scene.collection.objects.link(armature)
    activate(armature)
    bpy.ops.object.mode_set(mode="EDIT")
    for name, parent, head, tail in BONES + limb_bones("Left") + limb_bones("Right"):
        bone = data.edit_bones.new(name)
        bone.head = marks[head]
        bone.tail = marks[tail]
        bone.roll = 0.0
        if parent is not None:
            bone.parent = data.edit_bones[parent]
            bone.use_connect = parent not in ("Hips", "Spine2") and (bone.head - data.edit_bones[parent].tail).length < 1e-4
    bpy.ops.object.mode_set(mode="OBJECT")
    return armature


def bind(body, armature):
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    armature.select_set(True)
    bpy.context.view_layer.objects.active = armature
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    activate(body)
    bpy.ops.object.vertex_group_clean(group_select_mode="ALL", limit=0.001)
    bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=MAX_INFLUENCES)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
    unweighted = [vertex for vertex in body.data.vertices if not vertex.groups]
    fill_unweighted(body, unweighted)
    lock_head(body, armature)
    log("bound", filled=len(unweighted), unweighted=sum(1 for vertex in body.data.vertices if not vertex.groups))


def lock_head(body, armature):
    head = armature.data.bones["Head"]
    floor = head.head_local.z + (head.tail_local.z - head.head_local.z) * 0.08
    group = body.vertex_groups["Head"]
    names = {other.index: other.name for other in body.vertex_groups}
    locked = 0
    for vertex in body.data.vertices:
        if vertex.co.z <= floor:
            continue
        for other in list(vertex.groups):
            if names[other.group] != "Head":
                body.vertex_groups[other.group].remove([vertex.index])
        group.add([vertex.index], 1.0, "REPLACE")
        locked += 1
    log("head_locked", vertices=locked)


def fill_unweighted(body, unweighted):
    weighted = [vertex for vertex in body.data.vertices if vertex.groups]
    tree = KDTree(len(weighted))
    for index, vertex in enumerate(weighted):
        tree.insert(vertex.co, index)
    tree.balance()
    sources = {}
    for vertex in unweighted:
        _, index, _ = tree.find(vertex.co)
        sources[vertex.index] = [(group.group, group.weight) for group in weighted[index].groups]
    for vertex_index, groups in sources.items():
        for group_index, weight in groups:
            body.vertex_groups[group_index].add([vertex_index], weight, "REPLACE")


def organize(skin_id, body, armature):
    collection = bpy.data.collections.new(f"COL_Skin_{skin_id}")
    bpy.context.scene.collection.children.link(collection)
    for obj in (body, armature):
        for owner in obj.users_collection:
            owner.objects.unlink(obj)
        collection.objects.link(obj)
    body.name = f"SM_Skin_{skin_id}"
    body.data.name = f"SM_Skin_{skin_id}"
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    bpy.ops.object.shade_smooth()


def output_dir(skin_id):
    if skin_id in REFERENCE_SKINS.values():
        return BASE_DIR
    return SKIN_DIR


def shrink_game_textures():
    for image in bpy.data.images:
        width, height = image.size
        if max(width, height) > GAME_TEXTURE_SIZE:
            image.scale(GAME_TEXTURE_SIZE, GAME_TEXTURE_SIZE)


def export(skin_id):
    os.makedirs(output_dir(skin_id), exist_ok=True)
    os.makedirs(BLEND_DIR, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=skin_path(BLEND_DIR, skin_id, ".blend"), compress=True)
    shrink_game_textures()
    bpy.ops.export_scene.gltf(
        filepath=skin_path(output_dir(skin_id), skin_id, ".glb"),
        export_format="GLB",
        export_yup=True,
        export_apply=False,
        export_skins=True,
        export_animations=True,
        export_image_format="JPEG",
        export_jpeg_quality=90,
    )


def build(skin_id):
    reset()
    spec = SKINS[skin_id]
    raw = load_raw(skin_id, spec)
    body = prepare(raw, skin_id)
    marks = measure(body)
    armature = build_armature(marks)
    bind(body, armature)
    organize(skin_id, body, armature)
    export(skin_id)
    log("built", skin=skin_id, triangles=triangle_count(body), bones=len(armature.data.bones))


def world_bounds(obj):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    evaluated = obj.evaluated_get(depsgraph)
    points = [obj.matrix_world @ vertex.co for vertex in evaluated.to_mesh().vertices]
    evaluated.to_mesh_clear()
    return points


def vertical_index(armature):
    bone = armature.data.bones["mixamorig:Hips"]
    up = armature.matrix_world.to_3x3().inverted() @ Vector((0.0, 0.0, 1.0))
    local = bone.matrix_local.to_3x3().inverted() @ up
    return max(range(3), key=lambda index: abs(local[index]))


def keep_in_place(action, vertical):
    for curve in list(action.fcurves):
        if not curve.data_path.startswith("pose.bones"):
            action.fcurves.remove(curve)
            continue
        if action.name not in IN_PLACE:
            continue
        if curve.data_path == 'pose.bones["mixamorig:Hips"].location' and curve.array_index != vertical:
            for point in curve.keyframe_points:
                point.co.y = 0.0
                point.handle_left.y = 0.0
                point.handle_right.y = 0.0


def import_action(path, name):
    before_objects = set(bpy.data.objects)
    before_actions = set(bpy.data.actions)
    bpy.ops.import_scene.fbx(filepath=path)
    action = next(iter(set(bpy.data.actions) - before_actions))
    action.name = name
    action.use_fake_user = True
    return set(bpy.data.objects) - before_objects


def bone_order(armature):
    ordered = []
    pending = [bone for bone in armature.data.bones if bone.parent is None]
    while pending:
        bone = pending.pop(0)
        ordered.append(bone.name)
        pending.extend(bone.children)
    return ordered


def retarget_frame(source, target, names, ratio):
    posed = {}
    rotations = {}
    for name in names:
        source_bone = source.data.bones[name]
        target_bone = target.data.bones[name]
        target_rest = target_bone.matrix_local.to_quaternion()
        pose = source.pose.bones[name].matrix.to_quaternion() @ source_bone.matrix_local.to_quaternion().inverted() @ target_rest
        posed[name] = pose
        if target_bone.parent is None:
            rotations[name] = target_rest.inverted() @ pose
            continue
        parent = target_bone.parent
        rotations[name] = target_rest.inverted() @ parent.matrix_local.to_quaternion() @ posed[parent.name].inverted() @ pose
    displacement = (source.pose.bones[ROOT_BONE].head - source.data.bones[ROOT_BONE].head_local) * ratio
    location = target.data.bones[ROOT_BONE].matrix_local.to_quaternion().inverted() @ displacement
    return rotations, location


def retarget_action(path, name, target):
    created = import_action(path, f"{name}_source")
    source = next(obj for obj in created if obj.type == "ARMATURE")
    for obj in created:
        if obj is not source:
            bpy.data.objects.remove(obj)
    source_action = source.animation_data.action
    names = [bone for bone in bone_order(target) if bone in source.data.bones]
    ratio = target.data.bones[ROOT_BONE].head_local.length / source.data.bones[ROOT_BONE].head_local.length
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    curves = {}
    for bone in names:
        path_rotation = f'pose.bones["{bone}"].rotation_quaternion'
        curves[bone] = [action.fcurves.new(path_rotation, index=index, action_group=bone) for index in range(4)]
    location_path = f'pose.bones["{ROOT_BONE}"].location'
    location_curves = [action.fcurves.new(location_path, index=index, action_group=ROOT_BONE) for index in range(3)]
    previous = {}
    start, end = (int(value) for value in source_action.frame_range)
    for frame in range(start, end + 1):
        bpy.context.scene.frame_set(frame)
        rotations, location = retarget_frame(source, target, names, ratio)
        for bone, rotation in rotations.items():
            if bone in previous and previous[bone].dot(rotation) < 0.0:
                rotation.negate()
            previous[bone] = rotation
            for index in range(4):
                curves[bone][index].keyframe_points.insert(frame, rotation[index], options={"FAST"})
        for index in range(3):
            location_curves[index].keyframe_points.insert(frame, location[index], options={"FAST"})
    for curve in action.fcurves:
        curve.update()
    bpy.data.objects.remove(source)
    bpy.data.actions.remove(source_action)
    return action


def reference_skin(skin_id):
    return REFERENCE_SKINS.get(skin_id.split("_")[0], skin_id)


def import_mixamo_actions(skin_id, target):
    folder = skin_path(MIXAMO_DIR, skin_id)
    reference = reference_skin(skin_id)
    copied = []
    for name in ANIMATIONS:
        if name == "idle":
            continue
        own = os.path.join(folder, f"{name}.fbx")
        if os.path.exists(own) or reference == skin_id:
            for obj in import_action(own, name):
                bpy.data.objects.remove(obj)
            continue
        retarget_action(os.path.join(skin_path(MIXAMO_DIR, reference), f"{name}.fbx"), name, target)
        copied.append(name)
    log("animations", skin=skin_id, reference=reference, copied=",".join(copied) or "none")


def build_animated(skin_id):
    reset()
    spec = SKINS[skin_id]
    import_action(os.path.join(skin_path(MIXAMO_DIR, skin_id), "idle.fbx"), "idle")
    armature = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    import_mixamo_actions(skin_id, armature)
    bpy.context.view_layer.update()
    body = next(obj for obj in bpy.data.objects if obj.type == "MESH")
    armature.animation_data_create()
    armature.animation_data.action = None
    bpy.context.view_layer.update()
    points = world_bounds(body)
    width_x = max(point.x for point in points) - min(point.x for point in points)
    width_y = max(point.y for point in points) - min(point.y for point in points)
    if width_y > width_x:
        armature.rotation_euler.z += math.radians(90.0)
        bpy.context.view_layer.update()
        points = world_bounds(body)
    low_z = min(point.z for point in points)
    high_z = max(point.z for point in points)
    center_y = sum(point.y for point in points) / len(points)
    feet = [point for point in points if point.z < low_z + (high_z - low_z) * 0.03]
    if sum(point.y - center_y for point in feet) / len(feet) > 0.0:
        armature.rotation_euler.z += math.radians(180.0)
    armature.scale = armature.scale * (spec["height"] / (high_z - low_z))
    bpy.context.view_layer.update()
    points = world_bounds(body)
    armature.location.z -= min(point.z for point in points)
    image = base_color_image(body.data.materials[0])
    image.name = f"T_Skin_{skin_id}_BC"
    body.data.materials.clear()
    body.data.materials.append(skin_material(image))
    vertical = vertical_index(armature)
    for action in list(bpy.data.actions):
        if action.name in ANIMATIONS:
            keep_in_place(action, vertical)
        else:
            bpy.data.actions.remove(action)
    for action in bpy.data.actions:
        track = armature.animation_data.nla_tracks.new()
        track.name = action.name
        track.strips.new(action.name, int(action.frame_range[0]), action)
        track.mute = True
    body.name = f"SM_Skin_{skin_id}"
    armature.name = "ARM_Skin"
    output = skin_id
    bpy.data.orphans_purge(do_local_ids=True, do_linked_ids=True, do_recursive=True)
    os.makedirs(output_dir(output), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=skin_path(BLEND_DIR, output, ".blend"), compress=True)
    shrink_game_textures()
    bpy.ops.export_scene.gltf(
        filepath=skin_path(output_dir(output), output, ".glb"),
        export_format="GLB",
        export_yup=True,
        export_skins=True,
        export_animations=True,
        export_animation_mode="NLA_TRACKS",
        export_image_format="JPEG",
        export_jpeg_quality=90,
    )
    log("built_animated", skin=skin_id, actions=",".join(sorted(action.name for action in bpy.data.actions)), bones=len(armature.data.bones), triangles=triangle_count(body))


def export_mixamo_upload(skin_id):
    reset()
    raw = load_raw(skin_id, SKINS[skin_id])
    raw.name = f"Character_{skin_id}"
    activate(raw)
    bpy.ops.object.shade_smooth()
    folder = skin_path(RAW_DIR, skin_id, "_mixamo_obj")
    os.makedirs(folder, exist_ok=True)
    image = base_color_image(raw.data.materials[0])
    image.filepath_raw = os.path.join(folder, f"{skin_id}_basecolor.png")
    image.file_format = "PNG"
    image.save()
    raw.data.materials.clear()
    raw.data.materials.append(skin_material(image))
    bpy.ops.wm.obj_export(
        filepath=os.path.join(folder, f"{skin_id}.obj"),
        export_selected_objects=True,
        forward_axis="NEGATIVE_Z",
        up_axis="Y",
        export_materials=True,
        path_mode="RELATIVE",
    )
    material_path = os.path.join(folder, f"{skin_id}.mtl")
    with open(material_path) as handle:
        lines = handle.read().splitlines()
    lines = [f"map_Kd {skin_id}_basecolor.png" if line.startswith("map_Kd") else line for line in lines]
    with open(material_path, "w") as handle:
        handle.write("\n".join(lines) + "\n")
    archive = os.path.join(skin_path(MIXAMO_DIR, skin_id), "upload.zip")
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as bundle:
        for name in sorted(os.listdir(folder)):
            bundle.write(os.path.join(folder, name), name)
    shutil.rmtree(folder)
    log("mixamo_upload", skin=skin_id, zip=archive, triangles=triangle_count(raw))


def stride_range(armature, action):
    scene = bpy.context.scene
    armature.animation_data.action = action
    if action.slots:
        armature.animation_data.action_slot = action.slots[0]
    start, end = (int(value) for value in action.frame_range)
    offsets = {0: [], 1: []}
    for frame in range(start, end + 1):
        scene.frame_set(frame)
        hips = armature.matrix_world @ armature.pose.bones["mixamorig:Hips"].head
        for side in ("Left", "Right"):
            foot = armature.matrix_world @ armature.pose.bones[f"mixamorig:{side}Foot"].head
            for axis in offsets:
                offsets[axis].append(foot[axis] - hips[axis])
    return max(max(values) - min(values) for values in offsets.values())


def measure_strides(skin_id):
    reset()
    bpy.ops.wm.open_mainfile(filepath=skin_path(BLEND_DIR, skin_id, ".blend"))
    armature = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    walk = 2 * stride_range(armature, bpy.data.actions["walk"])
    run = 2 * stride_range(armature, bpy.data.actions["run"]) * RUN_FLIGHT_FACTOR
    print(f"STRIDE {skin_id} walkCycleMeters={walk:.2f} runCycleMeters={run:.2f}")


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if arguments[:1] == ["--mixamo-upload"]:
        for skin_id in arguments[1:]:
            export_mixamo_upload(skin_id)
        return
    if arguments[:1] == ["--measure"]:
        for skin_id in arguments[1:]:
            measure_strides(skin_id)
        return
    if arguments[:1] == ["--animated"]:
        for skin_id in arguments[1:]:
            build_animated(skin_id)
        return
    targets = arguments or [skin_id for skin_id in SKINS if os.path.exists(skin_path(RAW_DIR, skin_id, ".fbx"))]
    for skin_id in targets:
        build(skin_id)


main()
