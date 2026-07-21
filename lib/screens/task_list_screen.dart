import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/task_detail_screen.dart';
import 'package:flutter_application_2/utils/firebase_service.dart';
import '../models/task.dart';
import '../utils/date_extensions.dart';
import '../widgets/horizontal_calendar.dart';
import '../widgets/task_info_bar.dart';
import '../widgets/task_item.dart';
import '../widgets/stay_focused_card.dart';
import 'package:flutter_application_2/screens/task_edit_screen.dart';
import 'package:flutter_application_2/screens/task_add_screen.dart';
import 'package:intl/intl.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  late List<DateTime> _calendarDays;
  final int _todayIndex = 180;
  String _searchQuery = "";

  late Stream<List<Task>> _tasksStream;

  @override
  void initState() {
    super.initState();
    _generateCalendarDays();
    _tasksStream = FirebaseService.instance.getTasksStream();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToSelectedDate(animate: false),
    );
  }

  void _generateCalendarDays() {
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);

    _calendarDays = List.generate(
      365,
      (index) => todayMidnight.add(Duration(days: index - _todayIndex)),
    );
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
      (_) => _scrollToSelectedDate(animate: false),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSearching = _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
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
            // The calendar is isolated out of the StreamBuilder entirely now
            Visibility(
              visible: !isSearching,
              maintainState: true,
              child: HorizontalCalendar(
                selectedDate: _selectedDate,
                calendarDays: _calendarDays,
                scrollController: _scrollController,
                onDateSelected: _changeSelectedDate,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              key: const ValueKey('search_bar_container'),
              child: TextField(
                key: const ValueKey('global_search_field'),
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
            // Pass necessary data down to a dedicated sub-view stream consumer
            Expanded(
              child: StreamBuilder<List<Task>>(
                stream: _tasksStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Something went wrong: ${snapshot.error}'),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final allTasks = snapshot.data ?? [];
                  return _TasksView(
                    allTasks: allTasks,
                    selectedDate: _selectedDate,
                    searchQuery: _searchQuery,
                    isSearching: isSearching,
                    onScrollToSelectedDate: _scrollToSelectedDate,
                    onDateChanged: (newDate) => setState(() {
                      _searchController.clear();
                      _searchQuery = "";
                      _selectedDate = newDate;
                    }),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4F46E5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskAddScreen(initialDate: _selectedDate),
            ),
          );
        },
      ),
    );
  }
}

/// Extracted Widget to explicitly contain operations processing the raw task array
class _TasksView extends StatelessWidget {
  final List<Task> allTasks;
  final DateTime selectedDate;
  final String searchQuery;
  final bool isSearching;
  final VoidCallback onScrollToSelectedDate;
  final ValueChanged<DateTime> onDateChanged;

  const _TasksView({
    required this.allTasks,
    required this.selectedDate,
    required this.searchQuery,
    required this.isSearching,
    required this.onScrollToSelectedDate,
    required this.onDateChanged,
  });

  String _formatTaskDateString(String dateKey) {
    try {
      final parsed = DateTime.parse(dateKey);
      return DateFormat('MMM d, yyyy').format(parsed);
    } catch (_) {
      return dateKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateKey = selectedDate.toDateKey();

    // Locally process collections strictly inside this isolated layout node
    final Map<String, List<Task>> tasksByDate = {};
    for (final task in allTasks) {
      tasksByDate.putIfAbsent(task.date, () => []);
      tasksByDate[task.date]!.add(task);
    }

    final allCurrentTasks = tasksByDate[dateKey] ?? [];
    final int tasksLeft = allCurrentTasks
        .where((task) => !task.isCompleted)
        .length;

    final List<Task> globalFilteredTasks = [];
    if (isSearching) {
      final queryLower = searchQuery.toLowerCase();
      for (final task in allTasks) {
        if (task.title.toLowerCase().contains(queryLower)) {
          globalFilteredTasks.add(task);
        }
      }
    }

    return Column(
      children: [
        Visibility(
          visible: !isSearching,
          maintainState: true,
          child: TaskInfoBar(
            tasksLeft: tasksLeft,
            onClearAll: () => _clearAllForSelectedDay(allCurrentTasks),
          ),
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
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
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
                                onDateChanged(DateTime.parse(task.date));
                                WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => onScrollToSelectedDate(),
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
                          final currentTask = allCurrentTasks[index];
                          return TaskItem(
                            task: currentTask,
                            onToggle: () => _toggleTask(currentTask),
                            onDelete: () => _deleteTask(currentTask),
                            onEdit: () => _editTask(context, currentTask),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TaskDetailScreen(task: currentTask),
                                ),
                              );
                            },
                          );
                        },
                      )),
        ),
        Visibility(
          visible: !isSearching,
          maintainState: true,
          child: StayFocusedCard(tasksLeft: tasksLeft),
        ),
      ],
    );
  }

  Future<void> _toggleTask(Task task) async {
    task.isCompleted = !task.isCompleted;
    await FirebaseService.instance.updateTask(task);
  }

  Future<void> _deleteTask(Task task) async {
    if (task.id != null) {
      await FirebaseService.instance.deleteTask(task.id!);
    }
  }

  void _editTask(BuildContext context, Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskEditScreen(task: task)),
    );
  }

  void _clearAllForSelectedDay(List<Task> currentTasks) async {
    for (var task in currentTasks) {
      if (task.id != null) {
        await FirebaseService.instance.deleteTask(task.id!);
      }
    }
  }
}
