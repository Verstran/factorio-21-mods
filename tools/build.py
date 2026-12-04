import json, os, re, shutil, zipfile, datetime, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WORK = os.path.join(ROOT, "mods")
DIST = os.path.join(ROOT, "dist")
TODAY = datetime.date.today().isoformat()
SUFFIX = "-21fix"
JUNK_DIRS = {".git", ".idea", ".vscode", "__MACOSX", ".github"}
JUNK_FILES = {".DS_Store", ".gitignore", ".gitattributes", "imgui.ini"}
TEXT_EXT = {".lua", ".json", ".cfg", ".md", ".txt"}

# old name -> (new version, license for portal, list of change notes, extra)
MODS = {
    "Electric Furnaces": ("2.5.4", "MIT", [
        "Updated for Factorio 2.1.",
    ], {"category": "content", "author_lic": "GotLag"}),
    "FasterRoboportChargingUpdated": ("0.5.2", "Unlicense", [
        "Updated for Factorio 2.1.",
    ], {"category": "tweaks"}),
    "Lighted-Poles-Plus": ("2.0.6", "MIT", [
        "Updated for Factorio 2.1.",
        "Fixed: hidden lamps used the removed write access to LuaEntity::minable (now minable_flag).",
    ], {"category": "content"}),
    "Load-Furn-2-SpaceAgeFix": ("0.2.15", "MIT", [
        "Updated for Factorio 2.1.",
        "Fixed: recipes used RecipePrototype::category, which 2.1 ignores (furnace recipes, wood->coal and steel recipe were in the wrong category).",
        "Fixed: legacy mode did not detect vanilla recipes because of the new 'categories' array.",
        "Fixed: loader snapping and train loading used the old 8-direction values (0/2/4/6) and only worked facing north since Factorio 2.0.",
        "Fixed: underground belt snapping used the removed LuaEntity::neighbours (now underground_belt_neighbour).",
    ], {"category": "content", "author_lic": "fartdog, LightningMaster"}),
    "PipeVisualizer-Updated": ("2.4.7", "MIT", [
        "Updated for Factorio 2.1.",
        "Fixed: crash on load with the flib release for Factorio 2.1 (module __flib__.migration not found). The few flib modules used are now embedded; flib is no longer required.",
        "Fixed: LuaFluidBox was removed in 2.1; all fluid access now uses the new LuaEntity fluid methods.",
        "Fixed: PipeConnection::target is now the LuaEntity itself.",
        "Fixed: color-by-fluid never used the fluid segment contents (operator precedence bug).",
    ], {"category": "utilities"}),
    "RampantResources": ("1.3.2", "GPLv3", [
        "Updated for Factorio 2.1.",
        "Takes over the saved data of the original RampantResources mod (migrates_from), so resource amounts are not re-rolled.",
    ], {"category": "tweaks", "migrates_from": True}),
    "TheBigFurnace-Fork": ("0.2.3", "Unlicense", [
        "Updated for Factorio 2.1.",
        "Fixed: recipes used RecipePrototype::category, which 2.1 ignores (big smelting recipes could be crafted in assemblers/by hand).",
    ], {"category": "content"}),
    "UltimateBeltsSpaceAge": ("1.3.2", "MIT", [
        "Updated for Factorio 2.1.",
    ], {"category": "content"}),
    "beltcounter2": ("0.1.2", "Unlicense", [
        "Updated for Factorio 2.1.",
        "Fixed: data was stored in 'global' (renamed to 'storage' in 2.0) and therefore never saved; belt counters stopped working after loading a save.",
        "Fixed: existing belt counters are re-registered on load/update.",
        "Fixed: removed LuaEntity APIs in library code (minable, fluidbox, remove_fluid).",
    ], {"category": "utilities"}),
    "big-heat-furnace": ("0.0.7", "Unlicense", [
        "Updated for Factorio 2.1.",
        "Fixed: library code used removed recipe 'category' / item 'fuel_category' fields.",
    ], {"category": "content"}),
}
# kept under its original name (library other mods depend on by name), local use only
LOCAL_ONLY = {
    "simhelper": ("1.1.9", ["Updated for Factorio 2.1.", "Fixed: modloader uses 'storage' instead of 'global'."]),
}

UNLICENSE = """This is free and unencumbered software released into the public domain.

Anyone is free to copy, modify, publish, use, compile, sell, or
distribute this software, either in source code form or as a compiled
binary, for any purpose, commercial or non-commercial, and by any
means.

In jurisdictions that recognize copyright laws, the author or authors
of this software dedicate any and all copyright interest in the
software to the public domain. We make this dedication for the benefit
of the public at large and to the detriment of our heirs and
successors. We intend this dedication to be an overt act of
relinquishment in perpetuity of all present and future rights to this
software under copyright law.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR
OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
OTHER DEALINGS IN THE SOFTWARE.

For more information, please refer to <https://unlicense.org/>
"""

MIT = """MIT License

Copyright (c) {who}

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
"""


def new_name(old):
    return old.replace(" ", "-") + SUFFIX


def changelog_entry(version, notes):
    lines = ["-" * 99, f"Version: {version}", f"Date: {TODAY}", "  Changes:"]
    lines += [f"    - {n}" for n in notes]
    return "\n".join(lines) + "\n"


def fix_deps(deps, old):
    out = []
    for d in deps or []:
        m = re.match(r"^(\s*)base\s*(>=|>|=)?\s*[\d.]*\s*$", d)
        if m:
            out.append("base >= 2.1.0")
        else:
            out.append(d)
    if not any(re.match(r"^\s*base\b", d) for d in out):
        out.insert(0, "base >= 2.1.0")
    if old:
        out.append(f"! {old}")
    return out


