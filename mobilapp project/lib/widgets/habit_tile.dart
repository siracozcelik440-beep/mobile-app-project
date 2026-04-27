import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.isCompletedToday,
    required this.onChanged,
    required this.onDelete,
  });

  final Habit habit;
  final bool isCompletedToday;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1.2,
      child: ListTile(
        leading: Checkbox(
          value: isCompletedToday,
          onChanged: onChanged,
        ),
        title: Text(
          habit.name,
          style: TextStyle(
            decoration: isCompletedToday ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text('Frequency: ${habit.frequency}'),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
          tooltip: 'Delete Habit',
        ),
      ),
    );
  }
}
