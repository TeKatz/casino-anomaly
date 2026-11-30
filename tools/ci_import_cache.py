#!/usr/bin/env python3
"""Optional CI-only cache for Godot's derived imports, never for source assets.

Exact keys are intentional: no restore prefix may cross asset/config changes.
The editor filesystem/UID/shader caches and exported builds are not shared.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = "godot-import-v2"
SKIP_DIRS = {".git", ".godot", ".github", "__pycache__", "artifacts", "build",
             "qa-logs", ".idea", ".vscode", ".venv", "node_modules"}
NON_INPUT_SUFFIXES = {".md", ".txt", ".pyc", ".cs", ".csproj"}
STATE = ".godot/ci_import_inputs.json"
SIDECARS = ".godot/ci_import_sidecars"
IMPORTED = ".godot/imported"


def inventory(root):
    """Include new/ignored source assets after the verified source importers run."""
    for directory, dirs, names in os.walk(root, followlinks=False):
        # Documentation and raw source archives are not Godot import inputs.
        # Only skip these explicitly ignored root folders; their marker
        # itself participates in the key so removing it invalidates the cache.
        if Path(directory) == root:
            for name in ("docs", "source_assets"):
                marker = root / name / ".gdignore"
                if name in dirs and marker.is_file():
                    dirs.remove(name)
                    yield marker.relative_to(root), marker
        dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS)
        for name in sorted(names):
            p = Path(directory) / name
            rel = p.relative_to(root)
            if p.is_symlink() or not p.is_file():
                continue
            if rel.as_posix() in {"version.json", "import.log", "render-asset-audit.json"}:
                continue
            if rel.parts[:2] == ("src", "CasinoAnomaly.Updater"):
                continue
            if p.suffix.lower() in NON_INPUT_SUFFIXES:
                continue
            # Runtime-only GDScript edits don't alter native asset imports.
            # Import/editor plugins and any @tool script are conservative inputs.
            if p.suffix == ".gd" and rel.parts[0] not in {"addons", "editor", "tools"}:
                if not any(line.strip() == "@tool" for line in
                           p.read_text(encoding="utf-8-sig").splitlines()):
                    continue
            # UID sidecars are included for authored resources, but script UIDs
            # are reconstructed by the editor and are not imported asset bytes.
            if name.endswith(".gd.uid"):
                continue
            yield rel, p


def fingerprint(root, engine):
    digest = hashlib.sha256()
    digest.update((SCHEMA + "\0" + engine + "\0").encode())
    before = []
    for rel, path in sorted(inventory(root), key=lambda item: item[0].as_posix()):
        with path.open("rb") as stream:
            checksum = hashlib.file_digest(stream, "sha256").hexdigest()
        digest.update((rel.as_posix() + "\0" + checksum + "\n").encode())
        if rel.suffix == ".import":
            before.append(rel.as_posix())
    return digest.hexdigest(), before


def write_output(name, value):
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
            out.write(f"{name}={value}\n")


def prepare(root, engine):
    version = subprocess.check_output([engine, "--version"], text=True, timeout=15).strip()
    if not version:
        raise RuntimeError("Godot version unavailable")
    digest, before = fingerprint(root, version)
    state = root / STATE
    state.parent.mkdir(parents=True, exist_ok=True)
    state.write_text(json.dumps({"before": before, "restored": []}), encoding="utf-8")
    key = f"{SCHEMA}-{platform.system()}-{platform.machine()}-{digest}"
    print(f"Godot {version}; exact import cache key: {key}")
    write_output("key", key)
    return key


def read_state(root):
    return json.loads((root / STATE).read_text(encoding="utf-8"))


def safe_sidecar(root, relative):
    rel = Path(relative)
    if rel.is_absolute() or ".." in rel.parts or rel.suffix != ".import":
        raise ValueError(f"Invalid cached sidecar path: {relative}")
    target = root / rel
    if not target.resolve().is_relative_to(root.resolve()):
        raise ValueError(f"Sidecar escapes project: {relative}")
    return target


def clear(root, failed_import=False):
    """Clean derived CI data; never remove a pre-existing import preset."""
    state = read_state(root)
    generated = set(state["restored"])
    if failed_import:
        before = set(state["before"])
        generated.update(rel.as_posix() for rel, _ in inventory(root)
                         if rel.suffix == ".import" and rel.as_posix() not in before)
    for relative in generated:
        safe_sidecar(root, relative).unlink(missing_ok=True)
    state["restored"] = []
    (root / STATE).write_text(json.dumps(state), encoding="utf-8")
    for relative in (IMPORTED, SIDECARS, ".godot/editor", ".godot/shader_cache"):
        path = root / relative
        if path.exists():
            shutil.rmtree(path)
    (root / ".godot/uid_cache.bin").unlink(missing_ok=True)


def restore(root, hit):
    if not hit:
        clear(root)
        print("No exact cache hit; normal clean Godot import.")
        return False
    state = read_state(root)
    before = set(state["before"])
    try:
        if not (root / IMPORTED).is_dir():
            raise ValueError("Cache has no imported resources")
        snapshot = root / SIDECARS
        if snapshot.exists():
            for source in sorted(snapshot.rglob("*.import")):
                relative = source.relative_to(snapshot).as_posix()
                target = safe_sidecar(root, relative)
                if source.is_symlink() or relative in before or target.exists():
                    continue
                # Never introduce sidecars for a deleted or absent source.
                if not target.with_suffix("").is_file():
                    raise ValueError(f"Missing original asset for {relative}")
                # Journal first so a partial copy is also cleaned on failure.
                state["restored"].append(relative)
                (root / STATE).write_text(json.dumps(state), encoding="utf-8")
                shutil.copyfile(source, target)
        print(f"Exact import cache restored ({len(state['restored'])} generated sidecars).")
        return True
    except (OSError, ValueError) as error:
        print(f"Cache restore rejected: {error}; using clean import.")
        clear(root)
        return False


def pack(root):
    """After successful editor import, snapshot only newly generated sidecars."""
    state = read_state(root)
    before = set(state["before"])
    snapshot = root / SIDECARS
    if snapshot.exists():
        shutil.rmtree(snapshot)
    snapshot.mkdir(parents=True)
    count = 0
    for rel, source in inventory(root):
        if rel.suffix != ".import" or rel.as_posix() in before:
            continue
        if not source.with_suffix("").is_file():
            continue
        target = snapshot / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
        count += 1
    print(f"Prepared {count} generated import sidecars for cache.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    p = sub.add_parser("prepare")
    p.add_argument("--engine", required=True)
    p = sub.add_parser("restore")
    p.add_argument("--hit", default="")
    p = sub.add_parser("clear")
    p.add_argument("--failed-import", action="store_true")
    sub.add_parser("pack")
    args = parser.parse_args()
    if args.command == "prepare":
        prepare(ROOT, args.engine)
    elif args.command == "restore":
        write_output("reused", str(restore(ROOT, args.hit == "true")).lower())
    elif args.command == "clear":
        clear(ROOT, args.failed_import)
    elif args.command == "pack":
        pack(ROOT)


if __name__ == "__main__":
    main()
