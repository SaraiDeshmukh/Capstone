import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  static String cefrLevel = 'A1';       // Public static variable
  static String studentName = '';       // Public static variable
  static int _score = 0;
  static int _correctInARow = 0;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    cefrLevel = prefs.getString('cefrLevel') ?? 'A1';
    studentName = prefs.getString('userName') ?? '';
    _score = prefs.getInt('score') ?? 0;
    _correctInARow = prefs.getInt('correctInARow') ?? 0;
  }

  // Removed the getter: static String get cefrLevel => cefrLevel;

  static String get userName => studentName;
  static int get score => _score;
  static int get correctInARow => _correctInARow;

  static Future<void> setCefrLevel(String level) async {
    cefrLevel = level;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cefrLevel', level);
  }

  static Future<void> setUserName(String name) async {
    studentName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
  }

  static Future<void> setScore(int value) async {
    _score = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('score', value);
  }

  static Future<void> setCorrectInARow(int value) async {
    _correctInARow = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('correctInARow', value);
  }
}

