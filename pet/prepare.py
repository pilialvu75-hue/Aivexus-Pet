from pathlib import Path
import shutil
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parent
out = root.parent / "generated"
android = out / "android/app/src/main"
dest = android / "kotlin/com/aivexus/aivexus_pet"
dest.mkdir(parents=True, exist_ok=True)
for source in (root / "android").glob("*.kt"):
    shutil.copyfile(source, dest / source.name)

ns = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ns)
q = lambda x: f"{{{ns}}}{x}"
manifest = android / "AndroidManifest.xml"
doc = ET.parse(manifest)
m = doc.getroot()
for name in ("SYSTEM_ALERT_WINDOW", "FOREGROUND_SERVICE", "FOREGROUND_SERVICE_SPECIAL_USE"):
    ET.SubElement(m, "uses-permission", {q("name"): "android.permission." + name})
app = m.find("application")
service = ET.SubElement(app, "service", {
    q("name"): ".PetOverlayService",
    q("exported"): "false",
    q("foregroundServiceType"): "specialUse",
})
ET.SubElement(service, "property", {
    q("name"): "android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE",
    q("value"): "User-started desktop companion overlay with explicit stop control",
})
doc.write(manifest, encoding="utf-8", xml_declaration=True)

runner = out / "windows/runner"
shutil.copyfile(root / "windows/pet_overlay.h", runner / "pet_overlay.h")
from sheep_master import generate_master
generate_master(root, out)
from sprite_presets import generate_sprite_presets
generate_sprite_presets(root, out, dest)
main = runner / "main.cpp"
source = main.read_text(encoding="utf-8")
source = '#include "pet_overlay.h"\n' + source
needle = "  ::MSG msg;"
if needle not in source:
    raise RuntimeError("Unknown Flutter Windows runner layout")
source = source.replace(needle, "  pet::Start();\n" + needle)
source = source.replace("  ::CoUninitialize();", "  pet::Stop();\n  ::CoUninitialize();")
main.write_text(source, encoding="utf-8")
cmake = runner / "CMakeLists.txt"
with cmake.open("a", encoding="utf-8") as file:
    file.write('\ntarget_link_libraries(${BINARY_NAME} PRIVATE shell32 gdi32 user32 sapi ole32 winmm)\n')

pubspec = out / "pubspec.yaml"
config = pubspec.read_text(encoding="utf-8")
config = config.replace("\ndev_dependencies:", "\n  file_picker: ^10.3.3\ndev_dependencies:")
pubspec.write_text(config, encoding="utf-8")

# Preserve upstream MIT notices in both Flutter distributions.
notices = out / "assets/third_party"
notices.mkdir(parents=True, exist_ok=True)
for name, license_name in (("openpets", "LICENSE"), ("esheep", "LICENSE.md")):
    shutil.copyfile(root.parent / "third_party" / name / license_name, notices / (name + ".txt"))
config = pubspec.read_text(encoding="utf-8")
config = config.replace("\nflutter:\n", "\nflutter:\n  assets:\n    - assets/third_party/\n", 1)
# Bundle the original scene-gallery assets; the existing OTA path and
# application identity do not change.
gallery = out / "assets/private_pet"
shutil.copytree(root / "art/gallery", gallery, dirs_exist_ok=True)
for path in ("assets/private_pet/", "assets/private_pet/lamu/", "assets/private_pet/ataru/"):
    config = config.replace("    - assets/third_party/\n",
                            f"    - assets/third_party/\n    - {path}\n", 1)
pubspec.write_text(config, encoding="utf-8")

# Original updater dependency; pin the reviewed Library revision.
config = pubspec.read_text(encoding="utf-8")
config = config.replace("\ndev_dependencies:", "\n  aivexus_original_updater:\n    git:\n      url: https://github.com/pilialvu75-hue/AI-Orchestrator-Module-Library.git\n      ref: b4f3e6fc3d7ebcf319145d763baa90872d94e8af\n      path: packages/aivexus_original_updater\n  http: ^1.2.1\n  shared_preferences: ^2.3.2\n  package_info_plus: ^8.0.0\ndev_dependencies:")
pubspec.write_text(config, encoding="utf-8")

