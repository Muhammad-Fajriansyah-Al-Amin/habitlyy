import 'package:flutter/material.dart';

class DailyProgressCard extends StatelessWidget {
  final int totalHabits;
  final int completedHabits;

  const DailyProgressCard({
    super.key,
    required this.totalHabits,
    required this.completedHabits,
  });

  @override
  Widget build(BuildContext context) {
    final int pendingHabits = (totalHabits - completedHabits).clamp(0, totalHabits);
    final double progress =
        totalHabits == 0 ? 0.0 : (completedHabits / totalHabits).clamp(0.0, 1.0);
    final int percentage = (progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2D7A5E),
            Color(0xFF1D5B45),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D7A5E).withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "TODAY'S PROGRESS",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _getMotivationalTitle(totalHabits, percentage),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildMiniStat(
                      label: 'Total',
                      value: '$totalHabits',
                    ),
                    const SizedBox(width: 8),
                    _buildMiniStat(
                      label: 'Done',
                      value: '$completedHabits',
                    ),
                    const SizedBox(width: 8),
                    _buildMiniStat(
                      label: 'Pending',
                      value: '$pendingHabits',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 86,
            height: 86,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 86,
                  height: 86,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 8.5,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                SizedBox(
                  width: 86,
                  height: 86,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8.5,
                    strokeCap: StrokeCap.round,
                    color: Colors.white,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      '$completedHabits/$totalHabits',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat({
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMotivationalTitle(int total, int percentage) {
    if (total == 0) {
      return 'Start your first daily habit today!';
    } else if (percentage == 100) {
      return 'All habits completed! Amazing job!';
    } else if (percentage >= 50) {
      return 'Great momentum, keep going!';
    } else if (percentage > 0) {
      return 'Nice start! One step at a time.';
    } else {
      return 'Ready to build better habits?';
    }
  }
}