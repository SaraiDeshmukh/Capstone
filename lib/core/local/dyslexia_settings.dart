import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted accessibility preferences for dyslexia-friendly reading.
///
/// Singleton pattern mirrors UserSession so that AppText static methods
/// can read [DyslexiaSettings.enabled] without needing a BuildContext.
/// Widgets that need to rebuild on change should watch this via Provider.
class DyslexiaSettings extends ChangeNotifier {
  // ── Singleton ──────────────────────────────────────────────────────────────
  static DyslexiaSettings? _instance;

  DyslexiaSettings() {
    _instance = this;
  }

  // ── State ──────────────────────────────────────────────────────────────────
  bool _dyslexiaMode = false;
  bool _rulerEnabled = false;

  bool get dyslexiaMode => _dyslexiaMode;
  bool get rulerEnabled => _rulerEnabled;

  // ── Static getters (for AppText, which has no BuildContext) ───────────────
  static bool get enabled      => _instance?._dyslexiaMode ?? false;
  static bool get rulerActive  => (enabled) && (_instance?._rulerEnabled ?? false);

  // ── Initialise from SharedPreferences ─────────────────────────────────────
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _dyslexiaMode = prefs.getBool('dyslexiaMode') ?? false;
    _rulerEnabled = prefs.getBool('rulerEnabled') ?? false;
    notifyListeners();
  }

  // ── Setters ────────────────────────────────────────────────────────────────
  Future<void> setDyslexiaMode(bool value) async {
    _dyslexiaMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dyslexiaMode', value);
    notifyListeners();
  }

  Future<void> setRulerEnabled(bool value) async {
    _rulerEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rulerEnabled', value);
    notifyListeners();
  }
}