# Original native OTA host resources.
xml = android / "res/xml"
xml.mkdir(parents=True, exist_ok=True)
shutil.copyfile(root / "android/ota_paths.xml", xml / "ota_paths.xml")
for permission in ("INTERNET", "REQUEST_INSTALL_PACKAGES"):
    if not any(e.get(q("name")) == "android.permission." + permission for e in m.findall("uses-permission")):
        ET.SubElement(m, "uses-permission", {q("name"): "android.permission." + permission})
app.set(q("usesCleartextTraffic"), "false")
provider = ET.SubElement(app, "provider", {q("name"): "androidx.core.content.FileProvider", q("authorities"): "${applicationId}.fileprovider", q("exported"): "false", q("grantUriPermissions"): "true"})
ET.SubElement(provider, "meta-data", {q("name"): "android.support.FILE_PROVIDER_PATHS", q("resource"): "@xml/ota_paths"})
doc.write(manifest, encoding="utf-8", xml_declaration=True)
with (android.parent.parent / "build.gradle.kts").open("a", encoding="utf-8") as f:
    f.write('\ndependencies { implementation("androidx.core:core-ktx:1.13.1") }\n')

# Original Diagnostics package, same reviewed Library revision as the updater.
config = pubspec.read_text(encoding="utf-8")
config = config.replace("\ndev_dependencies:", "\n  aivexus_original_diagnostics:\n    git:\n      url: https://github.com/pilialvu75-hue/AI-Orchestrator-Module-Library.git\n      ref: b4f3e6fc3d7ebcf319145d763baa90872d94e8af\n      path: packages/aivexus_original_diagnostics\ndev_dependencies:")
pubspec.write_text(config, encoding="utf-8")
shutil.copyfile(root / "windows/resource_telemetry.h", runner / "resource_telemetry.h")
flutter_window = runner / "flutter_window.cpp"
source = flutter_window.read_text(encoding="utf-8")
anchor = "RegisterPlugins(flutter_controller_->engine());"
if source.count(anchor) != 1:
    raise RuntimeError("Unknown resource telemetry registration anchor")
source = source.replace('#include "flutter_window.h"', '#include "flutter_window.h"\n#include "resource_telemetry.h"')
source = source.replace(anchor, anchor + "\n  RegisterAivexusResourceTelemetry(flutter_controller_->engine()->messenger());")
flutter_window.write_text(source, encoding="utf-8")

# Native platform speech synthesis; no paid AI endpoint.
config = pubspec.read_text(encoding='utf-8')
config = config.replace('\ndev_dependencies:', '\n  flutter_tts: ^4.2.3\ndev_dependencies:')
pubspec.write_text(config, encoding='utf-8')
queries = m.find('queries')
if queries is None:
    queries = ET.SubElement(m, 'queries')
tts_query = ET.SubElement(queries, 'intent')
ET.SubElement(tts_query, 'action', {q('name'): 'android.intent.action.TTS_SERVICE'})
doc.write(manifest, encoding='utf-8', xml_declaration=True)

# Bundle exactly the licensed, normalized recordings. No network or decoder
# is needed at build time; all platform packages use the same verified bytes.
from bundle_audio import EFFECTS, stage_audio
raw = android / "res/raw"
stage_audio(root / "audio", raw)
shutil.copyfile(root / "audio/ATTRIBUTION.txt", notices / "pet_audio.txt")
for effect in EFFECTS:
    shutil.copyfile(raw / effect, runner / effect)
rc = runner / "Runner.rc"
with rc.open("a", encoding="utf-8") as f:
    f.write(chr(10) + chr(10).join(['701 WAVE "pet_bleat.wav"', '702 WAVE "pet_bleat_long.wav"', '703 WAVE "pet_howl.wav"']) + chr(10))

# Share the native sound with the Flutter preview on both platforms.
audio = out / "assets/audio"
audio.mkdir(parents=True, exist_ok=True)
for effect in EFFECTS:
    shutil.copyfile(raw / effect, audio / effect)
config = pubspec.read_text(encoding="utf-8")
config = config.replace("    - assets/third_party/\n", "    - assets/third_party/\n    - assets/audio/\n")
config = config.replace("\ndev_dependencies:", "\n  audioplayers: ^6.5.1\ndev_dependencies:")
pubspec.write_text(config, encoding="utf-8")
