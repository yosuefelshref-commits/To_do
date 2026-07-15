import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/task_detail_screen.dart';
import 'package:flutter_application_2/utils/database_helper.dart';
import '../models/task.dart';
import '../utils/date_extensions.dart';
import '../widgets/horizontal_calendar.dart';
import '../widgets/task_input_section.dart';
import '../widgets/task_info_bar.dart';
import '../widgets/task_item.dart';
import '../widgets/stay_focused_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  DateTime _selectedDate = DateTime.now();
  final Map<String, List<Task>> _tasksByDate = {};
  late List<DateTime> _calendarDays;
  final int _todayIndex = 180;

  @override
  void initState() {
    super.initState();

    _generateCalendarDays();

    _loadTasks();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToSelectedDate(animate: false),
    );
  }

  void _generateCalendarDays() {
    _calendarDays = List.generate(
      365,
      (index) => DateTime.now().add(Duration(days: index - _todayIndex)),
    );
  }

  Future<void> _loadTasks() async {
    final tasks = await DatabaseHelper.instance.getAllTasks();

    setState(() {
      _tasksByDate.clear();

      for (final task in tasks) {
        _tasksByDate.putIfAbsent(task.date, () => []);
        _tasksByDate[task.date]!.add(task);
      }
    });
  }

  void _scrollToSelectedDate({bool animate = true}) {
    if (!_scrollController.hasClients) return;

    final index = _calendarDays.indexWhere(
      (date) => date.toDateKey() == _selectedDate.toDateKey(),
    );
    if (index == -1) return;

    const itemWidth = 62.0;
    final screenWidth = MediaQuery.of(context).size.width;
    final targetOffset =
        (index * itemWidth) - (screenWidth / 2) + (itemWidth / 2);

    if (animate) {
      _scrollController.animateTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _scrollController.jumpTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
      );
    }
  }

  void _changeSelectedDate(DateTime newDate) {
    setState(() {
      _selectedDate = newDate;
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToSelectedDate(),
    );
  }

  Future<void> _addTask() async {
    final title = _titleController.text.trim();
    final subtitle = _subtitleController.text.trim();

    if (title.isEmpty) return;

    final task = Task(
      title: title,
      description: subtitle,
      date: _selectedDate.toDateKey(),
    );

    await DatabaseHelper.instance.insert(task);

    _titleController.clear();
    _subtitleController.clear();

    await _loadTasks();
  }

  Future<void> _toggleTask(int index) async {
    final dateKey = _selectedDate.toDateKey();
    final currentTasks = _tasksByDate[dateKey] ?? [];

    currentTasks[index].isCompleted = !currentTasks[index].isCompleted;

    await DatabaseHelper.instance.update(currentTasks[index]);

    await _loadTasks();
  }

  Future<void> _deleteTask(int index) async {
    final dateKey = _selectedDate.toDateKey();
    final currentTasks = _tasksByDate[dateKey] ?? [];

    await DatabaseHelper.instance.delete(currentTasks[index].id!);

    await _loadTasks();
  }

  void _clearAllForSelectedDay() {
    final dateKey = _selectedDate.toDateKey();
    setState(() {
      _tasksByDate[dateKey]?.clear();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateKey = _selectedDate.toDateKey();
    final currentTasks = _tasksByDate[dateKey] ?? [];
    final int tasksLeft = currentTasks
        .where((task) => !task.isCompleted)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Tasks',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF1E293B)),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: const Color(0xFF3B82F6), height: 2.0),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            HorizontalCalendar(
              selectedDate: _selectedDate,
              calendarDays: _calendarDays,
              scrollController: _scrollController,
              onDateSelected: _changeSelectedDate,
            ),
            TaskInputSection(
              titleController: _titleController,
              subtitleController: _subtitleController,
              onAddTask: _addTask,
            ),
            TaskInfoBar(
              tasksLeft: tasksLeft,
              onClearAll: _clearAllForSelectedDay,
            ),
            Expanded(
              child: currentTasks.isEmpty
                  ? const Center(
                      child: Text(
                        'No tasks scheduled for this day!',
                        style: TextStyle(color: Color(0xFF94A3B8)),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: currentTasks.length,
                      itemBuilder: (context, index) {
                        return TaskItem(
                          task: currentTasks[index],
                          onToggle: () => _toggleTask(index),
                          onDelete: () => _deleteTask(index),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    TaskDetailScreen(task: currentTasks[index]),
                              ),
                            );
                            await _loadTasks();
                          },
                        );
                      },
                    ),
            ),
            StayFocusedCard(tasksLeft: tasksLeft),
          ],
        ),
      ),
    );
  }
}
