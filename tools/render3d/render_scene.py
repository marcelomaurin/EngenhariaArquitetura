"""Blender 4.5 LTS reference adapter; run with --python-exit-code 1."""
import bpy, json, sys, math, hashlib, zipfile
from pathlib import Path
from mathutils import Vector

def run(job_path):
    root = job_path.resolve().parent
    job = json.loads(job_path.read_text(encoding="utf-8"))
    if job.get("schema_version") != "1.0" or job.get("units") != "m" or job.get("axes") != "Z-up":
        raise ValueError("Unsupported job version/units/axes")
    name = job["source"]["geometry"]
    src = (root / name).resolve()
    if src.parent != root or src.suffix.lower() != ".glb" or not src.is_file():
        raise ValueError("Reference adapter requires a local, self-contained GLB")
    r = job["render"]; cam = job["camera"]; env = job["environment"]
    engine, device = r["engine"], r["device"]
    formats = r["formats"]
    allowed = {"PNG","JPEG","TIFF","OPEN_EXR","GLB","GLTF","OBJ","BLEND","ZIP"}
    if not formats or len(set(formats)) != len(formats) or not set(formats) <= allowed:
        raise ValueError("Invalid formats")
    if engine not in {"CYCLES","BLENDER_EEVEE_NEXT"} or device not in {"CPU","CUDA"}:
        raise ValueError("Invalid engine/device")
    if engine != "CYCLES" and device == "CUDA":
        raise ValueError("CUDA selection is only for Cycles")
    for key, lo, hi in [("width",64,8192),("height",64,8192),("samples",1,4096)]:
        if type(r[key]) is not int or not lo <= r[key] <= hi: raise ValueError(key)
    out = root / "out"
    out.mkdir(exist_ok=False)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(src))
    scene = bpy.context.scene
    scene.render.engine = engine
    if engine == "CYCLES":
        scene.cycles.samples = r["samples"]
        scene.cycles.use_denoising = r["denoise"]
        if device == "CUDA":
            prefs = bpy.context.preferences.addons["cycles"].preferences
            prefs.compute_device_type = "CUDA"
            prefs.get_devices()
            found = False
            for d in prefs.devices:
                d.use = d.type == "CUDA"
                found |= d.use
            if not found: raise RuntimeError("CUDA unavailable; select CPU explicitly")
            scene.cycles.device = "GPU"
        else: scene.cycles.device = "CPU"
    eye, target = Vector(cam["eye"]), Vector(cam["target"])
    if (eye-target).length < 0.001: raise ValueError("Invalid camera")
    if not 10 <= cam["fov_deg"] <= 120: raise ValueError("FOV")
    bpy.ops.object.camera_add(location=eye)
    camera = bpy.context.object
    camera.rotation_euler = (target-eye).to_track_quat("-Z","Y").to_euler()
    camera.data.angle = math.radians(cam["fov_deg"])
    if cam["projection"] == "orthographic":
        camera.data.type = "ORTHO"; camera.data.ortho_scale = cam["ortho_scale"]
    elif cam["projection"] != "perspective": raise ValueError("projection")
    scene.camera = camera
    world = bpy.data.worlds.new("EA world"); scene.world = world; world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    preset = env["preset"]
    if preset not in {"day","night","interior"}: raise ValueError("preset")
    bg.inputs[0].default_value = (0.55,0.68,0.9,1)
    bg.inputs[1].default_value = 0.5 if preset == "day" else 0.08
    if preset == "day":
        bpy.ops.object.light_add(type="SUN")
        sun = bpy.context.object; sun.data.energy = 3.0; sun.data.angle = math.radians(2)
        el = math.radians(env.get("sun_elevation_deg",45)); az = math.radians(env.get("sun_azimuth_deg",135))
        direction = Vector((math.cos(el)*math.sin(az), math.cos(el)*math.cos(az), math.sin(el)))
        sun.rotation_euler = (-direction).to_track_quat("-Z","Y").to_euler()
    else:
        bpy.ops.object.light_add(type="AREA", location=target+Vector((0,0,3)))
        light = bpy.context.object; light.data.energy = 1000; light.data.shape = "DISK"; light.data.size = 3
        light.rotation_euler = (target-light.location).to_track_quat("-Z","Y").to_euler()
    scene.render.resolution_x = r["width"]; scene.render.resolution_y = r["height"]; scene.render.resolution_percentage = 100
    scene.render.film_transparent = r.get("transparent",False)
    # Export model-only geometry; exclude generated camera and lights.
    bpy.ops.object.select_all(action="DESELECT")
    for ob in scene.objects:
        if ob.type == "MESH": ob.select_set(True)
    if "GLB" in formats: bpy.ops.export_scene.gltf(filepath=str(out/"maquete.glb"),export_format="GLB",use_selection=True)
    if "GLTF" in formats: bpy.ops.export_scene.gltf(filepath=str(out/"maquete.gltf"),export_format="GLTF_SEPARATE",use_selection=True)
    if "OBJ" in formats: bpy.ops.wm.obj_export(filepath=str(out/"maquete.obj"),export_selected_objects=True,export_materials=True,path_mode="COPY")
    if "BLEND" in formats:
        bpy.ops.file.pack_all(); bpy.ops.wm.save_as_mainfile(filepath=str(out/"cena.blend"))
    image_formats = {"PNG":"png","JPEG":"jpg","TIFF":"tiff","OPEN_EXR":"exr"}
    requested = [f for f in image_formats if f in formats]
    if requested:
        bpy.ops.render.render()
        image = bpy.data.images.get("Render Result")
        for f in requested:
            settings = scene.render.image_settings
            settings.file_format = f
            settings.color_mode = "RGBA" if f != "JPEG" and r.get("transparent",False) else "RGB"
            settings.color_depth = "16" if f in {"TIFF","OPEN_EXR"} else "8"
            if f == "JPEG": settings.quality = r.get("jpeg_quality",92)
            image.save_render(str(out/("render."+image_formats[f])),scene=scene)
    def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
    files = [{"path":p.relative_to(out).as_posix(),"sha256":sha(p),"bytes":p.stat().st_size} for p in sorted(out.rglob("*")) if p.is_file()]
    result = {"schema_version":"1.0","status":"succeeded","source_sha256":sha(src),"revision":job["source"]["revision"],"engine":engine,"device":device if engine=="CYCLES" else "EEVEE_AUTO","blender_version":bpy.app.version_string,"width":r["width"],"height":r["height"],"files":files,"warnings":["Prototype: OBJ may lose PBR; EEVEE sampling uses engine defaults; verify UV and materials.","Prototype supports only self-contained GLB input; complete schema validation and cancellation belong to production adapter."]}
    result_file = out/"render-result.json"
    result_file.write_text(json.dumps(result,indent=2,ensure_ascii=False),encoding="utf-8")
    if "ZIP" in formats:
        with zipfile.ZipFile(out/"render-package.zip","w",zipfile.ZIP_DEFLATED) as z:
            z.write(job_path,"render-job.json"); z.write(src,"source/"+src.name)
            for p in sorted(out.rglob("*")):
                if p.is_file() and p.name!="render-package.zip": z.write(p,"out/"+p.relative_to(out).as_posix())
if __name__ == "__main__":
    run(Path(sys.argv[sys.argv.index("--")+1]))
