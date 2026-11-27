import 'package:flutter/material.dart';
import '../models/habit.dart';

class WeeklyTrackerCard extends StatelessWidget {
  final List<Habit> habits;

  const WeeklyTrackerCard({
    super.key,
    required this.habits,
  });

  @override
  Widget build(BuildContext context) {
    final int todayIndex = HabitDataHelper.todayIndex;
    final int perfectDaysCount = _countPerfectDays();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 19,
                      color: Color(0xFF2D7A5E),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Weekly Consistency',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2EC),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$perfectDaysCount/7 Perfect',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D7A5E),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                final String dayLabel = HabitDataHelper.dayLabels[index];
                final bool isToday = index == todayIndex;
                final bool isFuture = index > todayIndex;

                final int total = habits.length;
                final int doneCount = habits
                    .where((habit) => habit.weeklyStatus[index])
                    .length;

                final bool isAllDone = total > 0 && doneCount == total;
                final bool isPartialDone =
                    total > 0 && doneCount > 0 && doneCount < total;

                return Expanded(
                  child: Column(
                    children: [
                      Text(
                        dayLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday
                              ? const Color(0xFF2D7A5E)
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDayCircle(
                        isAllDone: isAllDone,
                        isPartialDone: isPartialDone,
                        isToday: isToday,
                        isFuture: isFuture,
                        doneCount: doneCount,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isToday
                              ? const Color(0xFF2D7A5E)
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCircle({
    required bool isAllDone,
    required bool isPartialDone,
    required bool isToday,
    required bool isFuture,
    required int doneCount,
  }) {
    if (isAllDone) {
      return Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Color(0xFF2D7A5E),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 19,
        ),
      );
    }

    if (isPartialDone) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFE3F2EC),
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF2D7A5E),
            width: isToday ? 2.0 : 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '$doneCount',
          style: const TextStyle(
            color: Color(0xFF2D7A5E),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    if (isToday) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF2D7A5E),
            width: 2.0,
          ),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Color(0xFF2D7A5E),
            shape: BoxShape.circle,
          ),
        ),
      );
    }

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isFuture ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
    );
  }

  int _countPerfectDays() {
    if (habits.isEmpty) return 0;
    int perfect = 0;
    for (int day = 0; day < 7; day++) {
      final bool allDone = habits.every((habit) => habit.weeklyStatus[day]);
      if (allDone) perfect++;
    }
    return perfect;
  }
}