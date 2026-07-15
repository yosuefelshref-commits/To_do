import 'package:flutter/material.dart';
import '../utils/date_extensions.dart';

class HorizontalCalendar extends StatelessWidget {
  final DateTime selectedDate;
  final List<DateTime> calendarDays;
  final ScrollController scrollController;
  final ValueChanged<DateTime> onDateSelected;

  const HorizontalCalendar({
    super.key,
    required this.selectedDate,
    required this.calendarDays,
    required this.scrollController,
    required this.onDateSelected,
  });

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final nowKey = DateTime.now().toDateKey();
    final selectedKey = selectedDate.toDateKey();

    return Column(
      children: [
        // Month Header Navigation
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Color(0xFF64748B)),
                onPressed: () {
                  onDateSelected(
                    DateTime(
                      selectedDate.year,
                      selectedDate.month - 1,
                      selectedDate.day,
                    ),
                  );
                },
              ),
              Text(
                '${_months[selectedDate.month - 1]} ${selectedDate.year}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
                onPressed: () {
                  onDateSelected(
                    DateTime(
                      selectedDate.year,
                      selectedDate.month + 1,
                      selectedDate.day,
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // Horizontal Date Selector
        SizedBox(
          height: 74,
          child: ListView.builder(
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: calendarDays.length,
            itemBuilder: (context, index) {
              final date = calendarDays[index];
              final isSelected = date.toDateKey() == selectedKey;
              final isToday = date.toDateKey() == nowKey;

              Color backgroundColor = Colors.white;
              if (isSelected) {
                backgroundColor = const Color(0xFF355CCA);
              } else if (isToday) {
                backgroundColor = const Color(0xFFEFF6FF);
              }

              Color borderColor = const Color(0xFFE2E8F0);
              if (isSelected) {
                borderColor = const Color(0xFF355CCA);
              } else if (isToday) {
                borderColor = const Color(0xFFBFDBFE);
              }

              return InkWell(
                onTap: () => onDateSelected(date),
                child: Container(
                  width: 54,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _weekdays[date.weekday - 1].toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white70
                              : (isToday
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF64748B)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : (isToday
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF1E293B)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