def copy_tree(src, dst):
    for root, dirs, files in os.walk(src):
        dirs[:] = [d for d in dirs if d not in JUNK_DIRS]
        rel = os.path.relpath(root, src)
        os.makedirs(os.path.join(dst, rel), exist_ok=True)
        for f in files:
            if f in JUNK_FILES:
                continue
            shutil.copy2(os.path.join(root, f), os.path.join(dst, rel, f))


def rename_refs(folder, old, new):
    for root, _, files in os.walk(folder):
        for f in files:
            if os.path.splitext(f)[1].lower() not in TEXT_EXT or f == "info.json":
                continue
            p = os.path.join(root, f)
            with open(p, encoding="utf-8", errors="surrogateescape") as fh:
                s = fh.read()
            s2 = s.replace(f"__{old}__", f"__{new}__")
            if f.endswith(".cfg"):
                # locale keys for the mod's own title/description
                s2 = re.sub(rf"(?m)^{re.escape(old)}=", f"{new}=", s2)
            if s2 != s:
                with open(p, "w", encoding="utf-8", errors="surrogateescape") as fh:
                    fh.write(s2)


def zip_mod(folder, zipname):
    top = os.path.basename(folder)
    with zipfile.ZipFile(zipname, "w", zipfile.ZIP_DEFLATED) as z:
        for root, _, files in os.walk(folder):
            for f in sorted(files):
                full = os.path.join(root, f)
                arc = os.path.join(top, os.path.relpath(full, folder)).replace(os.sep, "/")
                z.write(full, arc)


def find_src(name):
    """Source folder of a mod by its info.json name (folders are named <name>_<version>)."""
    for d in sorted(os.listdir(WORK)):
        p = os.path.join(WORK, d, "info.json")
        if os.path.exists(p):
            with open(p, encoding="utf-8-sig") as f:
                if json.load(f).get("name") == name:
                    return os.path.join(WORK, d)
    raise SystemExit(f"mod source not found: {name}")


PORTAL = os.path.join(ROOT, "portal")


def portal_summary(new):
    """Hand-written mod portal summary from portal/summaries.json, if any."""
    p = os.path.join(PORTAL, "summaries.json")
    if os.path.exists(p):
        with open(p, encoding="utf-8") as f:
            return json.load(f).get(new)


def portal_description(new):
    """Hand-written mod portal description from portal/descriptions/<new>.md, if any."""
    p = os.path.join(PORTAL, "descriptions", f"{new}.md")
    if os.path.exists(p):
        with open(p, encoding="utf-8") as f:
            return f.read()


def build_one(old, version, notes, extra, rename=True):
    src = find_src(old)
    with open(os.path.join(src, "info.json"), encoding="utf-8-sig") as f:
        info = json.load(f)
    name = new_name(old) if rename else old
    folder = os.path.join(DIST, "mods", f"{name}_{version}")
    shutil.rmtree(folder, ignore_errors=True)
    copy_tree(src, folder)
    if rename:
        rename_refs(folder, old, name)

    orig_author = info.get("author", "")
    info["name"] = name
    info["version"] = version
    info["factorio_version"] = "2.1"
    info["dependencies"] = fix_deps(info.get("dependencies"), old if rename else None)
    info.pop("package", None)
    if rename:
        info["title"] = f"{info.get('title', old)} (2.1 Fix)"
        orig_url = f"https://mods.factorio.com/mod/{old.replace(' ', '%20')}"
        summary = portal_summary(name)
        info["description"] = summary or (f"Factorio 2.1 port of '{old}' by {orig_author} ({orig_url}). "
                                          f"All credit to the original author(s). " + info.get("description", ""))
        info["author"] = f"{orig_author} (2.1 port)"
        info["homepage"] = orig_url
        info.pop("contact", None)
        if extra.get("migrates_from"):
            info["migrates_from"] = [old]
    with open(os.path.join(folder, "info.json"), "w", encoding="utf-8") as f:
        json.dump(info, f, indent=2, ensure_ascii=False)
        f.write("\n")

    # changelog (prepend)
    cl = os.path.join(folder, "changelog.txt")
    old_cl = ""
    if os.path.exists(cl):
        with open(cl, encoding="utf-8-sig", errors="surrogateescape") as f:
            old_cl = f.read()
    with open(cl, "w", encoding="utf-8", errors="surrogateescape") as f:
        if old_cl.strip() and not old_cl.lstrip().startswith("---"):
            old_cl = "-" * 99 + "\n" + old_cl.lstrip()
        f.write(changelog_entry(version, notes) + old_cl)

    # licence file for mods that ship none (MIT needs the author, Unlicense is fixed text)
    lic = MODS.get(old, (None, None))[1]
    has = any(n.lower().startswith(("license", "copying")) for n in os.listdir(folder))
    if rename and not has:
        if lic == "MIT" and "author_lic" in extra:
            with open(os.path.join(folder, "LICENSE"), "w") as f:
                f.write(MIT.format(who=extra["author_lic"]))
        elif lic == "Unlicense":
            with open(os.path.join(folder, "LICENSE"), "w") as f:
                f.write(UNLICENSE)

    zname = os.path.join(DIST, f"{name}_{version}.zip")
    zip_mod(folder, zname)
    return name, version, zname


if __name__ == "__main__":
    shutil.rmtree(DIST, ignore_errors=True)
    os.makedirs(os.path.join(DIST, "mods"))
    for old, (ver, lic, notes, extra) in MODS.items():
        print(build_one(old, ver, notes, extra))
    for old, (ver, notes) in LOCAL_ONLY.items():
        print(build_one(old, ver, notes, {}, rename=False))
