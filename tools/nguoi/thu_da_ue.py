# -*- coding: utf-8 -*-
# Chạy trong Unreal: thử nhiều bộ da mặt trên cùng một người (đã có khung mặt) -> _tam/nguoi/mat/da_<TEN>_<số>.png
import unreal, os, shutil
G = r"E:\gialaptrano"; D = os.path.join(G, "_tam", "nguoi", "mat"); T = globals()["TEN"]
sub = unreal.get_editor_subsystem(unreal.MetaHumanCharacterEditorSubsystem); ch = unreal.EditorAssetLibrary.load_asset("/Game/Nguoi/MH_" + T); sub.try_add_object_to_edit(ch)
for i in globals()["SO"]:
    s = ch.get_editor_property("skin_settings"); k = s.get_editor_property("skin"); k.set_editor_property("face_texture_index", i)
    for a, v in globals().get("THEM", {}).items(): k.set_editor_property(a, v)
    s.set_editor_property("skin", k); sub.commit_skin_settings(ch, s)
    p = unreal.MetaHumanCharacterTextureRequestParams(); p.set_editor_property("blocking", True); sub.request_texture_sources(ch, p)
    p = unreal.MetaHumanDCCExportParams()
    for x, y in (("external_path", D), ("archive_name", "thu"), ("compress_in_zip_file", False), ("bake_make_up", True)): p.set_editor_property(x, y)
    unreal.MetaHumanCharacterExportBlueprintLibrary.export_dcc(ch, p)
    f = os.path.join(D, "MH_" + T, "MH_%s.png" % T)
    shutil.copy(f, os.path.join(D, "da_%s_%d.png" % (T, i)))
sub.remove_object_to_edit(ch)
