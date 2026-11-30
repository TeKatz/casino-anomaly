#!/usr/bin/env python3
"""Verify and unpack the two user-approved Casino Anomaly seamless loops.

GitHub Actions and the local Godot editor use the same ZIP, checksum and
paths. Missing ZIP is a supported pre-upload state: no substitute audio is
silently inserted. Never download copyrighted assets during game runtime.
"""
import argparse
import hashlib
import json
import sys
import shutil
import subprocess
import tempfile
import urllib.request
import zipfile
from urllib.parse import urlsplit
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_ARCHIVE = ROOT / "source_assets/audio_drop" / "casino_anomaly_seamless_audio.zip"
DEFAULT_OUTPUT = ROOT / "audio"
HOTEL_SOURCE = ROOT / "source_assets/audio_drop/night_in_venice.mp3"
HOTEL_SOURCE_URL = "https://incompetech.com/music/royalty-free/mp3-royaltyfree/Night%20in%20Venice.mp3"
HOTEL_SOURCE_SHA256 = "c61435f6f86853b5aefcf4479f3a1266f8887da97d8022c8f1137798076129e4"
HOTEL_SOURCE_BYTES = 8860758
HOTEL_OUTPUT = "night_in_venice_gramophone.ogg"
# Exact edit of the owner-approved original. Remove opening/closing fades
# and overlap the two beat-aligned excerpts before joining the loop.
HOTEL_FILTER = (
    "[0:a]aformat=sample_rates=44100:channel_layouts=mono,"
    "highpass=f=180,lowpass=f=4200,volume=0.72,asplit=3[m][t][h];"
    "[m]atrim=start=2.13063:end=212.936,asetpts=PTS-STARTPTS[mid];"
    "[t]atrim=start=212.936:end=213.98863,asetpts=PTS-STARTPTS[tail];"
    "[h]atrim=start=1.078:end=2.13063,asetpts=PTS-STARTPTS[head];"
    "[tail][head]acrossfade=d=1.05263:c1=tri:c2=tri[blend];"
    "[mid][blend]concat=n=2:v=0:a=1[loop]"
)
ARCHIVE_SHA256 = "51fda271b62575657d86a11390879db8f7f6468f3ea7166298045ff70a9d6d44"
TRACKS = {
    "menu": {
        "name": "hmm_menu_seamless.ogg",
        "sha256": "2ceb4cd58c0ea6a8fe19aabed8db9b52f2549ec00afe9b02cd6721603cc18c69",
        "bytes": 1222176,
        "channels": 2,
        "duration_seconds": 92.754,
    },
    "ambient": {
        "name": "casino_room_tone_seamless.ogg",
        "sha256": "b2385458841299cda368ad523b77d31c95e49ea7d1e1cc008040d34f8a531717",
        "bytes": 117247,
        "channels": 1,
        "duration_seconds": 13.219,
    },
}
EXPECTED_NAMES = {
    "hmm_menu_seamless.ogg",
    "casino_room_tone_seamless.ogg",
    "audio_manifest.json",
    "LICENSE_AND_SOURCES.txt",
}


def import_audio(archive: Path, output: Path, required: bool = False) -> bool:
    if not archive.is_file():
        if required:
            raise FileNotFoundError(f"Audio ZIP missing at {archive}")
        print("Casino audio source ZIP not uploaded yet: silent audio fallback.")
        return False

    raw = archive.read_bytes()
    if hashlib.sha256(raw).hexdigest() != ARCHIVE_SHA256:
        raise ValueError("Casino audio ZIP SHA-256 differs from the user-reviewed package")

    with zipfile.ZipFile(archive) as bundle:
        names = set(bundle.namelist())
        if names != EXPECTED_NAMES:
            raise ValueError(f"Unexpected audio ZIP members: {sorted(names ^ EXPECTED_NAMES)}")
        manifest = json.loads(bundle.read("audio_manifest.json"))
        if manifest.get("schema_version") != 1:
            raise ValueError("Wrong audio manifest schema")
        for role, expected in TRACKS.items():
            entry = manifest["assets"][role]
            if entry.get("filename") != expected["name"]:
                raise ValueError(f"Wrong filename for {role}")
            payload = bundle.read(expected["name"])
            if len(payload) != expected["bytes"]:
                raise ValueError(f"Wrong byte count for {role}")
            if hashlib.sha256(payload).hexdigest() != expected["sha256"]:
                raise ValueError(f"Audio track hash differs for {role}")
            if payload[:4] != b"OggS":
                raise ValueError(f"Expected Ogg Vorbis for {role}")
            if entry.get("samplerate") != 44100 or entry.get("channels") != expected["channels"]:
                raise ValueError(f"Audio stream properties differ for {role}")
            if abs(float(entry.get("duration_seconds", 0)) - expected["duration_seconds"]) > 0.05:
                raise ValueError(f"Audio loop duration differs for {role}")
            if entry.get("processed_sha256") != expected["sha256"]:
                raise ValueError(f"Audio manifest hash differs for {role}")
        credits = bundle.read("LICENSE_AND_SOURCES.txt").decode("utf-8")
        if "Xythe" not in credits or "CC0" not in credits or "NOT established" not in credits:
            raise ValueError("Audio credit metadata is missing")
        output.mkdir(parents=True, exist_ok=True)
        for expected in TRACKS.values():
            (output / expected["name"]).write_bytes(bundle.read(expected["name"]))
    print("Verified both pre-crossfaded Casino Anomaly Ogg loops.")
    return True


