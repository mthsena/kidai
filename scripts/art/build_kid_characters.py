import math
import os
import random
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
EXPORT_DIR = os.path.join(PROJECT_ROOT, "assets", "characters")
SOURCE_DIR = os.path.join(EXPORT_DIR, "blender")
TEXTURE_DIR = os.path.join(EXPORT_DIR, "textures")
FACE_TEXTURE_SIZE = 1024
FACE_SPAN = 0.26
OUTLINE_THICKNESS = 0.007
HEAD_CENTER = Vector((0.0, 0.0, 1.06))
HEAD_SCALE = Vector((0.200, 0.180, 0.188))
HAIR_CENTER = HEAD_CENTER + Vector((0.0, 0.012, 0.012))
HEAD_PIVOT = Vector((0.0, 0.0, 0.875))
HEAD_GROWTH = 1.0
CHIN = Vector((0.0, 0.0, 1.13))
NECK_Z = 1.07
SHOULDER_Z = 1.02
HIP_Z = 0.68
KNEE_Z = 0.38
ANKLE_Z = 0.075
LEG_X = 0.074
ARM_ANGLE = math.radians(14.0)
UPPER_ARM_LENGTH = 0.22
FOREARM_LENGTH = 0.2
HAND_LENGTH = 0.10
NECKLINE_Z = 1.09
SLEEVE_LENGTH = 0.13
SHOE_GROWTH = 1.28

COLORS = {
    "outline": 0x3A2E3F,
    "ink": 0x2E2430,
    "eye_white": 0xFFFFFF,
    "iris": 0x5A3422,
    "pupil": 0x22181F,
    "eye_highlight": 0xFFFFFF,
    "mouth": 0x8A4048,
    "blush": 0xEE9A8C,
    "freckle": 0xB87452,
    "skin_light": 0xF2C29B,
    "skin_brown": 0xC98B62,
    "hair_brown": 0x8A5530,
    "hair_dark": 0x3B2420,
    "lagoon_light": 0x3FB6B2,
    "lagoon": 0x1E7C79,
    "cream": 0xFFFBF2,
    "charcoal": 0x4E4A57,
    "charcoal_deep": 0x3F3B47,
    "coral": 0xFF7A6B,
    "denim": 0x5B78B0,
    "denim_light": 0x8BA4D0,
    "lilac": 0xB48CF0,
    "sunshine": 0xFFC93C,
}

CHARACTERS = {
    "kid_male": {
        "torso": [
            (0.72, (0.135, 0.095)),
            (0.83, (0.13, 0.09)),
            (0.94, (0.148, 0.095)),
            (1.035, (0.138, 0.088)),
        ],
        "shoulder_half_width": 0.172,
        "leg_radii": (0.088, 0.074, 0.07),
        "waist_line": 0.79,
        "bottom_hem": 0.10,
        "sock_top": 0.10,
        "slots": {
            "skin": "skin_light",
            "hair": "hair_brown",
            "top": "lagoon_light",
            "top_trim": "cream",
            "top_print": "cream",
            "bottom": "denim",
            "bottom_detail": "denim_light",
            "sock": "cream",
            "shoe": "coral",
            "shoe_sole": "cream",
            "shoe_detail": "cream",
        },
        "pockets": False,
        "print_offset": 0.0,
        "print_size": 0.042,
        "hair_style": "messy_short",
        "lashes": False,
        "freckles": True,
        "seed": 7,
    },
    "kid_female": {
        "torso": [
            (0.72, (0.138, 0.094)),
            (0.83, (0.118, 0.084)),
            (0.94, (0.134, 0.09)),
            (1.035, (0.128, 0.084)),
        ],
        "shoulder_half_width": 0.16,
        "leg_radii": (0.078, 0.058, 0.048),
        "waist_line": 0.80,
        "bottom_hem": 0.53,
        "sock_top": 0.21,
        "slots": {
            "skin": "skin_brown",
            "hair": "hair_dark",
            "top": "cream",
            "top_trim": "coral",
            "top_print": "coral",
            "bottom": "charcoal",
            "bottom_detail": "charcoal_deep",
            "sock": "coral",
            "shoe": "coral",
            "shoe_sole": "cream",
            "shoe_detail": "cream",
        },
        "pockets": False,
        "print_offset": -0.045,
        "print_size": 0.026,
        "hair_style": "bob",
        "lashes": True,
        "freckles": False,
        "seed": 11,
    },
}

FIXED_SLOTS = {
    "outline": "outline",
    "ink": "ink",
    "eye_white": "eye_white",
    "iris": "iris",
    "pupil": "pupil",
    "eye_highlight": "eye_highlight",
}

BODY_SLOTS = ["skin", "top", "bottom", "sock"]

ACTIVE_SPEC = {}


def srgb_to_linear(channel):
    if channel <= 0.04045:
        return channel / 12.92
    return ((channel + 0.055) / 1.055) ** 2.4


def material(name):
    existing = bpy.data.materials.get(name)
    if existing is not None:
        return existing
    color_key = FIXED_SLOTS.get(name) or ACTIVE_SPEC["slots"][name]
    created = bpy.data.materials.new(name)
    created.use_nodes = True
    value = COLORS[color_key]
    rgb = [srgb_to_linear(((value >> shift) & 0xFF) / 255.0) for shift in (16, 8, 0)]
    principled = next(node for node in created.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    principled.inputs["Base Color"].default_value = (*rgb, 1.0)
    principled.inputs["Roughness"].default_value = 1.0
    created.diffuse_color = (*rgb, 1.0)
    created.use_backface_culling = name == "outline"
    return created


def reset_scene():
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for collection in (bpy.data.meshes, bpy.data.armatures, bpy.data.materials, bpy.data.curves, bpy.data.images):
        for block in list(collection):
            collection.remove(block)


def link(obj):
    bpy.context.scene.collection.objects.link(obj)
    return obj


def activate(obj):
    for selected in bpy.context.selected_objects:
        selected.select_set(False)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def apply_modifier(obj, name):
    activate(obj)
    with bpy.context.temp_override(object=obj, active_object=obj):
        bpy.ops.object.modifier_apply(modifier=name)


def apply_transform(obj):
    activate(obj)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)


def shade_smooth(obj):
    for polygon in obj.data.polygons:
        polygon.use_smooth = True


