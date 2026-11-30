import json
from pathlib import Path
import tempfile
import unittest

from tools import ci_import_cache as cache


class ImportCacheTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)

    def put(self, rel, data):
        p = self.root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(data, encoding="utf-8")
        return p

    def state(self, before=()):
        self.put(cache.STATE, json.dumps({"before": list(before), "restored": []}))

    def key(self, engine="4.5.1"):
        return cache.fingerprint(self.root, engine)[0]

    def test_exact_key_changes_for_asset_settings_engine_and_new_assets(self):
        asset = self.put("future_level/textures/a.png", "one")
        self.put("project.godot", "renderer=forward")
        sidecar = self.put("future_level/textures/a.png.import", "preset one")
        first = self.key()
        self.assertNotEqual(first, self.key("4.6"))
        asset.write_text("two")
        second = self.key()
        self.assertNotEqual(first, second)
        sidecar.write_text("preset two")
        third = self.key()
        self.assertNotEqual(second, third)
        self.put("future_level/new_asset.webp", "new")
        fourth = self.key()
        self.assertNotEqual(third, fourth)
        self.put("project.godot", "renderer=compatibility")
        self.assertNotEqual(fourth, self.key())

    def test_runtime_changes_and_generated_cache_do_not_change_key(self):
        self.put("assets/a.png", "asset")
        script = self.put("gameplay/player.gd", "extends Node")
        first = self.key()
        script.write_text("extends Node3D")
        self.put("version.json", "generated build")
        self.put("render-asset-audit.json", "build report")
        self.put("src/CasinoAnomaly.Updater/obj/generated.json", "dotnet build")
        self.put(cache.IMPORTED + "/a.ctex", "derived")
        self.assertEqual(first, self.key())
        self.put("addons/future_importer/plugin.gd", "extends EditorPlugin")
        self.assertNotEqual(first, self.key())

    def test_ignored_source_archives_and_docs_do_not_invalidate_imports(self):
        self.put("assets/a.png", "asset")
        marker = self.put("source_assets/.gdignore", "")
        self.put("docs/.gdignore", "")
        raw = self.put("source_assets/original.zip", "original")
        doc = self.put("docs/screenshot.png", "first")
        before = self.key()
        raw.write_text("changed archive")
        doc.write_text("changed screenshot")
        self.assertEqual(before, self.key())
        marker.unlink()
        self.assertNotEqual(before, self.key())

    def test_sidecars_preserve_authored_settings_and_clean_restored_only(self):
        self.put("assets/a.png", "asset")
        self.put("assets/b.png", "asset")
        self.put("assets/a.png.import", "authored")
        self.state(["assets/a.png.import"])
        self.put(cache.IMPORTED + "/a.ctex", "derived")
        self.put(cache.SIDECARS + "/assets/a.png.import", "stale")
        self.put(cache.SIDECARS + "/assets/b.png.import", "generated")
        self.assertTrue(cache.restore(self.root, True))
        self.assertEqual((self.root / "assets/a.png.import").read_text(), "authored")
        self.assertEqual((self.root / "assets/b.png.import").read_text(), "generated")
        cache.clear(self.root)
        self.assertTrue((self.root / "assets/a.png.import").exists())
        self.assertFalse((self.root / "assets/b.png.import").exists())
        self.assertFalse((self.root / cache.IMPORTED).exists())

    def test_pack_and_cold_miss(self):
        self.put("assets/a.png", "asset")
        self.put("assets/a.png.import", "authored")
        self.put("assets/b.png", "asset")
        self.state(["assets/a.png.import"])
        self.put("assets/b.png.import", "new")
        self.put(cache.IMPORTED + "/b.ctex", "derived")
        cache.pack(self.root)
        self.assertTrue((self.root / cache.SIDECARS / "assets/b.png.import").exists())
        self.assertFalse((self.root / cache.SIDECARS / "assets/a.png.import").exists())
        self.assertFalse(cache.restore(self.root, False))
        self.assertTrue((self.root / "assets/b.png.import").exists())

    def test_failed_import_retry_clears_new_sidecars_not_source_presets(self):
        self.put("assets/a.png", "source")
        self.put("assets/a.png.import", "authored")
        self.put("assets/b.png", "source")
        self.state(["assets/a.png.import"])
        self.put("assets/b.png.import", "incomplete import")
        cache.clear(self.root, failed_import=True)
        self.assertTrue((self.root / "assets/a.png.import").exists())
        self.assertFalse((self.root / "assets/b.png.import").exists())

    def test_invalid_cached_sidecar_falls_back_to_cold(self):
        self.state()
        self.put(cache.IMPORTED + "/bad.ctex", "derived")
        self.put(cache.SIDECARS + "/missing.png.import", "orphan")
        self.assertFalse(cache.restore(self.root, True))
        self.assertFalse((self.root / cache.IMPORTED).exists())


if __name__ == "__main__":
    unittest.main()
