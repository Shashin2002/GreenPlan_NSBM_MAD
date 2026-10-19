"""Validate exclusive file ownership and create source-only member ZIPs.

Run from any directory: python tools/prepare_handover.py
Never reads .env or includes ignored files. Does not run Git mutations.
"""
import json
from pathlib import Path
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def main():
    manifest = json.loads((ROOT / "handover/ownership.json").read_text(encoding="utf-8"))
    owned = {}
    for member in manifest["members"]:
        for commit in member["commits"]:
            for name in commit["files"]:
                if name in owned:
                    raise ValueError(f"Duplicate ownership: {name}")
                path = ROOT / name
                if not path.is_file() or not path.resolve().is_relative_to(ROOT):
                    raise ValueError(f"Missing or unsafe path: {name}")
                ignored = subprocess.run(["git", "check-ignore", "--quiet", "--no-index", name], cwd=ROOT)
                if ignored.returncode == 0:
                    raise ValueError(f"Ignored file in manifest: {name}")
                if ignored.returncode != 1:
                    raise RuntimeError(f"Could not check ignore rules: {name}")
                owned[name] = member["id"]
    visible = subprocess.check_output(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"], cwd=ROOT
    ).decode().split("\0")
    missing = set(filter(None, visible)) - set(owned)
    if missing:
        raise ValueError(f"Files missing from manifest: {sorted(missing)}")
    target = ROOT / "handover/packages"
    target.mkdir(parents=True, exist_ok=True)
    for member in manifest["members"]:
        files = [f for c in member["commits"] for f in c["files"]]
        archive = target / f'{member["id"]}-{member["short"]}.zip'
        with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as package:
            for name in files:
                package.write(ROOT / name, name)
        print(f'{member["id"]}: {len(files)} files, {len(member["commits"])} planned commits -> {archive.name}')
    print("Ownership coverage complete; no duplicate or ignored files packaged.")


if __name__ == "__main__":
    main()
