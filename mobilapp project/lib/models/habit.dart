class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.frequency,
    Map<String, bool>? completionByDate,
  }) : completionByDate = completionByDate ?? {};

  final String id;
  final String name;
  final String frequency;
  final Map<String, bool> completionByDate;

  bool isCompletedOn(String dateKey) => completionByDate[dateKey] ?? false;

  Habit toggleCompletion(String dateKey) {
    final updatedMap = Map<String, bool>.from(completionByDate);
    final currentValue = updatedMap[dateKey] ?? false;
    updatedMap[dateKey] = !currentValue;
    return Habit(
      id: id,
      name: name,
      frequency: frequency,
      completionByDate: updatedMap,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'frequency': frequency,
      'completionByDate': completionByDate,
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      frequency: json['frequency'] as String,
      completionByDate: (json['completionByDate'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, value as bool)),
    );
  }
}
