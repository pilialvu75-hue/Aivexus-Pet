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
