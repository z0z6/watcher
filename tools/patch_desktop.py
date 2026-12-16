#!/usr/bin/env python3
"""Po `flutter create --platforms=windows,linux`: tytuł okna "WatchPL", rozmiar startowy, ikona aplikacji.
Uruchamiany z katalogu app/ przez workflow (Windows i Linux). Wymaga Pillow tylko do ikony .ico."""
import pathlib
import re
import sys

ROOT = pathlib.Path(".")
ICON = pathlib.Path(__file__).resolve().parent / "branding" / "icon.png"
changed = []

for f in ROOT.glob("linux/**/my_application.cc"):
    s = f.read_text(encoding="utf-8")
    s = re.sub(r'(gtk_header_bar_set_title\(header_bar, )"[^"]*"', r'\1"WatchPL"', s)
    s = re.sub(r'(gtk_window_set_title\(window, )"[^"]*"', r'\1"WatchPL"', s)
    s = re.sub(r"gtk_window_set_default_size\(window, \d+, \d+\)", "gtk_window_set_default_size(window, 1280, 820)", s)
    f.write_text(s, encoding="utf-8")
    changed.append(str(f))

main_cpp = ROOT / "windows/runner/main.cpp"
if main_cpp.exists():
    s = main_cpp.read_text(encoding="utf-8")
    s = re.sub(r'window\.Create\(L"[^"]*"', 'window.Create(L"WatchPL"', s)
    s = re.sub(r"Win32Window::Size size\(\d+, \d+\)", "Win32Window::Size size(1280, 820)", s)
    main_cpp.write_text(s, encoding="utf-8")
    changed.append(str(main_cpp))

rc = ROOT / "windows/runner/Runner.rc"
if rc.exists():
    s = rc.read_text(encoding="utf-8", errors="replace")
    s = re.sub(r'(VALUE "(?:FileDescription|ProductName)", )"[^"]*"', r'\1"WatchPL"', s)
    rc.write_text(s, encoding="utf-8")

ico = ROOT / "windows/runner/resources/app_icon.ico"
if ico.exists():
    try:
        from PIL import Image
        Image.open(ICON).convert("RGBA").save(ico, sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
        changed.append(str(ico))
    except ImportError:
        print("Brak Pillow - ikona Windows zostaje domyślna")

if not changed:
    sys.exit("Nie znaleziono plików platform desktopowych - czy uruchomiono flutter create?")
print("desktop:", ", ".join(changed))
