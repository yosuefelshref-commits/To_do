import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/task_detail_screen.dart';
import 'package:flutter_application_2/utils/database_helper.dart';
import '../models/task.dart';
import '../utils/date_extensions.dart';
import '../widgets/horizontal_calendar.dart';
import '../widgets/task_info_bar.dart';
import '../widgets/task_item.dart';
import '../widgets/stay_focused_card.dart';
import 'package:flutter_application_2/screens/task_edit_screen.dart';
import 'package:flutter_application_2/screens/task_add_screen.dart';
import 'package:intl/intl.dart'; // Added for formatting dates in search results

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  final Map<String, List<Task>> _tasksByDate = {};
  late List<DateTime> _calendarDays;
  final int _todayIndex = 180;

  String _searchQuery = "";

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

  // Helper method to parse database date string back to a clean readable format
  String _formatTaskDateString(String dateKey) {
    try {
      // Assumes your dateKey format is YYYY-MM-DD
      final parsed = DateTime.parse(dateKey);
      return DateFormat('MMM d, yyyy').format(parsed);
    } catch (_) {
      return dateKey;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateKey = _selectedDate.toDateKey();
    final allCurrentTasks = _tasksByDate[dateKey] ?? [];
    final int tasksLeft = allCurrentTasks
        .where((task) => !task.isCompleted)
        .length;

    // --- NEW GLOBAL SEARCH LOGIC ---
    final bool isSearching = _searchQuery.isNotEmpty;
    final List<Task> globalFilteredTasks = [];

    if (isSearching) {
      // Loop through all dates in the map, not just the selected one
      _tasksByDate.forEach((date, tasksList) {
        for (final task in tasksList) {
          if (task.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
            globalFilteredTasks.add(task);
          }
        }
      });
    }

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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: const Color(0xFF3B82F6), height: 2.0),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Hide the calendar header during a global search to focus purely on results
            // if (!isSearching)
            HorizontalCalendar(
              selectedDate: _selectedDate,
              calendarDays: _calendarDays,
              scrollController: _scrollController,
              onDateSelected: _changeSelectedDate,
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search all tasks globally...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF64748B),
                    size: 20,
                  ),
                  suffixIcon: isSearching
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: Color(0xFF64748B),
                            size: 18,
                          ),
                          onPressed: () => setState(() {
                            _searchController.clear();
                            _searchQuery = "";
                          }),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            if (!isSearching)
              TaskInfoBar(
                tasksLeft: tasksLeft,
                onClearAll: _clearAllForSelectedDay,
              ),

            Expanded(
              child: isSearching
                  ? (globalFilteredTasks.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching tasks found anywhere!',
                              style: TextStyle(color: Color(0xFF94A3B8)),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: globalFilteredTasks.length,
                            itemBuilder: (context, index) {
                              final task = globalFilteredTasks[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  title: Text(
                                    task.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: task.isCompleted
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFF1E293B),
                                    ),
                                  ),
                                  subtitle: Text(
                                    task.description.isEmpty
                                        ? 'No description'
                                        : task.description,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  // Display when this task is due directly on the card
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0E7FF),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _formatTaskDateString(task.date),
                                      style: const TextStyle(
                                        color: Color(0xFF4F46E5),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  onTap: () {
                                    // --- MAGIC UX STEP ---
                                    // 1. Close search state
                                    setState(() {
                                      _searchController.clear();
                                      _searchQuery = "";
                                      // 2. Automatically jump the app to the target date!
                                      _selectedDate = DateTime.parse(task.date);
                                    });
                                    // 3. Smooth scroll the horizontal calendar row to match
                                    WidgetsBinding.instance
                                        .addPostFrameCallback(
                                          (_) => _scrollToSelectedDate(),
                                        );
                                  },
                                ),
                              );
                            },
                          ))
                  : (allCurrentTasks.isEmpty
                        ? const Center(
                            child: Text(
                              'No tasks scheduled for this day!',
                              style: TextStyle(color: Color(0xFF94A3B8)),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: allCurrentTasks.length,
                            itemBuilder: (context, index) {
                              return TaskItem(
                                task: allCurrentTasks[index],
                                onToggle: () =>
                                    _toggleTask(index, allCurrentTasks),
                                onDelete: () =>
                                    _deleteTask(index, allCurrentTasks),
                                onEdit: () => _editTask(index, allCurrentTasks),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TaskDetailScreen(
                                        task: allCurrentTasks[index],
                                      ),
                                    ),
                                  );
                                  await _loadTasks();
                                },
                              );
                            },
                          )),
            ),
            if (!isSearching) StayFocusedCard(tasksLeft: tasksLeft),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4F46E5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
        onPressed: () async {
          final bool? shouldRefresh = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => TaskAddScreen(initialDate: _selectedDate),
            ),
          );
          if (shouldRefresh == true) {
            await _loadTasks();
          }
        },
      ),
    );
  }

  // Kept old simple state management methods tied directly back to original local days maps
  Future<void> _toggleTask(int index, List<Task> baseList) async {
    baseList[index].isCompleted = !baseList[index].isCompleted;
    await DatabaseHelper.instance.update(baseList[index]);
    await _loadTasks();
  }

  Future<void> _deleteTask(int index, List<Task> baseList) async {
    await DatabaseHelper.instance.delete(baseList[index].id!);
    await _loadTasks();
  }

  Future<void> _editTask(int index, List<Task> baseList) async {
    final bool? shouldRefresh = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TaskEditScreen(task: baseList[index])),
    );
    if (shouldRefresh == true) {
      await _loadTasks();
    }
  }

  void _clearAllForSelectedDay() {
    final dateKey = _selectedDate.toDateKey();
    setState(() {
      _tasksByDate[dateKey]?.clear();
    });
  }
}
