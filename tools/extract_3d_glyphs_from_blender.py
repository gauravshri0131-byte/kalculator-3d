import bpy
import json
import os
import math

bpy.ops.wm.read_factory_settings(use_empty=True)

font_path = "K:/assets/fonts/BarlowCondensed-ExtraBold.ttf"
loaded_font = bpy.data.fonts.load(font_path)

chars = [
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
    '.', ',', '-', '+', '%', '=',
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
    'r', 'o'
]
glyph_library = {}

for ch in chars:
    # Clear scene
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for mesh in list(bpy.data.meshes):
        bpy.data.meshes.remove(mesh, do_unlink=True)
    for curve in list(bpy.data.curves):
        bpy.data.curves.remove(curve, do_unlink=True)

    curve_data = bpy.data.curves.new(name=f"Char_{ch}", type='FONT')
    curve_data.body = ch
    curve_data.font = loaded_font
    curve_data.size = 1.0
    # True 3D Extrusion and Bevel settings matching reference
    curve_data.extrude = 0.080       # 3D extrusion side depth (~8%)
    curve_data.bevel_depth = 0.020   # Bevel chamfer width (~2%)
    curve_data.bevel_resolution = 0  # 0 = crisp chiseled chamfer facet

    obj = bpy.data.objects.new(f"Obj_{ch}", curve_data)
    bpy.context.scene.collection.objects.link(obj)

    # Convert to MESH
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.convert(target='MESH')

    mesh = obj.data

    # Bounding box
    xs = [v.co.x for v in mesh.vertices]
    ys = [v.co.y for v in mesh.vertices]
    zs = [v.co.z for v in mesh.vertices]
    
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)
    min_z, max_z = min(zs), max(zs)
    advance = max_x - min_x

    # Vertices
    vertices = [[round(v.co.x - min_x, 5), round(v.co.y, 5), round(v.co.z, 5)] for v in mesh.vertices]

    # Classify faces
    front_cap_faces = []
    front_bevel_faces = []
    side_faces = []

    for poly in mesh.polygons:
        pts = list(poly.vertices)
        normal = [round(poly.normal.x, 4), round(poly.normal.y, 4), round(poly.normal.z, 4)]
        nz = poly.normal.z

        # Skip back faces (pointing away from viewer into the phone)
        if nz < -0.05:
            continue

        face_data = {
            "indices": pts,
            "normal": normal,
        }

        if nz >= 0.95:
            front_cap_faces.append(face_data)
        elif nz > 0.05:
            front_bevel_faces.append(face_data)
        else:
            side_faces.append(face_data)

    glyph_library[ch] = {
        "advance": round(advance + 0.04, 4),
        "width": round(max_x - min_x, 4),
        "height": round(max_y - min_y, 4),
        "min_y": round(min_y, 4),
        "max_y": round(max_y, 4),
        "depth": round(max_z - min_z, 4),
        "vertices": vertices,
        "front_cap_faces": front_cap_faces,
        "front_bevel_faces": front_bevel_faces,
        "side_faces": side_faces,
    }
    print(f"Extracted '{ch}': {len(vertices)} verts, {len(front_cap_faces)} caps, {len(front_bevel_faces)} bevels, {len(side_faces)} sides")

output_file = "K:/assets/geometry/glyph_3d_meshes.json"
os.makedirs("K:/assets/geometry", exist_ok=True)
with open(output_file, "w") as f:
    json.dump(glyph_library, f)

print(f"Successfully exported {len(glyph_library)} glyphs to {output_file} ({os.path.getsize(output_file)} bytes)")
