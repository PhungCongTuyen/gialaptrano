# -*- coding: utf-8 -*-
# Trong Blender: chạy danh sách việc Unreal (_tam/nguoi/viec.json) tối đa `giay`, trả về các dòng lỗi (nếu có)
import subprocess
def viec(giay=88):
    R = "E:/gialaptrano/"; L = R + "_tam/nguoi/viec.log"
    try: subprocess.run(["E:/Blender/blender.exe", "-b", "--factory-startup", "-P", R + "tools/nguoi/chay_ue.py", "--", R + "_tam/nguoi/viec.json"], stdout=open(R + "_tam/nguoi/viec_out.log", "wb"), stderr=subprocess.STDOUT, creationflags=0x08000000, timeout=giay)
    except subprocess.TimeoutExpired: pass
    t = open(L, encoding="utf-8").read(); return {"het": "HET" in t, "loi": "False" in t or "SAP" in t, "duoi": t[-700:]}
