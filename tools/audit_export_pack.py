#!/usr/bin/env python3
"""Read the actual unencrypted standalone Godot 4.5 PCK directory.
No extraction, modification, or game execution. Fail before publishing an
export missing required runtime resources or containing excluded resources.
"""
from __future__ import annotations

import argparse
import collections
import json
from pathlib import Path
import re
import struct
import sys

ROOT = Path(__file__).resolve().parents[1]
# Explicit exclusions, not an unsafe static-only reachability allowlist.
EXCLUDED_PREFIXES = ["tests/","docs/","source_assets/","tools/","editor/","models/backrooms/oxygen/sources/","models/backrooms/oxygen/vol1/","models/backrooms/oxygen/vol2/","models/silent_audience/female/","models/silent_audience/guard/","models/silent_audience/old_man/"]
EXCLUDED_FILES = ["branding/casino_anomaly_cinematic_1920x1080.png"]
REQUIRED = (
    "project.binary", "version.json", "ui/menu.tscn",
    "gameplay/tutorial.tscn", "gameplay/grand_entrance_hall.tscn",
    "gameplay/casino/main.tscn", "gameplay/hotel_wing/main.tscn",
    "gameplay/hotel_wing/room.tscn", "gameplay/midnight_pool/main.tscn",
    "gameplay/midnight_pool/room.tscn", "backrooms/backrooms_labyrinth.tscn",
    "models/silent_audience/security_guard/scene.gltf",
    "models/silent_audience/suit_man/scene.gltf",
    "models/escort_animations/UAL1_Standard.glb",
    "models/tutorial_user/vintage_gramophone/scene.gltf",
    "models/tutorial_user/books_with_magnifier/scene.gltf",
    "models/tutorial_user/wall_light/scene.gltf",
    "models/tutorial_user/desk_bell/scene.gltf",
    "audio/hmm_menu_seamless.ogg", "audio/casino_room_tone_seamless.ogg",
    "audio/night_in_venice_gramophone.ogg",
    "assets/qwantani_night_puresky/qwantani_night_puresky_4k.hdr",
    "lighting/hotel_wing.res", "lighting/main_wing.res", "lighting/west_wing.res",
)
REFERENCE_RE = re.compile(r'res://([^"\s\),]+)')
PATH_RE = re.compile(r'(?:^|\n)path(?:\.[^=\s]+)?\s*=\s*"res://([^"]+)"')


def excluded(name):
    return name in EXCLUDED_FILES or any(name.startswith(p) for p in EXCLUDED_PREFIXES)


def read_exact(stream, count):
    data = stream.read(count)
    if len(data) != count:
        raise ValueError("Truncated PCK directory")
    return data


def u32(stream):
    return struct.unpack("<I", read_exact(stream, 4))[0]


def directory(path):
    # Godot 4.5.1 core/io/file_access_pack.cpp: v3 uses a directory
    # offset; v2 has 16 reserved u32 words before the directory.
    total = path.stat().st_size
    with path.open("rb") as stream:
        magic, version, major, minor, patch, flags, base = struct.unpack(
            "<4sIIIIIQ", read_exact(stream, 32))
        if magic != b"GDPC" or version not in (2, 3) or major != 4 or flags & ~2:
            raise ValueError("Unsupported or encrypted standalone Godot PCK")
        if version == 3:
            offset = struct.unpack("<Q", read_exact(stream, 8))[0]
            if not 40 <= offset <= total - 4:
                raise ValueError("Invalid PCK directory offset")
            stream.seek(offset)
        else:
            read_exact(stream, 64)
        count = u32(stream)
        if not 0 < count <= 200000:
            raise ValueError("Invalid PCK entry count")
        entries = {}
        for _ in range(count):
            length = u32(stream)
            if not 0 < length <= 16384:
                raise ValueError("Invalid PCK entry path length")
            name = read_exact(stream, length).rstrip(b"\0").decode("utf-8").removeprefix("res://")
            offset, size, _, entry_flags = struct.unpack("<QQ16sI", read_exact(stream, 36))
            if entry_flags or base + offset + size > total or not name or name in entries:
                raise ValueError("Invalid or duplicate PCK entry: " + name)
            entries[name] = (base + offset, size)
    return entries


def remap_targets(text):
    return PATH_RE.findall(text)


