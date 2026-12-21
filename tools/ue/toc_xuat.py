import unreal, json, os
D = r"E:\gialaptrano\_tam\ue\toc"
os.makedirs(D, exist_ok=True)
G = "/Game/MetaHumans/MH_BaNam/Grooms/"
res = {}
def xuat(obj_path, fn, fbx=True):
    try:
        o = unreal.EditorAssetLibrary.load_asset(obj_path)
        t = unreal.AssetExportTask(); t.object = o; t.filename = os.path.join(D, fn)
        t.automated = True; t.prompt = False; t.replace_identical = True
        if fbx:
            opt = unreal.FbxExportOption(); opt.set_editor_property("level_of_detail", False); t.options = opt
        res[fn] = bool(unreal.Exporter.run_asset_export_task(t))
    except Exception as e:
        res[fn] = "loi " + str(e)
for n in ["Hair_M_BobCurly_CardsMesh_Group0_LOD%d" % i for i in range(5)] + ["Hair_M_BobCurly_Helmet_LOD5"]:
    xuat(G + n, n + ".fbx")
base = "/Game/MetaHumans/Common/Optional/Grooms/GroomAssets/Hair/Hair_M_BobCurly/Hair_M_BobCurly_"
for n in ["CardsAtlas_Attribute", "CardsAtlas_Tangent", "ColorXYDepthGroupID", "RooUVSeedCoverage", "TangentCoordU"]:
    xuat(base + n, n + ".png", False)
mats = {}
for m in ["MI_WI_Hair_M_BobCurly_Hair_Cards"]:
    try:
        mi = unreal.EditorAssetLibrary.load_asset(G + m)
        mats[m] = {"scalars": {str(p.parameter_info.name): p.parameter_value for p in mi.get_editor_property("scalar_parameter_values")},
                   "vectors": {str(p.parameter_info.name): [p.parameter_value.r, p.parameter_value.g, p.parameter_value.b, p.parameter_value.a] for p in mi.get_editor_property("vector_parameter_values")},
                   "textures": {str(p.parameter_info.name): str(p.parameter_value.get_path_name()) for p in mi.get_editor_property("texture_parameter_values")}}
    except Exception as e:
        mats[m] = "loi " + str(e)
res["mats"] = mats
json.dump(res, open(os.path.join(D, "toc.json"), "w"), indent=1, default=str)
unreal.log("TOC_XONG")
