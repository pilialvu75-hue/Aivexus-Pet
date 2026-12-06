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

# Natural recordings selected by owner; fetch only at build time.
import urllib.request
import hashlib
import subprocess
import shutil
raw = android / "res/raw"
raw.mkdir(parents=True, exist_ok=True)
sound = raw / "pet_bleat.wav"
# Build-only pinned decoder; no FFmpeg executable shipped to users.
import sys
subprocess.run([sys.executable, "-m", "pip", "install", "--disable-pip-version-check", "imageio-ffmpeg==0.6.0"], check=True)
import imageio_ffmpeg
ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
for name, filename in [("pet_bleat", "Sheep_bleat.ogg"), ("pet_bleat_long", "Sheep_bleating.ogg")]:
    digest = hashlib.md5(filename.encode("utf-8")).hexdigest()
    url = f"https://upload.wikimedia.org/wikipedia/commons/{digest[0]}/{digest[:2]}/{filename}"
    source = out / (name + ".ogg")
    request = urllib.request.Request(url, headers={"User-Agent":"AIVEXUS-Pet-build/1.0 (github.com/pilialvu75-hue/Aivexus-Pet)"})
    with urllib.request.urlopen(request, timeout=30) as response:
        payload = response.read(5000001)
    if len(payload) > 5000000 or not payload.startswith(b"OggS"):
        raise ValueError("Invalid source recording")
    source.write_bytes(payload)
    subprocess.run([ffmpeg,"-nostdin","-loglevel","error","-y","-i",str(source),"-ac","1","-ar","22050","-c:a","pcm_s16le",str(raw/(name+".wav"))],check=True)
# Original synthesized cartoon howl; no external audio or runtime dependency.
import math, struct, wave
with wave.open(str(raw / "pet_howl.wav"),"wb") as howl:
    rate=22050
    howl.setparams((1,2,rate,0,"NONE","not compressed"))
    samples=[]
    angle=0.0
    for i in range(int(rate*1.65)):
        t=i/rate
        q=t/1.65
        env=min(1.0,t/.17,max(0.0,(1.65-t)/.35))
        pitch=270+105*math.sin(math.pi*q)+11*math.sin(t*2*math.pi*5.2)
        angle+=2*math.pi*pitch/rate
        value=env*(.68*math.sin(angle)+.20*math.sin(2*angle)+.09*math.sin(3*angle))
        samples.append(struct.pack("<h",int(14000*value)))
    howl.writeframes(b"".join(samples))
# All bundled PCM effects pass through the same normalization before packaging.
from normalize_audio import normalize_pcm16
for effect in sorted(raw.glob("pet_*.wav")):
    normalize_pcm16(effect)
# Embed the same WAV in the Windows executable, avoiding extra installer files.
shutil.copyfile(sound, runner / "pet_bleat.wav")
shutil.copyfile(raw / "pet_bleat_long.wav", runner / "pet_bleat_long.wav")
shutil.copyfile(raw / "pet_howl.wav", runner / "pet_howl.wav")
rc = runner / "Runner.rc"
with rc.open("a", encoding="utf-8") as f:
    f.write(chr(10) + chr(10).join(['701 WAVE "pet_bleat.wav"', '702 WAVE "pet_bleat_long.wav"', '703 WAVE "pet_howl.wav"']) + chr(10))

# Share the native sound with the Flutter preview on both platforms.
audio = out / "assets/audio"
audio.mkdir(parents=True, exist_ok=True)
shutil.copyfile(sound, audio / "pet_bleat.wav")
shutil.copyfile(raw / "pet_bleat_long.wav", audio / "pet_bleat_long.wav")
shutil.copyfile(raw / "pet_howl.wav", audio / "pet_howl.wav")
config = pubspec.read_text(encoding="utf-8")
config = config.replace("    - assets/third_party/\n", "    - assets/third_party/\n    - assets/audio/\n")
config = config.replace("\ndev_dependencies:", "\n  audioplayers: ^6.5.1\ndev_dependencies:")
pubspec.write_text(config, encoding="utf-8")
