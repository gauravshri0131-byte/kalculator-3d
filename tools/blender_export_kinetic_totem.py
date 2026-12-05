"""
Blender / Standalone Python Asset Pipeline for Not Boring Style 3D Kinetic Totem.

Can be run in Blender:
    blender --background --python tools/blender_export_kinetic_totem.py -- assets/models/kinetic_totem.glb

Or run standalone in Python:
    python tools/blender_export_kinetic_totem.py assets/models/kinetic_totem.glb
"""

import sys
import os
import math
import struct
import json

def run_blender_export(output_glb_path):
    import bpy

    # Clear existing scene
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene

    # 1. Create Materials
    mat_obsidian = bpy.data.materials.new(name="Mat_Obsidian")
    mat_obsidian.use_nodes = True
    bsdf_obsidian = mat_obsidian.node_tree.nodes.get("Principled BSDF")
    if bsdf_obsidian:
        bsdf_obsidian.inputs["Base Color"].default_value = (0.09, 0.09, 0.11, 1.0) # #17171C
        bsdf_obsidian.inputs["Roughness"].default_value = 0.45
        bsdf_obsidian.inputs["Metallic"].default_value = 0.05

    mat_orange = bpy.data.materials.new(name="Mat_Orange")
    mat_orange.use_nodes = True
    bsdf_orange = mat_orange.node_tree.nodes.get("Principled BSDF")
    if bsdf_orange:
        bsdf_orange.inputs["Base Color"].default_value = (1.0, 0.33, 0.0, 1.0) # #FF5400
        bsdf_orange.inputs["Roughness"].default_value = 0.35
        bsdf_orange.inputs["Metallic"].default_value = 0.0

    mat_white = bpy.data.materials.new(name="Mat_White")
    mat_white.use_nodes = True
    bsdf_white = mat_white.node_tree.nodes.get("Principled BSDF")
    if bsdf_white:
        bsdf_white.inputs["Base Color"].default_value = (0.93, 0.94, 0.96, 1.0) # #EEEEF5
        bsdf_white.inputs["Roughness"].default_value = 0.30
        bsdf_white.inputs["Metallic"].default_value = 0.0

    # 2. Create Outer Gyro Ring (Stylized Low-Poly Beveled Torus)
    bpy.ops.mesh.primitive_torus_add(
        major_radius=1.35,
        minor_radius=0.28,
        major_segments=24,
        minor_segments=8,
        location=(0, 0, 0)
    )
    ring = bpy.context.active_object
    ring.name = "Kinetic_Ring"
    ring.data.materials.append(mat_obsidian)

    # 3. Create Inner Jewel Totem (Low-poly Icosahedron)
    bpy.ops.mesh.primitive_ico_sphere_add(
        subdivisions=1,
        radius=0.72,
        location=(0, 0, 0)
    )
    jewel = bpy.context.active_object
    jewel.name = "Kinetic_Jewel"
    jewel.data.materials.append(mat_orange)

    # 4. Create Tactile Accent Pins / Notches
    for i in range(4):
        angle = i * (math.pi / 2)
        px = math.cos(angle) * 1.35
        py = math.sin(angle) * 1.35
        bpy.ops.mesh.primitive_cylinder_add(
            radius=0.12,
            depth=0.70,
            vertices=6,
            location=(px, py, 0)
        )
        pin = bpy.context.active_object
        pin.name = f"Pin_{i}"
        pin.data.materials.append(mat_white)
        pin.parent = ring

    jewel.parent = ring

    # 5. Create Keyframe Animations
    scene.frame_start = 1
    scene.frame_end = 60

    # Animation 1: Idle Hover and Slow Rotation
    ring.rotation_euler = (0, 0, 0)
    ring.keyframe_insert(data_path="rotation_euler", frame=1)
    ring.location = (0, 0, 0)
    ring.keyframe_insert(data_path="location", frame=1)

    ring.rotation_euler = (0.15, math.pi, 0.08)
    ring.location = (0, 0, 0.1)
    ring.keyframe_insert(data_path="rotation_euler", frame=30)
    ring.keyframe_insert(data_path="location", frame=30)

    ring.rotation_euler = (0, math.pi * 2, 0)
    ring.location = (0, 0, 0)
    ring.keyframe_insert(data_path="rotation_euler", frame=60)
    ring.keyframe_insert(data_path="location", frame=60)

    # Ensure output dir exists
    os.makedirs(os.path.dirname(os.path.abspath(output_glb_path)), exist_ok=True)

    # 6. Export to GLB
    bpy.ops.export_scene.gltf(
        filepath=output_glb_path,
        export_format='GLB',
        export_animations=True,
        export_materials='EXPORT',
        export_cameras=False,
        export_lights=False
    )
    print(f"[Blender] Successfully exported GLB to: {output_glb_path}")


