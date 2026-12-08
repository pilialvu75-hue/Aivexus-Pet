"""Add iOS-only policy to the generated Flutter Info.plist."""

import argparse
import plistlib
from pathlib import Path


def configure_metadata(info):
    result = dict(info)
    if result.get("UIBackgroundModes"):
        raise ValueError("Pet must not register iOS background execution modes")
    result["CFBundleDisplayName"] = "AIVEXUS Pet"
    result["NSPhotoLibraryUsageDescription"] = (
        "Choose a photo to create your pet avatar on this device."
    )
    return result


def prepare_runner(path):
    with path.open("rb") as source:
        result = configure_metadata(plistlib.load(source))
    with path.open("wb") as target:
        plistlib.dump(result, target, sort_keys=False)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("plist", type=Path)
    prepare_runner(parser.parse_args().plist)
