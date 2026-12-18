import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../utils/todo_storage.dart';

class ViewTodoScreen extends StatelessWidget {
  final Todo todo;

  const ViewTodoScreen({Key? key, required this.todo}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Просмотр задачи',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              todo.title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 16),
            if (todo.description.isNotEmpty)
              Text(
                todo.description,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black54,
                ),
              ),
            SizedBox(height: 24),
            if (todo.dueDate != null)
              Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.blue[700]),
                  SizedBox(width: 8),
                  Text(
                    'Выполнить: ${todo.dueDate!.day}.${todo.dueDate!.month}.${todo.dueDate!.year} '
                        '${todo.dueDate!.hour.toString().padLeft(2, '0')}:${todo.dueDate!.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: todo.dueDate!.isBefore(DateTime.now()) && !todo.isCompleted
                          ? Colors.red[700]
                          : Colors.blue[900],
                    ),
                  ),
                ],
              ),
            SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  todo.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: todo.isCompleted ? Colors.green[600] : Colors.grey[600],
                ),
                SizedBox(width: 8),
                Text(
                  todo.isCompleted ? 'Выполнено' : 'В работе',
                  style: TextStyle(
                    fontSize: 16,
                    color: todo.isCompleted ? Colors.green[700] : Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: todo.color.withOpacity(0.2),
                border: Border.all(color: todo.color.withOpacity(0.5)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Цвет задачи',
                style: TextStyle(
                  color: todo.color,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 32),
            if (!todo.isCompleted)
              ElevatedButton(
                onPressed: () async {
                  final updatedTodo = Todo(
                    id: todo.id,
                    title: todo.title,
                    description: todo.description,
                    isCompleted: true,
                    createdAt: todo.createdAt,
                    dueDate: todo.dueDate,
                    color: todo.color,
                  );
                  final todos = await TodoStorage.loadTodos();
                  final index = todos.indexWhere((t) => t.id == todo.id);
                  if (index != -1) {
                    todos[index] = updatedTodo;
                    await TodoStorage.saveTodos(todos);
                  }
                  Navigator.pop(context, null);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  ' Выполнено ✅ ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            SizedBox(height: 16),
            if (todo.isCompleted)
              ElevatedButton(
                onPressed: () async {
                  final updatedTodo = Todo(
                    id: todo.id,
                    title: todo.title,
                    description: todo.description,
                    isCompleted: false,
                    createdAt: todo.createdAt,
                    dueDate: todo.dueDate,
                    color: todo.color,
                  );
                  final todos = await TodoStorage.loadTodos();
                  final index = todos.indexWhere((t) => t.id == todo.id);
                  if (index != -1) {
                    todos[index] = updatedTodo;
                    await TodoStorage.saveTodos(todos);
                  }
                  Navigator.pop(context, null);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[600],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Вернуть в работу ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}