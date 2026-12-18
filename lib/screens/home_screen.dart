import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../utils/todo_storage.dart';
import '../screens/add_edit_todo_screen.dart';
import '../screens/view_todo_screen.dart';

enum FilterType {
  all,
  completed,
  active,
  today,
  tomorrow,
  thisWeek,
  overdue,
  colorRed,
  colorOrange,
  colorYellow,
  colorGreen,
  colorBlue,
  colorIndigo,
  colorPurple,
  colorWhite,
}

extension FilterTypeExtension on FilterType {
  String get label {
    switch (this) {
      case FilterType.all: return 'Все задачи';
      case FilterType.completed: return 'Выполнено';
      case FilterType.active: return 'В процессе';
      case FilterType.today: return 'Сегодня';
      case FilterType.tomorrow: return 'Завтра';
      case FilterType.thisWeek: return 'На этой неделе';
      case FilterType.overdue: return 'Просрочено';
      case FilterType.colorRed: return 'Красные';
      case FilterType.colorOrange: return 'Оранжевые';
      case FilterType.colorYellow: return 'Жёлтые';
      case FilterType.colorGreen: return 'Зелёные';
      case FilterType.colorBlue: return 'Голубые';
      case FilterType.colorIndigo: return 'Индиго';
      case FilterType.colorPurple: return 'Фиолетовые';
      case FilterType.colorWhite: return 'Белые';
    }
  }

