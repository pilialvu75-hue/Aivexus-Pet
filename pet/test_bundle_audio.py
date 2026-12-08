import shutil
import tempfile
import unittest
from pathlib import Path

from bundle_audio import EFFECTS, stage_audio


class BundledAudioTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.source = Path(__file__).parent / "audio"

    def test_only_the_three_verified_recordings_are_staged(self):
        out = self.root / "out"
        stage_audio(self.source, out)
        self.assertEqual(set(EFFECTS), {path.name for path in out.iterdir()})
        for effect in EFFECTS:
            self.assertEqual((self.source / effect).read_bytes(), (out / effect).read_bytes())

    def test_modified_recording_fails_before_output(self):
        copied = self.root / "audio"
        shutil.copytree(self.source, copied)
        howl = copied / "pet_howl.wav"
        howl.write_bytes(howl.read_bytes() + b"bad")
        out = self.root / "out"
        with self.assertRaisesRegex(ValueError, "Unexpected audio digest"):
            stage_audio(copied, out)
        self.assertFalse(out.exists())

    def test_missing_recording_fails_before_output(self):
        copied = self.root / "audio"
        shutil.copytree(self.source, copied)
        (copied / "pet_bleat_long.wav").unlink()
        out = self.root / "out"
        with self.assertRaises(FileNotFoundError):
            stage_audio(copied, out)
        self.assertFalse(out.exists())


if __name__ == "__main__":
    unittest.main()
