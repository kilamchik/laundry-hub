String _two(int value) => value.toString().padLeft(2, '0');

/// Форматує дату як «03.12 о 18:30».
String formatDateTime(DateTime date) {
  return '${_two(date.day)}.${_two(date.month)} '
      'о ${_two(date.hour)}:${_two(date.minute)}';
}

/// Форматує час як «18:30:05».
String formatTime(DateTime date) {
  return '${_two(date.hour)}:${_two(date.minute)}:${_two(date.second)}';
}
