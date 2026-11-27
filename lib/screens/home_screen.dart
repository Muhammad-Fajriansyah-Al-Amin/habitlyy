import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/habit_card.dart';
import '../widgets/weekly_tracker_card.dart';
import 'add_habit_screen.dart';
import 'habit_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Habit> _habits = HabitDataHelper.getSampleHabits();
  int _selectedIndex = 0;

  int get _totalHabits => _habits.length;

  int get _completedTodayCount =>
      _habits.where((habit) => habit.isCompletedToday).length;

  void _toggleHabitCompletion(Habit habit) {
    setState(() {
      habit.toggleToday();
    });

    final bool isNowCompleted = habit.isCompletedToday;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isNowCompleted
                  ? Icons.check_circle_rounded
                  : Icons.undo_rounded,
              color: isNowCompleted
                  ? const Color(0xFF6EE7B7)
                  : const Color(0xFFFCD34D),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isNowCompleted
                    ? 'Great job! "${habit.title}" marked as completed.'
                    : '"${habit.title}" marked as pending.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _navigateToAddHabit() async {
    final Habit? newHabit = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddHabitScreen(),
      ),
    );

    if (newHabit != null) {
      setState(() {
        _habits.insert(0, newHabit);
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('New habit "${newHabit.title}" added!'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _navigateToHabitDetail(Habit habit) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HabitDetailScreen(
          habit: habit,
          onHabitChanged: () {
            setState(() {});
          },
          onHabitUpdated: (Habit updatedHabit) {
            setState(() {
              final int index =
                  _habits.indexWhere((item) => item.id == updatedHabit.id);
              if (index != -1) {
                _habits[index] = updatedHabit;
              }
            });
          },
          onHabitDeleted: (String habitId) {
            final String deletedTitle = habit.title;
            setState(() {
              _habits.removeWhere((item) => item.id == habitId);
            });
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Habit "$deletedTitle" deleted.'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _selectedIndex == 0
            ? _buildDashboardTab()
            : _buildWeeklyOverviewTab(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddHabit,
        backgroundColor: const Color(0xFF2D7A5E),
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Habit',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(
              Icons.space_dashboard_rounded,
              color: Color(0xFF2D7A5E),
            ),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(
              Icons.bar_chart_rounded,
              color: Color(0xFF2D7A5E),
            ),
            label: 'Weekly',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        // 1. Header Greeting & Tanggal Hari Ini
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    HabitDataHelper.getTimeGreeting(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Habitly',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.today_rounded,
                        size: 14,
                        color: Color(0xFF2D7A5E),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          HabitDataHelper.getFormattedTodayDate(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2D7A5E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2EC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF2D7A5E).withValues(alpha: 0.2),
                ),
              ),
              child: const Icon(
                Icons.eco_rounded,
                color: Color(0xFF2D7A5E),
                size: 26,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 2. Daily Progress Card
        DailyProgressCard(
          totalHabits: _totalHabits,
          completedHabits: _completedTodayCount,
        ),
        const SizedBox(height: 16),

        // 3. Weekly Consistency Tracker (Mon - Sun)
        WeeklyTrackerCard(habits: _habits),
        const SizedBox(height: 22),

        // 4. Section Title Today's Habits
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's Habits",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
                letterSpacing: -0.3,
              ),
            ),
            Text(
              '$_completedTodayCount of$_totalHabits done',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 5. Habit List atau Empty State
        if (_habits.isEmpty)
          _buildEmptyStateCard()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _habits.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final Habit habit = _habits[index];
              return HabitCard(
                habit: habit,
                onTap: () => _navigateToHabitDetail(habit),
                onToggleComplete: () => _toggleHabitCompletion(habit),
              );
            },
          ),
      ],
    );
  }

  Widget _buildWeeklyOverviewTab() {
    final int totalSlots = _habits.length * 7;
    final int totalCompletedSlots = _habits.fold<int>(
      0,
      (sum, habit) => sum + habit.completedDaysThisWeek,
    );
    final int weeklyRatePercent = totalSlots == 0
        ? 0
        : ((totalCompletedSlots / totalSlots) * 100).round();

    Habit? topHabit;
    for (final habit in _habits) {
      if (topHabit == null ||
          habit.completedDaysThisWeek > topHabit.completedDaysThisWeek) {
        topHabit = habit;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        const Text(
          'Weekly Overview',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Track your 7-day habit consistency & summary',
          style: TextStyle(
            fontSize: 13.5,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 20),

        // GridView 2x2 Ringkasan Statistik Mingguan
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _buildStatBox(
              title: 'Weekly Rate',
              value: '$weeklyRatePercent%',
              icon: Icons.pie_chart_rounded,
              accentColor: const Color(0xFF2D7A5E),
            ),
            _buildStatBox(
              title: 'Habits Done',
              value: '$totalCompletedSlots / $totalSlots',
              icon: Icons.check_circle_rounded,
              accentColor: const Color(0xFF0D9488),
            ),
            _buildStatBox(
              title: 'Active Habits',
              value: '${_habits.length} Habits',
              icon: Icons.layers_rounded,
              accentColor: const Color(0xFF2563EB),
            ),
            _buildStatBox(
              title: 'Top Streak',
              value: topHabit == null
                  ? '0 Days'
                  : '${topHabit.completedDaysThisWeek}/7 Days',
              icon: Icons.local_fire_department_rounded,
              accentColor: const Color(0xFFD97706),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Kartu Matriks Kebiasaan Mingguan (Senin - Minggu)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '7-Day Habit Matrix',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap any day circle to toggle completion status',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 16),
                if (_habits.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No habits available yet.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    ),
                  )
                else ...[
                  // Header Hari (M T W T F S S)
                  Row(
                    children: [
                      const Expanded(
                        flex: 4,
                        child: Text(
                          'Habit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                      ...List.generate(7, (index) {
                        final bool isToday =
                            index == HabitDataHelper.todayIndex;
                        return Expanded(
                          flex: 1,
                          child: Center(
                            child: Text(
                              HabitDataHelper.dayLabels[index][0],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isToday
                                    ? const Color(0xFF2D7A5E)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const Divider(height: 20, color: Color(0xFFE6ECE9)),
                  // Baris per Habit
                  ...List.generate(_habits.length, (habitIdx) {
                    final Habit habit = _habits[habitIdx];
                    final Color catColor =
                        HabitDataHelper.getCategoryColor(habit.category);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Row(
                              children: [
                                Icon(habit.icon, size: 18, color: catColor),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    habit.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...List.generate(7, (dayIdx) {
                            final bool isDone = habit.weeklyStatus[dayIdx];
                            return Expanded(
                              flex: 1,
                              child: Center(
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      habit.weeklyStatus[dayIdx] =
                                          !habit.weeklyStatus[dayIdx];
                                    });
                                  },
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? const Color(0xFF2D7A5E)
                                          : const Color(0xFFF1F5F9),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isDone
                                            ? const Color(0xFF2D7A5E)
                                            : const Color(0xFFCBD5E1),
                                        width: 1,
                                      ),
                                    ),
                                    child: isDone
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatBox({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: accentColor),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyStateCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFE3F2EC),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.spa_rounded,
                size: 32,
                color: Color(0xFF2D7A5E),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Habits Yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap the "+ Add Habit" button below to start building your daily routine.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}