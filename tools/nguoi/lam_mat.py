# -*- coding: utf-8 -*-
# Trong Blender: xuất lại đầu + nhập Godot + chụp. buoc: "ue" (chạy Unreal nền), "xuat", "chup"
import subprocess, os, glob
R = "E:/gialaptrano/"; GD = "E:/Godot v4.7.2/Godot_v4.7.2-stable_win64.exe"
def gd(a, to=85):
    try: p = subprocess.run([GD, "--path", R] + a, capture_output=True, timeout=to); o = p.stdout + p.stderr
    except subprocess.TimeoutExpired as e: o = (e.stdout or b"") + b"\nERROR het gio"
    return [l[:240] for l in o.decode("utf-8", "ignore").splitlines() if any(k in l for k in ("XONG", "ERROR", "SCRIPT", "rror(", "   at:"))][:16]
def nap_godot(): return gd(["--headless", "--import"])
def chup(ten="ba_tra", bai="mat"):
    [os.remove(f) for f in glob.glob(R + "_tam/anh/km_*.png")]; return gd(["-s", "res://tests/%s.gd" % bai, "--", R + "_tam/anh", ten])
def ue(): subprocess.Popen(["E:/Blender/blender.exe", "-b", "--factory-startup", "-P", R + "tools/nguoi/chay_ue.py", "--", R + "_tam/nguoi/viec.json"], stdout=open(R + "_tam/nguoi/viec_out.log", "wb"), stderr=subprocess.STDOUT, creationflags=0x08000000)
