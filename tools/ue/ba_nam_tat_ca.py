
# Chay TRONG cua so "NPC60Ngay - Unreal Editor" (Output Log > Cmd): py E:\gialaptrano\_tam\ue\ba_nam_tat_ca.py
# Thu tu: dang nguoi -> da -> rig (can dang nhap) -> texture -> luu -> DCC -> luoi -> FBX
import unreal, json, traceback, time, os
LOG = r"E:\gialaptrano\_tam\ue\ba_nam_tat_ca.json"
OUT = r"E:\gialaptrano\_tam\ue\export"; FBX = r"E:\gialaptrano\_tam\ue\fbx"
os.makedirs(FBX, exist_ok=True)
st = {"steps": []}
def save(): json.dump(st, open(LOG,"w",encoding="utf-8"), indent=1, ensure_ascii=False, default=str)
def step(name, fn):
    t=time.time()
    try:
        r = fn(); st["steps"].append({"step":name,"ok":True,"r":r,"s":round(time.time()-t,1)}); save(); return r
    except Exception as e:
        st["steps"].append({"step":name,"ok":False,"err":str(e),"tb":traceback.format_exc()[-600:]}); save(); return None
ch = unreal.EditorAssetLibrary.load_asset("/Game/MetaHumans/MH_BaNam")
sub = unreal.get_editor_subsystem(unreal.MetaHumanCharacterEditorSubsystem)
step("add_edit", lambda: sub.try_add_object_to_edit(ch))
def body():
    cs = list(sub.get_body_constraints(ch))
    want = {"Height":150.0, "Fat":-0.3}
    for c in cs:
        n = str(c.name)
        if n in want:
            c.set_editor_property("target_measurement", want[n]); c.set_editor_property("is_active", True)
    sub.set_body_constraints(ch, cs)
    sub.commit_body_state(ch)
    return [(str(c.name), round(c.target_measurement,1)) for c in sub.get_body_constraints(ch) if str(c.name) in want]
step("body", body)
def skin():
    s = ch.get_editor_property("skin_settings"); sk = s.get_editor_property("skin")
    sk.set_editor_property("u", 0.38); sk.set_editor_property("v", 0.42)
    s.set_editor_property("skin", sk); sub.commit_skin_settings(ch, s); return "ok"
step("skin", skin)
step("face_commit", lambda: sub.commit_face_state(ch))
step("save1", lambda: unreal.EditorAssetLibrary.save_loaded_asset(ch))
def rig():
    p = unreal.MetaHumanCharacterAutoRiggingRequestParams()
    p.set_editor_property("blocking", True); p.set_editor_property("report_progress", True)
    p.set_editor_property("rig_type", unreal.MetaHumanRigType.JOINTS_ONLY)
    sub.request_auto_rigging(ch, p); return "ok"
step("autorig", rig)
def tex():
    p = unreal.MetaHumanCharacterTextureRequestParams(); p.set_editor_property("blocking", True); p.set_editor_property("report_progress", True)
    sub.request_texture_sources(ch, p); return ch.get_editor_property("has_high_resolution_textures")
ok = step("textures", tex)
step("save2", lambda: unreal.EditorAssetLibrary.save_loaded_asset(ch))
if ok:
    def dcc():
        p = unreal.MetaHumanDCCExportParams()
        p.set_editor_property("external_path", OUT); p.set_editor_property("archive_name", "BaNam")
        p.set_editor_property("compress_in_zip_file", False); p.set_editor_property("bake_make_up", True)
        unreal.MetaHumanCharacterExportBlueprintLibrary.export_dcc(ch, p); return "ok"
    step("export_dcc", dcc)
    def geo():
        p = unreal.MetaHumanGeometryExportParams()
        p.set_editor_property("project_path", "/Game/MetaHumans/BaNamMesh")
        p.set_editor_property("head_skeletal_mesh", True); p.set_editor_property("body_skeletal_mesh", True)
        p.set_editor_property("full_body_skeletal_mesh", True); p.set_editor_property("overwrite_existing_assets", True)
        unreal.MetaHumanCharacterExportBlueprintLibrary.export_geometry(ch, p); return "ok"
    step("export_geometry", geo)
    ar = unreal.AssetRegistryHelpers.get_asset_registry()
    for a in ar.get_assets_by_path("/Game/MetaHumans/BaNamMesh", recursive=True):
        if str(a.asset_class_path.asset_name) != "SkeletalMesh": continue
        def fbx(a=a):
            task = unreal.AssetExportTask(); task.object = a.get_asset()
            task.filename = os.path.join(FBX, str(a.asset_name)+".fbx"); task.automated = True; task.prompt = False; task.replace_identical = True
            opt = unreal.FbxExportOption(); opt.set_editor_property("level_of_detail", True)
            opt.set_editor_property("export_morph_targets", False); opt.set_editor_property("vertex_color", False)
            task.options = opt; return unreal.Exporter.run_asset_export_task(task)
        step("fbx_"+str(a.asset_name), fbx)
try:
    sub.remove_object_to_edit(ch)
except Exception as e:
    unreal.log("nha_asset_loi %s" % e)
st["finished"] = True; save()
unreal.log("BA_NAM_TAT_CA_XONG co_texture=%s" % ok)