def run_standalone_export(output_glb_path):
    """
    Constructs a pristine binary glTF 2.0 (.glb) mesh with PBR materials and 
    animation tracks without external C++ or Blender dependencies.
    """
    print(f"[Standalone] Generating 3D Kinetic Totem GLB: {output_glb_path}")

    # Geometry Generation:
    # Part A: Outer Gyro Ring (Toroid with 24 major segments, 8 minor segments)
    # Part B: Inner Multifaceted Icosahedron Core
    vertices = []
    normals = []
    colors = []
    indices = []

    # 1. Torus Gyro Ring
    major_segments = 24
    minor_segments = 8
    R = 1.35
    r = 0.28
    obsidian_color = [0.12, 0.12, 0.15, 1.0] # High contrast matte obsidian

    ring_start_idx = len(vertices)
    for i in range(major_segments):
        u = i * (2.0 * math.pi / major_segments)
        cos_u = math.cos(u)
        sin_u = math.sin(u)
        for j in range(minor_segments):
            v = j * (2.0 * math.pi / minor_segments)
            cos_v = math.cos(v)
            sin_v = math.sin(v)

            # Vertex coordinates (Z-up in Blender / Y-up in glTF)
            x = (R + r * cos_v) * cos_u
            z = (R + r * cos_v) * sin_u
            y = r * sin_v

            # Normal vector
            nx = cos_v * cos_u
            nz = cos_v * sin_u
            ny = sin_v

            vertices.append((x, y, z))
            normals.append((nx, ny, nz))
            colors.append(obsidian_color)

    for i in range(major_segments):
        next_i = (i + 1) % major_segments
        for j in range(minor_segments):
            next_j = (j + 1) % minor_segments
            i0 = ring_start_idx + i * minor_segments + j
            i1 = ring_start_idx + next_i * minor_segments + j
            i2 = ring_start_idx + next_i * minor_segments + next_j
            i3 = ring_start_idx + i * minor_segments + next_j
            indices.extend([i0, i1, i2, i0, i2, i3])

    # 2. Inner Icosahedron Jewel Core (Electric Safety Orange)
    jewel_start_idx = len(vertices)
    orange_color = [1.0, 0.35, 0.0, 1.0] # Electric safety orange
    phi = (1.0 + math.sqrt(5.0)) / 2.0
    scale = 0.52

    ico_base_vertices = [
        (-1,  phi, 0), ( 1,  phi, 0), (-1, -phi, 0), ( 1, -phi, 0),
        ( 0, -1,  phi), ( 0,  1,  phi), ( 0, -1, -phi), ( 0,  1, -phi),
        ( phi, 0, -1), ( phi, 0,  1), (-phi, 0, -1), (-phi, 0,  1)
    ]

    for (vx, vy, vz) in ico_base_vertices:
        length = math.sqrt(vx*vx + vy*vy + vz*vz)
        nx = vx / length
        ny = vy / length
        nz = vz / length
        vertices.append((nx * scale, ny * scale, nz * scale))
        normals.append((nx, ny, nz))
        colors.append(orange_color)

    ico_faces = [
        (0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11),
        (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
        (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9),
        (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)
    ]

    for (f0, f1, f2) in ico_faces:
        indices.extend([
            jewel_start_idx + f0,
            jewel_start_idx + f1,
            jewel_start_idx + f2
        ])

    # 3. Four Tactile Accent Studs (Platinum White)
    white_color = [0.94, 0.95, 0.98, 1.0]
    for angle_deg in [0, 90, 180, 270]:
        rad = math.radians(angle_deg)
        cx = math.cos(rad) * 1.35
        cz = math.sin(rad) * 1.35
        stud_start = len(vertices)
        
        # 5-vertex pyramid stud
        stud_verts = [
            (cx - 0.08, 0.12, cz - 0.08),
            (cx + 0.08, 0.12, cz - 0.08),
            (cx + 0.08, 0.12, cz + 0.08),
            (cx - 0.08, 0.12, cz + 0.08),
            (cx, 0.32, cz) # apex
        ]
        for v in stud_verts:
            vertices.append(v)
            normals.append((0, 1.0, 0))
            colors.append(white_color)

        indices.extend([
            stud_start + 0, stud_start + 1, stud_start + 4,
            stud_start + 1, stud_start + 2, stud_start + 4,
            stud_start + 2, stud_start + 3, stud_start + 4,
            stud_start + 3, stud_start + 0, stud_start + 4,
            stud_start + 0, stud_start + 2, stud_start + 1,
            stud_start + 0, stud_start + 3, stud_start + 2
        ])

    # Convert to binary buffers
    # Positions: Vec3 float32
    pos_bytes = bytearray()
    min_pos = [float('inf')] * 3
    max_pos = [float('-inf')] * 3
    for v in vertices:
        for i in range(3):
            min_pos[i] = min(min_pos[i], v[i])
            max_pos[i] = max(max_pos[i], v[i])
        pos_bytes.extend(struct.pack('<3f', *v))

    # Normals: Vec3 float32
    norm_bytes = bytearray()
    for n in normals:
        norm_bytes.extend(struct.pack('<3f', *n))

    # Colors: Vec4 float32
    color_bytes = bytearray()
    for c in colors:
        color_bytes.extend(struct.pack('<4f', *c))

    # Indices: uint16
    idx_bytes = bytearray()
    for idx in indices:
        idx_bytes.extend(struct.pack('<H', idx))

    # 4. Animation Tracks:
    # Channel 1: Rotation around Y-axis (Quaternion: x, y, z, w)
    # Keyframe times: 0.0s, 1.0s, 2.0s, 3.0s, 4.0s
    anim_time_keys = [0.0, 1.0, 2.0, 3.0, 4.0]
    anim_times_bytes = bytearray()
    for t in anim_time_keys:
        anim_times_bytes.extend(struct.pack('<f', t))

    # Rotation quaternions
    anim_rot_bytes = bytearray()
    for t in anim_time_keys:
        angle = t * (math.pi / 2.0) # 0 to 2*pi
        half = angle / 2.0
        qy = math.sin(half)
        qw = math.cos(half)
        anim_rot_bytes.extend(struct.pack('<4f', 0.0, qy, 0.0, qw))

    # Channel 2: Vertical floating translation
    anim_trans_bytes = bytearray()
    for t in anim_time_keys:
        ty = math.sin(t * (math.pi / 2.0)) * 0.12
        anim_trans_bytes.extend(struct.pack('<3f', 0.0, ty, 0.0))

    # Channel 3: Tactile scale bounce
    anim_scale_bytes = bytearray()
    for t in anim_time_keys:
        s = 1.0 + math.sin(t * math.pi) * 0.06
        anim_scale_bytes.extend(struct.pack('<3f', s, s, s))

    # Assemble Binary Buffer with proper 4-byte alignment
    def align_4(b):
        pad = (4 - (len(b) % 4)) % 4
        return b + b'\x00' * pad

    buffer_data = bytearray()
    
    offset_pos = len(buffer_data)
    buffer_data.extend(align_4(pos_bytes))
    len_pos = len(pos_bytes)

    offset_norm = len(buffer_data)
    buffer_data.extend(align_4(norm_bytes))
    len_norm = len(norm_bytes)

    offset_color = len(buffer_data)
    buffer_data.extend(align_4(color_bytes))
    len_color = len(color_bytes)

    offset_idx = len(buffer_data)
    buffer_data.extend(align_4(idx_bytes))
    len_idx = len(idx_bytes)

    offset_anim_times = len(buffer_data)
    buffer_data.extend(align_4(anim_times_bytes))
    len_anim_times = len(anim_times_bytes)

    offset_anim_rot = len(buffer_data)
    buffer_data.extend(align_4(anim_rot_bytes))
    len_anim_rot = len(anim_rot_bytes)

    offset_anim_trans = len(buffer_data)
    buffer_data.extend(align_4(anim_trans_bytes))
    len_anim_trans = len(anim_trans_bytes)

    offset_anim_scale = len(buffer_data)
    buffer_data.extend(align_4(anim_scale_bytes))
    len_anim_scale = len(anim_scale_bytes)

    # glTF JSON manifest
    gltf = {
        "asset": {
            "version": "2.0",
            "generator": "Not Boring 3D Asset Generator (Blender/Python Pipeline)"
        },
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [
            {
                "name": "Kinetic_Totem_Root",
                "mesh": 0,
                "rotation": [0.0, 0.0, 0.0, 1.0],
                "translation": [0.0, 0.0, 0.0],
                "scale": [1.0, 1.0, 1.0]
            }
        ],
        "materials": [
            {
                "name": "Matte_Material",
                "pbrMetallicRoughness": {
                    "metallicFactor": 0.05,
                    "roughnessFactor": 0.42
                },
                "doubleSided": True
            }
        ],
        "meshes": [
            {
                "name": "Kinetic_Totem_Mesh",
                "primitives": [
                    {
                        "attributes": {
                            "POSITION": 0,
                            "NORMAL": 1,
                            "COLOR_0": 2
                        },
                        "indices": 3,
                        "material": 0,
                        "mode": 4 # TRIANGLES
                    }
                ]
            }
        ],
        "animations": [
            {
                "name": "Kinetic_Idle_Rotation",
                "samplers": [
                    {"input": 4, "interpolation": "LINEAR", "output": 5},
                    {"input": 4, "interpolation": "LINEAR", "output": 6},
                    {"input": 4, "interpolation": "LINEAR", "output": 7}
                ],
                "channels": [
                    {"sampler": 0, "target": {"node": 0, "path": "rotation"}},
                    {"sampler": 1, "target": {"node": 0, "path": "translation"}},
                    {"sampler": 2, "target": {"node": 0, "path": "scale"}}
                ]
            }
        ],
        "accessors": [
            # 0: POSITION
            {
                "bufferView": 0,
                "componentType": 5126, # FLOAT
                "count": len(vertices),
                "type": "VEC3",
                "max": max_pos,
                "min": min_pos
            },
            # 1: NORMAL
            {
                "bufferView": 1,
                "componentType": 5126, # FLOAT
                "count": len(normals),
                "type": "VEC3"
            },
            # 2: COLOR_0
            {
                "bufferView": 2,
                "componentType": 5126, # FLOAT
                "count": len(colors),
                "type": "VEC4"
            },
            # 3: INDICES
            {
                "bufferView": 3,
                "componentType": 5123, # UNSIGNED_SHORT
                "count": len(indices),
                "type": "SCALAR"
            },
            # 4: ANIMATION TIME KEYS
            {
                "bufferView": 4,
                "componentType": 5126,
                "count": len(anim_time_keys),
                "type": "SCALAR",
                "min": [anim_time_keys[0]],
                "max": [anim_time_keys[-1]]
            },
            # 5: ANIMATION ROTATION
            {
                "bufferView": 5,
                "componentType": 5126,
                "count": len(anim_time_keys),
                "type": "VEC4"
            },
            # 6: ANIMATION TRANSLATION
            {
                "bufferView": 6,
                "componentType": 5126,
                "count": len(anim_time_keys),
                "type": "VEC3"
            },
            # 7: ANIMATION SCALE
            {
                "bufferView": 7,
                "componentType": 5126,
                "count": len(anim_time_keys),
                "type": "VEC3"
            }
        ],
        "bufferViews": [
            {"buffer": 0, "byteOffset": offset_pos, "byteLength": len_pos, "target": 34962},
            {"buffer": 0, "byteOffset": offset_norm, "byteLength": len_norm, "target": 34962},
            {"buffer": 0, "byteOffset": offset_color, "byteLength": len_color, "target": 34962},
            {"buffer": 0, "byteOffset": offset_idx, "byteLength": len_idx, "target": 34963},
            {"buffer": 0, "byteOffset": offset_anim_times, "byteLength": len_anim_times},
            {"buffer": 0, "byteOffset": offset_anim_rot, "byteLength": len_anim_rot},
            {"buffer": 0, "byteOffset": offset_anim_trans, "byteLength": len_anim_trans},
            {"buffer": 0, "byteOffset": offset_anim_scale, "byteLength": len_anim_scale}
        ],
        "buffers": [
            {"byteLength": len(buffer_data)}
        ]
    }

    # Encode glTF JSON
    json_bytes = json.dumps(gltf, separators=(',', ':')).encode('utf-8')
    pad_json = (4 - (len(json_bytes) % 4)) % 4
    json_bytes += b' ' * pad_json

    total_glb_size = 12 + 8 + len(json_bytes) + 8 + len(buffer_data)

    # 12-byte GLB Header
    header = struct.pack('<4sII', b'glTF', 2, total_glb_size)
    # JSON Chunk Header
    json_chunk_header = struct.pack('<I4s', len(json_bytes), b'JSON')
    # BIN Chunk Header
    bin_chunk_header = struct.pack('<I4s', len(buffer_data), b'BIN\x00')

    os.makedirs(os.path.dirname(os.path.abspath(output_glb_path)), exist_ok=True)
    with open(output_glb_path, 'wb') as f:
        f.write(header)
        f.write(json_chunk_header)
        f.write(json_bytes)
        f.write(bin_chunk_header)
        f.write(buffer_data)

    print(f"[Standalone] Successfully created valid glTF 2.0 GLB ({len(vertices)} verts, {len(indices)//3} tris, size: {total_glb_size} bytes)")


def main():
    target_path = "assets/models/kinetic_totem.glb"
    if len(sys.argv) > 1 and not sys.argv[1].startswith('-'):
        target_path = sys.argv[1]

    # Detect if running under Blender or standard Python
    try:
        import bpy
        print("[Pipeline] Running in Blender environment...")
        run_blender_export(target_path)
    except ImportError:
        print("[Pipeline] Running in Standalone Python environment...")
        run_standalone_export(target_path)

if __name__ == "__main__":
    main()
