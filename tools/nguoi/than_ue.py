# -*- coding: utf-8 -*-
# Chạy trong Unreal: dựng riêng phần thân theo tools/nguoi/dang_nguoi.json rồi xuất FBX ra _tam/nguoi/than. TEN = [...] để chọn người.
import unreal, json, os, time, traceback
G = r"E:\gialaptrano"; D = os.path.join(G, "_tam", "nguoi", "than"); os.makedirs(D, exist_ok=True)
sub = unreal.get_editor_subsystem(unreal.MetaHumanCharacterEditorSubsystem); EAL = unreal.EditorAssetLibrary
for sp in json.load(open(os.path.join(G, "tools", "nguoi", "dang_nguoi.json"), encoding="utf-8")):
    if sp["ten"] not in globals().get("TEN", []): continue
    kq = {"ten": sp["ten"]}; ch = None; t0 = time.time()
    try:
        p = "/Game/Nguoi/MH_" + sp["ten"]
        if EAL.does_asset_exist(p): EAL.delete_asset(p)
        EAL.duplicate_asset("/MetaHumanCharacter/Optional/Presets/" + sp["goc"], p); ch = EAL.load_asset(p); sub.try_add_object_to_edit(ch)
        cs = list(sub.get_body_constraints(ch)); kq["goc"] = {str(c.name): round(c.target_measurement, 2) for c in cs}
        for c in cs:
            n = str(c.name); on = n in sp["so_do"]; c.set_editor_property("is_active", on)
            if on: c.set_editor_property("target_measurement", float(sp["so_do"][n]))
        sub.set_body_constraints(ch, cs); sub.commit_body_state(ch)
        kq["sau"] = {str(c.name): round(c.target_measurement, 2) for c in sub.get_body_constraints(ch)}
        EAL.save_loaded_asset(ch)
        e = unreal.MetaHumanGeometryExportParams(); m = "/Game/Nguoi/Luoi_" + sp["ten"]
        for a, b in (("project_path", m), ("head_skeletal_mesh", True), ("body_skeletal_mesh", True), ("full_body_skeletal_mesh", False), ("overwrite_existing_assets", True)): e.set_editor_property(a, b)
        try: unreal.MetaHumanCharacterExportBlueprintLibrary.export_geometry(ch, e)
        except Exception as x: kq["loi_xuat"] = str(x)
        kq["luoi"] = []
        for a in unreal.AssetRegistryHelpers.get_asset_registry().get_assets_by_path(m, recursive=True):
            if str(a.asset_class_path.asset_name) != "SkeletalMesh": continue
            t = unreal.AssetExportTask(); t.object = a.get_asset(); t.filename = os.path.join(D, str(a.asset_name) + ".fbx"); t.automated = True; t.prompt = False; t.replace_identical = True
            o = unreal.FbxExportOption(); o.set_editor_property("level_of_detail", False); t.options = o; kq["luoi"].append([str(a.asset_name), bool(unreal.Exporter.run_asset_export_task(t))])
    except Exception: kq["loi"] = traceback.format_exc()[-900:]
    try: sub.remove_object_to_edit(ch)
    except Exception: pass
    unreal.SystemLibrary.collect_garbage(); kq["s"] = round(time.time() - t0, 1)
    json.dump(kq, open(os.path.join(D, sp["ten"] + ".json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