def _verify_hotel_source(source: Path) -> None:
    if source.stat().st_size != HOTEL_SOURCE_BYTES:
        raise ValueError("Night in Venice source size differs from owner-approved MP3")
    with source.open("rb") as stream:
        if hashlib.file_digest(stream, "sha256").hexdigest() != HOTEL_SOURCE_SHA256:
            raise ValueError("Night in Venice source SHA-256 differs from owner-approved MP3")


def import_hotel_audio(source: Path, output: Path) -> None:
    """Prepare a filtered, mono Ogg loop before editor import/export."""
    ffmpeg = shutil.which("ffmpeg")
    if ffmpeg is None:
        raise FileNotFoundError("FFmpeg with libvorbis is required to prepare Hotel Wing music")
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="hotel-audio-") as directory:
        temp = Path(directory)
        if not source.is_file():
            if source != HOTEL_SOURCE:
                raise FileNotFoundError(source)
            source = temp / "Night in Venice.mp3"
            request = urllib.request.Request(
                HOTEL_SOURCE_URL, headers={"User-Agent": "CasinoAnomalyAudioImport/1.0"}
            )
            with urllib.request.urlopen(request, timeout=120) as response:
                target = urlsplit(response.geturl())
                if target.scheme != "https" or target.hostname not in (
                    "incompetech.com", "www.incompetech.com", "downloads.incompetech.com"
                ) or target.port not in (None, 443):
                    raise ValueError("Unapproved music source redirect")
                payload = response.read(HOTEL_SOURCE_BYTES + 1)
            if len(payload) != HOTEL_SOURCE_BYTES:
                raise ValueError("Downloaded music does not match the approved file size")
            source.write_bytes(payload)
        _verify_hotel_source(source)
        staged = output / (HOTEL_OUTPUT + ".tmp")
        try:
            subprocess.run(
                [ffmpeg, "-hide_banner", "-loglevel", "error", "-y",
                 "-i", str(source), "-filter_complex", HOTEL_FILTER,
                 "-map", "[loop]", "-c:a", "libvorbis", "-q:a", "4",
                 "-map_metadata", "-1",
                 "-metadata", "title=Night in Venice (Gramophone Loop)",
                 "-metadata", "artist=Kevin MacLeod",
                 "-metadata", "license=CC BY 4.0",
                 "-metadata", "comment=Mono, filtered and crossfaded for Casino Anomaly",
                 "-f", "ogg", str(staged)], check=True
            )
            with staged.open("rb") as result:
                if result.read(4) != b"OggS":
                    raise ValueError("Hotel audio encoder did not produce Ogg")
            staged.replace(output / HOTEL_OUTPUT)
        finally:
            staged.unlink(missing_ok=True)
    print("Verified original Night in Venice and generated Hotel Wing mono Ogg loop.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--require", action="store_true",
                        help="Fail if the ZIP is missing; use after the one-time upload.")
    parser.add_argument("--archive", type=Path, default=DEFAULT_ARCHIVE)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--hotel-source", type=Path, default=HOTEL_SOURCE,
                        help="Use the exact original owner-approved Night in Venice MP3")
    parser.add_argument("--hotel-only", action="store_true",
                        help="Prepare only the Hotel Wing gramophone track")
    args = parser.parse_args()
    try:
        if not args.hotel_only:
            import_audio(args.archive, args.output, required=args.require)
        if args.hotel_only or (args.archive == DEFAULT_ARCHIVE and args.output == DEFAULT_OUTPUT):
            import_hotel_audio(args.hotel_source, args.output)
    except (OSError, ValueError, KeyError, TypeError, zipfile.BadZipFile,
            json.JSONDecodeError, subprocess.CalledProcessError) as error:
        print("Casino audio import failed:", error, file=sys.stderr)
        sys.exit(1)
