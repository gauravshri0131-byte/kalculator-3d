import bpy
import os
import math

bpy.ops.wm.read_factory_settings(use_empty=True)

# Scene setup
scene = bpy.context.scene
scene.render.resolution_x = 720
scene.render.resolution_y = 720
scene.render.film_transparent = True
scene.view_settings.view_transform = 'Standard'

# Load font
font_path = "K:/assets/fonts/BebasNeue-Regular.ttf"
loaded_font = bpy.data.fonts.load(font_path)

# Text Curve
curve = bpy.data.curves.new(name="TextCurve", type='FONT')
curve.body = "25%"
curve.font = loaded_font
curve.size = 1.0
curve.extrude = 0.075           # 3D side wall depth
curve.bevel_depth = 0.032       # Chiseled bevel width
curve.bevel_resolution = 0      # Crisp chamfer / facet
curve.align_x = 'CENTER'
curve.align_y = 'CENTER'

obj = bpy.data.objects.new("TextObj", curve)
scene.collection.objects.link(obj)

# Position text
obj.location = (0, 0, 0)
obj.rotation_euler = (math.radians(90), 0, 0) # Orient facing Y or Z

# Material
mat = bpy.data.materials.new(name="DigitMat")
mat.use_nodes = True
nodes = mat.node_tree.nodes
principled = nodes.get("Principled BSDF")
if principled:
    # Off-white / light silver-grey matte
    principled.inputs["Base Color"].default_value = (0.88, 0.90, 0.94, 1.0)
    principled.inputs["Roughness"].default_value = 0.35
    if "Metallic" in principled.inputs:
        principled.inputs["Metallic"].default_value = 0.05
obj.data.materials.append(mat)

# Camera
cam_data = bpy.data.cameras.new(name="Camera")
cam_data.type = 'ORTHO'
cam_data.ortho_scale = 1.6
cam_obj = bpy.data.objects.new("Camera", cam_data)
# Slight angle from above and slightly right/left to match the reference isometric perspective
cam_obj.location = (-0.08, -3.0, 0.35)
cam_obj.rotation_euler = (math.radians(84), 0, math.radians(-1.5))
scene.collection.objects.link(cam_obj)
scene.camera = cam_obj

# Lights
# 1. Main Key Light (Top-left)
light_data = bpy.data.lights.new(name="KeyLight", type='SUN')
light_data.energy = 3.5
light_obj = bpy.data.objects.new("KeyLight", light_data)
light_obj.rotation_euler = (math.radians(45), math.radians(-30), math.radians(45))
scene.collection.objects.link(light_obj)

# 2. Ambient Fill Light
fill_data = bpy.data.lights.new(name="FillLight", type='SUN')
fill_data.energy = 1.0
fill_obj = bpy.data.objects.new("FillLight", fill_data)
fill_obj.rotation_euler = (math.radians(70), math.radians(40), math.radians(-60))
scene.collection.objects.link(fill_obj)

# Render to artifact directory
output_path = "C:/Users/khatr/.gemini/antigravity/brain/909ebb19-145c-49a3-9248-14e740135621/blender_render_25percent.png"
scene.render.filepath = output_path
bpy.ops.render.render(write_still=True)
print(f"Rendered to {output_path}")
