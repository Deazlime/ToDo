import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';
import 'dart:convert';

class TodoStorage
{
  static const String _key = 'todos';
  static Future<List<Todo>> loadTodos() async
  {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => Todo.fromJson(e as Map<String, dynamic>)).toList();
  }
  static Future<void> saveTodos(List<Todo> todos) async
  {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(todos.map((e) => e.toJson()).toList());
    await prefs.setString(_key, jsonString);
  }
}