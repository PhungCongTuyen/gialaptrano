# -*- coding: utf-8 -*-
# Gửi lệnh Python sang Unreal Editor đang mở (Python Remote Execution, bật trong Config/DefaultEngine.ini của
# D:\UE_Projects\NPC60Ngay) từ Blender trên cùng máy. Dùng:
#   exec(open(R + "tools/ue/ue_tu_xa.py", encoding="utf-8").read()); kq = ue_chay("import unreal; print(1)")
import sys, time
_RX = r"D:\Epic Games\UE_5.9\Engine\Plugins\Experimental\PythonScriptPlugin\Content\Python"
if _RX not in sys.path:
    sys.path.append(_RX)
import remote_execution as _re

import bpy
_UE = bpy.app.driver_namespace.setdefault("ue_tu_xa", {"rx": None})     # giữ kết nối qua các lần exec


def ue_ket_noi(cho=20.0):
    rx = _UE["rx"]
    if rx is not None and rx.has_command_connection():
        return rx
    cfg = _re.RemoteExecutionConfig()
    cfg.multicast_bind_address = "127.0.0.1"
    rx = _re.RemoteExecution(cfg)
    rx.start()
    t = time.time()
    while not rx.remote_nodes and time.time() - t < cho:
        time.sleep(0.3)
    if not rx.remote_nodes:
        rx.stop()
        raise RuntimeError("không thấy Unreal Editor (đã mở và bật Remote Execution chưa?)")
    rx.open_command_connection(rx.remote_nodes[0]["node_id"])
    _UE["rx"] = rx
    return rx


def ue_chay(ma):
    """chạy đoạn mã Python (nhiều dòng) trong Unreal, trả về {'success', 'result', 'output'}"""
    rx = ue_ket_noi()
    kq = rx.run_command(ma, unattended=True, exec_mode=_re.MODE_EXEC_FILE)
    out = "\n".join(str(o.get("output", "")) for o in kq.get("output", []))
    return {"success": kq.get("success"), "result": kq.get("result"), "output": out[-4000:]}


def ue_dong():
    if _UE["rx"] is not None:
        _UE["rx"].stop()
        _UE["rx"] = None
