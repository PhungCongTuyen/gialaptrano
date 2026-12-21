
import unreal, json, traceback, time, os
out={"steps":[]}
LOG=r"E:\gialaptrano\_tam\ue\lap_rap_ao.json"
FBX=r"E:\gialaptrano\_tam\ue\ao"
os.makedirs(FBX, exist_ok=True)
def save(): json.dump(out, open(LOG,"w"), indent=1, default=str)
try:
    ch = unreal.EditorAssetLibrary.load_asset("/Game/MetaHumans/MH_BaNam")
    sub = unreal.get_editor_subsystem(unreal.MetaHumanCharacterEditorSubsystem)
    before=set(unreal.EditorAssetLibrary.list_assets("/Game/MetaHumans", recursive=True))
    out["steps"].append(("add_edit", sub.try_add_object_to_edit(ch))); save()
    bp=unreal.MetaHumanCharacterEditorBuildParameters()
    bp.set_editor_property("absolute_build_path", "/Game/MetaHumans/Ao")
    t=time.time()
    sub.build_meta_human(ch, bp)
    out["steps"].append(("build", round(time.time()-t,1))); save()
    after=set(unreal.EditorAssetLibrary.list_assets("/Game/MetaHumans", recursive=True))
    new=sorted(after-before); out["new"]=new; save()
    sks=[]
    for a in new:
        d=unreal.EditorAssetLibrary.find_asset_data(a)
        cn=str(d.asset_class_path.asset_name) if hasattr(d,"asset_class_path") else str(d.asset_class)
        if cn=="SkeletalMesh": sks.append(a)
    out["sks"]=sks
    for a in sks:
        o=unreal.EditorAssetLibrary.load_asset(a)
        nm=a.split(".")[-1]
        task=unreal.AssetExportTask(); task.object=o; task.filename=os.path.join(FBX, nm+".fbx")
        task.automated=True; task.prompt=False; task.replace_identical=True
        opt=unreal.FbxExportOption(); opt.set_editor_property("level_of_detail", True); task.options=opt
        ok=unreal.Exporter.run_asset_export_task(task)
        out["steps"].append(("fbx", nm, ok)); save()
    # vật liệu & texture của quần áo
    for a in new:
        d=unreal.EditorAssetLibrary.find_asset_data(a)
        cn=str(d.asset_class_path.asset_name)
        if cn in ("Texture2D",) and any(k in a for k in ("Khaos","Casual","Outfit","Cloth")):
            o=unreal.EditorAssetLibrary.load_asset(a); nm=a.split(".")[-1]
            task=unreal.AssetExportTask(); task.object=o; task.filename=os.path.join(FBX, nm+".png"); task.automated=True; task.prompt=False; task.replace_identical=True
            out["steps"].append(("tex", nm, unreal.Exporter.run_asset_export_task(task)))
    try: sub.remove_object_to_edit(ch)
    except Exception: pass
    unreal.EditorAssetLibrary.save_directory("/Game/MetaHumans/Ao")
except Exception:
    out["err"]=traceback.format_exc()
save()
unreal.SystemLibrary.quit_editor()
