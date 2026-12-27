# -*- coding: utf-8 -*-
# Chạy trong Unreal: thử khung mặt = trộn hệ số các mẫu + kéo mốc; chỉ xuất lưới đầu (12 giây, không cần máy chủ).
# TEN, MA (tên phương án), TRON {mẫu: trọng số}, MOC [[tên,[chỉ số],ra,trước,lên]...]
import unreal, json, os
G = r"E:\gialaptrano"; D = os.path.join(G, "_tam", "nguoi", "khung"); os.makedirs(D, exist_ok=True); H = globals()
sub = unreal.get_editor_subsystem(unreal.MetaHumanCharacterEditorSubsystem); EAL = unreal.EditorAssetLibrary
def he_so(ten):
    f = os.path.join(G, "_tam", "nguoi", "he_so.json"); d = json.load(open(f)) if os.path.exists(f) else {}
    if ten not in d:
        c = EAL.load_asset("/MetaHumanCharacter/Optional/Presets/" + ten); sub.try_add_object_to_edit(c); d[ten] = list(sub.get_face_model_coefficients(c)); sub.remove_object_to_edit(c); json.dump(d, open(f, "w"))
    return d[ten]
def dat_mat(ch, tron, moc):
    if tron:
        t = sum(tron.values()); hs = {m: he_so(m) for m in tron}; c = [sum(hs[m][i] * w for m, w in tron.items()) / t for i in range(len(next(iter(hs.values()))))]
        sub.set_face_model_coefficients(ch, c); sub.commit_face_state(ch)
    if moc:
        L = sub.get_face_landmarks(ch); i = []; v = []
        for _, cs, ra, tr, le in moc:
            for k in cs: i.append(k); v.append(unreal.Vector(ra * (0 if abs(L[k].x) < .3 else 1 if L[k].x > 0 else -1), tr, le))
        sub.translate_face_landmarks(ch, i, v); sub.commit_face_state(ch)
def chay():
    p = "/Game/Nguoi/Thu_" + H["MA"]
    if EAL.does_asset_exist(p): EAL.delete_asset(p)
    for m in H["TRON"]: he_so(m)
    sp = next(x for x in json.load(open(os.path.join(G, "tools", "nguoi", "dang_nguoi.json"), encoding="utf-8")) if x["ten"] == H["TEN"])
    EAL.duplicate_asset("/MetaHumanCharacter/Optional/Presets/" + H.get("GOC", sp["goc"]), p); ch = EAL.load_asset(p); sub.try_add_object_to_edit(ch)
    cs = list(sub.get_body_constraints(ch))
    for c in cs:
        n = str(c.name); on = n in sp["so_do"]; c.set_editor_property("is_active", on)
        if on: c.set_editor_property("target_measurement", float(sp["so_do"][n]))
    sub.set_body_constraints(ch, cs); sub.commit_body_state(ch); dat_mat(ch, H["TRON"], H["MOC"])
    e = unreal.MetaHumanGeometryExportParams(); m = "/Game/Nguoi/LuoiThu_" + H["MA"]
    for a, b in (("project_path", m), ("head_skeletal_mesh", True), ("body_skeletal_mesh", False), ("full_body_skeletal_mesh", False), ("overwrite_existing_assets", True)): e.set_editor_property(a, b)
    unreal.MetaHumanCharacterExportBlueprintLibrary.export_geometry(ch, e)
    for a in unreal.AssetRegistryHelpers.get_asset_registry().get_assets_by_path(m, recursive=True):
        if str(a.asset_class_path.asset_name) != "SkeletalMesh": continue
        t = unreal.AssetExportTask(); t.object = a.get_asset(); t.filename = os.path.join(D, H["MA"] + ".fbx"); t.automated = True; t.prompt = False; t.replace_identical = True
        o = unreal.FbxExportOption(); o.set_editor_property("level_of_detail", False); t.options = o; unreal.Exporter.run_asset_export_task(t)
    sub.remove_object_to_edit(ch); unreal.SystemLibrary.collect_garbage()
if "MA" in H: chay()
