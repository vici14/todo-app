import 'package:equatable/equatable.dart';

/// A recurring habit with a weekly completion target.
class Habit extends Equatable {
  final String id;
  final String title;
  final String? description;
  final int weeklyTarget;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Habit({
    required this.id,
    required this.title,
    this.description,
    this.weeklyTarget = 3,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Habit copyWith({
    String? id,
    String? title,
    String? description,
    int? weeklyTarget,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        weeklyTarget,
        isArchived,
        createdAt,
        updatedAt,
      ];
}