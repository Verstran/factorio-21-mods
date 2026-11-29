import sys, json, os, re
from lupa import lua52

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
FD = os.environ.get("FACTORIO_DATA", os.path.join(ROOT, "factorio-data"))
DEPS = os.path.join(ROOT, "deps")
BASE_MODS = [
    ("base", FD + "/base"), ("elevated-rails", FD + "/elevated-rails"), ("recycler", FD + "/recycler"),
    ("quality", FD + "/quality"), ("space-age", FD + "/space-age"),
]

def info(path):
    with open(os.path.join(path, "info.json"), encoding="utf-8-sig") as f:
        return json.load(f)

def build_mod_list(extra_paths):
    mods = [(n, p, info(p)["version"]) for n, p in BASE_MODS]
    extra = []
    for p in extra_paths:
        i = info(p)
        extra.append((i["name"], p, i["version"], i.get("dependencies", [])))
    names = {m[0] for m in mods} | {e[0] for e in extra}
    # simple topo sort: required/optional deps that are present load first, then by name (case-insensitive)
    def deps(e):
        out = []
        for d in e[3]:
            d = d.strip()
            if d.startswith("!"): continue
            d = re.sub(r"^(\(\?\)|\?|\+|~)\s*", "", d)
            n = re.split(r"\s*(>=|<=|=|>|<)\s*", d)[0].strip()
            if n in names: out.append(n)
        return out
    placed = {m[0] for m in mods}
    remaining = sorted(extra, key=lambda e: e[0].lower())
    order = []
    while remaining:
        for e in remaining:
            if all(d in placed for d in deps(e)):
                order.append(e); placed.add(e[0]); remaining.remove(e); break
        else:
            order.extend(remaining); break
    return mods + [(e[0], e[1], e[2]) for e in order]

def main(extra_paths, validate=True):
    L = lua52.LuaRuntime(unpack_returned_tuples=True)
    modlist = build_mod_list(extra_paths)
    lua_mods = L.table_from([L.table_from({"name": n, "path": p, "version": v}) for n, p, v in modlist])
    g = L.globals()
    g.MODS = lua_mods
    g.FD = FD
    ov = json.loads(os.environ.get("OVERRIDES", "{}"))
    g.OVERRIDES = L.table_from(ov)
    L.execute(open(os.path.join(HERE, "harness.lua")).read())
    res = g.run_all()
    errs = list(res.errors.values()) if res.errors else []
    print("Load order:", ", ".join(m[0] for m in modlist))
    for e in errs:
        print(f"\n### ERROR [{e.stage}] {e.mod} / {e.file}:\n{e.err}")
    if validate:
        L.execute(open(os.path.join(HERE, "validate.lua")).read())
        own = L.table_from({n: p for n, p, v in modlist if not p.startswith(FD) and not p.startswith(DEPS)})
        out = g.validate(own)
        print("\n".join(list(out.values())) if out else "validation: nothing")
    print(f"\n{len(errs)} load error(s)")

if __name__ == "__main__":
    # no args: test all mods in ./mods (+ deps); otherwise the given mod folders
    paths = sys.argv[1:] or ([os.path.join(DEPS, d) for d in sorted(os.listdir(DEPS))] +
                             [os.path.join(ROOT, "mods", d) for d in sorted(os.listdir(os.path.join(ROOT, "mods")))])
    main(paths, validate=os.environ.get("NOVAL") != "1")
