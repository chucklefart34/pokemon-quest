"""Run with Blender: blender -b -P tools/import_rumble.py -- archives models
Name each downloaded ZIP with its four-digit species number, e.g. 0001.zip.
Original archives and converted models remain local.
"""
import bpy
import sys, pathlib, tempfile, zipfile, re

args = sys.argv[sys.argv.index("--")+1:]
source, output = map(pathlib.Path,args)
output.mkdir(parents=True,exist_ok=True)
for archive in sorted(source.glob("*.zip")):
    match = re.match(r"(\d{1,4})",archive.stem)
    if not match:
        print("Skipping unnumbered archive",archive.name)
        continue
    species = int(match.group(1))
    with tempfile.TemporaryDirectory() as tmp:
        with zipfile.ZipFile(archive) as z:
            z.extractall(tmp)
        files = sorted(pathlib.Path(tmp).rglob("*.obj"))
        if not files:
            print("No OBJ:",archive.name)
            continue
        for shiny in (False,True):
            bpy.ops.wm.read_factory_settings(use_empty=True)
            bpy.ops.wm.obj_import(filepath=str(files[0]))
            if shiny:
                replaced = 0
                for img in list(bpy.data.images):
                    path = pathlib.Path(bpy.path.abspath(img.filepath))
                    alternate = path.with_name(path.stem+"_C"+path.suffix)
                    if alternate.exists():
                        img.filepath = str(alternate)
                        img.reload()
                        replaced += 1
                if not replaced:
                    print("No alternate textures:",archive.name)
                    continue
            meshes = [o for o in bpy.context.scene.objects if o.type=="MESH"]
            if not meshes:
                continue
            from mathutils import Vector
            points = [o.matrix_world @ Vector(v) for o in meshes for v in o.bound_box]
            lo = Vector(tuple(min(v[i] for v in points) for i in range(3)))
            hi = Vector(tuple(max(v[i] for v in points) for i in range(3)))
            center = Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
            scale = 2.0/max(hi.z-lo.z,0.001)
            root = bpy.data.objects.new("Visual",None)
            bpy.context.collection.objects.link(root)
            for o in meshes:
                o.parent = root
            root.location = -center*scale
            root.scale = (scale,)*3
            for img in bpy.data.images:
                if img.source=="FILE":
                    img.pack()
            dest = output / ("%04d%s.glb"%(species,"_shiny" if shiny else ""))
            bpy.ops.export_scene.gltf(filepath=str(dest.resolve()),export_format="GLB")
            print("Exported",dest)
