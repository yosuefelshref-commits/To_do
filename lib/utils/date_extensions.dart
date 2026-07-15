extension DateKeyExtension on DateTime {
  /// Converts DateTime into standard 'YYYY-MM-DD' String key
  String toDateKey() {
    return "$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}";
  }
}
