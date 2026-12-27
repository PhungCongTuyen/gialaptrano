# -*- coding: utf-8 -*-
# Chạy trong Unreal: lấy da mặt cho người đã dựng thân (/Game/Nguoi/MH_<TEN>), xuất ảnh da + lưới ra _tam/nguoi/mat
import unreal, json, os, time, traceback
G = r"E:\gialaptrano"; D = os.path.join(G, "_tam", "nguoi", "mat"); T = globals()["TEN"]
sub = unreal.get_editor_subsystem(unreal.MetaHumanCharacterEditorSubsystem); EAL = unreal.EditorAssetLibrary
kq = {"buoc": []}; ch = EAL.load_asset("/Game/Nguoi/MH_" + T); sub.try_add_object_to_edit(ch)
def b(ten, f):
    t = time.time()
    try: r = f(); kq["buoc"].append([ten, True, str(r)[:300], round(time.time() - t, 1)])
    except Exception: kq["buoc"].append([ten, False, traceback.format_exc()[-400:], round(time.time() - t, 1)])
def moc(): kq["moc"] = [[round(v.x, 2), round(v.y, 2), round(v.z, 2)] for v in sub.get_face_landmarks(ch)]; return len(kq["moc"])
def da():
    s = ch.get_editor_property("skin_settings"); sk = s.get_editor_property("skin"); kq["da"] = str(s)[:260]; return kq["da"]
SP = next(x for x in json.load(open(os.path.join(G, "tools", "nguoi", "dang_nguoi.json"), encoding="utf-8")) if x["ten"] == T)
def chinh():
    """kéo mốc trên mặt: [tên, [chỉ số], ra ngoài, về trước, lên] (cm), đối xứng hai bên"""
    m = sub.get_face_landmarks(ch); i = []; v = []
    for _, cs, ra, tr, le in SP.get("mat", []):
        for c in cs: i.append(c); v.append(unreal.Vector(ra * (0 if abs(m[c].x) < .3 else 1 if m[c].x > 0 else -1), tr, le))
    if i: sub.translate_face_landmarks(ch, i, v); sub.commit_face_state(ch)
    return len(i)
def tu_do():
    col = ch.get_editor_property("internal_collection"); inst = col.get_default_instance(); r = {}
    for slot, k in (("Hair", "toc"), ("Eyebrows", "may"), ("Beard", "rau"), ("Mustache", "ria")):
        if not SP.get(k): continue
        wi = next((a.get_asset() for a in unreal.AssetRegistryHelpers.get_asset_registry().get_assets_by_path("/MetaHumanCharacter", recursive=True) if str(a.asset_name) == SP[k]), None)
        if wi is None: r[slot] = "khong co"; continue
        ks = list(col.get_item_keys_for_wardrobe_item(wi)); ks = ks or [col.try_add_item_from_wardrobe_item(slot, wi)]; inst.set_single_slot_selection(slot, ks[0]); r[slot] = SP[k]
    return r
def rig():
    p = unreal.MetaHumanCharacterAutoRiggingRequestParams(); p.set_editor_property("blocking", True); p.set_editor_property("rig_type", unreal.MetaHumanRigType.JOINTS_ONLY); sub.request_auto_rigging(ch, p); return "ok"
def tex():
    p = unreal.MetaHumanCharacterTextureRequestParams(); p.set_editor_property("blocking", True); sub.request_texture_sources(ch, p); return ch.get_editor_property("has_high_resolution_textures")
def dcc():
    p = unreal.MetaHumanDCCExportParams()
    for x, y in (("external_path", D), ("archive_name", T), ("compress_in_zip_file", False), ("bake_make_up", True)): p.set_editor_property(x, y)
    unreal.MetaHumanCharacterExportBlueprintLibrary.export_dcc(ch, p); return "ok"
for n, f in (("moc", moc), ("da", da), ("chinh", chinh), ("tu_do", tu_do), ("rig", rig), ("texture", tex), ("luu", lambda: EAL.save_loaded_asset(ch)), ("dcc", dcc)): b(n, f)
sub.remove_object_to_edit(ch)
json.dump(kq, open(os.path.join(D, T + ".json"), "w", encoding="utf-8"), ensure_ascii=False)
