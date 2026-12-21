
import unreal, json, os, traceback
out={}
D=r"E:\gialaptrano\_tam\ue\ao"
try:
    sk=unreal.EditorAssetLibrary.load_asset("/Game/MetaHumans/Ao/MH_BaNam/Clothing/MH_BaNam_Outfits")
    mats=sk.get_editor_property("materials")
    L=[]; done=set()
    for i,m in enumerate(mats):
        mi=m.get_editor_property("material_interface")
        d={"i":i,"slot":str(m.get_editor_property("material_slot_name")),"mat":mi.get_path_name() if mi else None}
        if mi and isinstance(mi, unreal.MaterialInstance):
            try:
                d["parent"]=mi.get_editor_property("parent").get_path_name()
            except: pass
            tp={}
            for p in mi.get_editor_property("texture_parameter_values"):
                t=p.get_editor_property("parameter_value"); n=str(p.get_editor_property("parameter_info").get_editor_property("name"))
                tp[n]=t.get_path_name() if t else None
                if t and t.get_path_name() not in done:
                    done.add(t.get_path_name())
                    task=unreal.AssetExportTask(); task.object=t; task.filename=os.path.join(D,"tex",t.get_name()+".png"); task.automated=True; task.prompt=False; task.replace_identical=True
                    os.makedirs(os.path.join(D,"tex"),exist_ok=True)
                    unreal.Exporter.run_asset_export_task(task)
            d["tex"]=tp
            d["vec"]={str(p.get_editor_property("parameter_info").get_editor_property("name")): str(p.get_editor_property("parameter_value")) for p in mi.get_editor_property("vector_parameter_values")}
            d["sca"]={str(p.get_editor_property("parameter_info").get_editor_property("name")): p.get_editor_property("parameter_value") for p in mi.get_editor_property("scalar_parameter_values")}
        L.append(d)
    out["mats"]=L
except Exception: out["err"]=traceback.format_exc()
json.dump(out, open(os.path.join(D,"vat_lieu.json"),"w"), indent=1, default=str)
