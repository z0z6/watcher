import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Platformy: Android ma pełny zestaw (powiadomienia w tle, GPS). Windows i Linux to wersje desktopowe:
/// bez zadań w tle (WorkManager istnieje tylko na Androidzie), powiadomienia tylko gdy aplikacja jest otwarta.
bool get isAndroid => !kIsWeb && Platform.isAndroid;
bool get isDesktop => !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);
