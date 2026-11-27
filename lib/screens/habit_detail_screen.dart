import 'package:flutter/material.dart';
import '../models/habit.dart';
import 'edit_habit_screen.dart';

class HabitDetailScreen extends StatefulWidget {
  final Habit habit;
  final VoidCallback onHabitChanged;
  final ValueChanged<Habit> onHabitUpdated;
  final ValueChanged<String> onHabitDeleted;

  const HabitDetailScreen({
    super.key,
    required this.habit,
    required this.onHabitChanged,
    required this.onHabitUpdated,
    required this.onHabitDeleted,
  });

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  late Habit _habit;

  @override
  void initState() {
    super.initState();
    _habit = widget.habit;
  }

  void _toggleTodayStatus() {
    setState(() {
      _habit.toggleToday();
    });
    widget.onHabitChanged();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _habit.isCompletedToday
              ? 'Habit completed for today!'
              : 'Habit marked as pending.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _navigateToEdit() async {
    final Habit? updatedHabit = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(
        builder: (context) => EditHabitScreen(habit: _habit),
      ),
    );

    if (updatedHabit != null) {
      setState(() {
        _habit = updatedHabit;
      });
      widget.onHabitUpdated(updatedHabit);

      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Habit updated successfully!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _confirmAndDeleteHabit() async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFDC2626),
              ),
              SizedBox(width: 10),
              Text(
                'Delete Habit?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to delete "${_habit.title}"? This action cannot be undone.',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF475569),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                minimumSize: const Size(92, 42),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      widget.onHabitDeleted(_habit.id);
      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDone = _habit.isCompletedToday;
    final Color categoryColor =
        HabitDataHelper.getCategoryColor(_habit.category);
    final Color categoryBg =
        HabitDataHelper.getCategoryBgColor(_habit.category);
    final int weeklyPercent = (_habit.weeklyCompletionRate * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Detail'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Habit',
            onPressed: _navigateToEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete Habit',
            onPressed: _confirmAndDeleteHabit,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFDC2626),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            // 1. Hero Summary Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: categoryBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        _habit.icon,
                        size: 34,
                        color: categoryColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _habit.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: categoryBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _habit.category,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: categoryColor,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.flag_rounded,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _habit.target,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isDone
                            ? const Color(0xFFE3F2EC)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDone
                                ? Icons.check_circle_rounded
                                : Icons.schedule_rounded,
                            size: 18,
                            color: isDone
                                ? const Color(0xFF2D7A5E)
                                : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isDone ? 'Completed Today' : 'Pending Today',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDone
                                  ? const Color(0xFF2D7A5E)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Weekly Progress Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Weekly Progress',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        Text(
                          '${_habit.completedDaysThisWeek}/7 Days ($weeklyPercent%)',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D7A5E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _habit.weeklyCompletionRate,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE3F2EC),
                        color: const Color(0xFF2D7A5E),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (index) {
                        final bool dayDone = _habit.weeklyStatus[index];
                        final bool isToday =
                            index == HabitDataHelper.todayIndex;

                        return Expanded(
                          child: Column(
                            children: [
                              Text(
                                HabitDataHelper.dayLabels[index],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isToday
                                      ? const Color(0xFF2D7A5E)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _habit.weeklyStatus[index] =
                                        !_habit.weeklyStatus[index];
                                  });
                                  widget.onHabitChanged();
                                },
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: dayDone
                                        ? const Color(0xFF2D7A5E)
                                        : const Color(0xFFF8FAFC),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: dayDone
                                          ? const Color(0xFF2D7A5E)
                                          : isToday
                                              ? const Color(0xFF2D7A5E)
                                              : const Color(0xFFCBD5E1),
                                      width: isToday ? 2 : 1.2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: dayDone
                                        ? Colors.white
                                        : Colors.transparent,
                                  ),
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
            ),
            const SizedBox(height: 16),

            // 3. Description Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notes & Description',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _habit.description.isEmpty
                          ? 'No additional notes provided for this habit.'
                          : _habit.description,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: _habit.description.isEmpty
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 4. Primary Action: Toggle Completed / Uncompleted
            FilledButton.icon(
              onPressed: _toggleTodayStatus,
              style: FilledButton.styleFrom(
                backgroundColor: isDone
                    ? const Color(0xFF475569)
                    : const Color(0xFF2D7A5E),
              ),
              icon: Icon(
                isDone ? Icons.undo_rounded : Icons.check_circle_rounded,
              ),
              label: Text(
                isDone ? 'Mark as Uncompleted' : 'Mark as Completed',
              ),
            ),
            const SizedBox(height: 12),

            // 5. Secondary Actions: Edit & Delete Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _navigateToEdit,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      side: const BorderSide(color: Color(0xFF2D7A5E)),
                      foregroundColor: const Color(0xFF2D7A5E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.edit_rounded, size: 19),
                    label: const Text(
                      'Edit Habit',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _confirmAndDeleteHabit,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      side: const BorderSide(color: Color(0xFFDC2626)),
                      foregroundColor: const Color(0xFFDC2626),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.delete_rounded, size: 19),
                    label: const Text(
                      'Delete',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}