import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The user's theme-mode preference (light/dark/system), set from the
/// Settings screen and consumed by `HealthBuxusApp` (lib/app/app.dart).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
