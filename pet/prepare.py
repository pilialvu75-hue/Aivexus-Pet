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

# Original procedural sheep sound, generated locally without external audio assets.
import math
import wave
import struct
raw = android / "res/raw"
raw.mkdir(parents=True, exist_ok=True)
sound = raw / "pet_bleat.wav"
rate = 22050
phase = 0.0
samples = bytearray()
for i in range(int(rate * 0.78)):
    t = i / rate
    f = 265 - 95 * t + 19 * math.sin(2 * math.pi * 6.3 * t)
    phase += 2 * math.pi * f / rate
    env = min(1, t / .045, max(0, (.78 - t) / .16))
    pulse = .68 + .32 * math.sin(2 * math.pi * 8 * t)
    v = sum(math.sin(phase * k) * amp for k, amp in ((1,.40),(2,.24),(3,.15),(5,.12),(7,.06)))
    samples.extend(struct.pack("<h", int(18000 * env * pulse * v)))
with wave.open(str(sound), "wb") as f:
    f.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    f.writeframes(samples)
# All bundled PCM effects pass through the same normalization before packaging.
from normalize_audio import normalize_pcm16
for effect in sorted(raw.glob("pet_*.wav")):
    normalize_pcm16(effect)
# Embed the same WAV in the Windows executable, avoiding extra installer files.
shutil.copyfile(sound, runner / "pet_bleat.wav")
rc = runner / "Runner.rc"
with rc.open("a", encoding="utf-8") as f:
    f.write('\\n701 WAVE "pet_bleat.wav"\\n')

# Share the native sound with the Flutter preview on both platforms.
audio = out / "assets/audio"
audio.mkdir(parents=True, exist_ok=True)
shutil.copyfile(sound, audio / "pet_bleat.wav")
config = pubspec.read_text(encoding="utf-8")
config = config.replace("    - assets/third_party/\n", "    - assets/third_party/\n    - assets/audio/\n")
config = config.replace("\ndev_dependencies:", "\n  audioplayers: ^6.5.1\ndev_dependencies:")
pubspec.write_text(config, encoding="utf-8")
