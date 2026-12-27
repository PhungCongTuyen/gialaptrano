# -*- coding: utf-8 -*-
# Chạy nền (blender -b --factory-startup -P chay_ue.py -- <tệp việc .json>): gửi lần lượt từng việc sang Unreal, sập thì tự mở lại và làm tiếp.
# việc = [[tệp .py trong tools/nguoi, {biến}], ...]; nhật ký _tam/nguoi/viec.log
import sys, json, time, subprocess, os
R = "E:/gialaptrano/"; V = json.load(open(sys.argv[sys.argv.index("--") + 1], encoding="utf-8")); L = R + "_tam/nguoi/viec.log"
def ghi(*a): open(L, "a", encoding="utf-8").write(time.strftime("%H:%M:%S ") + " ".join(map(str, a)) + "\n")
def nap(): exec(open(R + "tools/nguoi/mo_ue.py", encoding="utf-8").read(), globals()); exec(open(R + "tools/nguoi/ue_tu_xa.py", encoding="utf-8").read(), globals())
def song(): return b"UnrealEditor.exe" in subprocess.run(["tasklist"], capture_output=True).stdout
nap(); open(L, "w").close()
def san_sang():
    if not song(): ghi("mo", mo_ue()); time.sleep(50)
    for _ in range(40):
        try:
            nap()
            if ue_chay("print(1)")["success"]: return
        except Exception: time.sleep(5)
for f, b in V:
    for lan in range(3):
        san_sang(); t = time.time()
        try: k = ue_chay('exec(open(r"E:\\gialaptrano\\tools\\nguoi\\%s",encoding="utf-8").read(),%r)' % (f, b)); ghi(f, str(b)[:60], k["success"], k["output"][-300:], k["result"] if not k["success"] else "", round(time.time() - t)); break
        except Exception as e:
            ghi(f, str(b)[:60], "SAP", e); time.sleep(6); subprocess.run("taskkill /F /IM CrashReportClientEditor.exe", shell=True, capture_output=True)
            try: ue_dong()
            except Exception: pass
ghi("HET")
