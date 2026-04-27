import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../services/habit_storage_service.dart';
import '../widgets/habit_tile.dart';
import 'add_habit_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final HabitStorageService _storageService = HabitStorageService();
  final List<Habit> _habits = <Habit>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final loadedHabits = await _storageService.loadHabits();
    if (!mounted) {
      return;
    }
    setState(() {
      _habits
        ..clear()
        ..addAll(loadedHabits);
      _isLoading = false;
    });
  }

  Future<void> _saveHabits() async {
    await _storageService.saveHabits(_habits);
  }

  String get _todayKey {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  double get _progress {
    if (_habits.isEmpty) {
      return 0;
    }

    final completed = _habits.where((h) => h.isCompletedOn(_todayKey)).length;
    return completed / _habits.length;
  }

  Future<void> _addNewHabit() async {
    final result = await Navigator.of(context).push<Habit>(
      MaterialPageRoute<Habit>(
        builder: (_) => const AddHabitScreen(),
      ),
    );

    if (result == null) {
      return;
    }

    setState(() {
      _habits.add(result);
    });
    await _saveHabits();
  }

  Future<void> _toggleHabitCompletion(int index) async {
    setState(() {
      _habits[index] = _habits[index].toggleCompletion(_todayKey);
    });
    await _saveHabits();
  }

  Future<void> _deleteHabit(int index) async {
    setState(() {
      _habits.removeAt(index);
    });
    await _saveHabits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker Dashboard'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewHabit,
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Today\'s Progress',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _progress,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 8),
                  Text('${(_progress * 100).toStringAsFixed(0)}% completed'),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _habits.isEmpty
                        ? const Center(
                            child: Text(
                              'No habits added yet.\nTap "Add Habit" to get started.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: _habits.length,
                            itemBuilder: (context, index) {
                              final habit = _habits[index];
                              return HabitTile(
                                habit: habit,
                                isCompletedToday: habit.isCompletedOn(_todayKey),
                                onChanged: (_) => _toggleHabitCompletion(index),
                                onDelete: () => _deleteHabit(index),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
