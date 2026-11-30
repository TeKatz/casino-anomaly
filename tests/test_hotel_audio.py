import sys
import unittest
from array import array
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from import_audio import _crossfade_pcm, HOTEL_LOOP_SAMPLES


class HotelAudioTest(unittest.TestCase):
    def test_exact_crossfade_and_loop_boundary(self):
        source = array("h", range(20))
        if sys.byteorder != "little":
            source.byteswap()
        result = array("h")
        result.frombytes(_crossfade_pcm(source.tobytes(), 2, 18, 4))
        if sys.byteorder != "little":
            result.byteswap()
        self.assertEqual(list(result), list(range(6, 14)) + [14, 11, 8, 5])
        self.assertEqual(len(result), 12)
        self.assertEqual(result[-1] + 1, result[0])
        self.assertEqual(HOTEL_LOOP_SAMPLES, 9296517)

    def test_rejects_truncated_source(self):
        with self.assertRaises(ValueError):
            _crossfade_pcm(b"\x00" * 20, 2, 18, 4)
        with self.assertRaises(ValueError):
            _crossfade_pcm(b"\x00", 0, 1, 2)


if __name__ == "__main__":
    unittest.main()
