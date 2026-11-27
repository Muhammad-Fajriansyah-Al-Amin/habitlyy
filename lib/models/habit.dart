import 'package:flutter/material.dart';

class Habit {
  final String id;
  String title;
  String category;
  String description;
  String target;
  IconData icon;
  List<bool> weeklyStatus; // Index 0 = Senin (Mon) ... Index 6 = Minggu (Sun)

  Habit({
    required this.id,
    required this.title,
    required this.category,
    this.description = '',
    required this.target,
    required this.icon,
    List<bool>? weeklyStatus,
  }) : weeklyStatus = weeklyStatus ?? List<bool>.filled(7, false);

  /// Mengambil index hari ini (0 = Senin, 6 = Minggu)
  int get todayIndex => HabitDataHelper.todayIndex;

  /// Mengecek apakah habit ini sudah selesai hari ini
  bool get isCompletedToday => weeklyStatus[todayIndex];

  /// Mengubah status selesai/belum selesai untuk hari ini
  void toggleToday() {
    weeklyStatus[todayIndex] = !weeklyStatus[todayIndex];
  }

  /// Menghitung total hari yang selesai dalam minggu ini (0 - 7)
  int get completedDaysThisWeek =>
      weeklyStatus.where((isDone) => isDone).length;

  /// Menghitung persentase konsistensi mingguan (0.0 - 1.0)
  double get weeklyCompletionRate => completedDaysThisWeek / 7.0;
}

class HabitDataHelper {
  /// Index hari ini berdasarkan sistem kalender (Senin = 0 ... Minggu = 6)
  static int get todayIndex => DateTime.now().weekday - 1;

  static const List<String> dayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> categories = [
    'Health',
    'Productivity',
    'Learning',
    'Mindfulness',
    'Fitness',
  ];

  static const List<IconData> availableIcons = [
    Icons.water_drop_rounded,
    Icons.menu_book_rounded,
    Icons.fitness_center_rounded,
    Icons.self_improvement_rounded,
    Icons.code_rounded,
    Icons.bedtime_rounded,
    Icons.directions_run_rounded,
    Icons.savings_rounded,
  ];

  /// Warna utama berdasarkan kategori agar kartu terlihat hidup namun harmonis
  static Color getCategoryColor(String category) {
    switch (category) {
      case 'Health':
        return const Color(0xFF0D9488); // Teal
      case 'Productivity':
        return const Color(0xFF2D7A5E); // Emerald Sage
      case 'Learning':
        return const Color(0xFF2563EB); // Royal Blue
      case 'Mindfulness':
        return const Color(0xFF7C3AED); // Soft Violet
      case 'Fitness':
        return const Color(0xFFD97706); // Warm Amber
      default:
        return const Color(0xFF2D7A5E);
    }
  }

  /// Warna latar lembut untuk badge kategori dan kotak ikon
  static Color getCategoryBgColor(String category) {
    return getCategoryColor(category).withValues(alpha: 0.12);
  }

  /// Sapaan dinamis berdasarkan jam saat ini
  static String getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning,';
    } else if (hour < 17) {
      return 'Good Afternoon,';
    } else {
      return 'Good Evening,';
    }
  }

  /// Format tanggal hari ini tanpa membutuhkan package eksternal
  static String getFormattedTodayDate() {
    final now = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final dayName = weekdays[now.weekday - 1];
    final monthName = months[now.month - 1];
    return '$dayName, ${now.day} $monthName ${now.year}';
  }

  /// Data awal aplikasi agar dashboard langsung menampilkan visualisasi progres
  static List<Habit> getSampleHabits() {
    final today = todayIndex;

    List<bool> buildRealisticWeek(List<bool> pattern, bool doneToday) {
      final result = List<bool>.filled(7, false);
      for (int i = 0; i < 7; i++) {
        if (i < today) {
          result[i] = pattern[i];
        } else if (i == today) {
          result[i] = doneToday;
        } else {
          result[i] = false;
        }
      }
      return result;
    }

    return [
      Habit(
        id: 'habit_1',
        title: 'Drink 8 Glasses of Water',
        category: 'Health',
        target: '8 Glasses / day',
        description:
            'Stay hydrated throughout the day by drinking at least 2 liters of mineral water.',
        icon: Icons.water_drop_rounded,
        weeklyStatus: buildRealisticWeek(
          [true, true, true, true, true, true, true],
          true,
        ),
      ),
      Habit(
        id: 'habit_2',
        title: 'Read Non-Fiction Book',
        category: 'Learning',
        target: '20 Pages / day',
        description:
            'Read at least 20 pages before sleep to build continuous knowledge and focus.',
        icon: Icons.menu_book_rounded,
        weeklyStatus: buildRealisticWeek(
          [true, true, false, true, true, true, false],
          true,
        ),
      ),
      Habit(
        id: 'habit_3',
        title: 'Practice Flutter & Dart',
        category: 'Productivity',
        target: '45 Mins / day',
        description:
            'Build clean UI components and sharpen mobile app architecture skills.',
        icon: Icons.code_rounded,
        weeklyStatus: buildRealisticWeek(
          [true, true, true, false, true, false, false],
          false,
        ),
      ),
      Habit(
        id: 'habit_4',
        title: 'Evening Stretching & Walk',
        category: 'Fitness',
        target: '30 Mins / day',
        description:
            'Light cardio walk and stretching to relieve posture tension after studying.',
        icon: Icons.directions_run_rounded,
        weeklyStatus: buildRealisticWeek(
          [false, true, true, true, false, true, false],
          false,
        ),
      ),
    ];
  }
}