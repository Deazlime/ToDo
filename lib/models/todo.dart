import 'package:flutter/material.dart';

class Todo
{
  String id;
  String title;
  String description;
  bool isCompleted;
  DateTime createdAt;
  DateTime? dueDate;
  Color color;

  Todo(
      {
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    Color? color,
  }) : color = color ?? Colors.grey[200]!;

  Map<String, dynamic> toJson()
  {
    return
      {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'color': color.value,
    };
  }
  factory Todo.fromJson(Map<String, dynamic> json)
  {
    return Todo(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      isCompleted: json['isCompleted'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
      color: Color(json['color'] as int),
    );
  }
}