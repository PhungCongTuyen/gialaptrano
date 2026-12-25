# tải vật liệu / model / bầu trời CC0 từ polyhaven.com vào textures/ph, models/ph
import urllib.request, json, os, sys, re
from concurrent.futures import ThreadPoolExecutor
R = "E:/gialaptrano/"
T = "asphalt_02 asphalt_04 concrete_pavers concrete_pavement pavement_05 yellow_plaster worn_mossy_plasterwall white_plaster_02 plastered_wall_03 grey_plaster_02 painted_plaster_wall peeling_painted_wall blue_plaster_weathered damaged_plaster concrete_wall_006 concrete_floor_worn_001 concrete_floor_02 large_red_bricks corrugated_iron_02 worn_corrugated_iron rusty_corrugated_iron painted_metal_shutter rusty_metal_shutter green_metal_rust blue_metal_plate rusty_metal_02 interior_tiles floor_tiles_06 floor_tiles_08 long_white_tiles granite_tile terrazzo_tiles marble_01 wood_table_001 dark_wood plywood laminate_floor_02 wood_cabinet_worn_long".split()
M = "exterior_aircon_unit plastic_monobloc_chair_01 jacaranda_tree tree_small_02 potted_plant_01 potted_plant_02 potted_plant_04 pachira_aquatica_01 utility_box_01 power_box_01 trashbag modular_metal_gutter modular_pipes_plastic_01 cement_bag cardboard_box_01 plastic_crate_01 plastic_crate_02 small_lpg_tank steel_frame_shelves_01 worn_metal_rack fern_02 weed_plant_02 shrub_01 ladder_sectioned_01 hand_truck old_tyre television_02 wall_clock plastic_broom plastic_container plastic_bottle_gallon metal_office_desk wooden_table_02".split()
def lay(u): return urllib.request.urlopen(urllib.request.Request(u, headers={"User-Agent": "game-60-ngay/1.0"}), timeout=120).read()
def js(a): return json.loads(lay("https://api.polyhaven.com/files/" + a))
def ghi(f, u, n):
    if os.path.exists(f) and os.path.getsize(f) == n: return
    os.makedirs(os.path.dirname(f), exist_ok=True); b = lay(u); assert len(b) == n, (f, len(b), n); open(f, "wb").write(b)
KT = {}
def t(a):
    d = js(a); i = json.loads(lay("https://api.polyhaven.com/info/" + a)); KT[a] = [round(x / 1000, 3) for x in i.get("dimensions", [2000, 2000])[:2]]
    for k, o in (("Diffuse", "mau"), ("nor_gl", "nor"), ("arm", "arm")):
        q = next(d[x] for x in d if x.lower() == k.lower())["2k"]["jpg"]; ghi(R + "textures/ph/%s_%s.jpg" % (a, o), q["url"], q["size"])
def m(a):
    g = js(a)["gltf"]["1k"]["gltf"]; o = R + "models/ph/%s/" % a; ghi(o + a + ".gltf", g["url"], g["size"])
    for p, q in g["include"].items():
        assert ".." not in p and not p.startswith("/"); ghi(o + p, q["url"], q["size"])
def an(f):
    def g(a):
        for l in range(3):
            try: f(a); return None
            except Exception as e: x = "%s %s" % (a, str(e)[:120])
        return x
    return g
with ThreadPoolExecutor(6) as ex: loi = list(filter(None, list(ex.map(an(t), T)) + list(ex.map(an(m), M))))
a = "kloofendal_48d_partly_cloudy_puresky"; h = js(a)["hdri"]["4k"]["hdr"]; ghi(R + "textures/ph/troi.hdr", h["url"], h["size"])
json.dump(KT, open(R + "textures/ph/kich_thuoc.json", "w"), indent=0); open(R + "_tam/tai.txt", "w").write("XONG " + str(loi) + " " + str(KT))
