#!/usr/bin/env python3
"""Po `flutter create` dopisuje uprawnienia do manifestu, włącza desugaring (wymagany przez
flutter_local_notifications), ustawia nazwę i ikonę, a gdy istnieje android/key.properties - podpis wydania
stałym kluczem (zamiast klucza debug, który na każdym runnerze CI jest inny). Uruchamiany z katalogu app/."""
import pathlib
import re
import sys

PERMS = """    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
"""

root = pathlib.Path("android/app")

# --- manifest ---
mf = root / "src/main/AndroidManifest.xml"
txt = mf.read_text(encoding="utf-8")
QUERIES = """    <queries>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
    </queries>
"""
if "ACCESS_FINE_LOCATION" not in txt:
    txt = txt.replace("<application", PERMS + QUERIES + "    <application", 1)
    print("manifest: dodano uprawnienia")
txt = re.sub(r'android:label="[^"]*"', 'android:label="WatchPL"', txt, count=1)
# kopia zapasowa systemu Android zawierałaby punkty "dom"/"praca" i ostatnią pozycję - wyłączamy
if "android:allowBackup" not in txt:
    txt = txt.replace("<application", '<application\n        android:allowBackup="false"', 1)
mf.write_text(txt, encoding="utf-8")

# --- gradle (kts lub groovy) ---
kts, groovy = root / "build.gradle.kts", root / "build.gradle"
if kts.exists():
    g = kts.read_text(encoding="utf-8")
    if "isCoreLibraryDesugaringEnabled" not in g:
        g, n = re.subn(r"(compileOptions\s*\{)", r"\1\n        isCoreLibraryDesugaringEnabled = true", g, count=1)
        if n == 0:
            sys.exit("Nie znaleziono compileOptions w build.gradle.kts - dopisz desugaring ręcznie")
    if "desugar_jdk_libs" not in g:
        g += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
    if pathlib.Path("android/key.properties").exists() and 'create("release")' not in g:
        signing = """    signingConfigs {
        create("release") {
            val kp = java.util.Properties()
            kp.load(rootProject.file("key.properties").inputStream())
            keyAlias = kp.getProperty("keyAlias")
            keyPassword = kp.getProperty("keyPassword")
            storeFile = rootProject.file(kp.getProperty("storeFile"))
            storePassword = kp.getProperty("storePassword")
        }
    }

    buildTypes {"""
        g, n = re.subn(r"\n\s*buildTypes\s*\{", "\n" + signing, g, count=1)
        g, m = re.subn(r'signingConfigs\.getByName\("debug"\)', 'signingConfigs.getByName("release")', g)
        if n == 0 or m == 0:
            sys.exit("Nie udało się ustawić podpisu wydania w build.gradle.kts")
        print("gradle.kts: podpis wydania kluczem z key.properties")
    else:
        print("gradle.kts: BRAK key.properties - APK podpisany kluczem debug (instalacja wymaga odinstalowania poprzedniej wersji)")
    kts.write_text(g, encoding="utf-8")
    print("gradle.kts: włączono desugaring")
elif groovy.exists():
    g = groovy.read_text(encoding="utf-8")
    if "coreLibraryDesugaringEnabled" not in g:
        g, n = re.subn(r"(compileOptions\s*\{)", r"\1\n        coreLibraryDesugaringEnabled true", g, count=1)
        if n == 0:
            sys.exit("Nie znaleziono compileOptions w build.gradle - dopisz desugaring ręcznie")
    if "desugar_jdk_libs" not in g:
        g += "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'\n}\n"
    groovy.write_text(g, encoding="utf-8")
    print("gradle: włączono desugaring")
else:
    sys.exit("Brak android/app/build.gradle(.kts)")

# --- ikona aplikacji ---
try:
    from PIL import Image
    src = Image.open(pathlib.Path(__file__).resolve().parent / "branding" / "icon.png").convert("RGBA")
    for d, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        out = root / f"src/main/res/mipmap-{d}/ic_launcher.png"
        if out.parent.exists():
            src.resize((px, px), Image.LANCZOS).save(out)
    print("ikona: ustawiona")
except ImportError:
    print("ikona: brak Pillow - zostaje domyślna")
