import bpy
import os
import sys

# Clear all existing objects in scene
bpy.ops.wm.read_factory_settings(use_empty=True)

font_path = "K:/assets/fonts/BebasNeue-Regular.ttf"
if not os.path.exists(font_path):
    print(f"Font not found: {font_path}")
    sys.exit(1)

loaded_font = bpy.data.fonts.load(font_path)

# Create 3D Text Curve for character '2'
curve_data = bpy.data.curves.new(name="Char_2", type='FONT')
curve_data.body = "2"
curve_data.font = loaded_font
curve_data.size = 1.0
curve_data.extrude = 0.08      # 3D depth
curve_data.bevel_depth = 0.035  # Bevel width
curve_data.bevel_resolution = 0 # 0 gives clean chiseled chamfer facets!

obj = bpy.data.objects.new("Char_2_Obj", curve_data)
bpy.context.scene.collection.objects.link(obj)

# Convert to mesh to get exact 3D geometry
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
bpy.ops.object.convert(target='MESH')

mesh = obj.data
print(f"Mesh generated: {len(mesh.vertices)} vertices, {len(mesh.polygons)} polygons")

# Inspect sample vertices and normals
z_vals = [v.co.z for v in mesh.vertices]
print(f"Z min: {min(z_vals):.4f}, Z max: {max(z_vals):.4f}")

# Count normal directions
normals_z = [p.normal.z for p in mesh.polygons]
front_bevel = [n for n in normals_z if n > 0.1 and n < 0.99]
front_flat = [n for n in normals_z if n >= 0.99]
sides = [n for n in normals_z if abs(n) <= 0.1]
back = [n for n in normals_z if n < -0.1]

print(f"Front flat faces: {len(front_flat)}, Front bevel facets: {len(front_bevel)}, Side faces: {len(sides)}, Back faces: {len(back)}")
