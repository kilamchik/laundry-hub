/// Бізнес-правила валідації вхідних даних.
///
/// Кожен метод повертає текст помилки або `null`, якщо все гаразд.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final RegExp _digit = RegExp(r'\d');

  static const int minPasswordLength = 8;

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Введіть імʼя';
    if (text.length < 2) return 'Імʼя занадто коротке';
    if (_digit.hasMatch(text)) return 'Імʼя не може містити цифри';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Введіть email';
    if (!_email.hasMatch(text)) return 'Email має містити @ і домен';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Введіть пароль';
    if (text.length < minPasswordLength) {
      return 'Пароль має містити щонайменше $minPasswordLength символів';
    }
    return null;
  }

  static String? notEmpty(String? value, String message) {
    return (value?.trim() ?? '').isEmpty ? message : null;
  }

  static String? passwordConfirm(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Повторіть пароль';
    if (value != password) return 'Паролі не збігаються';
    return null;
  }

  static String? bookingStart(DateTime? start, {DateTime? now}) {
    if (start == null) return 'Оберіть дату й час';
    if (!start.isAfter(now ?? DateTime.now())) {
      return 'Час бронювання має бути в майбутньому';
    }
    return null;
  }
}
