# -*- coding: utf-8 -*-
# Chạy trong Unreal: dựng trọn một người theo tools/nguoi/dang_nguoi.json: thân, khung mặt, da, tóc, bộ cơ mặt -> _tam/nguoi/ra/<TEN>
import unreal, json, os, time, traceback
G = r"E:\gialaptrano"; T = globals()["TEN"]; D = os.path.join(G, "_tam", "nguoi", "ra", T); os.makedirs(D, exist_ok=True)
_k = {k: v for k, v in globals().items() if k not in ("MA",)}; exec(open(os.path.join(G, "tools", "nguoi", "khung_mat_ue.py"), encoding="utf-8").read(), _k); dat_mat = _k["dat_mat"]; he_so = _k["he_so"]
sub = unreal.get_editor_subsystem(unreal.MetaHumanCharacterEditorSubsystem); EAL = unreal.EditorAssetLibrary; AR = unreal.AssetRegistryHelpers.get_asset_registry()
SP = next(x for x in json.load(open(os.path.join(G, "tools", "nguoi", "dang_nguoi.json"), encoding="utf-8")) if x["ten"] == T); kq = {"buoc": []}; P = "/Game/Nguoi/MH_" + T
def b(ten, f):
    t = time.time()
    try: kq["buoc"].append([ten, True, str(f())[:400], round(time.time() - t, 1)])
    except Exception: kq["buoc"].append([ten, False, traceback.format_exc()[-500:], round(time.time() - t, 1)])
    json.dump(kq, open(os.path.join(D, "nhat_ky.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
for m in SP.get("tron", {}): he_so(m)
if EAL.does_asset_exist(P): EAL.delete_asset(P)
EAL.duplicate_asset("/MetaHumanCharacter/Optional/Presets/" + SP["goc"], P); ch = EAL.load_asset(P); sub.try_add_object_to_edit(ch)
def than():
    cs = list(sub.get_body_constraints(ch))
    for c in cs:
        n = str(c.name); on = n in SP["so_do"]; c.set_editor_property("is_active", on)
        if on: c.set_editor_property("target_measurement", float(SP["so_do"][n]))
    sub.set_body_constraints(ch, cs); sub.commit_body_state(ch)
def da():
    s = ch.get_editor_property("skin_settings"); k = s.get_editor_property("skin")
    for a, v in SP["da"].items(): k.set_editor_property(a, v)
    s.set_editor_property("skin", k); sub.commit_skin_settings(ch, s)
def tu_do():
    col = ch.get_editor_property("internal_collection"); inst = col.get_default_instance(); r = {}
    for slot, k in (("Hair", "toc"), ("Eyebrows", "may"), ("Beard", "rau"), ("Mustache", "ria"), ("Outfits", "do")):
        if not SP.get(k): continue
        wi = next((a.get_asset() for g9 in ("/MetaHumanCharacter", "/Game") for a in AR.get_assets_by_path(g9, recursive=True) if str(a.asset_name) == SP[k]), None); ks = list(col.get_item_keys_for_wardrobe_item(wi)) or [col.try_add_item_from_wardrobe_item(slot, wi)]; inst.set_single_slot_selection(slot, ks[0]); r[slot] = SP[k]
    return r
def rig(): p = unreal.MetaHumanCharacterAutoRiggingRequestParams(); p.set_editor_property("blocking", True); p.set_editor_property("rig_type", unreal.MetaHumanRigType.JOINTS_ONLY); sub.request_auto_rigging(ch, p)
def tex(): p = unreal.MetaHumanCharacterTextureRequestParams(); p.set_editor_property("blocking", True); sub.request_texture_sources(ch, p); return ch.get_editor_property("has_high_resolution_textures")
def dcc():
    p = unreal.MetaHumanDCCExportParams()
    for x, y in (("external_path", D), ("archive_name", T), ("compress_in_zip_file", False), ("bake_make_up", True)): p.set_editor_property(x, y)
    unreal.MetaHumanCharacterExportBlueprintLibrary.export_dcc(ch, p)
def ghi_fbx(a, tep, lod):
    t = unreal.AssetExportTask(); t.object = a.get_asset(); t.filename = tep; t.automated = True; t.prompt = False; t.replace_identical = True
    if tep.endswith("fbx"): o = unreal.FbxExportOption(); o.set_editor_property("level_of_detail", lod); t.options = o
    return bool(unreal.Exporter.run_asset_export_task(t))
def luoi():
    m = "/Game/Nguoi/Luoi_" + T; e = unreal.MetaHumanGeometryExportParams()
    for a, v in (("project_path", m), ("head_skeletal_mesh", True), ("body_skeletal_mesh", True), ("full_body_skeletal_mesh", False), ("overwrite_existing_assets", True)): e.set_editor_property(a, v)
    unreal.MetaHumanCharacterExportBlueprintLibrary.export_geometry(ch, e)
    return [(str(a.asset_name), ghi_fbx(a, os.path.join(D, str(a.asset_name) + ".fbx"), True)) for a in AR.get_assets_by_path(m, recursive=True) if str(a.asset_class_path.asset_name) == "SkeletalMesh"]
def build(): p = unreal.MetaHumanCharacterEditorBuildParameters(); p.set_editor_property("absolute_build_path", "/Game/Nguoi/Ghep"); sub.build_meta_human(ch, p)
def quan_ao():
    r = []
    for a in AR.get_assets_by_path("/Game/Nguoi/Ghep/MH_" + T, recursive=True):
        if str(a.asset_class_path.asset_name) == "SkeletalMesh" and ("Outfit" in str(a.asset_name) or "Cloth" in str(a.package_path)): r.append((str(a.asset_name), ghi_fbx(a, os.path.join(D, "do.fbx"), True)))
    return r
def toc():
    d = os.path.join(D, "toc"); os.makedirs(d, exist_ok=True); r = []
    for a in AR.get_assets_by_path("/Game/Nguoi/Ghep/MH_" + T, recursive=True):
        n = str(a.asset_name)
        if "CardsMesh" in n or "Helmet" in n: r.append((n, ghi_fbx(a, os.path.join(d, n + ".fbx"), False)))
    ks = [SP[k].replace("WI_", "") for k in ("toc", "may", "rau", "ria") if SP.get(k)]
    for a in AR.get_assets_by_path("/MetaHumanCharacter/Optional/Grooms/GroomAssets", recursive=True):
        n = str(a.asset_name)
        if str(a.asset_class_path.asset_name) == "Texture2D" and any(n.startswith(k + "_") for k in ks): r.append((n, ghi_fbx(a, os.path.join(d, n + ".png"), False)))
    return r
for n, f in (("than", than), ("mat", lambda: dat_mat(ch, SP.get("tron"), SP.get("mat"))), ("da", da), ("tu_do", tu_do), ("rig", rig), ("texture", tex), ("luu", lambda: EAL.save_loaded_asset(ch)), ("dcc", dcc), ("luoi", luoi), ("build", build), ("quan_ao", quan_ao), ("toc", toc)): b(n, f)
sub.remove_object_to_edit(ch); unreal.SystemLibrary.collect_garbage()
