"""Bake an original tabletop receiver in Blender. Pass the local material library after --."""
import bpy
import math
import sys
from pathlib import Path

bpy.ops.wm.read_factory_settings(use_empty=True)
with bpy.data.libraries.load(sys.argv[-1]) as (available, requested):
    requested.materials=['Black Plastic']
plastic=requested.materials[0]
assert plastic and plastic.use_nodes


def paint(name,c):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(*c,1.)
    return m


brass=paint('Brushed brass',(.66,.33,.095))
case=paint('Emergency red',(.60,.073,.018))
dial=paint('Tuner',(.018,.055,.052))
ivory=paint('Markings',(.86,.77,.56))
parts=[]

def part(p,d,mat,round_part=False,bevel=.001):
    if round_part:
        bpy.ops.mesh.primitive_cylinder_add(vertices=48,location=p,rotation=(math.pi/2,0,0))
    else:
        bpy.ops.mesh.primitive_cube_add(location=p)
    ob=bpy.context.object
    ob.dimensions=d
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    ob.data.materials.append(mat)
    if bevel:
        mod=ob.modifiers.new('Rolled edges','BEVEL')
        mod.width=bevel
        mod.segments=3
        bpy.ops.object.modifier_apply(modifier=mod.name)
    parts.append(ob)
    return ob


part((0,0,.117),(.39,.127,.23),case,bevel=.023)
part((0,-.064,.117),(.364,.015,.199),plastic,bevel=.007)
part((-.076,-.073,.116),(.171,.013,.171),brass,True)
part((-.076,-.082,.116),(.159,.01,.159),dial,True)
for i in range(-12,13):
    part((-.076,-.09,.116+i*.006),(2*math.sqrt(.079**2-(i*.006)**2),.004,.0033),plastic,bevel=.0007)
part((.091,-.074,.166),(.144,.01,.063),brass)
part((.091,-.08,.166),(.132,.006,.051),dial)
for i in range(23):
    part((.033+i*.005,-.085,.169),(.0014,.002,.024 if i%4==0 else .011),ivory,bevel=0)
part((.116,-.087,.166),(.004,.003,.048),case)
for i in (-1,1):
    x=.088+.04*i
    part((x,-.079,.075),(.066,.018,.066),brass,True)
    part((x,-.099,.075),(.058,.029,.058),plastic,True,bevel=.004)
    part((x,-.115,.095),(.004,.001,.011),ivory)
    part((i*.138,0,.26),(.016,.022,.079),plastic)
    part((i*.137,0,.01),(.061,.078,.02),plastic)
part((0,0,.30),(.29,.026,.027),plastic,bevel=.009)
part((-.164,.03,.39),(.006,.006,.34),brass).rotation_euler.y=-.28
for ob in parts:ob.select_set(True)
bpy.context.view_layer.objects.active=parts[0]
bpy.ops.object.join()
radio=bpy.context.object
radio.name='Receiver'
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(island_margin=.002)
bpy.ops.object.mode_set(mode='OBJECT')
image=bpy.data.images.new('ReceiverFinish',1024,1024)
for m in radio.data.materials:
    node=m.node_tree.nodes.new('ShaderNodeTexImage')
    node.image=image
    m.node_tree.nodes.active=node
s=bpy.context.scene
s.render.engine='CYCLES'
s.cycles.samples=3
s.render.bake.margin=2
s.render.bake.use_pass_direct=False
s.render.bake.use_pass_indirect=False
s.render.bake.use_pass_color=True
bpy.ops.object.bake(type='DIFFUSE')
image.pack()
m=paint('Receiver atlas',(.5,.5,.5))
tex=m.node_tree.nodes.new('ShaderNodeTexImage')
tex.image=image
bsdf=m.node_tree.nodes['Principled BSDF']
m.node_tree.links.new(tex.outputs[0],bsdf.inputs['Base Color'])
radio.data.materials.clear()
radio.data.materials.append(m)
output=Path(__file__).resolve().parents[2]/'game/alder/receiver.glb'
bpy.ops.export_scene.gltf(filepath=str(output),export_format='GLB',export_materials='EXPORT')