def read_entry(stream, entry):
    offset, size = entry
    if size > 1024 * 1024:
        raise ValueError("Unexpectedly large resource remap")
    stream.seek(offset)
    return read_exact(stream, size).decode("utf-8-sig")


def resource_present(stream, entries, path):
    if path in entries:
        return True
    for suffix in (".remap", ".import"):
        if path + suffix in entries:
            if any(target in entries for target in remap_targets(
                    read_entry(stream, entries[path + suffix]))):
                return True
    return path.endswith(".gd") and path[:-3] + ".gdc" in entries


def forbidden_references(root):
    bad = []
    # Only game code, scenes, materials and live resource descriptions.
    # Editor bake target registry intentionally references offline tools.
    for folder in ("gameplay", "ui", "backrooms", "assets/materials"):
        for path in (root / folder).rglob("*"):
            if path.suffix not in (".gd", ".gdshader", ".tscn", ".tres", ".json"):
                continue
            for match in REFERENCE_RE.findall(path.read_text(encoding="utf-8-sig")):
                if excluded(match):
                    bad.append(f"{path.relative_to(root).as_posix()}: {match}")
    return sorted(set(bad))


def audit(root, pack, zip_path=None):
    entries = directory(pack)
    missing, leaked = [], []
    forbidden = forbidden_references(root)
    required = list(REQUIRED)
    required += [
        p.relative_to(root).as_posix()
        for folder, pattern in (("gameplay/anomaly_definitions", "*.tres"),
                                ("audio/footsteps", "*.wav"),
                                ("audio/flood", "*.wav"))
        for p in sorted((root / folder).rglob(pattern))
    ]
    with pack.open("rb") as stream:
        for path in sorted(set(required)):
            if not resource_present(stream, entries, path):
                missing.append(path)
    # Excluded source paths must not leave their imported .ctex/.scn
    # payloads behind under .godot/imported either.
    excluded_targets = set()
    for prefix in EXCLUDED_PREFIXES:
        for sidecar in (root / prefix).rglob("*.import"):
            excluded_targets.update(remap_targets(sidecar.read_text(encoding="utf-8-sig")))
    for name in EXCLUDED_FILES:
        sidecar = root / (name + ".import")
        if sidecar.is_file():
            excluded_targets.update(remap_targets(sidecar.read_text(encoding="utf-8-sig")))
    for name in entries:
        if excluded(name) or name in excluded_targets:
            leaked.append(name)
    # Attribute imported payloads back to their original source directories
    # when their exported remap identifies one; count every payload once.
    origins = {}
    with pack.open("rb") as stream:
        for name, entry in entries.items():
            if name.endswith((".remap", ".import")):
                for target in remap_targets(read_entry(stream, entry)):
                    origins.setdefault(target, name)
    groups = collections.Counter()
    for name, (_, size) in entries.items():
        group = origins.get(name, name).split("/")[0]
        groups[group] += size
    report = {
        "pack_bytes": pack.stat().st_size,
        "package_zip_bytes": zip_path.stat().st_size if zip_path else None,
        "entry_count": len(entries),
        "payload_bytes_by_group": dict(groups.most_common()),
        "largest_entries": [
            {"path": n, "source_remap": origins.get(n), "bytes": s}
            for n, (_, s) in sorted(entries.items(), key=lambda item: -item[1][1])[:50]
        ],
        "required_count": len(set(required)),
        "missing_required": missing,
        "excluded_payloads": sorted(leaked),
        "forbidden_runtime_references": forbidden,
    }
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pack", type=Path)
    parser.add_argument("--zip", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--root", type=Path, default=ROOT)
    args = parser.parse_args()
    try:
        report = audit(args.root, args.pack, args.zip)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        print(f"Export inventory: {report['entry_count']} entries; "
              f"PCK {report['pack_bytes']:,} bytes; ZIP {report['package_zip_bytes']} bytes.")
        for key in ("missing_required", "excluded_payloads", "forbidden_runtime_references"):
            if report[key]:
                print(key, report[key], file=sys.stderr)
        if any(report[k] for k in ("missing_required", "excluded_payloads", "forbidden_runtime_references")):
            return 1
        return 0
    except (OSError, ValueError, struct.error) as error:
        print("Export audit failed:", error, file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
