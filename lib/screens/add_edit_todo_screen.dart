import 'package:flutter/material.dart';
import '../models/todo.dart';
import 'dart:math' as math;

class AddEditTodoScreen extends StatefulWidget
{
  final Todo? todo;

  const AddEditTodoScreen({Key? key, this.todo}) : super(key: key);

  @override
  State<AddEditTodoScreen> createState() => _AddEditTodoScreenState();
}

class _AddEditTodoScreenState extends State<AddEditTodoScreen>
{
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  Color _selectedColor = Colors.grey[200]!;

  @override
  void initState()
  {
    super.initState();
    _titleController = TextEditingController(text: widget.todo?.title ?? '');
    _descriptionController = TextEditingController(text: widget.todo?.description ?? '');

    if (widget.todo != null)
    {
      _selectedDate = widget.todo?.dueDate;
      if (_selectedDate != null)
      {
        _selectedTime = TimeOfDay.fromDateTime(_selectedDate!);
      }
      _selectedColor = widget.todo!.color;
    }
  }

  @override
  void dispose()
  {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _generateId()
  {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        if (_selectedTime == null)
        {
          _selectedTime = TimeOfDay.now();
        }
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async
  {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null)
    {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _save()
  {
    final title = _titleController.text.trim();
    if (title.isEmpty)
    {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Введите название задачи', style: TextStyle(fontSize: 16)),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    DateTime? dueDate;
    if (_selectedDate != null && _selectedTime != null)
    {
      final date = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
      dueDate = date;
    }

    final newTodo = Todo(
      id: widget.todo?.id ?? _generateId(),
      title: title,
      description: _descriptionController.text.trim(),
      isCompleted: widget.todo?.isCompleted ?? false,
      createdAt: widget.todo?.createdAt ?? DateTime.now(),
      dueDate: dueDate,
      color: _selectedColor,
    );

    Navigator.pop(context, newTodo);
  }

  void _delete()
  {
    if (widget.todo != null)
    {
      Navigator.pop(context, null);
    }
  }

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.todo == null ? 'Добавить задачу' : 'Редактировать задачу',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: widget.todo != null
            ? [
          IconButton(
            icon: Icon(Icons.delete, size: 28),
            onPressed: _delete,
          ),
        ]
            : [],
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Название задачи *',
                  labelStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
                  hintStyle: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  border: OutlineInputBorder(),
                ),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                autofocus: true,
                maxLines: 1,
              ),
              SizedBox(height: 24),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Описание (опционально)',
                  labelStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
                  hintStyle: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  border: OutlineInputBorder(),
                ),
                style: TextStyle(fontSize: 18, color: Colors.black),
                maxLines: 5,
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => _selectDate(context),
                    child: Text('Выбрать дату'),
                  ),
                  SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () => _selectTime(context),
                    child: Text('Выбрать время'),
                  ),
                ],
              ),
              SizedBox(height: 24),
              if (_selectedDate != null || _selectedTime != null)
                Text(
                  'Выполнить: ${_selectedDate != null ? '${_selectedDate!.day}.${_selectedDate!.month}.${_selectedDate!.year}' : ''} '
                      '${_selectedTime != null ? '${_selectedTime!.hour}:${_selectedTime!.minute}' : ''}',
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
              SizedBox(height: 24),
              Text(
                'Выберите цвет:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final color in [
                    Colors.white,
                    Colors.red[300]!,
                    Colors.orange[300]!,
                    Colors.yellow[300]!,
                    Colors.green[300]!,
                    Colors.blue[300]!,
                    Colors.indigo[300]!,
                    Colors.purple[300]!,
                  ])
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedColor = color;
                        });
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedColor == color ? Colors.black : Colors.grey[300]!,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                child: Text(widget.todo == null ? 'Добавить' : 'Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}