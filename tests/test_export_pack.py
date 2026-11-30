import struct
import tempfile
import unittest
from pathlib import Path
from tools import audit_export_pack as audit


class ExportPackTest(unittest.TestCase):
    def test_v3_directory_and_resource_remap(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root / "test.pck"
            payloads = {
                "models/live.gltf.import": b'[remap]\npath="res://.godot/imported/live.scn"\n',
                ".godot/imported/live.scn": b"scene",
                "project.binary": b"project",
            }
            base = 112
            payload = bytearray()
            directory = bytearray(struct.pack("<I", len(payloads)))
            for name, data in payloads.items():
                raw = name.encode()
                raw += b"\0" * ((-len(raw)) % 4)
                directory += struct.pack("<I", len(raw)) + raw
                directory += struct.pack("<QQ16sI", len(payload), len(data), b"\0"*16, 0)
                payload += data
            header = struct.pack("<4sIIIIIQQ", b"GDPC", 3, 4, 5, 1, 2, base, base+len(payload))
            path.write_bytes(header.ljust(base, b"\0") + payload + directory)
            entries = audit.directory(path)
            self.assertEqual(set(entries), set(payloads))
            with path.open("rb") as stream:
                self.assertTrue(audit.resource_present(stream, entries, "models/live.gltf"))
                self.assertFalse(audit.resource_present(stream, entries, "models/missing.gltf"))
            self.assertTrue(audit.excluded("models/silent_audience/female/scene.gltf"))
            self.assertFalse(audit.excluded("models/silent_audience/suit_man/scene.gltf"))

    def test_runtime_reference_guard(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "gameplay").mkdir()
            (root / "gameplay/test.gd").write_text(
                'const BAD = "res://models/silent_audience/old_man/scene.gltf"\n'
                'const OK = "res://models/silent_audience/security_guard/scene.gltf"\n')
            self.assertEqual(len(audit.forbidden_references(root)), 1)

    def test_current_runtime_has_no_excluded_references(self):
        self.assertEqual(audit.forbidden_references(audit.ROOT), [])


if __name__ == "__main__":
    unittest.main()
