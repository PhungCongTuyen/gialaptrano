
import unreal, json, traceback, time, os
out={"steps":[]}
LOG=r"E:\gialaptrano\_tam\ue\lap_rap_ao2.json"
D=r"E:\gialaptrano\_tam\ue\ao2"; os.makedirs(os.path.join(D,"tex"), exist_ok=True)
def save(): json.dump(out, open(LOG,"w"), indent=1, default=str)
try:
    ch = unreal.EditorAssetLibrary.load_asset("/Game/MetaHumans/MH_BaNam")
    sub = unreal.get_editor_subsystem(unreal.MetaHumanCharacterEditorSubsystem)
    col = ch.get_editor_property("internal_collection"); inst = col.get_default_instance()
    wi_b = unreal.EditorAssetLibrary.load_asset("/Game/Outfits/KhaosMDF492/WI_OA_KhaosMDF492")
    wi_c = unreal.EditorAssetLibrary.load_asset("/Game/MetaOutfits/Casual_F_Outfit/WI_OA_Casual_F_Outfit")
    kb = list(col.get_item_keys_for_wardrobe_item(wi_b)); kc = list(col.get_item_keys_for_wardrobe_item(wi_c))
    out["keys"]=(len(kb),len(kc))
    out["sel_before"]=str(inst.get_slot_selections())[:1500]
    inst.set_single_slot_selection("Outfits", kb[0])
    out["sel_set"]=str(inst.get_slot_selections())[:1500]; save()
    out["steps"].append(("add_edit", sub.try_add_object_to_edit(ch)))
    bp=unreal.MetaHumanCharacterEditorBuildParameters(); bp.set_editor_property("absolute_build_path", "/Game/MetaHumans/Ao2")
    t=time.time(); sub.build_meta_human(ch, bp); out["steps"].append(("build", round(time.time()-t,1))); save()
    sk=unreal.EditorAssetLibrary.load_asset("/Game/MetaHumans/Ao2/MH_BaNam/Clothing/MH_BaNam_Outfits")
    task=unreal.AssetExportTask(); task.object=sk; task.filename=os.path.join(D,"MH_BaNam_Ao.fbx"); task.automated=True; task.prompt=False; task.replace_identical=True
    opt=unreal.FbxExportOption(); opt.set_editor_property("level_of_detail", True); task.options=opt
    out["steps"].append(("fbx", unreal.Exporter.run_asset_export_task(task))); save()
    L=[]; done=set()
    for i,m in enumerate(sk.get_editor_property("materials")):
        mi=m.get_editor_property("material_interface")
        d={"i":i,"slot":str(m.get_editor_property("material_slot_name")),"mat":mi.get_path_name() if mi else None}
        if mi and isinstance(mi, unreal.MaterialInstance):
            tp={}
            for p in mi.get_editor_property("texture_parameter_values"):
                t=p.get_editor_property("parameter_value"); n=str(p.get_editor_property("parameter_info").get_editor_property("name"))
                tp[n]=t.get_name() if t else None
                if t and t.get_path_name() not in done:
                    done.add(t.get_path_name())
                    tk=unreal.AssetExportTask(); tk.object=t; tk.filename=os.path.join(D,"tex",t.get_name()+".png"); tk.automated=True; tk.prompt=False; tk.replace_identical=True
                    unreal.Exporter.run_asset_export_task(tk)
            d["tex"]=tp
            d["vec"]={str(p.get_editor_property("parameter_info").get_editor_property("name")): [round(x,4) for x in (p.get_editor_property("parameter_value").r,p.get_editor_property("parameter_value").g,p.get_editor_property("parameter_value").b)] for p in mi.get_editor_property("vector_parameter_values")}
            d["sca"]={str(p.get_editor_property("parameter_info").get_editor_property("name")): p.get_editor_property("parameter_value") for p in mi.get_editor_property("scalar_parameter_values")}
            try: d["parent"]=mi.get_editor_property("parent").get_path_name()
            except: pass
        L.append(d)
    out["mats"]=L
    # tham số tô màu của áo (instance parameters)
    try:
        for ip in inst.get_instance_parameter_item_paths():
            out.setdefault("ip",[]).append([str(x.get_editor_property("name"))+"="+str(x.get_editor_property("value") if hasattr(x,"value") else "") for x in inst.get_instance_parameters(ip)][:40])
    except Exception as e: out["ip_err"]=str(e)[:200]
    inst.set_single_slot_selection("Outfits", kc[0])
    out["sel_after"]=str(inst.get_slot_selections())[:600]
    try: sub.remove_object_to_edit(ch)
    except Exception: pass
    unreal.EditorAssetLibrary.save_directory("/Game/MetaHumans/Ao2")
except Exception:
    out["err"]=traceback.format_exc()
save()
unreal.SystemLibrary.quit_editor()