  Color? get color {
    switch (this) {
      case FilterType.colorRed: return Colors.red[300];
      case FilterType.colorOrange: return Colors.orange[300];
      case FilterType.colorYellow: return Colors.yellow[300];
      case FilterType.colorGreen: return Colors.green[300];
      case FilterType.colorBlue: return Colors.blue[300];
      case FilterType.colorIndigo: return Colors.indigo[300];
      case FilterType.colorPurple: return Colors.purple[300];
      case FilterType.colorWhite: return Colors.white;
      default: return null;
    }
  }
}

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Todo> todos = [];
  FilterType _currentFilter = FilterType.all;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final loaded = await TodoStorage.loadTodos();
    setState(() {
      todos = loaded;
    });
  }

  Future<void> _saveTodos() async {
    await TodoStorage.saveTodos(todos);
  }

  List<Todo> _filterTodos(List<Todo> list) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime tomorrow = DateTime(now.year, now.month, now.day + 1);
    DateTime endOfWeek = today.add(Duration(days: 7 - today.weekday));

    List<Todo> filtered = list;

    switch (_currentFilter) {
      case FilterType.completed:
        filtered = filtered.where((t) => t.isCompleted).toList();
        break;
      case FilterType.active:
        filtered = filtered.where((t) => !t.isCompleted).toList();
        break;
      default:
        break;
    }

    switch (_currentFilter) {
      case FilterType.today:
        filtered = filtered.where((t) => t.dueDate != null && DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day) == today).toList();
        break;
      case FilterType.tomorrow:
        filtered = filtered.where((t) => t.dueDate != null && DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day) == tomorrow).toList();
        break;
      case FilterType.thisWeek:
        filtered = filtered.where((t) => t.dueDate != null && t.dueDate!.isAfter(today) && t.dueDate!.isBefore(endOfWeek.add(Duration(days: 1)))).toList();
        break;
      case FilterType.overdue:
        filtered = filtered.where((t) =>
        !t.isCompleted && t.dueDate != null && t.dueDate!.isBefore(DateTime.now())
        ).toList();
        break;
      default:
        break;
    }

    if (_currentFilter.color != null) {
      filtered = filtered.where((t) => t.color.value == _currentFilter.color!.value).toList();
    }

    return filtered;
  }

  void _addTodo() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditTodoScreen()),
    );
    if (result != null && result is Todo) {
      setState(() {
        todos.add(result);
      });
      _saveTodos();
    }
  }

  void _editTodo(Todo todo) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditTodoScreen(todo: todo)),
    );
    if (result != null && result is Todo) {
      setState(() {
        final index = todos.indexWhere((t) => t.id == todo.id);
        if (index != -1) {
          todos[index] = result;
        }
      });
      _saveTodos();
    }
  }

  void _deleteTodo(Todo todo) {
    setState(() {
      todos.removeWhere((t) => t.id == todo.id);
    });
    _saveTodos();
  }

  void _toggleComplete(Todo todo) {
    setState(() {
      todo.isCompleted = !todo.isCompleted;
    });
    _saveTodos();
  }

  @override
  Widget build(BuildContext context) {
    final filteredTodos = _filterTodos(todos);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Todo',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<FilterType>(
            onSelected: (FilterType result) {
              setState(() {
                _currentFilter = result;
              });
            },
            icon: Icon(Icons.filter_list, size: 30),
            tooltip: 'Фильтр задач',
            itemBuilder: (BuildContext context) => <PopupMenuEntry<FilterType>>[
              PopupMenuItem<FilterType>(value: FilterType.all, child: Text('Все задачи')),
              PopupMenuItem<FilterType>(value: FilterType.active, child: Text('В процессе')),
              PopupMenuItem<FilterType>(value: FilterType.completed, child: Text('Выполнено')),
              const PopupMenuDivider(),
              PopupMenuItem<FilterType>(value: FilterType.today, child: Text('Сегодня')),
              PopupMenuItem<FilterType>(value: FilterType.tomorrow, child: Text('Завтра')),
              PopupMenuItem<FilterType>(value: FilterType.thisWeek, child: Text('На этой неделе')),
              PopupMenuItem<FilterType>(value: FilterType.overdue, child: Text('Просрочено')),
              const PopupMenuDivider(),
              PopupMenuItem<FilterType>(value: FilterType.colorRed, child: Row(children: [ColorDot(color: Colors.red[300]!), Text(' Красные')])),
              PopupMenuItem<FilterType>(value: FilterType.colorOrange, child: Row(children: [ColorDot(color: Colors.orange[300]!), Text(' Оранжевые')])),
              PopupMenuItem<FilterType>(value: FilterType.colorYellow, child: Row(children: [ColorDot(color: Colors.yellow[300]!), Text(' Жёлтые')])),
              PopupMenuItem<FilterType>(value: FilterType.colorGreen, child: Row(children: [ColorDot(color: Colors.green[300]!), Text(' Зелёные')])),
              PopupMenuItem<FilterType>(value: FilterType.colorBlue, child: Row(children: [ColorDot(color: Colors.blue[300]!), Text(' Голубые')])),
              PopupMenuItem<FilterType>(value: FilterType.colorIndigo, child: Row(children: [ColorDot(color: Colors.indigo[300]!), Text(' Индиго')])),
              PopupMenuItem<FilterType>(value: FilterType.colorPurple, child: Row(children: [ColorDot(color: Colors.purple[300]!), Text(' Фиолетовые')])),
              PopupMenuItem<FilterType>(value: FilterType.colorWhite, child: Row(children: [ColorDot(color: Colors.white), Text(' Белые')])),
            ],
          ),
        ],
      ),
      body: filteredTodos.isEmpty
          ? Center(
        child: Text(
          'Нет запланированных задач',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
      )
          : ListView.builder(
        itemCount: filteredTodos.length,
        itemBuilder: (context, index) {
          final todo = filteredTodos[index];
          return InkWell(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ViewTodoScreen(todo: todo)),
              );
              if (result == null)
              {
                _loadTodos();
              }
            },
            child: Card(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              color: todo.color,
              child: ListTile(
                leading: Checkbox(
                  value: todo.isCompleted,
                  onChanged: (_) => _toggleComplete(todo),
                  activeColor: Colors.blue,
                ),
                title: Text(
                  todo.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: todo.isCompleted ? Colors.grey[600] : Colors.black87,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (todo.description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          todo.description,
                          style: TextStyle(
                            fontSize: 16,
                            color: todo.isCompleted ? Colors.grey[600] : Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (todo.dueDate != null)
                      Text(
                        'До: ${todo.dueDate!.day}.${todo.dueDate!.month}.${todo.dueDate!.year} ${todo.dueDate!.hour.toString().padLeft(2, '0')}:${todo.dueDate!.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: todo.isCompleted
                              ? Colors.grey[500]
                              : todo.dueDate!.isBefore(DateTime.now())
                              ? Colors.red[700]
                              : Colors.blue[900],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, size: 26),
                      onPressed: () => _editTodo(todo),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, size: 26),
                      onPressed: () => _deleteTodo(todo),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTodo,
        child: Icon(Icons.add, size: 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class ColorDot extends StatelessWidget {
  final Color color;
  const ColorDot({Key? key, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey[400]!, width: 1),
      ),
    );
  }
}