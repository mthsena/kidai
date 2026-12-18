"""Run from the repository root with Blender in background mode. Reads GLBs only."""
import csv
import math
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Vector

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / ".claude/artifacts/etapa_12"
CLIPS = ("idle", "walk", "run", "jump", "wave", "dance", "yes", "no")
SKINS = sorted((ROOT / "assets/characters").glob("*/*.glb"))
SAMPLES = 25
OUT.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 30


def sample(mesh, frame):
    scene.frame_set(math.floor(frame), subframe=frame % 1)
    obj = mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
    vertices = obj.data.vertices
    xyz = np.empty(3 * len(vertices), dtype=np.float32)
    vertices.foreach_get("co", xyz)
    world = np.asarray(obj.matrix_world)
    return xyz.reshape(-1, 3) @ world[:3, :3].T + world[:3, 3]


def snapshot(mesh, pose, row, column):
    copy = mesh.data.copy()
    copy.vertices.foreach_set("co", pose.astype(np.float32).ravel())
    copy.update()
    obj = bpy.data.objects.new(CLIPS[column], copy)
    scene.collection.objects.link(obj)
    angles = [-28, -85, 75, -30, 0, 25, 65, 0]
    rotation = Matrix.Rotation(math.radians(angles[column]), 4, "Z")
    points = pose @ np.asarray(rotation)[:3, :3].T
    center = (points.min(axis=0) + points.max(axis=0)) / 2
    size = max(np.ptp(points[:, 0]), np.ptp(points[:, 2]))
    obj.matrix_world = (Matrix.Translation((column * 2, 0, -row * 2))
                        @ Matrix.Scale(1.85 / size, 4) @ Matrix.Translation(-Vector(center)) @ rotation)


def inspect(path, row):
    previous = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    imported = set(bpy.data.objects) - previous
    rig = next(o for o in imported if o.type == "ARMATURE")
    mesh = max((o for o in imported if o.type == "MESH"), key=lambda o: len(o.data.vertices))
    data = rig.animation_data
    actions = {track.name: track.strips[0].action for track in data.nla_tracks}
    data.use_nla = False
    skin = f"{path.parent.name}_{path.stem}"
    for column, name in enumerate(CLIPS):
        action = actions[name]
        data.action = action
        data.action_slot = action.slots[0]
        start, end = action.frame_range
        poses = np.stack([sample(mesh, f) for f in np.linspace(start, end, SAMPLES)])
        if not np.isfinite(poses).all() or end <= start:
            raise ValueError(f"{skin} {name} failed")
        distances = np.linalg.norm(poses - poses[0], axis=2)
        movement = distances.max()
        if movement < 0.0001:
            raise ValueError(f"{skin} {name} static mesh")
        key = int(np.argmax(distances.max(axis=1))) if name not in ("walk", "run") else 4
        snapshot(mesh, poses[key], row, column)
        feet = poses[:, :, 2].min(axis=1)
        yield [skin, name, len(rig.data.bones), len(mesh.data.loop_triangles),
               round((end - start) / scene.render.fps, 3), SAMPLES, round(movement, 4),
               round(feet.min(), 4), round(feet.max(), 4), round(distances[-1].max(), 4)]
    for obj in imported:
        bpy.data.objects.remove(obj, do_unlink=True)


with (OUT / "medidas.csv").open("w", newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["skin", "clip", "bones", "triangles", "seconds", "samples", "max_motion_m",
                     "lowest_min_m", "lowest_max_m", "max_seam_m"])
    for row, path in enumerate(SKINS):
        writer.writerows(inspect(path, row))
        file.flush()

scene.render.engine = "CYCLES"
scene.cycles.samples = 3
scene.cycles.use_denoising = False
scene.cycles.max_bounces = 1
scene.world = bpy.data.worlds.new("Studio")
scene.world.use_nodes = True
scene.world.node_tree.nodes.get("Background").inputs[0].default_value = (0.8, 0.86, 0.95, 1)
bpy.ops.object.light_add(type="SUN", rotation=(math.radians(55), 0, math.radians(-25)))
bpy.context.object.data.energy = 2.2
bpy.ops.object.camera_add(location=(len(CLIPS)-1, -20, 1-len(SKINS)), rotation=(math.pi/2, 0, 0))
scene.camera = bpy.context.object
scene.camera.data.type = "ORTHO"
scene.camera.data.ortho_scale = 2 * max(len(SKINS), len(CLIPS))
scene.render.resolution_x = 168 * len(CLIPS)
scene.render.resolution_y = 168 * len(SKINS)
scene.render.resolution_percentage = 100
scene.render.filepath = str(OUT / "poses.png")
bpy.ops.render.render(write_still=True)
