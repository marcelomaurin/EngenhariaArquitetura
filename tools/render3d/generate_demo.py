"""Generate a small two-storey architectural GLB for the reference adapter."""
import bpy, sys
from pathlib import Path
root=Path(sys.argv[sys.argv.index("--")+1]).resolve()
root.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
def material(name,color,rough,metal=0):
    m=bpy.data.materials.new(name); m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*color,1); p.inputs["Roughness"].default_value=rough; p.inputs["Metallic"].default_value=metal
    return m
wall=material("Reboco",(0.75,0.72,0.62),0.65)
slab=material("Concreto",(0.25,0.28,0.30),0.8)
wood=material("Madeira",(0.36,0.14,0.06),0.45)
glass=material("Vidro azul demonstrativo",(0.12,0.35,0.48),0.15,0.25)
grass=material("Terreno",(0.18,0.30,0.12),0.9)
def box(name,center,size,mat):
    bpy.ops.mesh.primitive_cube_add(size=1,location=center)
    o=bpy.context.object; o.name=name; o.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(mat)
for z in [0,2.8,5.6]: box("Laje",(3,2,z),(6.2,4.2,0.18),slab)
for z in [1.4,4.2]:
    box("Parede fundos",(3,4,z),(6,0.18,2.62),wall)
    box("Parede esquerda",(0,2,z),(0.18,4,2.62),wall)
    box("Parede direita",(6,2,z),(0.18,4,2.62),wall)
    for x,w in [(0.6,1.2),(3.0,1.2),(5.4,1.2)]: box("Fachada",(x,0,z),(w,0.18,2.62),wall)
    for x in [1.8,4.2]:
        box("Peitoril",(x,0,z-0.95),(1.2,0.18,0.72),wall)
        box("Verga",(x,0,z+0.95),(1.2,0.18,0.72),wall)
        box("Janela",(x,0,z),(1.2,0.08,1.16),glass if z>2 else wood)
box("Terreno",(3,2,-0.22),(20,20,0.2),grass)
bpy.ops.export_scene.gltf(filepath=str(root/"maquete.glb"),export_format="GLB")
