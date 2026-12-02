"""Loads every mod's control.lua main chunk with a stubbed runtime API (catches require/top-level errors)."""
import os
from lupa import lua52
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
FD = os.environ.get("FACTORIO_DATA", os.path.join(ROOT, "factorio-data"))
L = lua52.LuaRuntime(); g = L.globals(); g.FD = FD
L.execute(open(os.path.join(HERE, "ctl.lua")).read())
# flib deliberately not provided: deps/flib (GitHub) is outdated, the 2.1 release differs; mods must not need it at runtime
mp = {"core": os.path.join(FD, "core")}
mods = os.path.join(ROOT, "mods")
import json
def modname(d):  # folders are named <name>_<version>; the real name is in info.json
    with open(os.path.join(mods, d, "info.json"), encoding="utf-8-sig") as f:
        return json.load(f)["name"]
for d in os.listdir(mods): mp[modname(d)] = os.path.join(mods, d)
t = L.table_from(mp)
for d in sorted(os.listdir(mods)):
    if os.path.exists(os.path.join(mods, d, "control.lua")):
        n = modname(d)
        print(f"{n:32s}", g.check_control(os.path.join(mods, d), n, t))
