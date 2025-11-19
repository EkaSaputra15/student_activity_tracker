// lib/model/activity_model.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- 1. Activity Model ---
class Activity {
  String name;
  String category;
  double duration;
  bool isCompleted;
  String notes;
  DateTime createdAt;

  Activity({
    required this.name,
    required this.category,
    required this.duration,
    this.isCompleted = false,
    this.notes = '',
    required this.createdAt,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      name: json['name'] as String,
      category: json['category'] as String,
      duration: json['duration'] as double,
      isCompleted: json['isCompleted'] as bool,
      notes: json['notes'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'duration': duration,
      'isCompleted': isCompleted,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

// --- 2. Storage Helper (SharedPreferences) ---
const _storageKey = 'activityList';
const _themeKey = 'themeMode';

Future<void> saveActivitiesToStorage(List<Activity> activities) async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = jsonEncode(activities.map((a) => a.toJson()).toList());
  await prefs.setString(_storageKey, jsonString);
}

Future<List<Activity>> loadActivitiesFromStorage() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = prefs.getString(_storageKey);

  if (jsonString == null) {
    return [];
  }

  try {
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => Activity.fromJson(json)).toList();
  } catch (e) {
    debugPrint('Error loading activities: $e');
    return [];
  }
}

// --- 3. Theme Data dan Theme Notifier (Desain Kustom Futuristik) ---
// WARNA BARU: Dark Mode Aksen Tinggi (Maskulin & Keren)
const Color primaryColor = Color(0xFF00FFFF); // Electric Cyan (Aksen Kuat)
const Color secondaryColor = Color(0xFF0A6C7E); // Deep Navy (Dasar Maskulin)
const Color tertiaryColor = Color(0xFF00FF80); // Neon Green (Aksen Kedua)
const Color darkSurface = Color(0xE6090303); // Background sangat gelap

final lightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: secondaryColor,
    brightness: Brightness.light,
    primary: secondaryColor, // Deep Navy sebagai Primary
    secondary: primaryColor, // Electric Cyan sebagai Secondary
    tertiary: tertiaryColor,
    surface: Colors.white,
    error: Colors.red.shade700,
  ),
  useMaterial3: true,
  fontFamily: 'Roboto',
  appBarTheme: AppBarTheme(
    centerTitle: true,
    backgroundColor: Colors.white,
    elevation: 0,
    iconTheme: IconThemeData(color: secondaryColor),
    titleTextStyle: TextStyle(
      color: secondaryColor,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),
  // cardTheme DIHAPUS agar tidak ada error konversi tipe
);

final darkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: secondaryColor,
    brightness: Brightness.dark,
    primary: primaryColor, // Electric Cyan sebagai Primary di Dark Mode
    secondary: tertiaryColor, // Neon Green sebagai Secondary
    tertiary: secondaryColor, // Deep Navy sebagai Tertiary
    surface: darkSurface,
    onSurface: Colors.white,
    error: Colors.red.shade400,
  ),
  useMaterial3: true,
  fontFamily: 'Roboto',
  appBarTheme: AppBarTheme(
    centerTitle: true,
    backgroundColor: darkSurface,
    elevation: 0,
    iconTheme: IconThemeData(color: primaryColor),
    titleTextStyle: TextStyle(
      color: primaryColor,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),
  // cardTheme DIHAPUS agar tidak ada error konversi tipe
);

class ThemeNotifier with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  ThemeNotifier() {
    _loadThemeMode();
  }

  void setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.toString().split('.').last);
  }

  void _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final themeString = prefs.getString(_themeKey);

    if (themeString == 'light') {
      _themeMode = ThemeMode.light;
    } else if (themeString == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }
}

// --- 4. Activity Notifier (Mengelola Daftar Aktivitas) ---
class ActivityNotifier with ChangeNotifier {
  List<Activity> _activities = [];
  bool _isLoading = true;

  List<Activity> get activities => _activities;
  bool get isLoading => _isLoading;

  ActivityNotifier() {
    loadActivities(); // Dipanggil saat inisialisasi
  }

  // Fungsi loadActivities dibuat public
  Future<void> loadActivities() async {
    _isLoading = true;
    notifyListeners();

    try {
      _activities = await loadActivitiesFromStorage();
      _activities.sort((a, b) => a.isCompleted.toString().compareTo(b.isCompleted.toString()));
    } catch (e) {
      debugPrint('Error loading activities in Notifier: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // [BARU] Menghapus semua aktivitas
  Future<void> deleteAllActivities() async {
    _activities = [];
    notifyListeners();
    await saveActivitiesToStorage(_activities); // Panggil helper function
  }

  Future<void> addActivity(Activity newActivity) async {
    _activities.add(newActivity);
    _activities.sort((a, b) => a.isCompleted.toString().compareTo(b.isCompleted.toString()));
    notifyListeners();
    await saveActivitiesToStorage(_activities);
  }

  Future<void> deleteActivity(Activity activity) async {
    _activities.removeWhere((a) =>
    a.createdAt.isAtSameMomentAs(activity.createdAt) && a.name == activity.name
    );
    notifyListeners();
    await saveActivitiesToStorage(_activities);
  }

  // [DIUBAH] Menggunakan objek Activity, bukan index
  Future<void> toggleActivityStatus(Activity activityToToggle) async {
    final index = _activities.indexWhere((a) =>
    a.createdAt.isAtSameMomentAs(activityToToggle.createdAt) && a.name == activityToToggle.name
    );

    if (index != -1) {
      _activities[index].isCompleted = !_activities[index].isCompleted;
      _activities.sort((a, b) => a.isCompleted.toString().compareTo(b.isCompleted.toString()));
      notifyListeners();
      await saveActivitiesToStorage(_activities);
    }
  }
}