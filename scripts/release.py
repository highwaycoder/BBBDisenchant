#!/usr/bin/env python3
"""Build the addon zip and (optionally) upload it to CurseForge.

    python scripts/release.py              # build dist/BBBDisenchant-<version>.zip
    python scripts/release.py --upload    # build, then upload to CurseForge

Upload needs these environment variables:
    CF_API_TOKEN         CurseForge API token (https://authors-old.curseforge.com/account/api-tokens)
    CF_PROJECT_ID        numeric project id (shown in the project's About box on CurseForge)
    CF_GAME_VERSION_IDS  optional, comma-separated CurseForge game version ids. If unset, the
                         script looks up the version named after the TOC's ## Interface
                         (16001 -> "1.60.1") and fails if it doesn't find exactly one.

The version comes from the TOC. If RELEASE_TAG (or GITHUB_REF_NAME on a tag push) is set,
it must be "v<version>", so a tag can't ship a zip with a different version inside.
Release type: "alpha"/"beta" in the version -> alpha/beta file, otherwise release.
Changelog: the "## <version>" section of CHANGELOG.md.

Standard library only, so it runs the same on Windows and in GitHub Actions.
"""
import json
import os
import re
import sys
import urllib.error
import urllib.request
import uuid
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ADDON = "BBBDisenchant"
API = "https://wow.curseforge.com/api"


def toc_field(name):
    text = (ROOT / ADDON / f"{ADDON}.toc").read_text(encoding="utf-8-sig")
    m = re.search(rf"^## {name}:\s*(.+?)\s*$", text, re.M)
    if not m:
        sys.exit(f"TOC has no ## {name}")
    return m.group(1)


def changelog(version):
    path = ROOT / "CHANGELOG.md"
    if not path.exists():
        return f"Version {version}"
    m = re.search(rf"^## {re.escape(version)}\s*\n(.*?)(?=^## |\Z)", path.read_text(encoding="utf-8"), re.M | re.S)
    return m.group(1).strip() if m else f"Version {version}"


def build(version):
    dist = ROOT / "dist"
    dist.mkdir(exist_ok=True)
    out = dist / f"{ADDON}-{version}.zip"
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted((ROOT / ADDON).rglob("*")):
            if f.is_file():
                z.write(f, f.relative_to(ROOT).as_posix())
    print(f"built {out.relative_to(ROOT)}")
    return out


def request(url, token, data=None, headers=None):
    req = urllib.request.Request(url, data=data, headers={"X-Api-Token": token, **(headers or {})})
    try:
        with urllib.request.urlopen(req) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        sys.exit(f"CurseForge {e.code} for {url}: {e.read().decode(errors='replace')}")


def game_versions(token):
    ids = os.environ.get("CF_GAME_VERSION_IDS", "").strip()
    if ids:
        return [int(i) for i in ids.split(",") if i.strip()]
    n = int(toc_field("Interface"))
    name = f"{n // 10000}.{n // 100 % 100}.{n % 100}"
    matches = [v for v in request(f"{API}/game/versions", token) if v.get("name") == name]
    if len(matches) != 1:
        found = ", ".join(f"{v['id']} (type {v.get('gameVersionTypeID')})" for v in matches) or "none"
        sys.exit(f"Game version '{name}': found {found}. Set CF_GAME_VERSION_IDS explicitly.")
    print(f"game version {name} -> id {matches[0]['id']}")
    return [matches[0]["id"]]


def upload(zip_path, version):
    token, project = os.environ.get("CF_API_TOKEN"), os.environ.get("CF_PROJECT_ID")
    if not token or not project:
        sys.exit("CF_API_TOKEN and CF_PROJECT_ID must be set to upload")
    lower = version.lower()
    metadata = {
        "changelog": changelog(version),
        "changelogType": "markdown",
        "displayName": f"{ADDON} {version}",
        "gameVersions": game_versions(token),
        "releaseType": "alpha" if "alpha" in lower else "beta" if "beta" in lower else "release",
    }
    boundary = uuid.uuid4().hex
    body = b"".join([
        f'--{boundary}\r\nContent-Disposition: form-data; name="metadata"\r\n'
        f"Content-Type: application/json\r\n\r\n".encode(),
        json.dumps(metadata).encode(), b"\r\n",
        f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="{zip_path.name}"\r\n'
        f"Content-Type: application/zip\r\n\r\n".encode(),
        zip_path.read_bytes(), f"\r\n--{boundary}--\r\n".encode(),
    ])
    result = request(f"{API}/projects/{project}/upload-file", token, body,
                     {"Content-Type": f"multipart/form-data; boundary={boundary}"})
    print(f"uploaded {zip_path.name} to CurseForge project {project} as {metadata['releaseType']}: file id {result.get('id')}")


def main():
    version = toc_field("Version")
    tag = os.environ.get("RELEASE_TAG") or (os.environ.get("GITHUB_REF_NAME") if os.environ.get("GITHUB_REF_TYPE") == "tag" else None)
    if tag and tag != f"v{version}":
        sys.exit(f"tag {tag} does not match TOC version {version} (expected v{version})")
    zip_path = build(version)
    if "--upload" in sys.argv[1:]:
        upload(zip_path, version)


if __name__ == "__main__":
    main()
