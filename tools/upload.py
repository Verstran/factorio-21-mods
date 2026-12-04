"""Publish the built mods (dist/*.zip) to the Factorio mod portal.

Run tools/build.py first. Without --go nothing is uploaded: the script only
shows what it would do and writes the portal descriptions to dist/portal/.

    python3 tools/upload.py                      # dry run for all mods
    python3 tools/upload.py --go                 # upload all mods
    python3 tools/upload.py --go beltcounter2    # only this mod (original name)

Needs an API key from https://factorio.com/profile ("API keys") with the
scopes "ModPortal: Upload Mods", "ModPortal: Publish Mods" and
"ModPortal: Edit Mods", in the environment variable FACTORIO_API_KEY.

New mods are published (init_publish), existing ones get a new release
(init_upload). A release whose version is already on the portal is skipped.
API: https://wiki.factorio.com/Mod_upload_API
"""
import json, os, sys, urllib.parse, urllib.request, urllib.error, uuid

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build  # noqa: E402

API = "https://mods.factorio.com/api"
SOURCE_URL = "https://github.com/Verstran/factorio-21-mods"
LICENSES = {"MIT": "default_mit", "GPLv3": "default_gnugplv3", "Unlicense": "default_unlicense"}


def http(method, url, key=None, fields=None, file=None):
    headers = {"User-Agent": "factorio-21-mods-upload"}
    if key:
        headers["Authorization"] = f"Bearer {key}"
    body = None
    if file is not None:
        boundary = uuid.uuid4().hex
        parts = []
        for k, v in (fields or {}).items():
            parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode())
        with open(file, "rb") as f:
            data = f.read()
        parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="{os.path.basename(file)}"\r\n'
                     f"Content-Type: application/zip\r\n\r\n".encode() + data + b"\r\n")
        parts.append(f"--{boundary}--\r\n".encode())
        body = b"".join(parts)
        headers["Content-Type"] = f"multipart/form-data; boundary={boundary}"
    elif fields is not None:
        body = urllib.parse.urlencode(fields).encode()
        headers["Content-Type"] = "application/x-www-form-urlencoded"
    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            return r.status, json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        try:
            return e.code, json.loads(e.read() or b"{}")
        except ValueError:
            return e.code, {}


def portal_releases(name):
    """Versions already on the portal, or None if the mod does not exist yet."""
    status, data = http("GET", f"{API}/mods/{urllib.parse.quote(name)}")
    if status == 404:
        return None
    if status != 200:
        raise SystemExit(f"{name}: portal lookup failed (HTTP {status}): {data}")
    return {r["version"] for r in data.get("releases", [])}


def description(old, new, info, notes):
    custom = build.portal_description(new)  # hand-written text in portal/descriptions/<new>.md
    if custom:
        return custom.rstrip() + f"\n\nSource code and all changes: {SOURCE_URL}\n"
    orig = f"https://mods.factorio.com/mod/{old.replace(' ', '%20')}"
    lines = [
        f"Factorio 2.1 port of [{old}]({orig}) by {info.get('author', '').replace(' (2.1 port)', '')}.",
        "All credit goes to the original author(s). This fork only makes the mod work on Factorio 2.1;",
        "if the original gets updated for 2.1, please switch back to it.",
        "",
        f"Cannot be enabled together with the original `{old}`. Prototype and setting names are unchanged,",
        "so existing saves keep their buildings, items and settings.",
        "",
        "## Changes in this port",
        "",
    ] + [f"- {n}" for n in notes] + [
        "",
        f"Source code and all changes: {SOURCE_URL}",
    ]
    return "\n".join(lines) + "\n"


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    go = "--go" in sys.argv
    key = os.environ.get("FACTORIO_API_KEY")
    if go and not key:
        raise SystemExit("FACTORIO_API_KEY is not set (see the top of this file).")
    os.makedirs(os.path.join(build.DIST, "portal"), exist_ok=True)

    for old, (version, lic, notes, extra) in build.MODS.items():
        if args and old not in args:
            continue
        new = build.new_name(old)
        zpath = os.path.join(build.DIST, f"{new}_{version}.zip")
        if not os.path.exists(zpath):
            raise SystemExit(f"{zpath} missing, run tools/build.py first")
        info = json.load(open(os.path.join(build.DIST, "mods", f"{new}_{version}", "info.json"), encoding="utf-8"))
        desc = description(old, new, info, notes)
        with open(os.path.join(build.DIST, "portal", f"{new}.md"), "w", encoding="utf-8") as f:
            f.write(desc)
        details = {
            "description": desc,
            "category": extra.get("category", "no-category"),
            "license": LICENSES[lic],
            "source_url": SOURCE_URL,
        }

        if not go:
            print(f"[dry run] {new} {version}: {os.path.basename(zpath)}, category={details['category']}, "
                  f"license={details['license']}, description -> dist/portal/{new}.md")
            continue

        releases = portal_releases(new)
        if releases is not None and version in releases:
            print(f"{new} {version}: already on the portal, skipped")
            continue
        endpoint = "v2/mods/init_publish" if releases is None else "v2/mods/releases/init_upload"
        status, data = http("POST", f"{API}/{endpoint}", key, {"mod": new})
        if status != 200 or "upload_url" not in data:
            raise SystemExit(f"{new}: {endpoint} failed (HTTP {status}): {data}")
        fields = details if releases is None else {}
        status, data = http("POST", data["upload_url"], fields=fields, file=zpath)
        if status != 200 or not data.get("success"):
            raise SystemExit(f"{new}: upload failed (HTTP {status}): {data}")
        print(f"{new} {version}: {'published' if releases is None else 'uploaded'}")

    if not go:
        print("\nNothing uploaded. Check dist/portal/*.md, then run again with --go.")


if __name__ == "__main__":
    main()
