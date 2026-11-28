# CI Godot import cache

The regular development workflow caches **derived** Godot imports after source
asset preparation. It never skips source verification, the editor's import
scan, QA suites, or the Windows export. Manual diagnostics stay clean.

- Exact content fingerprint, computed after asset generators, includes source
  files (including untracked generated assets), import presets, project settings,
  editor/import tooling and authored resources. Runtime-only GDScript and its
  generated UID, documentation and generated version metadata are excluded.
- Godot's actual version, runner OS and architecture are part of the key.
  There is no cross-version, cross-platform or partial-key restoration.
- Only .godot/imported and a snapshot of newly generated .import sidecars are
  cached. Existing .import files are never overwritten by the cache.
- New content/configuration produces a fresh import. Ordinary runtime script
  changes can reuse an existing exact cache. Windows QA and Windows Build can
  share an already populated cache if their input fingerprints match.
- A failed cached editor import is retried once with clean derived files.
  Both attempts still require the normal import error checks. Cold import
  failures remain failures. Cache upload failure is non-fatal.
- Only successful imports on dev pushes publish caches; test and export jobs
  remain independent. Cache eviction is a normal cold import.
- For a full clean CI run, dispatch the development workflow with
  clean_import=true (and publish=false unless a release is intended).
  The separate manual diagnostics workflow is also unchanged.
  To invalidate all regular import caches, bump SCHEMA in tools/ci_import_cache.py.

Check cache-hit logs and actual elapsed import times before changing the policy.
