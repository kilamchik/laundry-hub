/// Форматує дату як «03.12 о 18:30».
String formatDateTime(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(date.day)}.${two(date.month)} '
      'о ${two(date.hour)}:${two(date.minute)}';
}
