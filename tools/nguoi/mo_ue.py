# mở Unreal (dự án NPC60Ngay), ghi PID; gọi từ Blender
import subprocess, os, time, bpy
def mo_ue():
    try: bpy.app.driver_namespace["ue_tu_xa"]["rx"].stop()
    except Exception: pass
    bpy.app.driver_namespace["ue_tu_xa"] = {"rx": None}
    s = r"D:\UE_Projects\NPC60Ngay\Saved\Autosaves"
    if os.path.exists(s): os.rename(s, s + time.strftime("_%d%H%M%S"))
    p = subprocess.Popen([r"D:\Epic Games\UE_5.9\Engine\Binaries\Win64\UnrealEditor.exe", r"D:\UE_Projects\NPC60Ngay\NPC60Ngay.uproject", "-LocalDataCachePath=D:/UE_DDC/Local"], creationflags=8)
    open("E:/gialaptrano/_tam/ue_pid.txt", "w").write(str(p.pid)); return p.pid
