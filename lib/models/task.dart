class Task {
  final String? id; // Changed from int? to String? to support Firestore IDs
  String title;
  String description;
  bool isCompleted;
  String date;

  Task({
    this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    required this.date,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    String? date,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
    );
  }

  // Converts Task instance to a Map structure for Firestore insertion
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': date,
      'isCompleted': isCompleted, // Stored as a pure boolean in Firestore
    };
  }

  // Maps custom document snapshots directly back into our application entities
  factory Task.fromMap(Map<String, dynamic> map, String documentId) {
    return Task(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: map['date'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}
