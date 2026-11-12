import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The design is light only (`color-scheme: light`).
final themeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.light);