def assign_single_material(obj, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    for polygon in obj.data.polygons:
        polygon.material_index = 0


def mesh_object(name, builder, mat):
    mesh = bpy.data.meshes.new(name)
    builder.to_mesh(mesh)
    builder.free()
    obj = link(bpy.data.objects.new(name, mesh))
    shade_smooth(obj)
    assign_single_material(obj, mat)
    return obj


def ellipsoid(name, location, scale, mat, rotation=(0.0, 0.0, 0.0), segments=12, rings=8):
    builder = bmesh.new()
    bmesh.ops.create_uvsphere(builder, u_segments=segments, v_segments=rings, radius=1.0)
    obj = mesh_object(name, builder, mat)
    obj.scale = scale
    obj.rotation_euler = rotation
    obj.location = location
    apply_transform(obj)
    return obj


def rounded_box(name, location, size, mat, exponent=0.45, rotation=(0.0, 0.0, 0.0), segments=12, rings=8):
    builder = bmesh.new()
    bmesh.ops.create_uvsphere(builder, u_segments=segments, v_segments=rings, radius=1.0)
    for vertex in builder.verts:
        vertex.co = Vector([math.copysign(abs(component) ** exponent, component) for component in vertex.co])
    obj = mesh_object(name, builder, mat)
    obj.scale = (size[0] * 0.5, size[1] * 0.5, size[2] * 0.5)
    obj.rotation_euler = rotation
    obj.location = location
    apply_transform(obj)
    return obj


def sweep(name, points, widths, thicknesses, references, mat, sides=6, closed=False):
    builder = bmesh.new()
    rings = []
    count = len(points)
    for index, point in enumerate(points):
        if closed:
            tangent = points[(index + 1) % count] - points[index - 1]
        else:
            tangent = points[min(index + 1, count - 1)] - points[max(index - 1, 0)]
        tangent.normalize()
        normal = references[index] - tangent * references[index].dot(tangent)
        if normal.length < 1e-6:
            normal = tangent.orthogonal()
        normal.normalize()
        binormal = tangent.cross(normal)
        if widths[index] < 1e-5 or thicknesses[index] < 1e-5:
            rings.append([builder.verts.new(point)])
            continue
        ring = []
        for side in range(sides):
            angle = 2.0 * math.pi * side / sides
            ring.append(builder.verts.new(point + binormal * math.cos(angle) * widths[index] + normal * math.sin(angle) * thicknesses[index]))
        rings.append(ring)
    for index in range(count if closed else count - 1):
        current = rings[index]
        following = rings[(index + 1) % count]
        if len(current) == 1 and len(following) == 1:
            continue
        if len(following) == 1:
            for side in range(sides):
                builder.faces.new((current[side], following[0], current[(side + 1) % sides]))
            continue
        if len(current) == 1:
            for side in range(sides):
                builder.faces.new((current[0], following[(side + 1) % sides], following[side]))
            continue
        for side in range(sides):
            builder.faces.new((current[side], current[(side + 1) % sides], following[(side + 1) % sides], following[side]))
    if not closed and len(rings[0]) > 1:
        builder.faces.new(list(reversed(rings[0])))
    if not closed and len(rings[-1]) > 1:
        builder.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(builder, faces=builder.faces[:])
    return mesh_object(name, builder, mat)


def smoothstep(edge0, edge1, value):
    t = max(0.0, min(1.0, (value - edge0) / (edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)


def lerp(start, end, t):
    return start + (end - start) * t


def head_point(theta, phi, k, center=HAIR_CENTER):
    return center + Vector((
        math.cos(phi) * math.cos(theta) * HEAD_SCALE.x * k,
        math.cos(phi) * math.sin(theta) * HEAD_SCALE.y * k,
        math.sin(phi) * HEAD_SCALE.z * k,
    ))


def to_world_head(point):
    return CHIN + (point - HEAD_PIVOT) * HEAD_GROWTH


def arm_points(spec, side):
    direction = Vector((math.sin(ARM_ANGLE) * side, 0.0, -math.cos(ARM_ANGLE)))
    shoulder = Vector((spec["shoulder_half_width"] * side, 0.0, SHOULDER_Z))
    elbow = shoulder + direction * UPPER_ARM_LENGTH
    wrist = elbow + direction * FOREARM_LENGTH
    return direction, shoulder, elbow, wrist


def leg_points(side):
    return (
        Vector((LEG_X * side, 0.0, HIP_Z)),
        Vector((LEG_X * side, -0.008, KNEE_Z)),
        Vector((LEG_X * side, 0.0, ANKLE_Z)),
        Vector((LEG_X * side, -0.09, 0.035)),
    )


def along_arm(point, spec):
    side = math.copysign(1.0, point.x)
    direction, shoulder, _, _ = arm_points(spec, side)
    return (point - shoulder).dot(direction)


def is_arm(point, spec):
    side = math.copysign(1.0, point.x)
    direction, shoulder, _, _ = arm_points(spec, side)
    along = (point - shoulder).dot(direction)
    nearest = shoulder + direction * max(0.0, min(UPPER_ARM_LENGTH + FOREARM_LENGTH + HAND_LENGTH, along))
    return along > -0.012 and (point - nearest).length < 0.075 and abs(point.x) > spec["shoulder_half_width"] - 0.025


def body_skeleton(spec):
    vertices = [((0.0, 0.0, z), radius) for z, radius in spec["torso"]]
    vertices.append(((0.0, 0.004, 1.085), (0.054, 0.052)))
    vertices.append(((0.0, 0.006, 1.18), (0.05, 0.048)))
    edges = [(index, index + 1) for index in range(len(vertices) - 1)]
    chest_top = len(spec["torso"]) - 1
    thigh, knee, ankle = spec["leg_radii"]
    for side in (1.0, -1.0):
        hip, knee_point, ankle_point, toe = leg_points(side)
        first = len(vertices)
        vertices += [
            (tuple(hip), (thigh, thigh)),
            (tuple(knee_point), (knee, knee)),
            (tuple(ankle_point), (ankle, ankle)),
            (tuple(toe), (0.035, 0.03)),
        ]
        edges += [(0, first), (first, first + 1), (first + 1, first + 2), (first + 2, first + 3)]
        direction, shoulder, elbow, wrist = arm_points(spec, side)
        first = len(vertices)
        vertices += [
            (tuple(shoulder), (0.055, 0.055)),
            (tuple(elbow), (0.049, 0.049)),
            (tuple(wrist), (0.038, 0.038)),
            (tuple(wrist + direction * 0.02), (0.034, 0.034)),
        ]
        edges += [
            (chest_top, first),
            (first, first + 1),
            (first + 1, first + 2),
            (first + 2, first + 3),
        ]
    return vertices, edges


FINGERS = (
    ("index", 0.026, 0.034, 0.026, 0.0098),
    ("middle", 0.0088, 0.038, 0.029, 0.0102),
    ("ring", -0.0088, 0.035, 0.027, 0.0096),
    ("pinky", -0.025, 0.027, 0.021, 0.0084),
)


def hand_frame(spec, side):
    direction, _, _, wrist = arm_points(spec, side)
    palm_normal = Vector((-side, 0.0, 0.0))
    palm_normal = (palm_normal - direction * palm_normal.dot(direction)).normalized()
    across = direction.cross(palm_normal).normalized()
    if across.y > 0.0:
        across = -across
    return wrist, direction, palm_normal, across


def hand_layout(spec, side):
    wrist, down, palm_normal, across = hand_frame(spec, side)
    layout = {"wrist": wrist, "palm": wrist + down * 0.04, "knuckle_line": wrist + down * 0.078}
    for name, offset, first, second, radius in FINGERS:
        knuckle = wrist + down * (0.078 - abs(offset) * 0.25) + across * offset
        splay = across * offset * 0.25
        middle = knuckle + down * first * math.cos(0.25) + palm_normal * first * math.sin(0.25) + splay
        tip = middle + down * second * math.cos(0.6) + palm_normal * second * math.sin(0.6) + splay * 0.6
        layout[name] = (knuckle, middle, tip, radius)
    thumb_base = wrist + down * 0.022 + across * 0.026 + palm_normal * 0.01
    thumb_middle = thumb_base + down * 0.022 + across * 0.014 + palm_normal * 0.012
    thumb_tip = thumb_middle + down * 0.02 + across * 0.004 + palm_normal * 0.014
    layout["thumb"] = (thumb_base, thumb_middle, thumb_tip, 0.0155)
    return layout


def build_hand(spec, side):
    layout = hand_layout(spec, side)
    vertices = [(layout["wrist"] - hand_frame(spec, side)[1] * 0.025, 0.026), (layout["palm"], 0.037)]
    edges = [(0, 1)]
    for name in ("index", "middle", "ring", "pinky", "thumb"):
        knuckle, middle, tip, radius = layout[name]
        first = len(vertices)
        vertices += [(knuckle, radius), (middle, radius * 0.92), (tip, radius * 0.82)]
        edges += [(1 if name != "thumb" else 0, first), (first, first + 1), (first + 1, first + 2)]
    mesh = bpy.data.meshes.new("hand")
    mesh.from_pydata([tuple(position) for position, _ in vertices], edges, [])
    obj = link(bpy.data.objects.new("hand", mesh))
    obj.modifiers.new("Skin", "SKIN")
    for index, (_, radius) in enumerate(vertices):
        skin = mesh.skin_vertices[0].data[index]
        skin.radius = (radius, radius * 0.85)
        skin.use_root = index == 0
    subdivision = obj.modifiers.new("Subdivision", "SUBSURF")
    subdivision.levels = 1
    apply_modifier(obj, "Skin")
    apply_modifier(obj, "Subdivision")
    shade_smooth(obj)
    assign_single_material(obj, material("skin"))
    return obj


def body_zone(center, spec):
    if center.z < spec["sock_top"]:
        return "sock"
    if center.z < spec["bottom_hem"]:
        return "skin"
    if is_arm(center, spec):
        if along_arm(center, spec) < SLEEVE_LENGTH:
            return "top"
        return "skin"
    if spec["waist_line"] <= center.z < NECKLINE_Z:
        return "top"
    if center.z < spec["waist_line"]:
        return "bottom"
    return "skin"


def cut_planes(spec):
    planes = [(Vector((0.0, 0.0, height)), Vector((0.0, 0.0, 1.0))) for height in (spec["sock_top"], spec["bottom_hem"], spec["waist_line"], NECKLINE_Z)]
    for side in (1.0, -1.0):
        direction, shoulder, _, _ = arm_points(spec, side)
        planes.append((shoulder + direction * SLEEVE_LENGTH, direction))
    return planes


def build_body(name, spec):
    vertices, edges = body_skeleton(spec)
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([position for position, _ in vertices], edges, [])
    obj = link(bpy.data.objects.new(name, mesh))
    obj.modifiers.new("Skin", "SKIN")
    for index, (_, radius) in enumerate(vertices):
        skin = mesh.skin_vertices[0].data[index]
        skin.radius = radius
        skin.use_root = index == 0
    subdivision = obj.modifiers.new("Subdivision", "SUBSURF")
    subdivision.levels = 1
    apply_modifier(obj, "Skin")
    apply_modifier(obj, "Subdivision")
    builder = bmesh.new()
    builder.from_mesh(obj.data)
    for point, normal in cut_planes(spec):
        geometry = builder.verts[:] + builder.edges[:] + builder.faces[:]
        bmesh.ops.bisect_plane(builder, geom=geometry, plane_co=point, plane_no=normal)
    builder.to_mesh(obj.data)
    builder.free()
    shade_smooth(obj)
    for slot in BODY_SLOTS:
        obj.data.materials.append(material(slot))
    for polygon in obj.data.polygons:
        polygon.material_index = BODY_SLOTS.index(body_zone(Vector(polygon.center), spec))
    hands = [build_hand(spec, side) for side in (1.0, -1.0)]
    return join([obj] + hands, name)


def shell_from_body(body, name, keep, push, thickness, mat):
    obj = body.copy()
    obj.data = body.data.copy()
    obj.name = name
    link(obj)
    builder = bmesh.new()
    builder.from_mesh(obj.data)
    doomed = [face for face in builder.faces if not keep(face.calc_center_median())]
    bmesh.ops.delete(builder, geom=doomed, context="FACES")
    loose = [vertex for vertex in builder.verts if not vertex.link_faces]
    bmesh.ops.delete(builder, geom=loose, context="VERTS")
    builder.normal_update()
    for vertex in builder.verts:
        vertex.co += vertex.normal * push
    builder.to_mesh(obj.data)
    builder.free()
    assign_single_material(obj, mat)
    solidify = obj.modifiers.new("Thickness", "SOLIDIFY")
    solidify.thickness = thickness
    solidify.offset = 1.0
    while obj.modifiers.find("Thickness") > 0:
        with bpy.context.temp_override(object=obj, active_object=obj):
            bpy.ops.object.modifier_move_up(modifier="Thickness")
    apply_modifier(obj, "Thickness")
    shade_smooth(obj)
    return obj


def ring_on_body(tree, name, center, normal, push, tube, mat, samples=32):
    normal = normal.normalized()
    axis_x = Vector((1.0, 0.0, 0.0))
    axis_x = (axis_x - normal * axis_x.dot(normal)).normalized()
    axis_y = normal.cross(axis_x)
    points = []
    for index in range(samples):
        angle = 2.0 * math.pi * index / samples
        direction = axis_x * math.cos(angle) + axis_y * math.sin(angle)
        hit, _, _, _ = tree.ray_cast(center, direction, 0.5)
        if hit is None:
            hit = center + direction * 0.05
        points.append(hit + direction * push)
    references = [point - center for point in points]
    return sweep(name, points, [tube] * samples, [tube * 0.8] * samples, references, mat, sides=6, closed=True)


def set_weights(obj, weights_of):
    for group in list(obj.vertex_groups):
        obj.vertex_groups.remove(group)
    groups = {}
    for vertex in obj.data.vertices:
        for bone_name, weight in weights_of(vertex.co):
            if weight <= 0.0:
                continue
            if bone_name not in groups:
                groups[bone_name] = obj.vertex_groups.new(name=bone_name)
            groups[bone_name].add([vertex.index], weight, "REPLACE")
    return obj


def bind_rigid(obj, bone_name):
    return set_weights(obj, lambda co: [(bone_name, 1.0)])


def sneaker(side):
    x = LEG_X * side
    collar_points = []
    for step in range(16):
        angle = 2.0 * math.pi * step / 16
        collar_points.append(Vector((x + math.cos(angle) * 0.04, 0.012 + math.sin(angle) * 0.048, 0.104 - 0.022 * max(0.0, -math.sin(angle)))))
    collar = sweep("shoe_collar", collar_points, [0.011] * 16, [0.009] * 16, [Vector((math.cos(2.0 * math.pi * step / 16), math.sin(2.0 * math.pi * step / 16), 0.0)) for step in range(16)], material("shoe"), closed=True)
    parts = [
        rounded_box("shoe_sole", (x, -0.03, 0.017), (0.098, 0.205, 0.034), material("shoe_sole"), exponent=0.4, segments=18, rings=8),
        rounded_box("shoe_upper", (x, 0.008, 0.06), (0.084, 0.118, 0.088), material("shoe"), exponent=0.5),
        ellipsoid("shoe_toe", (x, -0.066, 0.043), (0.044, 0.072, 0.032), material("shoe"), segments=14, rings=8),
        ellipsoid("shoe_cap", (x, -0.103, 0.034), (0.04, 0.034, 0.022), material("shoe_sole"), segments=12, rings=8),
        rounded_box("shoe_tongue", (x, -0.026, 0.098), (0.05, 0.02, 0.05), material("shoe"), exponent=0.5, rotation=(-0.45, 0.0, 0.0)),
        rounded_box("shoe_stripe", (x + 0.041 * side, -0.006, 0.055), (0.008, 0.085, 0.02), material("shoe_detail"), exponent=0.5, rotation=(0.3, 0.0, 0.0)),
        collar,
    ]
    for index, (y, z) in enumerate(((-0.058, 0.07), (-0.04, 0.081), (-0.022, 0.092))):
        parts.append(rounded_box(f"shoe_lace_{index}", (x, y, z), (0.058, 0.009, 0.009), material("shoe_detail"), exponent=0.5, rotation=(0.6, 0.0, 0.0), segments=8, rings=6))
    pivot = Vector((x, -0.02, 0.0))
    suffix = "L" if side > 0 else "R"
    for part in parts:
        for vertex in part.data.vertices:
            toe_lift = smoothstep(-0.08, -0.13, vertex.co.y) * 0.012
            vertex.co = pivot + (vertex.co - pivot) * SHOE_GROWTH
            vertex.co.z += toe_lift
        set_weights(part, lambda co: [(f"foot.{suffix}", 1.0 - smoothstep(-0.05, -0.1, co.y)), (f"toe.{suffix}", smoothstep(-0.05, -0.1, co.y))])
    return parts


def outfit_pieces(body, spec):
    tree = bvh_of(body)
    waist = spec["waist_line"]
    pieces = [
        bind_rigid(ring_on_body(tree, "collar", Vector((0.0, 0.0, NECKLINE_Z - 0.006)), Vector((0.0, -0.35, 1.0)), 0.001, 0.008, material("top_trim")), "chest"),
        bind_rigid(ring_on_body(tree, "hem", Vector((0.0, 0.0, waist + 0.01)), Vector((0.0, 0.0, 1.0)), 0.003, 0.011, material("top_trim")), "hips"),
        chest_print(tree, spec),
    ]
    for side, suffix in ((1.0, "L"), (-1.0, "R")):
        direction, shoulder, _, _ = arm_points(spec, side)
        cuff = ring_on_body(tree, "cuff", shoulder + direction * (SLEEVE_LENGTH - 0.008), direction, 0.003, 0.01, material("top_trim"))
        pieces.append(bind_rigid(cuff, f"upper_arm.{suffix}"))
        hem_z = spec["bottom_hem"] + 0.014
        leg_center = Vector((LEG_X * side, -0.008 * (1.0 - abs(hem_z - KNEE_Z) / 0.4), hem_z))
        hem = ring_on_body(tree, "bottom_cuff", leg_center, Vector((0.0, 0.0, 1.0)), 0.004, 0.013, material("bottom_detail"))
        pieces.append(bind_rigid(hem, f"shin.{suffix}" if hem_z < KNEE_Z else f"thigh.{suffix}"))
    if spec["sock_top"] < spec["bottom_hem"]:
        pieces.append(shell_from_body(body, "sock_band", lambda c: spec["sock_top"] - 0.014 <= c.z < spec["sock_top"], 0.003, 0.005, material("shoe_detail")))
    if spec["pockets"]:
        for side, suffix in ((1.0, "L"), (-1.0, "R")):
            pocket = rounded_box("pocket", (side * (LEG_X + 0.062), 0.0, 0.57), (0.02, 0.075, 0.08), material("bottom_detail"), exponent=0.5)
            flap = rounded_box("pocket_flap", (side * (LEG_X + 0.066), 0.0, 0.61), (0.02, 0.08, 0.02), material("bottom_detail"), exponent=0.5)
            pieces.append(bind_rigid(pocket, f"thigh.{suffix}"))
            pieces.append(bind_rigid(flap, f"thigh.{suffix}"))
    return pieces


def bvh_of(obj):
    builder = bmesh.new()
    builder.from_mesh(obj.data)
    builder.transform(obj.matrix_world)
    tree = BVHTree.FromBMesh(builder)
    builder.free()
    return tree


def project(tree, x, z, offset):
    hit, normal, _, _ = tree.ray_cast(Vector((x, -2.0, z)), Vector((0.0, 1.0, 0.0)))
    if hit is None:
        return Vector((x, 0.0, z))
    return hit + normal * offset


def chest_print(tree, spec):
    builder = bmesh.new()
    center_x = spec["print_offset"]
    center_z = 0.95
    outer = spec["print_size"]
    inner = outer * 0.44
    hub = builder.verts.new(project(tree, center_x, center_z, 0.003))
    ring = []
    for index in range(10):
        angle = math.pi / 2 + index * math.pi / 5
        radius = outer if index % 2 == 0 else inner
        ring.append(builder.verts.new(project(tree, center_x + math.cos(angle) * radius, center_z + math.sin(angle) * radius, 0.003)))
    for index in range(10):
        builder.faces.new((hub, ring[index], ring[(index + 1) % 10]))
    builder.normal_update()
    for face in builder.faces:
        if face.normal.y > 0.0:
            face.normal_flip()
    star = mesh_object("chest_print", builder, material("top_print"))
    return bind_rigid(star, "chest")


def arc_points(cx, cz, rx, rz, start, end, count=14):
    return [
        (cx + math.cos(math.radians(lerp(start, end, step / (count - 1)))) * rx, cz + math.sin(math.radians(lerp(start, end, step / (count - 1)))) * rz)
        for step in range(count)
    ]


def tapered(count, width, end_width):
    return [lerp(end_width, width, max(0.0, math.sin(math.pi * step / (count - 1))) ** 0.6) for step in range(count)]


def hex_rgb(key):
    value = COLORS[key]
    return np.array([((value >> shift) & 0xFF) / 255.0 for shift in (16, 8, 0)], dtype=np.float32)


class FacePainter:
    def __init__(self):
        self.size = FACE_TEXTURE_SIZE
        self.pixel = 2.0 * FACE_SPAN / self.size
        self.pixels = np.zeros((self.size, self.size, 4), dtype=np.float32)
        centers = (np.arange(self.size, dtype=np.float32) + 0.5) * self.pixel - FACE_SPAN
        self.xs = centers
        self.zs = centers + HEAD_CENTER.z

    def window(self, min_x, max_x, min_z, max_z):
        first_x = max(0, int((min_x + FACE_SPAN) / self.pixel) - 2)
        last_x = min(self.size, int((max_x + FACE_SPAN) / self.pixel) + 3)
        first_z = max(0, int((min_z - HEAD_CENTER.z + FACE_SPAN) / self.pixel) - 2)
        last_z = min(self.size, int((max_z - HEAD_CENTER.z + FACE_SPAN) / self.pixel) + 3)
        grid_z, grid_x = np.meshgrid(self.zs[first_z:last_z], self.xs[first_x:last_x], indexing="ij")
        return (slice(first_z, last_z), slice(first_x, last_x)), grid_x, grid_z

    def composite(self, region, coverage, color):
        target = self.pixels[region]
        alpha = coverage[..., None]
        target[..., :3] = color * alpha + target[..., :3] * (1.0 - alpha)
        target[..., 3:] = alpha + target[..., 3:] * (1.0 - alpha)

    def ellipse_coverage(self, grid_x, grid_z, cx, cz, rx, rz, rotation=0.0):
        dx = grid_x - cx
        dz = grid_z - cz
        local_x = dx * math.cos(rotation) + dz * math.sin(rotation)
        local_z = -dx * math.sin(rotation) + dz * math.cos(rotation)
        distance = np.sqrt((local_x / rx) ** 2 + (local_z / rz) ** 2)
        return np.clip((1.0 - distance) * min(rx, rz) / self.pixel + 0.5, 0.0, 1.0)

    def ellipse(self, cx, cz, rx, rz, color, rotation=0.0, opacity=1.0, clip=None):
        reach = max(rx, rz)
        region, grid_x, grid_z = self.window(cx - reach, cx + reach, cz - reach, cz + reach)
        coverage = self.ellipse_coverage(grid_x, grid_z, cx, cz, rx, rz, rotation) * opacity
        if clip is not None:
            coverage = coverage * self.ellipse_coverage(grid_x, grid_z, *clip)
        self.composite(region, coverage, color)

    def stroke(self, points, widths, color):
        xs = [point[0] for point in points]
        zs = [point[1] for point in points]
        reach = max(widths)
        region, grid_x, grid_z = self.window(min(xs) - reach, max(xs) + reach, min(zs) - reach, max(zs) + reach)
        coverage = np.zeros(grid_x.shape, dtype=np.float32)
        for index in range(len(points) - 1):
            ax, az = points[index]
            bx, bz = points[index + 1]
            sx = bx - ax
            sz = bz - az
            length = max(sx * sx + sz * sz, 1e-12)
            t = np.clip(((grid_x - ax) * sx + (grid_z - az) * sz) / length, 0.0, 1.0)
            distance = np.sqrt((grid_x - ax - t * sx) ** 2 + (grid_z - az - t * sz) ** 2)
            half = (widths[index] + (widths[index + 1] - widths[index]) * t) * 0.5
            coverage = np.maximum(coverage, np.clip((half - distance) / self.pixel + 0.5, 0.0, 1.0))
        self.composite(region, coverage, color)

    def save(self, name):
        os.makedirs(TEXTURE_DIR, exist_ok=True)
        image = bpy.data.images.new(f"{name}_face", self.size, self.size, alpha=True)
        image.pixels.foreach_set(self.pixels.ravel())
        image.filepath_raw = os.path.join(TEXTURE_DIR, f"{name}_face.png")
        image.file_format = "PNG"
        image.save()
        return image


def paint_face(spec, name):
    painter = FacePainter()
    for side in (1.0, -1.0):
        x = 0.072 * side
        painter.ellipse(0.112 * side, 0.962, 0.026, 0.013, hex_rgb("blush"), opacity=0.45)
        if spec["freckles"]:
            for dx, dz in ((-0.011, 0.004), (0.0, -0.006), (0.011, 0.003)):
                painter.ellipse(0.1 * side + dx, 0.985 + dz, 0.0035, 0.0035, hex_rgb("freckle"), opacity=0.8)
        brow = [(x + side * lerp(-0.036, 0.042, step / 9), 1.098 + 0.007 * math.sin(math.pi * step / 11) - 0.004 * step / 9) for step in range(10)]
        painter.stroke(brow, tapered(10, 0.01 if spec["lashes"] else 0.014, 0.004), hex_rgb(spec["slots"]["hair"]))
    smile = [(lerp(-0.022, 0.022, step / 11), 0.946 + 0.007 * (lerp(-1.0, 1.0, step / 11) ** 2)) for step in range(12)]
    painter.stroke(smile, tapered(12, 0.0055, 0.003), hex_rgb("mouth"))
    return painter.save(name)


def face_material(image):
    created = bpy.data.materials.new("face")
    created.use_nodes = True
    nodes = created.node_tree.nodes
    links = created.node_tree.links
    principled = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    principled.inputs["Roughness"].default_value = 1.0
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    clip = nodes.new("ShaderNodeMath")
    clip.operation = "ROUND"
    links.new(texture.outputs["Color"], principled.inputs["Base Color"])
    links.new(texture.outputs["Alpha"], clip.inputs[0])
    links.new(clip.outputs["Value"], principled.inputs["Alpha"])
    created.blend_method = "CLIP"
    return created


def face_overlay(head, image):
    builder = bmesh.new()
    builder.from_mesh(head.data)
    builder.normal_update()
    doomed = [face for face in builder.faces if face.normal.y > -0.15]
    bmesh.ops.delete(builder, geom=doomed, context="FACES")
    loose = [vertex for vertex in builder.verts if not vertex.link_faces]
    bmesh.ops.delete(builder, geom=loose, context="VERTS")
    uv_layer = builder.loops.layers.uv.verify()
    for face in builder.faces:
        for loop in face.loops:
            point = loop.vert.co
            loop[uv_layer].uv = ((point.x + FACE_SPAN) / (2.0 * FACE_SPAN), (point.z - HEAD_CENTER.z + FACE_SPAN) / (2.0 * FACE_SPAN))
    for vertex in builder.verts:
        vertex.co += vertex.normal * 0.0015
    return mesh_object("face", builder, face_material(image))


EYE_RADIUS = 0.045
EYE_Z = 1.035
EYE_X = 0.073


def eyeball_center(tree, side):
    x = EYE_X * side
    hit, _, _, _ = tree.ray_cast(Vector((x, -2.0, EYE_Z)), Vector((0.0, 1.0, 0.0)))
    return Vector((x, hit.y + EYE_RADIUS * 0.5, EYE_Z))


def eye_parts(tree, spec, side):
    center = eyeball_center(tree, side)
    builder = bmesh.new()
    bmesh.ops.create_uvsphere(builder, u_segments=20, v_segments=16, radius=EYE_RADIUS)
    obj = mesh_object("eyeball", builder, material("eye_white"))
    obj.rotation_euler = (math.pi / 2, 0.0, 0.0)
    obj.scale = (1.0, 1.0, 1.08)
    obj.location = center
    apply_transform(obj)
    for slot in ("iris", "pupil"):
        obj.data.materials.append(material(slot))
    gaze = Vector((0.0, -1.0, 0.0))
    for polygon in obj.data.polygons:
        angle = math.degrees((Vector(polygon.center) - center).angle(gaze))
        polygon.material_index = 2 if angle < 22.0 else 1 if angle < 44.0 else 0
    highlight_direction = Vector((-0.4, -1.0, 0.5)).normalized()
    highlight = ellipsoid("eye_highlight", center + highlight_direction * EYE_RADIUS * 1.02, (0.0085, 0.004, 0.0095), material("eye_highlight"), segments=10, rings=6)
    sparkle = ellipsoid("eye_highlight", center + Vector((0.35, -1.0, -0.3)).normalized() * EYE_RADIUS * 1.02, (0.0035, 0.002, 0.0035), material("eye_highlight"), segments=8, rings=5)
    def lid_cut(local_x):
        arch = max(0.0, 1.0 - (local_x / EYE_RADIUS) ** 2)
        return EYE_RADIUS * ((0.42 if spec["lashes"] else 0.4) + 0.36 * arch)
    lid_radius = EYE_RADIUS * 1.1
    builder = bmesh.new()
    bmesh.ops.create_uvsphere(builder, u_segments=20, v_segments=12, radius=lid_radius)
    lid = mesh_object("eyelid", builder, material("skin"))
    lid.scale = (1.0, 1.0, 1.08)
    lid.location = center
    apply_transform(lid)
    lid_builder = bmesh.new()
    lid_builder.from_mesh(lid.data)
    doomed = [face for face in lid_builder.faces if (face.calc_center_median() - center).z < lid_cut((face.calc_center_median() - center).x)]
    bmesh.ops.delete(lid_builder, geom=doomed, context="FACES")
    lid_builder.to_mesh(lid.data)
    lid_builder.free()
    solidify = lid.modifiers.new("Thickness", "SOLIDIFY")
    solidify.thickness = 0.004
    apply_modifier(lid, "Thickness")
    lash_points = []
    for step in range(13):
        angle = math.radians(lerp(222.0, 318.0, step / 12))
        height = lid_cut(0.0)
        for _ in range(3):
            ring = math.sqrt(max(EYE_RADIUS ** 2 - (height / 1.08) ** 2, 1e-6)) + 0.002
            height = lid_cut(math.cos(angle) * ring) - 0.003
        lash_points.append(center + Vector((math.cos(angle) * ring, math.sin(angle) * ring, height)))
    outer_tip = lash_points[0] if side < 0 else lash_points[-1]
    flick = Vector((0.012 * side, 0.004, 0.008 if spec["lashes"] else 0.003))
    if side > 0:
        lash_points.append(outer_tip + flick)
    else:
        lash_points.insert(0, outer_tip + flick)
    count = len(lash_points)
    thickness = 0.0042 if spec["lashes"] else 0.0032
    widths = [thickness * (0.5 + 0.5 * math.sin(math.pi * index / (count - 1)) ** 0.4) for index in range(count)]
    widths[0] = widths[-1] = 0.0
    lashes = sweep("lash_line", lash_points, widths, widths, [point - center for point in lash_points], material("ink"), sides=6)
    return [obj, lid, lashes], [highlight, sparkle]


def build_head_surface():
    builder = bmesh.new()
    bmesh.ops.create_uvsphere(builder, u_segments=36, v_segments=24, radius=1.0)
    for vertex in builder.verts:
        jaw = smoothstep(0.0, -1.0, vertex.co.z) ** 1.4
        vertex.co.x *= HEAD_SCALE.x * (1.0 - 0.2 * jaw)
        vertex.co.y *= HEAD_SCALE.y * (1.0 - 0.06 * jaw)
        vertex.co.z *= HEAD_SCALE.z * (1.0 + 0.06 * jaw)
        vertex.co += HEAD_CENTER
    return mesh_object("head", builder, material("skin"))


def hair_cap(front_cut, side_cut, back_cut):
    cap = ellipsoid("hair_cap", HAIR_CENTER, (HEAD_SCALE.x * 1.04, HEAD_SCALE.y * 1.06, HEAD_SCALE.z * 1.04), material("hair"), segments=28, rings=18)
    for vertex in cap.data.vertices:
        direction = vertex.co - HAIR_CENTER
        angle = math.atan2(direction.y, direction.x)
        front = max(0.0, -math.sin(angle))
        back = max(0.0, math.sin(angle))
        cut = side_cut + (front_cut - side_cut) * front ** 2 + (back_cut - side_cut) * back ** 2
        tuck = smoothstep(cut + 0.01, cut - 0.02, vertex.co.z)
        vertex.co = HAIR_CENTER + direction * lerp(1.0, 0.9, tuck)
    return cap


def lock(name, theta0, phi0, theta1, phi1, width, thickness, lift, curl, steps=10):
    points = []
    widths = []
    thicknesses = []
    references = []
    start = Vector((math.cos(phi0) * math.cos(theta0), math.cos(phi0) * math.sin(theta0), math.sin(phi0)))
    end = Vector((math.cos(phi1) * math.cos(theta1), math.cos(phi1) * math.sin(theta1), math.sin(phi1)))
    for step in range(steps + 1):
        t = step / steps
        direction = start.slerp(end, t) if start.angle(end) > 1e-4 else start
        direction.normalize()
        k = 0.99 + lift * t ** 1.2
        point = HAIR_CENTER + Vector((direction.x * HEAD_SCALE.x * k, direction.y * HEAD_SCALE.y * k, direction.z * HEAD_SCALE.z * k)) + curl * t ** 3
        points.append(point)
        profile = (1.0 - t ** 2.2) ** 0.7
        widths.append(width * profile)
        thicknesses.append(thickness * profile)
        references.append(point - HAIR_CENTER)
    return sweep(name, points, widths, thicknesses, references, material("hair"), sides=7)


def messy_short_hair(spec):
    rng = random.Random(spec["seed"])
    parts = [hair_cap(front_cut=1.13, side_cut=1.06, back_cut=0.93)]
    for index in range(10):
        root_theta = math.radians(70 + rng.uniform(-30, 30))
        end_theta = math.radians(-90 + lerp(-60, 45, index / 9) + rng.uniform(-6, 6))
        front = 1.0 - abs(lerp(-1.0, 1.0, index / 9))
        parts.append(lock("top", root_theta, math.radians(rng.uniform(70, 80)), end_theta, math.radians(lerp(10, 34, front) + rng.uniform(-3, 3)), 0.095, 0.036, 0.16 + front * 0.14, Vector((0.035 + 0.02 * front, -0.035, 0.012 + front * 0.06))))
    for offset in (-38, -26):
        parts.append(lock("fringe", math.radians(-60), math.radians(60), math.radians(-90 + offset), math.radians(rng.uniform(6, 10)), 0.065, 0.028, 0.09, Vector((-0.012, -0.03, -0.004))))
    for side in (1.0, -1.0):
        for index in range(4):
            theta = (0.0 if side > 0 else math.pi) + math.radians(lerp(-45, 40, index / 3)) * side
            parts.append(lock("side", math.radians(90 - 50 * side), math.radians(72), theta, math.radians(rng.uniform(-2, 8)), 0.08, 0.032, 0.13, Vector((math.cos(theta) * 0.025, math.sin(theta) * 0.015, 0.012))))
    for index in range(9):
        theta = math.radians(25 + index * 130 / 8)
        parts.append(lock("back", math.radians(90), math.radians(74), theta + rng.uniform(-0.12, 0.12), math.radians(rng.uniform(-38, -28)), 0.085, 0.034, 0.12, Vector((math.cos(theta) * 0.02, math.sin(theta) * 0.035, 0.03))))
    return parts


def bob_hair(spec):
    rng = random.Random(spec["seed"])
    parts = [hair_cap(front_cut=1.17, side_cut=1.0, back_cut=0.92)]
    for index in range(12):
        theta = math.radians(index * 30.0 + rng.uniform(-6, 6))
        outward = Vector((math.cos(theta), math.sin(theta), 0.0))
        parts.append(lock("crown", theta, math.radians(82), theta + rng.uniform(-0.2, 0.2), math.radians(rng.uniform(30, 40)), 0.09, 0.034, 0.1, outward * 0.01))
    for offset in (-30, -14, 2, 18):
        parts.append(lock("fringe", math.radians(-130), math.radians(70), math.radians(-90 + offset + 24), math.radians(rng.uniform(24, 32)), 0.07, 0.03, 0.07, Vector((0.025, -0.02, 0.01))))
    for index in range(22):
        theta = math.radians(lerp(-40, 220, index / 21) + rng.uniform(-4, 4))
        outward = Vector((math.cos(theta), math.sin(theta), 0.0))
        front = max(0.0, -math.sin(theta))
        parts.append(lock("bob", math.radians(90 - 60 * math.cos(theta)), math.radians(74), theta + rng.uniform(-0.08, 0.08), math.radians(rng.uniform(-74, -66) + front * 16), 0.095, 0.036, 0.18, outward * 0.13 + Vector((0.0, 0.0, 0.1))))
    return parts


def build_head(name, spec):
    head = build_head_surface()
    skin = material("skin")
    shell = [head]
    shell += [ellipsoid("ear", (HEAD_SCALE.x * 0.95 * side, 0.012, 1.03), (0.028, 0.022, 0.042), skin) for side in (1.0, -1.0)]
    shell.append(ellipsoid("nose", (0.0, -HEAD_SCALE.y * 0.92, 0.985), (0.021, 0.02, 0.02), skin))
    hair = messy_short_hair(spec) if spec["hair_style"] == "messy_short" else bob_hair(spec)
    tree = bvh_of(head)
    highlights = []
    for side in (1.0, -1.0):
        parts, shines = eye_parts(tree, spec, side)
        shell += parts
        highlights += shines
    for part in shell + hair + highlights:
        bind_rigid(part, "head")
    face = bind_rigid(face_overlay(head, paint_face(spec, name)), "head")
    return shell + hair, [face] + highlights


def join(objects, name):
    activate(objects[0])
    for obj in objects[1:]:
        obj.select_set(True)
    with bpy.context.temp_override(active_object=objects[0], selected_editable_objects=objects):
        bpy.ops.object.join()
    objects[0].name = name
    objects[0].data.name = name
    return objects[0]


def add_outline(obj, thickness):
    outline = material("outline")
    slots = len(obj.data.materials)
    for _ in range(slots):
        obj.data.materials.append(outline)
    solidify = obj.modifiers.new("Outline", "SOLIDIFY")
    solidify.thickness = thickness
    solidify.offset = 1.0
    solidify.use_flip_normals = True
    solidify.use_rim = False
    solidify.use_quality_normals = True
    solidify.material_offset = slots
    while obj.modifiers.find("Outline") > 0:
        with bpy.context.temp_override(object=obj, active_object=obj):
            bpy.ops.object.modifier_move_up(modifier="Outline")
    apply_modifier(obj, "Outline")


def build_armature(name, spec):
    armature = bpy.data.armatures.new(f"{name}_rig")
    obj = link(bpy.data.objects.new(f"{name}_rig", armature))
    activate(obj)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = {}

    def bone(bone_name, head, tail, parent):
        created = armature.edit_bones.new(bone_name)
        created.head = head
        created.tail = tail
        if parent:
            created.parent = bones[parent]
            created.use_connect = (created.head - bones[parent].tail).length < 1e-4
        bones[bone_name] = created

    bone("root", (0.0, 0.0, 0.0), (0.0, 0.15, 0.0), None)
    bone("hips", (0.0, 0.0, HIP_Z), (0.0, 0.0, 0.78), "root")
    bone("spine", (0.0, 0.0, 0.78), (0.0, 0.0, 0.88), "hips")
    bone("spine.001", (0.0, 0.0, 0.88), (0.0, 0.0, 0.97), "spine")
    bone("chest", (0.0, 0.0, 0.97), (0.0, 0.0, NECK_Z), "spine.001")
    bone("neck", (0.0, 0.0, NECK_Z), (0.0, 0.0, CHIN.z), "chest")
    bone("head", (0.0, 0.0, CHIN.z), (0.0, 0.0, CHIN.z + 0.3), "neck")
    for side, suffix in ((1.0, "L"), (-1.0, "R")):
        direction, shoulder, elbow, wrist = arm_points(spec, side)
        hip, knee, ankle, toe = leg_points(side)
        bone(f"shoulder.{suffix}", (0.03 * side, 0.0, SHOULDER_Z + 0.01), shoulder, "chest")
        bone(f"upper_arm.{suffix}", shoulder, elbow, f"shoulder.{suffix}")
        bone(f"forearm.{suffix}", elbow, wrist, f"upper_arm.{suffix}")
        layout = hand_layout(spec, side)
        bone(f"hand.{suffix}", wrist, layout["knuckle_line"], f"forearm.{suffix}")
        for finger in ("index", "middle", "ring", "pinky", "thumb"):
            knuckle, middle, tip, _ = layout[finger]
            bone(f"{finger}.01.{suffix}", knuckle, middle, f"hand.{suffix}")
            bone(f"{finger}.02.{suffix}", middle, tip, f"{finger}.01.{suffix}")
        bone(f"thigh.{suffix}", hip, knee, "hips")
        bone(f"shin.{suffix}", knee, ankle, f"thigh.{suffix}")
        bone(f"foot.{suffix}", ankle, Vector((LEG_X * side, -0.06, 0.03)), f"shin.{suffix}")
        bone(f"toe.{suffix}", Vector((LEG_X * side, -0.06, 0.03)), Vector((LEG_X * side, -0.15, 0.03)), f"foot.{suffix}")
    bpy.ops.object.mode_set(mode="OBJECT")
    return obj


def bind_body(body, rig):
    for selected in bpy.context.selected_objects:
        selected.select_set(False)
    body.select_set(True)
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")


def build_character(name):
    spec = CHARACTERS[name]
    ACTIVE_SPEC.clear()
    ACTIVE_SPEC.update(spec)
    reset_scene()
    body = build_body(name, spec)
    rig = build_armature(name, spec)
    bind_body(body, rig)
    pieces = outfit_pieces(body, spec) + sneaker(1.0) + sneaker(-1.0)
    for piece in pieces:
        piece.parent = None
        piece.modifiers.clear()
    body = join([body] + pieces, name)
    add_outline(body, OUTLINE_THICKNESS)
    shell, features = build_head(name, spec)
    head = join(shell, "head_shell")
    add_outline(head, OUTLINE_THICKNESS / HEAD_GROWTH)
    head = join([head] + features, "head_parts")
    for vertex in head.data.vertices:
        vertex.co = to_world_head(vertex.co)
    merged = join([body, head], name)
    merged.parent = rig
    return merged, rig


def export(name, mesh, rig):
    os.makedirs(SOURCE_DIR, exist_ok=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE_DIR, f"{name}.blend"))
    for selected in bpy.context.selected_objects:
        selected.select_set(False)
    mesh.select_set(True)
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(
        filepath=os.path.join(EXPORT_DIR, f"{name}.glb"),
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_skins=True,
        export_animations=False,
        export_yup=True,
    )


def report(name, mesh):
    triangles = sum(len(polygon.vertices) - 2 for polygon in mesh.data.polygons)
    names = [slot.material.name for slot in mesh.material_slots]
    top = max(vertex.co.z for vertex in mesh.data.vertices)
    print(f"character_built name={name} triangles={triangles} height={top:.3f} materials={sorted(set(names))}")


def main():
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    selected = arguments or list(CHARACTERS)
    for name in selected:
        mesh, rig = build_character(name)
        report(name, mesh)
        export(name, mesh, rig)


if __name__ == "__main__":
    main()
