# Runtime-generated audio files

The binary Ogg files are extracted from the user-supplied verified ZIP
in source_assets/audio_drop/ by running: python tools/import_audio.py

Generated resource paths:
- audio/hmm_menu_seamless.ogg - plays only on the main menu.
- audio/casino_room_tone_seamless.ogg - plays continuously through an autoload.

Their tails/heads have been crossfaded and both Ogg streams are explicitly
configured with loop=true in AudioDirector. The imported binaries are ignored
by Git to avoid storing a duplicate of the same 1.3 MB pack.

## Recorded footsteps

The 36 prepared 48 kHz mono WAV clips belong directly in the project under
`audio/footsteps/` (wood_walk, wood_run, carpet_walk, carpet_run: six each;
wet_carpet_walk: twelve). They are ordinary game resources, not a separate
download or runtime extraction dependency. Once committed, a regular pull and
Godot's normal import process are sufficient. The Windows export preset uses
all resources, so the clips are included in development and release builds.

For the one-time asset commit, apply the supplied binary Git patch from the
repository root, then commit the staged files. No Python importer is required.
The original source ZIP is redundant and should not be committed.

The existing FOOTSTEP volume control and WORLD reverb bus apply. Corridor and
Flood cues remain separate; Backrooms always use wet carpet walking. Source
credits are in the game Credits panel, ASSET_CREDITS.md and the asset directory.
Synthesized fallback steps remain available for checkouts lacking the WAVs.

## Hotel Wing — Gramophone

"Night in Venice" by Kevin MacLeod, CC BY 4.0 (ISRC USUAN1900056).
The source is the owner-approved 8,860,758-byte MP3, SHA-256
`c61435f6f86853b5aefcf4479f3a1266f8887da97d8022c8f1137798076129e4`.
The existing audio importer restores it from the official source at build time
or uses the identical local file at `source_assets/audio_drop/night_in_venice.mp3`.
FFmpeg (libvorbis) is needed to prepare the loop, not to run the game.

Windows local preparation using a downloaded original:
```powershell
py -3.12 tools/import_audio.py --hotel-only --hotel-source "C:\path\to\Night in Venice.mp3"
```
The generated `audio/night_in_venice_gramophone.ogg` is mono 44.1 kHz,
band-limited, level adjusted and crossfaded (210.805 s). It is imported by Godot
and exported as an ordinary game resource. No game-runtime network or FFmpeg.
The persistent Hotel Wing controller owns the only playing 3D voice and
repositions it at the active room's Gramophone/SoundOrigin on handoff.
