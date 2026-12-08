import unittest

from prepare_runner import configure_metadata


class RunnerMetadataTests(unittest.TestCase):
    def test_keeps_flutter_build_variables_and_limits_photo_access_purpose(self):
        base = {
            "CFBundleIdentifier": "$(PRODUCT_BUNDLE_IDENTIFIER)",
            "CFBundleShortVersionString": "$(FLUTTER_BUILD_NAME)",
        }
        changed = configure_metadata(base)
        self.assertEqual(changed["CFBundleIdentifier"], base["CFBundleIdentifier"])
        self.assertEqual(
            changed["CFBundleShortVersionString"], base["CFBundleShortVersionString"]
        )
        self.assertEqual(changed["CFBundleDisplayName"], "AIVEXUS Pet")
        self.assertIn("on this device", changed["NSPhotoLibraryUsageDescription"])
        self.assertNotIn("NSCameraUsageDescription", changed)
        self.assertNotIn("UIBackgroundModes", changed)
        self.assertEqual(configure_metadata(changed), changed)
        self.assertNotIn("CFBundleDisplayName", base)

    def test_rejects_background_audio_as_a_workaround_for_foreground_only_app(self):
        with self.assertRaisesRegex(ValueError, "background execution"):
            configure_metadata({"UIBackgroundModes": ["audio"]})
